import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../constants.dart';
import '../consts/drawer.dart';
import '../model/routine_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class RoutinePage extends StatefulWidget {
  static const routeName = '/routine';
  const RoutinePage({super.key});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic routine;
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  static var today = DateTime.now();

  static var items = [
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];

  // static String currentday=items[today.weekday-1];
  String selectedValue = today.weekday == 7
      ? items[today.weekday - 7]
      : items[today.weekday];

  List<RoutineModel> routineData = [];
  List<Routine> routineDataDemo = [];

  fetchRoutine() async {
    setState(() {
      isLoading = true;
      routineData.clear();
      routineDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);
    // print(currentday);

    var url = "$baseUrl/api/routine";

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
      routine = jsonDecode(response.body);
      RoutineModel routineModel = RoutineModel(
        classId: routine["class_id"],
        className: routine["class_name"],
        sectionId: routine["section_id"],
        sectionName: routine["section_name"],
        schoolId: routine["school_id"],
        sessionId: routine["session_id"],
      );
      setState(() {
        routineData.add(routineModel);
      });

      for (var data in routine["routines"]) {
        if (data["day"] == selectedValue) {
          Routine routinedemo = Routine(
            id: data["id"],
            subjectId: data["subject_id"],
            subjectName: data["subject_name"],
            startingTime: data["starting_time"],
            endingTime: data["ending_time"],
            roomId: data["room_id"],
            roomName: data["room_name"],
            day: data["day"],
            teacherId: data["teacher_id"],
            teacherName: data["teacher_name"],
            teacherImage: data["teacher_image"],
            teacherDesignation: data["teacher_designation"],
          );
          setState(() {
            routineDataDemo.add(routinedemo);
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
    fetchRoutine();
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
        title: const Text('Class Routine', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'routine'),
      body: Column(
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
                      'Select a day: ',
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
                            "Select a Day",
                            style: TextStyle(
                              fontSize: 15,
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
                        value: selectedValue,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                        ), //white color
                        onChanged: (value) {
                          setState(() {
                            selectedValue = value!;
                          });

                          fetchRoutine();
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

          routineList(),
        ],
      ),
    );
  }

  routineList() {
    if (isLoading && routineDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return routineDataDemo.isNotEmpty
          ? SizedBox(
              height: MediaQuery.of(context).size.height * 0.79,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15.0,
                  vertical: 10,
                ),
                child: GridView.builder(
                  itemCount: routineDataDemo.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    childAspectRatio: .6,
                    crossAxisCount: 2,
                    crossAxisSpacing: 7,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    return Column(
                      children: [
                        //if(routineDataDemo[index].day==selectedValue)
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: Card(
                            elevation: 0.3,
                            semanticContainer: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5.0),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Center(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        routineDataDemo[index].teacherImage
                                            .toString(),
                                        width: 80,
                                        height: 90,
                                        fit: BoxFit.fitHeight,
                                        // height: 90,
                                        // width: 75,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Center(
                                    child: Text(
                                      "${routineDataDemo[index].teacherName}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Center(
                                    child: Text(
                                      "${routineDataDemo[index].teacherDesignation}",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(left: 15, right: 15),
                                  child: Divider(height: 12, thickness: 0.8),
                                ),
                                Row(
                                  children: [
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          left: 35,
                                          top: 10,
                                        ),
                                        child: Icon(
                                          Icons.circle_outlined,
                                          size: 12,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: Text(
                                          "${routineDataDemo[index].subjectName}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w400,
                                            color: Colors.black87,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 37),
                                    child: Image.asset(
                                      'assets/images/dote.png',
                                      height: 12,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Padding(
                                        padding: EdgeInsets.only(left: 35),
                                        child: Icon(
                                          Icons.circle_outlined,
                                          size: 12,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      "${routineDataDemo[index].startingTime}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black87,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 37),
                                    child: Image.asset(
                                      'assets/images/dote.png',
                                      height: 12,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Row(
                                    children: [
                                      const Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 35),
                                          child: Icon(
                                            Icons.circle_outlined,
                                            size: 12,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        "${routineDataDemo[index].day}"
                                            .replaceFirst(
                                              routineDataDemo[index].day![0],
                                              routineDataDemo[index].day![0]
                                                  .toUpperCase(),
                                            ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black87,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
                    'No data found for selected day',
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
