import 'dart:convert';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/subject_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SubjectPage extends StatefulWidget {
  static const routeName = '/subject';
  const SubjectPage({super.key});

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic subject;
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<SubjectModel> subjectData = [];
  List<Subject> subjectDataDemo = [];

  fetchSubject() async {

    setState(() {
      isLoading = true;
      subjectData.clear();
      subjectDataDemo.clear();

    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/subjects";

    final response = await http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (response.statusCode == 201) {
      // print(response.body);
      subject = jsonDecode(response.body);
      SubjectModel subjectModel = SubjectModel(
        classId: subject['class_id'],
        className: subject['class_name'],
        schoolId: subject['school_id'],
        sessionId: subject['session_id'],
        subjects: [],
      );
      setState(() {
        subjectData.add(subjectModel);
      });

      for (var data in subject["subjects"]) {
        Subject subjectdemo = Subject(id: data["id"], name: data["name"]);
        setState(() {
          subjectDataDemo.add(subjectdemo);
        });
      }
    }
    setState(() {
      isLoading = false;
    });

  }

  @override
  void initState() {
    fetchSubject();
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
        title: const Text('Subjects', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'subject'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 15, top: 15),
              child: Text(
                'Subject List', 
                style: TextStyle(
                  fontWeight: FontWeight.w600, 
                  fontSize: 15,
                  ),
                ),
            ),
            subjectList(),
          ],
        ),
      ),
    );
  }

  subjectList() {
    if (isLoading && subjectDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else {
      return subjectDataDemo.isNotEmpty 
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
          child: Card(
            elevation: 0.3,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  child: Row(
                    children: [
                      Text(
                        "Name",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Spacer(),
                      Text(
                        "Class",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1.5,
                ),
                ListView.builder(
                  itemCount: subjectDataDemo.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 5.0),
                                  child: Text(
                                    subjectDataDemo[index].name,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0XFF7C7F8D)),
                                  ),
                                ),
                              ),
                              // const Spacer(),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "${subject['class_name']}",
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF7C7F8D)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if(index != subjectDataDemo.length-1)
                          const Divider(
                            thickness: 0.5,
                          ),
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
                padding: const EdgeInsets.only(top: 60, left: 90, right: 90),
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
                  color: Color(0XFF7C7F8D)),
            ),
          ],
        ),
      );
    }
  }

}
