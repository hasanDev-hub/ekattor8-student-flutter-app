import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/marks_model.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class MarksPage extends StatefulWidget {
  static const routeName = '/marks';
  const MarksPage({super.key});

  @override
  State<MarksPage> createState() => _MarksPageState();
}

class _MarksPageState extends State<MarksPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic marks;
  var count = 0;
  dynamic examcategory;
  dynamic totalMark = 0;
  dynamic averageMark = 0;
  String averageMarkString = "0";
  String? selectedValue = "all";
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<MarksModel> marksData = [];
  List<ExamMark> examMarkData = [];
  List<ExamCategory> examCategoryData = [];
  List<Subject> marksDataDemo = [];

  fetchMarks() async {
    setState(() {
      isLoading = true;
      marksData.clear();
      examMarkData.clear();
      examCategoryData.clear();
      marksDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/marks";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 201) {
      setState(() {
        marksData.clear();
        examMarkData.clear();
        examCategoryData.clear();
        marksDataDemo.clear();
        count = 0;
        examcategory;
        totalMark = 0;
        averageMark = 0;
        averageMarkString = "0";
        examCategoryData.insert(
          0,
          ExamCategory(examCategoryId: 0, examCategoryName: "Select Exam"),
        );
      });

      // print(response.body);
      marks = jsonDecode(response.body);
      MarksModel marksModel = MarksModel(
        classId: marks['class_id'],
        className: marks['class_name'],
        sectionId: marks['section_id'],
        sectionName: marks['section_name'],
        schoolId: marks['school_id'],
        sessionId: marks['session_id'],
        examMarks: [],
        examCategories: [],
      );
      setState(() {
        marksData.add(marksModel);
      });

      for (var exammark in marks["exam_marks"]) {
        if (selectedValue == 'all') {
          ExamMark exammarksdemo = ExamMark(
            examId: exammark['exam_id'],
            examCategoryId: exammark['exam_category_id'],
            examCategoryName: exammark['exam_category_name'],
            comment: exammark['comment'],
            subjects: [],
          );
          setState(() {
            examMarkData.add(exammarksdemo);
          });
        }

        if (exammark["exam_category_name"] == selectedValue) {
          ExamMark exammarksdemo = ExamMark(
            examId: exammark['exam_id'],
            examCategoryId: exammark['exam_category_id'],
            examCategoryName: exammark['exam_category_name'],
            comment: exammark['comment'],
            subjects: [],
          );
          setState(() {
            examMarkData.add(exammarksdemo);
          });
        }
      }

      for (examcategory in marks["exam_categories"]) {
        ExamCategory examCategory = ExamCategory(
          examCategoryId: examcategory['exam_category_id'],
          examCategoryName: examcategory['exam_category_name'],
        );
        setState(() {
          examCategoryData.add(examCategory);
        });
      }

      for (var exammarks in marks["exam_marks"]) {
        // totalMark=0;
        count = 0;
        for (var data in exammarks["subjects"]) {
          if (exammarks['exam_category_name'] == selectedValue) {
            Subject marksdemo = Subject(
              subjectId: data['subject_id'],
              subjectName: data['subject_name'],
              marks: data['marks'],
            );
            setState(() {
              count++;
              marksDataDemo.add(marksdemo);
            });
            totalMark = totalMark + (double.parse(data["marks"]));
            averageMark = (totalMark / count);
            averageMarkString = averageMark.toStringAsFixed(0);
            // print(totalMark);
            // print(averageMark);
          }
        }
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    fetchMarks();
    super.initState();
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
        title: const Text('Exam Marks', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'marks'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.only(top: 15.0),
                      child: Text(
                        'Select a exam: ',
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
                              "Select a Subject",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: kAppDefaultColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          items: examCategoryData.map((cd) {
                            return DropdownMenuItem(
                              value: cd.examCategoryId == 0
                                  ? 'all'
                                  : cd.examCategoryName.toString(),
                              onTap: () {
                                setState(() {
                                  selectedValue = cd.examCategoryName
                                      .toString();
                                });
                                // print(selectedValue);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10.0),
                                child: Text(
                                  cd.examCategoryName.toString(),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: kAppDefaultColor,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          value: selectedValue,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ), //white color
                          onChanged: (value) {
                            setState(() {
                              selectedValue = value!;
                            });

                            fetchMarks();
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
            marksList(),
          ],
        ),
      ),
    );
  }

  marksList() {
    if (isLoading && marksDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return marksDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.only(top: 20, left: 10, right: 10),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Card(
                  elevation: 0.3,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Subject",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              "Mark",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, thickness: 1),
                      ListView.builder(
                        itemCount: marksDataDemo.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0,
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      marksDataDemo[index].subjectName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0XFF7C7F8D),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        right: 15.0,
                                      ),
                                      child: Text(
                                        marksDataDemo[index].marks,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0XFF7C7F8D),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, thickness: 0.5),
                            ],
                          );
                        },
                      ),
                      if (averageMarkString != '0')
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Row(
                            children: [
                              const Expanded(flex: 1, child: Text('')),
                              Expanded(
                                flex: 1,
                                child: CircularPercentIndicator(
                                  animation: true,
                                  radius: 40,
                                  lineWidth: 5,
                                  percent: (averageMark.toDouble() / 100),
                                  progressColor: kAppDefaultColor,
                                  circularStrokeCap: CircularStrokeCap.round,
                                  center: Text("$averageMarkString %"),
                                  // center: Text(averageMark), //$averageMark
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    right: 5,
                                    left: 5,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Text("Total: "),
                                          Text(
                                            "$totalMark",
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0XFF7C7F8D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
                    'No data found for selected exam',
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
