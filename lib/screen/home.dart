import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/user_details_model.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  dynamic name;
  dynamic user;
  bool isLoading = true;
  List<UserDetailsModel> userData = [];
  SharedPreferences? sharedPreferences;

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  fetchUser() async {
    
    setState(() {
      userData.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/user_details";

    final response = await http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (response.statusCode == 201) {
      // print(response.body);
      user = jsonDecode(response.body);
      // print(user["name"]);
      UserDetailsModel userDetailsModel = UserDetailsModel(
          userId: user["user_id"],
          classId: user["class_id"],
          sectionId: user["section_id"],
          schoolId: user["school_id"],
          schoolName: user["school_name"],
          code: user["code"],
          parentName: user["parent_name"],
          name: user["name"],
          email: user["email"],
          role: user["role"],
          address: user["address"],
          phone: user["phone"],
          gender: user["gender"],
          bloodGroup: user["blood_group"],
          photo: user["photo"],
          runningSession: user["running_session"],
          className: user["class_name"],
          sectionName: user["section_name"]);
      setState(() {
        userData.add(userDetailsModel);

        sharedPreferences!.setString("user_name", user["name"]);
        sharedPreferences!.setString("user_photo", user["photo"]);
        sharedPreferences!.setString("school_name", user["school_name"]);
        name = user["name"];

        isLoading = false;

      });
    }

  }

  @override
  Widget build(BuildContext context) {

    final String greeting = _getGreeting();
    final String currentDate = _getCurrentDate();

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
        title: const Text('Home', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'home'),
      backgroundColor: kHomeScreentColor,
      body:  isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : userData.isNotEmpty
            ? SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 50, right: 50, top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $name',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            greeting,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentDate,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/profile.png', 'Profile', '/profile')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/exam.png', 'Exam', '/exam')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/fee.png', 'Fee', '/fee')),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/marks.png', 'Marks', '/marks')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/attendance.png', 'Attendance', '/attendance')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/routine.png', 'Routine', '/routine')),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/syllabus.png', 'Syllabus', '/syllabus')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/subject.png', 'Subject', '/subject')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/teachers.png', 'Teachers', '/teachers')),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/book.png', 'Book', '/book')),
                          Expanded(flex: 1, child: buildImageCard(context, 'assets/icons/book_issue.png', 'Book Issue', '/issued_book')),
                          const Expanded(flex: 1, child: SizedBox(width: 100)),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : const Center(
                child: Text("No user data available."),
              ),
    );
  }

  Widget buildImageCard(BuildContext context, String imagePath, String text, String routeName) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, routeName);
      },
      child: Column(
        children: [
          Image.asset(
            imagePath,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),),
        ],
      ),
    );
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  String _getCurrentDate() {
    var now = DateTime.now();
    var formatter = DateFormat('MMMM dd, yyyy');
    return formatter.format(now);
  }
}