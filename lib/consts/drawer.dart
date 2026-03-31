import '../constants.dart';
import '../screen/attendance.dart';
import '../screen/book.dart';
import '../screen/exams.dart';
import '../screen/fee.dart';
import '../screen/home.dart';
import '../screen/issue_book.dart';
import '../screen/marks.dart';
import '../screen/profile.dart';
import '../screen/routine.dart';
import '../screen/subject.dart';
import '../screen/syllabus.dart';
import '../screen/teachers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DemoDrawer extends StatefulWidget {
  final String selectedItem;
  const DemoDrawer({Key? key, required this.selectedItem}) : super(key: key);

  @override
  State<DemoDrawer> createState() => _DemoDrawerState();
}

class _DemoDrawerState extends State<DemoDrawer> {
  dynamic user;
  SharedPreferences? sharedPreferences;

  dynamic name;
  dynamic photo;
  dynamic schoolName;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.remove('access_token');
    prefs.remove('user_name');
    prefs.remove('user_photo');
    prefs.remove('school_name');
    prefs.clear();
  }

  Future<void> getUserInfo() async {
    final sharedPreferences = await SharedPreferences.getInstance();
      setState(() {
        name = sharedPreferences.getString("user_name");
        photo = sharedPreferences.getString("user_photo");
        schoolName = sharedPreferences.getString("school_name");
      });
  }

  @override
  void initState() {
    getUserInfo();
    super.initState();
  }

  buildPopupDialog(BuildContext context) {
    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      title: const Padding(
        padding: EdgeInsets.only(left: 15.0, right: 15, top: 10),
        child: Text('Notifying', style: TextStyle(fontSize: 18)),
      ),
      contentPadding: EdgeInsets.zero,
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
            child: Text('Do you want to logout from your account?', style: TextStyle(fontSize: 13)),
          )
        ],
      ),
      actions: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: MaterialButton(
                  elevation: 0,
                  color: Colors.red,
                  onPressed: (){
                    Navigator.of(context).pop();
                  },
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 7),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadiusDirectional.circular(6),
                    // side: const BorderSide(color: kRedColor),
                  ),
                  child: const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        'No',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: MaterialButton(
                  elevation: 0,
                  color: Colors.blue,
                  onPressed: (){
                    logout();
                    Navigator.pushNamedAndRemoveUntil(
                      context, '/login', (r) => false);
                  },
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 7),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadiusDirectional.circular(6),
                    // side: const BorderSide(color: kRedColor),
                  ),
                  child: const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        'Yes',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: kDrawerBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topRight: Radius.circular(30),
            bottomRight: Radius.circular(30)),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: SizedBox(
              height: 135,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  photo == null
                    ? const CircleAvatar(
                      radius: 40,
                      backgroundImage: AssetImage('assets/images/loading_animated.gif'),
                      backgroundColor: Colors.grey,
                    ) 
                    : CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage('$photo'),
                      backgroundColor: Colors.grey,
                    ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0, top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: name == null
                              ? const Text('')
                              : Text(
                                  name,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
                                ),
                              ),
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Text(
                              'Student',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF9899A0)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: schoolName == null
                              ? const Text('')
                              : Text(
                                schoolName,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF9899A0)),
                              ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'home' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'home' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'home'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const HomeScreen()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/home.png',
                    height: 18,
                    width: 20,
                    color: widget.selectedItem == 'home' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Home",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'attendance' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'attendance' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'attendance'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const AttendancePage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/attendance_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'attendance' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Attendance",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'routine' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'routine' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'routine'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const RoutinePage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/routine_icon.png',
                    height: 18,
                    width: 20,
                    color: widget.selectedItem == 'routine' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Routine",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'syllabus' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'syllabus' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'syllabus'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const SyllabusPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/syllabus_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'syllabus' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Syllabus",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'marks' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'marks' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'marks'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (context) => const MarksPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/marks_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'marks' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Marks",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'exam' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'exam' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'exam'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const ExamsPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/exam_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'exam' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Exam",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'fee' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'fee' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'fee'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (context) => const FeePage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/fee_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'fee' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Fee",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'subject' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'subject' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'subject'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const SubjectPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/subject_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'subject' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Subjects",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'teachers' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'teachers' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'teachers'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const TeachersPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/teachers_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'teachers' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Teachers",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'book' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'book' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'book'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const BookPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/book_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'book' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Book",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'issued_book' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'issued_book' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'issued_book'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const IssueBookPage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/book_issue_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'issued_book' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Book Issue",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: SizedBox(
              height: widget.selectedItem == 'profile' ?  45 : 40,
              child: ListTile(
                horizontalTitleGap: 12,
                minLeadingWidth: 5,
                tileColor: widget.selectedItem == 'profile' ?  kDrawerSelectedItemColor.withOpacity(1) : null,
                shape: widget.selectedItem == 'profile'
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => const ProfilePage()));
                },
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/icons/profile_icon.png',
                    height: 16,
                    width: 20,
                    color: widget.selectedItem == 'profile' ?  kAppDefaultColor : null,
                  ),
                ),
                title: const Padding(
                  padding: EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    "Profile",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            height: 40,
            child: ListTile(
              horizontalTitleGap: 12,
              minLeadingWidth: 5,
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (BuildContext context) =>
                      buildPopupDialog(context),
                );
              },
              leading: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Image.asset(
                  'assets/icons/logout_icon.png',
                  height: 23,
                  width: 22,
                ),
              ),
              title: const Text(
                "Logout",
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
