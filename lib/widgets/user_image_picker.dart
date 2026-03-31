import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class UserImagePicker extends StatefulWidget {
  final String? image;
  const UserImagePicker({Key? key, this.image}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _UserImagePickerState createState() => _UserImagePickerState();
}

class _UserImagePickerState extends State<UserImagePicker> {
  File? _image;
  final picker = ImagePicker();
  var _isLoading = false;
  dynamic user;

  SharedPreferences? sharedPreferences;

  void _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _image = File(pickedFile!.path);
    });
  }

  Future<void> _submitImage() async {
    setState(() {
      _isLoading = true;
    });

    sharedPreferences = await SharedPreferences.getInstance();
    dynamic token = sharedPreferences!.getString("access_token");
    // print(token);

    var url = "$baseUrl/api/change_profile_photo";
    var uri = Uri.parse(url);
    var request = http.MultipartRequest('POST', uri);
    request.headers['authorization'] = 'Bearer $token';

    request.files.add(http.MultipartFile(
        'user_image', _image!.readAsBytes().asStream(), _image!.lengthSync(),
        filename: basename(_image!.path)));

    try {
      var response = await request.send();
      if (response.statusCode == 201) {
        response.stream.transform(utf8.decoder).listen((value) {
          final responseData = json.decode(value);
          // print(responseData);
          user = responseData['student_data'];
      
          setState(() {

            sharedPreferences!.setString("user_name", user["name"]);
            sharedPreferences!.setString("user_photo", user["photo"]);
            sharedPreferences!.setString("school_name", user["school_name"]);
          });

          Fluttertoast.showToast(msg: responseData['message']);

        });
      }
    } catch (error) {
      rethrow;
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // final user = Provider.of<Auth>(context, listen: false).user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Preview",
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(
          height: 15,
        ),
        Row(
          children: [
            Container(
              height: 155,
              width: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.black12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: _image != null
                      ? Image.file(_image!)
                      : Image.network(
                      widget.image.toString(),
                      fit: BoxFit.contain,
                    ),
                ),
              ),
            ),
            const Spacer(),
            Column(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  style: ElevatedButton.styleFrom(
                    elevation: 0.3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7.0),
                    ), backgroundColor: kAppDefaultColor,
                  ),
                  icon: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text('Choose Image', style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
                if (_image != null)
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : ElevatedButton.icon(
                        onPressed: _submitImage,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7.0),
                          ), backgroundColor: Colors.black,
                        ),
                        icon: const Icon(
                          Icons.file_upload,
                          color: Colors.grey,
                          size: 20,
                        ),
                        label: const Text(
                          'Upload Image', 
                          style: TextStyle(
                            fontSize: 12, 
                            color: Colors.white,
                          ),
                        ),
                      ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
