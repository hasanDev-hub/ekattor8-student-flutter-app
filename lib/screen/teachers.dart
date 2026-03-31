import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/teachers_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class TeachersPage extends StatefulWidget {
  static const routeName = '/teachers';
  const TeachersPage({super.key});

  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic teacher;
  dynamic selectedValue = "all";
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<TeachersModel> teacherData = [];
  List<Teacher> teacherDataDemo = [];
  List<Department> departmentsData = [];

  fetchTeacher() async {
    setState(() {
      isLoading = true;
      teacherData.clear();
      teacherDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/teacher_list";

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
        teacherData.clear();
        teacherDataDemo.clear();
        departmentsData.clear();
        departmentsData.insert(
          0,
          Department(departmentId: 0, departmentName: "All"),
        );
      });
      // print(response.body);
      teacher = jsonDecode(response.body);
      TeachersModel teachersModel = TeachersModel(
        classId: teacher['class_id'],
        className: teacher['class_name'],
        schoolId: teacher['school_id'],
        sessionId: teacher['session_id'],
        sectionId: teacher['section_id'],
        sectionName: teacher['section_name'],
        teachers: [],
        departments: [],
      );
      setState(() {
        teacherData.add(teachersModel);
      });

      for (var data in teacher["teachers"]) {
        if (selectedValue == 'all') {
          Teacher teacherdemo = Teacher(
            id: data["id"],
            name: data["name"],
            departmentId: data["department_id"],
            departmentName: data["department_name"],
            schoolId: data["school_id"],
            designation: data["designation"],
          );
          setState(() {
            teacherDataDemo.add(teacherdemo);
          });
        }

        // print(data["department_id"]);

        if (data["department_id"].toString() == selectedValue) {
          Teacher teacherdemo = Teacher(
            id: data["id"],
            name: data["name"],
            departmentId: data["department_id"],
            departmentName: data["department_name"],
            schoolId: data["school_id"],
            designation: data["designation"],
          );
          setState(() {
            teacherDataDemo.add(teacherdemo);
          });
        }
      }

      for (var data in teacher["departments"]) {
        Department departments = Department(
          departmentId: data["department_id"],
          departmentName: data["department_name"],
        );
        setState(() {
          departmentsData.add(departments);
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    fetchTeacher();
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
        title: const Text('Teachers', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'teachers'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        'Select Department: ',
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
                          items: departmentsData.map((cd) {
                            return DropdownMenuItem(
                              value: cd.departmentId == 0
                                  ? 'all'
                                  : cd.departmentId.toString(),
                              onTap: () {
                                setState(() {
                                  selectedValue = cd.departmentName.toString();
                                });
                                // print(selectedValue);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10.0),
                                child: Text(
                                  cd.departmentName.toString(),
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

                            fetchTeacher();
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

            teacherList(),
          ],
        ),
      ),
    );
  }

  teacherList() {
    if (isLoading && teacherDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return teacherDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Card(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          Text(
                            "Name",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Spacer(),
                          Text(
                            "Designation",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1.5),
                    ListView.builder(
                      itemCount: teacherDataDemo.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    teacherDataDemo[index].name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF7C7F8D),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    "${teacherDataDemo[index].designation}",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF7C7F8D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (index != teacherDataDemo.length - 1)
                              const Divider(thickness: 0.5),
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
                    'No data found for the selected department',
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
