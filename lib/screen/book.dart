import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import '../consts/drawer.dart';
import '../model/book_model.dart';

class BookPage extends StatefulWidget {
  static const routeName = '/book';
  const BookPage({super.key});

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic book;
  SharedPreferences? sharedPreferences;

  List<BookModel> bookData = [];
  List<Book> bookDataDemo = [];
  List<Book> filteredBook = [];
  bool isSearching = false;
  bool isLoading = false;

  // TextEditingController searchController = TextEditingController();

  fetchBook() async {

    setState(() {
      isLoading = true;
      bookData.clear();
      bookDataDemo.clear();
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/book_list";

    final response = await http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });


    if (response.statusCode == 201) {
      // print(response.body);
      book = jsonDecode(response.body);
      BookModel bookModel = BookModel(
        classId: book['class_id'],
        className: book['class_name'],
        sectionId: book['section_id'],
        sectionName: book['section_name'],
        schoolId: book['school_id'],
        sessionId: book['session_id'],
        books: [],
      );
      setState(() {
        bookData.add(bookModel);
      });

      for (var data in book["books"]) {
        Book bookdemo = Book(
          id: data["id"],
          name: data["name"],
          author: data["author"],
          copies: data["copies"],
          availableCopies: data["available_copies"],
        );
        setState(() {
          bookDataDemo.add(bookdemo);
        });
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    fetchBook();
    setState(() {
      filteredBook = bookDataDemo;
    });
    super.initState();
  }

  void filterBook(value) {
    setState(() {
      filteredBook = bookDataDemo
          .where((element) =>
              element.name.toLowerCase().contains(value.toLowerCase()))
          .toList();
          
      // filteredBook = bookDataDemo
      //     .where((element) =>
      //         element.author.toLowerCase().contains(value.toLowerCase()))
      //     .toList();
          
    });
  }

  InputDecoration getInputDecoration(String hintext, IconData iconData) {
    return InputDecoration(
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(5.0)),
        borderSide: BorderSide(color: Color(0XFFF4F7F9), width: 1.0),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(7.0)),
        borderSide: BorderSide(color: Color(0XFFF4F7F9), width: 1.0),
      ),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(7.0)),
        borderSide: BorderSide(color: Color(0XFFF4F7F9), width: 1.0),
      ),
      filled: true,
      prefixIcon: Icon(
        iconData,
        color: kTextLowBlackColor,
        size: 20,
      ),
      hintStyle: const TextStyle(color: Colors.black54, fontSize: 12),
      hintText: hintext,
      fillColor: const Color(0XFFF5F7F9),
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
    );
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
        title: const Text('Book', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'book'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: TextFormField(
                style: const TextStyle(fontSize: 13),
                decoration: getInputDecoration(
                  'Search book',
                  Icons.search,
                ),
                keyboardType: TextInputType.text,
                onChanged: (value) {
                  filterBook(value);
                },
              ),
            ),
            bookList(),
          ],
        ),
      ),
    );
  }

  bookList() {
    if (isLoading && bookDataDemo.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else {
      return filteredBook.isNotEmpty 
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.764,
            child: ListView.builder(
              itemCount: filteredBook.length,
              shrinkWrap: true,
              // physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Card(
                    elevation: 0,
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                          child: Row(
                            children: [
                              Text(
                                "Book Name",
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600),
                              ),
                              Spacer(),
                              Text(
                                "Available Copies",
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  filteredBook[index].name,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF11152C)),
                                ),
                              ),
                              Text(
                                "${filteredBook[index].availableCopies}",
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0XFF7C7F8D)),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              filteredBook[index].author,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0XFF7C7F8D)),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 5,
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
                  padding: const EdgeInsets.only(top: 60, left: 90, right: 90),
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
                    color: Color(0XFF7C7F8D)),
              ),
            ],
          ),
        );
    }
  }
}
