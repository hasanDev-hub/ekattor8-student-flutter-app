import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:ekattor8_student_app/consts/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/fee_model.dart';

class FeePage extends StatefulWidget {
  static const routeName = '/fee';
  const FeePage({super.key});

  @override
  State<FeePage> createState() => _FeePageState();
}

class _FeePageState extends State<FeePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic fee;
  dynamic issueDate;
  dynamic dt;
  dynamic dissue;
  dynamic start;
  dynamic end;
  var inputFormat = DateFormat('yyyy-MM-dd HH:mm');
  var outputFormat = DateFormat('dd/MM/yy');

  String selectedValue = 'all';
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<FeeModel> feeData = [];
  List<Invoice> feeDataDemo = [];

  filterFee() async {
    setState(() {
      isLoading = true;
      feeData.clear();
      feeDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");
    final start = dateRange.start;
    final end = dateRange.end;

    String datesString =
        '${start.year}/${start.month}/${start.day}-${end.year}/${end.month}/${end.day}';

    // print(token);
    // print("Date Range");
    // print(datesString);

    var url = "$baseUrl/api/fee_list";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        // 'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {'date_range': datesString},
    );

    // print(response.body);

    if (response.statusCode == 201) {
      // print(response.body);
      fee = jsonDecode(response.body);
      FeeModel feeModel = FeeModel(
        classId: fee['class_id'],
        className: fee['class_name'],
        sectionId: fee['section_id'],
        sectionName: fee['section_name'],
        schoolId: fee['school_id'],
        sessionId: fee['session_id'],
        invoices: [],
      );
      setState(() {
        feeData.add(feeModel);
      });

      for (var data in fee["invoices"]) {
        if (selectedValue == 'all') {
          issueDate = int.parse(data["timestamp"].toString());
          dt = DateTime.fromMillisecondsSinceEpoch(issueDate * 1000);
          dissue = DateFormat('d MMM,yyyy').format(dt);
          Invoice feedemo = Invoice(
            id: data["id"],
            title: data["title"],
            totalAmount: data["total_amount"],
            paymentMethod: data["payment_method"],
            paidAmount: data["paid_amount"],
            status: data["status"],
            timestamp: dissue,
          );

          setState(() {
            feeDataDemo.add(feedemo);
          });
        }

        if (data["status"] == selectedValue) {
          issueDate = int.parse(data["timestamp"].toString());
          dt = DateTime.fromMillisecondsSinceEpoch(issueDate * 1000);
          dissue = DateFormat('d MMM,yyyy').format(dt);
          Invoice feedemo = Invoice(
            id: data["id"],
            title: data["title"],
            totalAmount: data["total_amount"],
            paymentMethod: data["payment_method"],
            paidAmount: data["paid_amount"],
            status: data["status"],
            timestamp: dissue,
          );
          setState(() {
            feeDataDemo.add(feedemo);
          });
        } else {
          issueDate = int.parse(data["timestamp"].toString());
          dt = DateTime.fromMillisecondsSinceEpoch(issueDate * 1000);
          dissue = DateFormat('d MMM,yyyy').format(dt);
          // ignore: unused_local_variable
          Invoice feedemo = Invoice(
            id: data["id"],
            title: data["title"],
            totalAmount: data["total_amount"],
            paymentMethod: data["payment_method"],
            paidAmount: data["paid_amount"],
            status: data["status"],
            timestamp: dissue,
          );
        }
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    filterFee();
    super.initState();
  }

  static var status = ['all', 'paid', 'unpaid', 'pending'];

  DateTimeRange dateRange = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    ),
  );

  Future pickDateRange() async {
    DateTimeRange? newDateRange = await showDateRangePicker(
      context: context,
      initialDateRange: dateRange,
      firstDate: DateTime(2019),
      lastDate: DateTime(2099),
    );
    setState(() {
      dateRange = newDateRange ?? dateRange;

      // if (newDateRange == null) return;
      // setState(() => dateRange = newDateRange);
    });
  }

  Future<void> _launchURL(String url) async {
    final link = Uri.parse(url);
    if (!await launchUrl(link, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $link');
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = inputFormat.parse(dateRange.start.toString());
    final end = inputFormat.parse(dateRange.end.toString());
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: kAppDefaultColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        title: const Text('Fee & Payment', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'fee'),
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 185,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: Colors.blue.withOpacity(0.1),
                    ),
                    child: MaterialButton(
                      onPressed: pickDateRange,
                      child: Center(
                        child: Text(
                          '${outputFormat.format(start)} - ${outputFormat.format(end)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: kAppDefaultColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2(
                        isExpanded: true,
                        hint: const Center(
                          child: Text(
                            "Select Status",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: kAppDefaultColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        items: status
                            .map(
                              (item) => DropdownMenuItem<String>(
                                value: item,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Text(
                                    item.replaceFirst(
                                      item[0],
                                      item[0].toUpperCase(),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: kAppDefaultColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        value: selectedValue,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                        ), //white color
                        onChanged: (value) {
                          setState(() {
                            selectedValue = value!;
                          });
                          filterFee();
                        },
                        buttonStyleData: ButtonStyleData(
                          padding: const EdgeInsets.only(left: 14, right: 14),
                          height: 40,
                          width: 160,
                          decoration: BoxDecoration(
                            color: const Color(0XFFE7F5FE),
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.white,
                                blurRadius: 1,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          elevation: 1,
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.keyboard_arrow_down_outlined),
                          iconSize: 18,
                          iconEnabledColor: kAppDefaultColor,
                          iconDisabledColor: kAppDefaultColor,
                        ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 300,
                          width: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.white,
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromARGB(31, 49, 49, 49),
                                blurRadius: 12,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          offset: const Offset(0, 0),
                          scrollbarTheme: ScrollbarThemeData(
                            radius: const Radius.circular(40),
                            thickness: MaterialStateProperty.all(6),
                            thumbVisibility: MaterialStateProperty.all(true),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          height: 40,
                          padding: EdgeInsets.only(left: 14, right: 14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: InkWell(
                  onTap: () {
                    filterFee();
                  },
                  child: SizedBox(
                    height: 45,
                    child: Container(
                      width: 140,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0XFF00A2FE),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Center(
                        child: Text(
                          "Filter",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0XFFFAFDFE),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            feeList(),
          ],
        ),
      ),
    );
  }

  feeList() {
    if (isLoading && feeDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return feeDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.70,
                child: ListView.builder(
                  itemCount: feeDataDemo.length,
                  shrinkWrap: true,
                  // physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.34,
                        child: Card(
                          elevation: 0.3,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Invoice Id",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      feeDataDemo[index].id.toString().padLeft(
                                        8,
                                        '0',
                                      ),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0XFF7C7F8D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(thickness: 0.5),

                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Invoice Title",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      feeDataDemo[index].title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0XFF7C7F8D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(thickness: 0.5),

                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Total Amount",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      feeDataDemo[index].totalAmount.toString(),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0XFF7C7F8D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(thickness: 0.5),

                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Paid Amount",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      feeDataDemo[index].paidAmount.toString(),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0XFF7C7F8D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(thickness: 0.5),

                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 10,
                                  right: 10,
                                ),
                                child: Row(
                                  children: [
                                    const Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(bottom: 0),
                                        child: Center(
                                          child: Text(
                                            "",
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (feeDataDemo[index].status == "unpaid")
                                      Row(
                                        children: [
                                          Container(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                0.22,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                0.050,
                                            decoration: BoxDecoration(
                                              color: const Color(0XFFFEE4EB),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Center(
                                              child: Text(
                                                feeDataDemo[index].status
                                                    .capitalize(),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0XFFF2547B),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Center(
                                            child: InkWell(
                                              onTap: () async {
                                                sharedPreferences =
                                                    await SharedPreferences.getInstance();
                                                var email = sharedPreferences!
                                                    .getString("email");
                                                var password =
                                                    sharedPreferences!
                                                        .getString("password");
                                                DateTime currentDateTime =
                                                    DateTime.now();
                                                int currentTimestamp =
                                                    (currentDateTime
                                                                .millisecondsSinceEpoch /
                                                            1000)
                                                        .floor();

                                                String authToken =
                                                    'Basic ${base64Encode(utf8.encode('$email:$password:$currentTimestamp'))}';
                                                // print(authToken);
                                                final url =
                                                    '$baseUrl/web_redirect_to_pay_fee?auth=$authToken&&fee_id=${feeDataDemo[index].id}&&unique_id=ekattor8bycreativeitem';
                                                // print(url);
                                                _launchURL(url);
                                              },
                                              child: SizedBox(
                                                height:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.height *
                                                    0.05,
                                                child: Container(
                                                  width: 80,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0XFF00A2FE,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                  ),
                                                  child: const Center(
                                                    child: Text(
                                                      "Pay",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Color(
                                                          0XFFFAFDFE,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (feeDataDemo[index].status == "paid")
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.22,
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.050,
                                        decoration: BoxDecoration(
                                          color: const Color(0XFFDAFEEB),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            feeDataDemo[index].status
                                                .capitalize(),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0XFF3DC57B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (feeDataDemo[index].status == "pending")
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.22,
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.050,
                                        decoration: BoxDecoration(
                                          color: const Color(0XFFfcf5db),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            feeDataDemo[index].status
                                                .capitalize(),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0XFFffc700),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 60,
                        left: 90,
                        right: 90,
                      ),
                      child: Image.asset(
                        'assets/images/no_data_found.png',
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const Text(
                    'No data found for the selected date range',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0XFF7C7F8D),
                    ),
                  ),
                ],
              ),
            );
    }
  }
}
