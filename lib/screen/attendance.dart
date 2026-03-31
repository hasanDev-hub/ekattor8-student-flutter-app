import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/attendance_model.dart';

class AttendancePage extends StatefulWidget {
  static const routeName = '/attendance';
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? selectedMonth = DateFormat.MMMM().format(DateTime.now());
  String? selectedYear = DateFormat.y().format(DateTime.now());

  int startingYear = 2015;
  dynamic totalDays;
  late List<String> yearList;
  bool isLoading = false;

  SharedPreferences? sharedPreferences;
  dynamic attendance;
  dynamic attendanceDate;
  dynamic dt;
  dynamic d12;
  dynamic month;
  dynamic lastIndex;

  List<AttendanceModel> attendanceData = [];
  List<Attendance> attendanceDataDemo = [];

  @override
  void initState() {
    super.initState();

    // Take the input year, month number, and pass it inside DateTime()
    var now = DateTime(
      int.parse(selectedYear!),
      (items.indexOf(selectedMonth!) + 1),
    );

    // Getting the total number of days of the month
    totalDays = daysInMonth(now);
    yearList = List.generate(
      (int.parse(selectedYear!) - startingYear) + 1,
      (index) => (startingYear + index).toString(),
    );

    fetchAttendance();
  }

  fetchAttendance() async {
    var now = DateTime(
      int.parse(selectedYear!),
      (items.indexOf(selectedMonth!) + 1),
    );

    setState(() {
      isLoading = true;
      attendanceData.clear();
      attendanceDataDemo.clear();

      // Getting the total number of days of the month
      totalDays = daysInMonth(now);
    });

    // print(items.indexOf(selectedMonth!));
    // print(selectedMonth?.characters.take(3));

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    var url = "$baseUrl/api/attendance";

    final response = await http.post(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      body: {
        'month': selectedMonth?.characters.take(3).toString(),
        'year': selectedYear.toString(),
      },
    );

    // print(response.body);

    if (response.statusCode == 201) {
      // print(response.body);
      attendance = jsonDecode(response.body);
      AttendanceModel attendanceModel = AttendanceModel(
        classId: attendance['class_id'],
        className: attendance['class_name'],
        schoolId: attendance['school_id'],
        sectionId: attendance['section_id'],
        sectionName: attendance['section_name'],
        sessionId: attendance['session_id'],
        attedances: [],
      );
      setState(() {
        attendanceData.add(attendanceModel);
      });

      for (int i = 1; i <= totalDays; i++) {
        Attendance attendancedemo = Attendance(
          id: i,
          status: '-',
          timestamp: dateFormatter(i),
        );

        setState(() {
          attendanceDataDemo.add(attendancedemo);
        });
      }

      for (var data in attendance["attedances"]) {
        attendanceDate = int.parse(
          data["timestamp"],
        ); //DateTime.parse(item['date']).month == now.month).toList()
        dt = DateTime.fromMillisecondsSinceEpoch(attendanceDate * 1000);
        //d12 = DateFormat('dd/MM/yyyy, hh:mm a').format(dt);
        d12 = DateFormat('EEE').format(dt);
        final RegExp regexp = RegExp(r'^0+(?=.)');
        var date = DateFormat('dd').format(dt);
        date = date.replaceAll(regexp, '');
        // print(date);
        final tile = attendanceDataDemo.firstWhere(
          (item) => item.id == int.parse(date),
        );
        // setState(() => tile.status = data["status"]);
        setState(() {
          tile.status = data["status"];
          tile.timestamp = d12;
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  final List<String> items = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String dateFormatter(dayNumber) {
    String formattedDay = dayNumber.toString().padLeft(2, '0');
    String formattedMonth = (items.indexOf(selectedMonth!) + 1)
        .toString()
        .padLeft(2, '0');

    var dayString = "$selectedYear-$formattedMonth-$formattedDay";

    DateTime date = DateTime.parse(dayString);
    // print(date);

    dynamic dayData =
        '{ "1" : "Mon", "2" : "Tue", "3" : "Wed", "4" : "Thu", "5" : "Fri", "6" : "Sat", "7" : "Sun" }';

    return json.decode(dayData)['${date.weekday}'];
  }

  // String dateFormatter(timestamp) {
  //   DateTime date;
  //   timestamp = 1662660000;
  //   date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

  //   dynamic dayData =
  //       '{ "1" : "Mon", "2" : "Tue", "3" : "Wed", "4" : "Thur", "5" : "Fri", "6" : "Sat", "7" : "Sun" }';

  //   dynamic monthData =
  //       '{ "1" : "Jan", "2" : "Feb", "3" : "Mar", "4" : "Apr", "5" : "May", "6" : "June", "7" : "Jul", "8" : "Aug", "9" : "Sep", "10" : "Oct", "11" : "Nov", "12" : "Dec" }';

  //   return json.decode(dayData)['${date.weekday}'] +
  //     ", " +
  //     date.day.toString() +
  //     " " +
  //     json.decode(monthData)['${date.month}'] +
  //     " " +
  //     date.year.toString();
  // }

  // this returns the last date of the month using DateTime
  int daysInMonth(DateTime date) {
    var firstDayThisMonth = DateTime(date.year, date.month, date.day);
    var firstDayNextMonth = DateTime(
      firstDayThisMonth.year,
      firstDayThisMonth.month + 1,
      firstDayThisMonth.day,
    );
    return firstDayNextMonth.difference(firstDayThisMonth).inDays;
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Attendance', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'attendance'),
      body: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  const Expanded(
                    flex: 1,
                    child: Padding(
                      padding: EdgeInsets.only(top: 15.0),
                      child: Text(
                        'Filter: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20, left: 10),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2(
                          isExpanded: true,
                          hint: const Center(
                            child: Text(
                              "Select Month",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: kAppDefaultColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          items: items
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
                          value: selectedMonth,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ), //white color
                          onChanged: (value) {
                            setState(() {
                              selectedMonth = value as String;
                            });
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
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20, left: 10),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2(
                          isExpanded: true,
                          hint: const Center(
                            child: Text(
                              "Select Year",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: kAppDefaultColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          items: yearList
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
                          value: selectedYear,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ), //white color
                          onChanged: (value) {
                            setState(() {
                              selectedYear = value as String;
                            });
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
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Center(
                child: InkWell(
                  onTap: () {
                    fetchAttendance();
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
            attendanceList(),
          ],
        ),
      ),
    );
  }

  attendanceList() {
    if (isLoading && attendanceDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return attendanceDataDemo.isEmpty
          ? SizedBox(
              height: MediaQuery.of(context).size.height * 0.68,
              child: Column(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 60,
                        left: 70,
                        right: 70,
                      ),
                      child: Image.asset(
                        'assets/images/no_data_found.png',
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const Text(
                    'No data found for selected filter',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0XFF7C7F8D),
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Card(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(
                        left: 10,
                        top: 10,
                        right: 10,
                        bottom: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Date",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Day",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              "Status",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1.5),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * .58,
                      child: ListView.builder(
                        itemCount: attendanceDataDemo.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        attendanceDataDemo[index].id.toString(),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0XFF7C7F8D),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        attendanceDataDemo[index].timestamp
                                            .toString(),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0XFF7C7F8D),
                                        ),
                                      ),
                                    ),
                                    if (attendanceDataDemo[index].status
                                            .toString() ==
                                        '1')
                                      const Expanded(
                                        flex: 1,
                                        child: Center(
                                          child: Text(
                                            'P',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0XFF3DC57B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (attendanceDataDemo[index].status
                                            .toString() ==
                                        '0')
                                      const Expanded(
                                        flex: 1,
                                        child: Center(
                                          child: Text(
                                            'A',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (attendanceDataDemo[index].status
                                            .toString() ==
                                        '-')
                                      const Expanded(
                                        flex: 1,
                                        child: Center(
                                          child: Text(
                                            '-',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0XFF7C7F8D),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (index == 0 ||
                                  index != attendanceData.length - 1)
                                const Divider(height: 1, thickness: 0.5),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
    }
  }
}
