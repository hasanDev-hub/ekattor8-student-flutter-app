import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import '../constants.dart';
import '../consts/drawer.dart';
import '../model/user_details_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../widgets/user_image_picker.dart';
import 'login.dart';

class ProfilePage extends StatefulWidget {
  static const routeName = '/profile';
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  dynamic user;
  dynamic _value;
  dynamic name;
  dynamic photo;
  dynamic schoolName;

  SharedPreferences? sharedPreferences;
  bool isLoading = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController addressController = TextEditingController();


  List<UserDetailsModel> userData = [];
  fetchUser() async {
    
    setState(() {
      isLoading = true;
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
        _value = user["gender"];

        sharedPreferences!.setString("user_name", user["name"]);
        sharedPreferences!.setString("user_photo", user["photo"]);
        sharedPreferences!.setString("school_name", user["school_name"]);
        //print(user["birthday"]);
        // birthday= DateFormat('yyyy/MM/dd').format(user["birthday"]);
      });
    }
    
    setState(() {
      isLoading = false;
    });

  }

  accountDelete() async {

    var navigator = Navigator.of(context);

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");

    // print(token);

    var url = "$baseUrl/api/account_delete";

    final response = await http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    var data = jsonDecode(response.body);

    // print(data);

    if (response.statusCode == 201) {

      Fluttertoast.showToast(msg: data['message']);

      final prefs = await SharedPreferences.getInstance();
      prefs.remove('access_token');
      prefs.remove('user_name');
      prefs.remove('user_photo');
      prefs.remove('school_name');
      prefs.clear();

      navigator.pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginPage()));

    }

  }
 
  @override
  void initState() {
    fetchUser();
    super.initState();
  }

  saveChanges() async {
    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");
    // print(token);

    var url = "$baseUrl/api/profile_update";

    dynamic name = nameController.text.isEmpty ? userData.first.name : nameController.text.toString();
    dynamic phone = phoneNumberController.text.isEmpty ? userData.first.phone : phoneNumberController.text.toString();
    dynamic address = addressController.text.isEmpty ? userData.first.address : addressController.text.toString();
    

    final response = await http.post(Uri.parse(url), headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    }, body: {
      'name': name,
      'email': userData.first.email,
      'phone': phone,
      'address': address,
      'gender': _value,
    });

    var res = jsonDecode(response.body);

    if(response.statusCode == 201) {
      Fluttertoast.showToast(msg: res['message']);
    } else {
      Fluttertoast.showToast(msg: res['message']);
    }

  }

  InputDecoration getInputDecoration(String hintext) {
    return InputDecoration(
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(5.0)),
        borderSide: BorderSide(color: Colors.black26, width: 0.8),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(7.0)),
        borderSide: BorderSide(color: Colors.black26, width: 0.8),
      ),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(7.0)),
        borderSide: BorderSide(color: Colors.black26, width: 0.8),
      ),
      filled: true,
      hintStyle: const TextStyle(color: Colors.black54, fontSize: 12),
      hintText: hintext,
      fillColor: kBackgroundColor,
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
        title: const Text('Student Profile', style: TextStyle(fontSize: 18)),
      ),
      drawer: const DemoDrawer(selectedItem: 'profile'),
      backgroundColor: kBackgroundColor,
      body: profileDetails(),
    );
  }

  profileDetails() {
    if (isLoading && userData.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * .5,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else {
      return userData.isNotEmpty 
        ? SizedBox(
            width: MediaQuery.of(context).size.width,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 15, bottom: 20),
                    child: Center(
                      child: Container(
                        width: 190,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: const Center(
                            child: Text(
                          "Student Profile Image",
                          style: TextStyle(
                              fontSize: 16,
                              color: kAppDefaultColor,
                              fontWeight: FontWeight.w500),
                        )),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      child: UserImagePicker(
                        image: '${user['photo']}',
                      ),
                    ),
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(
                        child: Text(
                      "Personal Info",
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    )),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Center(
                      child: Container(
                        width: 100,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(Radius.circular(5)),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: const Center(
                            child: Text(
                          "Basic Info",
                          style: TextStyle(
                              fontSize: 16,
                              color: kAppDefaultColor,
                              fontWeight: FontWeight.w500),
                        )),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 5),
                    child: Text(
                      "Full Name",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),


                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: TextFormField(
                      style: const TextStyle(fontSize: 12),
                      decoration: getInputDecoration(
                        'Name',
                      ),
                      // controller: nameController,
                      initialValue: userData.first.name,
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Name cannot be empty';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          nameController.text = value;
                        });
                      },
                    ),
                  ),


                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 5),
                    child: Text(
                      "Email",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: TextFormField(
                      readOnly: true,
                      style: const TextStyle(fontSize: 12),
                      decoration: getInputDecoration(
                        '${user['email']}',
                      ),
                      // controller: emailController,
                      initialValue: userData.first.email,
                      keyboardType: TextInputType.emailAddress,
                      // validator: (input) =>
                      //   !RegExp(r"[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?")
                      //           .hasMatch(input!)
                      //       ? "Email Id should be valid"
                      //       : null,
                      // onSaved: (value) {
                      //   emailController.text = value as String;
                      // },
                    ),
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 5),
                    child: Text(
                      "Phone Number",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: TextFormField(
                      style: const TextStyle(fontSize: 12),
                      decoration: getInputDecoration(
                        'Phone',
                      ),
                      // controller: phoneNumberController,
                      initialValue: userData.first.phone,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Phone number cannot be empty';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          phoneNumberController.text = value;
                        });
                      },
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 5),
                    child: Text(
                      "Gender",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 100,
                          height: 40,
                          decoration: BoxDecoration(
                              color: kBackgroundColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.black26, width: 0.8),
                            ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.scale(
                                scale: 0.8,
                                child: Radio(
                                  value: 'Female', 
                                  groupValue: _value,
                                  onChanged: (value) {
                                    setState(() {
                                      _value = value;
                                    });
                                  },
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity),
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              const Text(
                                'Female', 
                                style: TextStyle(
                                  color: Colors.black54, 
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        Container(
                          width: 100,
                          height: 40,
                          decoration: BoxDecoration(
                              color: kBackgroundColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.black26, width: 0.8),
                            ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.scale(
                                scale: 0.8,
                                child: Radio(
                                  value: 'Male', 
                                  groupValue: _value,
                                  onChanged: (value) {
                                    setState(() {
                                      _value = value;
                                    });
                                  },
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity),
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              const Text(
                                'Male', 
                                style: TextStyle(
                                  color: Colors.black54, 
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        Container(
                          width: 100,
                          height: 40,
                          decoration: BoxDecoration(
                              color: kBackgroundColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.black26, width: 0.8),
                            ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.scale(
                                scale: 0.8,
                                child: Radio(
                                  value: 'Others', 
                                  groupValue: _value,
                                  onChanged: (value) {
                                    setState(() {
                                      _value = value;
                                    });
                                  },
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity),
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              const Text(
                                'Others', 
                                style: TextStyle(
                                  color: Colors.black54, 
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 5),
                    child: Center(
                      child: Text(
                        "Address",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: Center(
                      child: Container(
                        width: 155,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: const Center(
                          child: Text(
                            "Student Address",
                            style: TextStyle(
                            fontSize: 16,
                            color: kAppDefaultColor,
                            fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 5),
                    child: Text(
                      "Address",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: TextFormField(
                      style: const TextStyle(fontSize: 12),
                      decoration: getInputDecoration(
                        'Your address',
                      ),
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      initialValue: userData.first.address,
                      minLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Address cannot be empty';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          addressController.text = value;
                        });
                      },
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: InkWell(
                      onTap: () {
                        saveChanges();
                      },
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          alignment: Alignment.centerRight,
                          width: 120,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Center(
                              child: Text(
                            "Save Changes",
                            style: TextStyle(
                                fontSize: 14, color: Colors.white),
                          )),
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(
                        right: 20, bottom: 20, left: 20),
                    child: Container(
                      alignment: Alignment.centerLeft,
                      height: 300,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 1,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        height: 400,
                        child: Column(
                          children: [
                            const Padding(
                              padding:
                                EdgeInsets.only(top: 20, left: 20),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Delete Your Account",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(
                                  left: 20, right: 20, top: 20),
                              child: Divider(
                                height: 5,
                                thickness: 1,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(
                                  top: 10, left: 20, right: 20),
                              child: Text(
                                "When you delete your account you will lose accesss to your account services and we permanentlly delete your personal data.",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  right: 20, bottom: 10, top: 10, left: 200),
                              child: Container(
                                alignment: Alignment.centerLeft,
                                width: 100,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEC5252),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Center(
                                  child: InkWell(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) =>
                                            buildPopupDialog(context),
                                      );
                                    },
                                    child: const Text(
                                      "Delete",
                                      style: TextStyle(
                                          fontSize: 15, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
            child: Text('Are you sure you want to delete your account?', style: TextStyle(fontSize: 13)),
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
                    Navigator.of(context).pop();

                    accountDelete();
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

}
