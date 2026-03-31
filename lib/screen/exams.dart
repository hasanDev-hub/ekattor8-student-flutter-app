import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/exams_model.dart';

class ExamsPage extends StatefulWidget {
  static const routeName = '/exam';
  const ExamsPage({super.key});

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic exams;
  dynamic examStartDate;
  dynamic examEndDate;
  dynamic dt1;
  dynamic dt2;
  dynamic dstart;
  dynamic dend;
  String selectedValue = "Upcoming";
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<ExamsModel> examsData = [];
  List<Exam> examsDataDemo = [];

  fetchExams() async {
    setState(() {
      isLoading = true;
      examsData.clear();
      examsDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/exam_list";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 201) {
      // print(response.body);
      exams = jsonDecode(response.body);
      ExamsModel examsModel = ExamsModel(
        classId: exams['class_id'],
        className: exams['class_name'],
        sectionId: exams['section_id'],
        sectionName: exams['section_name'],
        schoolId: exams['school_id'],
        sessionId: exams['session_id'],
        exams: [],
      );
      setState(() {
        examsData.add(examsModel);
      });

      for (var data in exams["exams"]) {
        if (data["status"] == selectedValue) {
          examStartDate = int.parse(data["starting_time"]);
          dt1 = DateTime.fromMillisecondsSinceEpoch(examStartDate * 1000);
          dstart = DateFormat('d MMM,yyyy  h:mm a').format(dt1);
          examEndDate = int.parse(data["ending_time"]);
          dt2 = DateTime.fromMillisecondsSinceEpoch(examEndDate * 1000);
          dend = DateFormat('d MMM,yyyy  h:mm a').format(dt2);
          Exam examsdemo = Exam(
            id: data["id"],
            name: data["name"],
            examType: data["exam_type"],
            subjectId: data["subject_id"],
            subjectName: data["subject_name"],
            startingTime: dstart,
            endingTime: dend,
            totalMarks: data["total_marks"],
            status: data["status"],
          );

          setState(() {
            examsDataDemo.add(examsdemo);
          });
        }
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    fetchExams();
    super.initState();
  }

  static var examStatus = ['Expired', 'Upcoming'];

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
        title: const Text('Exam List', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'exam'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.only(top: 15.0),
                      child: Text(
                        'Exam schedule: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DropdownButtonHideUnderline(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20, left: 10),
                        child: DropdownButton2(
                          isExpanded: true,
                          hint: const Padding(
                            padding: EdgeInsets.only(left: 10.0),
                            child: Text(
                              "Select a Exam",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: kAppDefaultColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          items: examStatus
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

                            fetchExams();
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
            examList(),
          ],
        ),
      ),
    );
  }

  examList() {
    if (isLoading && examsDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return examsDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.78,
                child: ListView.builder(
                  itemCount: examsDataDemo.length,
                  shrinkWrap: true,
                  //physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.34,
                        child: Card(
                          elevation: 0.3,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 10,
                                  right: 10,
                                  top: 5,
                                  bottom: 5,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Exam",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      examsDataDemo[index].name,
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
                                  left: 10,
                                  right: 10,
                                  top: 5,
                                  bottom: 5,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Subject",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      examsDataDemo[index].subjectName,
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
                                  left: 10,
                                  right: 10,
                                  top: 5,
                                  bottom: 5,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Status",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      examsDataDemo[index].status,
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
                                  left: 10,
                                  right: 10,
                                  top: 5,
                                  bottom: 5,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Starting Time",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      examsDataDemo[index].startingTime,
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
                                  left: 10,
                                  right: 10,
                                  top: 5,
                                ),
                                child: Row(
                                  children: [
                                    const Text(
                                      "Ending Time",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      examsDataDemo[index].endingTime,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0XFF7C7F8D),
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
                        top: 90,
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
                    'No data found',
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
