import 'dart:convert';
import 'package:ekattor8_student_app/consts/string_extension.dart';

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/book_issue_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class IssueBookPage extends StatefulWidget {
  static const routeName = '/issued_book';
  const IssueBookPage({super.key});

  @override
  State<IssueBookPage> createState() => _IssueBookPageState();
}

class _IssueBookPageState extends State<IssueBookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic issuebook;
  String? selectedValue;
  dynamic issuedate;
  dynamic dt;
  dynamic d12;
  dynamic start;
  dynamic end;
  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  List<IssueBookModel> issuebookData = [];
  List<IssuedBook> issuebookDataDemo = [];

  fetchIssueBook() async {
    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/book_issue_list";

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
      issuebook = jsonDecode(response.body);
      IssueBookModel issuebookModel = IssueBookModel(
        classId: issuebook['class_id'],
        className: issuebook['class_name'],
        sectionId: issuebook['section_id'],
        sectionName: issuebook['section_name'],
        schoolId: issuebook['school_id'],
        sessionId: issuebook['session_id'],
        issuedBooks: [],
      );
      setState(() {
        issuebookData.add(issuebookModel);
      });

      for (var data in issuebook["issued_books"]) {
        issuedate = int.parse(data['issue_date']);
        dt = DateTime.fromMillisecondsSinceEpoch(issuedate * 1000);
        d12 = DateFormat('d MMM,yyyy  h:mm a').format(dt);
        IssuedBook issuebookdemo = IssuedBook(
          id: data['id'],
          bookId: data['book_id'],
          bookName: data['book_name'],
          author: data['author'],
          issueDate: d12,
          status: data['status'],
        );
        setState(() {
          issuebookDataDemo.add(issuebookdemo);
        });
      }
    } else if (response.statusCode == 400) {
      issuebookData = [];
      issuebookDataDemo = [];
    }
  }

  @override
  void initState() {
    filterIssueBook();
    super.initState();
  }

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

  filterIssueBook() async {
    setState(() {
      isLoading = true;
      issuebookData.clear();
      issuebookDataDemo.clear();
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

    var url = "$baseUrl/api/book_issue_list";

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
      issuebook = jsonDecode(response.body);
      IssueBookModel issuebookModel = IssueBookModel(
        classId: issuebook['class_id'],
        className: issuebook['class_name'],
        sectionId: issuebook['section_id'],
        sectionName: issuebook['section_name'],
        schoolId: issuebook['school_id'],
        sessionId: issuebook['session_id'],
        issuedBooks: [],
      );
      setState(() {
        issuebookData.add(issuebookModel);
      });

      for (var data in issuebook["issued_books"]) {
        issuedate = int.parse(data['issue_date']);
        dt = DateTime.fromMillisecondsSinceEpoch(issuedate * 1000);
        d12 = DateFormat('d MMM,yyyy  h:mm a').format(dt);
        IssuedBook issuebookdemo = IssuedBook(
          id: data['id'],
          bookId: data['book_id'],
          bookName: data['book_name'],
          author: data['author'],
          issueDate: d12,
          status: data['status'],
        );
        setState(() {
          issuebookDataDemo.add(issuebookdemo);
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final start = dateRange.start;
    final end = dateRange.end;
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
        title: const Text('Book Issue Report', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'issued_book'),
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 15, top: 15),
              child: Text(
                'Select date range',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: MaterialButton(
                          onPressed: pickDateRange,
                          child: Center(
                            child: Text(
                              '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: kAppDefaultColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          filterIssueBook();
                          // print(start);
                          // print(end);
                        },
                        child: SizedBox(
                          height: 40,
                          child: Container(
                            width: 75,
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
                ],
              ),
            ),

            issuedBookList(),
          ],
        ),
      ),
    );
  }

  issuedBookList() {
    if (isLoading && issuebookDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return issuebookDataDemo.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: ListView.builder(
                  itemCount: issuebookDataDemo.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Card(
                        elevation: 0,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    flex: 1,
                                    child: Text(
                                      "Book Name",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        issuebookDataDemo[index].bookName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0XFF7C7F8D),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Divider(height: 1, thickness: 0.5),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    "Issue Date",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const Spacer(),

                                  // ts = issuebookDataDemo[index].issueDate;
                                  // DateTime tsdate = DateTime.fromMillisecondsSinceEpoch(issuebookDataDemo[index].issueDate);
                                  // String datetime = tsdate.year.toString() + "/" + tsdate.month.toString() + "/" + tsdate.day.toString();

                                  //   var date = DateTime.fromMicrosecondsSinceEpoch(issuebookDataDemo[index].issueDate);
                                  // String datetime = tsdate.year.toString() + "/" + tsdate.month.toString() + "/" + tsdate.day.toString();
                                  // issuedate=int.parse(issuebookDataDemo[index].issueDate);
                                  Text(
                                    issuebookDataDemo[index].issueDate,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF7C7F8D),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Divider(height: 1, thickness: 0.5),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 0),
                                      child: Center(
                                        child: Text(
                                          "Status",
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  issuebookDataDemo[index].status == "pending"
                                      ? Container(
                                          width:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.21,
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.045,
                                          decoration: BoxDecoration(
                                            color: const Color(0XFFFDF4D3),
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              issuebookDataDemo[index].status
                                                  .capitalize(),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0XFFFEC600),
                                              ),
                                            ),
                                          ),
                                        )
                                      : Container(
                                          width:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.21,
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.045,
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              214,
                                              247,
                                              214,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              issuebookDataDemo[index].status
                                                  .capitalize(),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: Color.fromARGB(
                                                  255,
                                                  57,
                                                  175,
                                                  57,
                                                ),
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
