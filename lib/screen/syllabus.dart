import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/syllabus_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SyllabusPage extends StatefulWidget {
  static const routeName = '/syllabus';
  const SyllabusPage({super.key});

  @override
  State<SyllabusPage> createState() => _SyllabusPageState();
}

class _SyllabusPageState extends State<SyllabusPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic syllabus;
  String selectedValue = "all";
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<SyllabusModel> syllabusData = [];
  List<Syllabuse> syllabusDataDemo = [];
  List<Subject> subjectsData = [];

  fetchSyllabus() async {
    setState(() {
      isLoading = true;
      syllabusData.clear();
      syllabusDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/syllabus_list";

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
        syllabusData.clear();
        syllabusDataDemo.clear();
        subjectsData.clear();
        subjectsData.insert(0, Subject(subjectId: 0, subjectName: "All"));
      });

      // print(response.body);
      syllabus = jsonDecode(response.body);
      SyllabusModel syllabusModel = SyllabusModel(
        classId: syllabus['class_id'],
        className: syllabus['class_name'],
        sectionId: syllabus['section_id'],
        sectionName: syllabus['section_name'],
        schoolId: syllabus['school_id'],
        sessionId: syllabus['session_id'],
        syllabuses: [],
        subjects: [],
      );
      setState(() {
        syllabusData.add(syllabusModel);
      });

      for (var data in syllabus["syllabuses"]) {
        if (selectedValue == 'all') {
          Syllabuse syllabusdemo = Syllabuse(
            id: data["id"],
            title: data['title'],
            subjectId: data['subject_id'],
            subjectName: data['subject_name'],
            file: data['file'],
            fileUrl: data['file_url'],
          );
          setState(() {
            syllabusDataDemo.add(syllabusdemo);
          });
        }

        if (data["subject_name"] == selectedValue) {
          Syllabuse syllabusdemo = Syllabuse(
            id: data["id"],
            title: data['title'],
            subjectId: data['subject_id'],
            subjectName: data['subject_name'],
            file: data['file'],
            fileUrl: data['file_url'],
          );
          setState(() {
            syllabusDataDemo.add(syllabusdemo);
          });
        }
      }

      for (var data in syllabus["subjects"]) {
        Subject subject = Subject(
          subjectId: data["subject_id"],
          subjectName: data["subject_name"],
        );
        setState(() {
          subjectsData.add(subject);
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    fetchSyllabus();

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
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
        title: const Text('Academic Syllabus', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'syllabus'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        'Select Subject: ',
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
                          items: subjectsData.map((cd) {
                            return DropdownMenuItem(
                              value: cd.subjectId == 0
                                  ? 'all'
                                  : cd.subjectName.toString(),
                              onTap: () {
                                setState(() {
                                  selectedValue = cd.subjectName.toString();
                                });
                                // print(selectedValue);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10.0),
                                child: Text(
                                  cd.subjectName.toString(),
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

                            fetchSyllabus();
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
            syllabusList(),
          ],
        ),
      ),
    );
  }

  syllabusList() {
    if (isLoading && syllabusDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return syllabusDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                        children: [
                          Text(
                            "Title",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Spacer(),
                          Text(
                            "Syllabus",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1.0),
                    ListView.builder(
                      itemCount: syllabusDataDemo.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    syllabusDataDemo[index].title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF7C7F8D),
                                    ),
                                  ),
                                  const Spacer(), // progress != null ? const CircularProgressIndicator():
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      final url =
                                          syllabusDataDemo[index].fileUrl;
                                      _launchURL(url);
                                    },
                                    icon: const Icon(
                                      Icons.remove_red_eye_outlined,
                                      size: 16.0,
                                    ),
                                    label: const Text(
                                      'View',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0.3,
                                      backgroundColor: kAppDefaultColor,
                                      minimumSize: Size.zero,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (index != syllabusDataDemo.length - 1)
                              const Divider(height: 1, thickness: 0.5),
                          ],
                        );
                      },
                    ),
                  ],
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
                    'No data found for the selected subject',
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

  Future<void> _launchURL(String url) async {
    final link = Uri.parse(url);
    if (!await launchUrl(link, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $link');
    }
  }
}
