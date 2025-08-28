import 'dart:convert';
import 'dart:io';

import 'package:clothes/api/api_connect.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AdminUploadItemsScreen extends StatefulWidget {
  const AdminUploadItemsScreen({Key? key}) : super(key: key);

  @override
  State<AdminUploadItemsScreen> createState() => _AdminUploadItemsScreenState();
}

class _AdminUploadItemsScreenState extends State<AdminUploadItemsScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? pickedImageXFile;

  var formKey = GlobalKey<FormState>();

  var nameController = TextEditingController();
  var colorController = TextEditingController();
  var ratingController = TextEditingController();
  var tagsController = TextEditingController();
  var priceController = TextEditingController();
  var sizeController = TextEditingController();
  var descriptionController = TextEditingController();
  var imageLink = "";

  // التقاط الصورة من الكاميرا
  captureImageWithPhoneCamera() async {
    pickedImageXFile = await _picker.pickImage(source: ImageSource.camera);
    Get.back();

    setState(() => pickedImageXFile);
  }

  // اختيار الصورة من المعرض
  pickImageFromPhoneGallery() async {
    pickedImageXFile = await _picker.pickImage(source: ImageSource.gallery);
    Get.back();

    setState(() => pickedImageXFile);
  }

  // عرض حوار لاختيار الصورة
  showDialogBoxForImagePick() {
    return showDialog(
        context: context,
        builder: (context) {
          return SimpleDialog(
            backgroundColor: Colors.black,
            title: const Text(
              "صورة المنتج",
              style: TextStyle(
                color: Colors.deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
            children: [
              SimpleDialogOption(
                onPressed: () {
                  captureImageWithPhoneCamera();
                },
                child: const Text(
                  "التقاط صورة بالكاميرا",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
              SimpleDialogOption(
                onPressed: () {
                  pickImageFromPhoneGallery();
                },
                child: const Text(
                  "اختيار صورة من المعرض",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
              SimpleDialogOption(
                onPressed: () {
                  Get.back();
                },
                child: const Text(
                  "إلغاء",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          );
        });
  }

  // الشاشة الأساسية
  Widget defaultScreen() {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black54, Colors.deepPurple],
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        title: const Text(
          "مرحبًا بك، المدير",
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black54, Colors.deepPurple],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_photo_alternate,
                color: Colors.white54,
                size: 200,
              ),

              // زر إضافة منتج جديد
              Material(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(30),
                child: InkWell(
                  onTap: () {
                    showDialogBoxForImagePick();
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 28,
                    ),
                    child: Text(
                      "إضافة منتج جديد",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // شاشة نموذج تحميل المنتج
  Widget uploadItemFormScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black54, Colors.deepPurple],
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        title: const Text("نموذج التحميل"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            setState(() {
              pickedImageXFile = null;
              nameController.clear();
              priceController.clear();
              tagsController.clear();
              colorController.clear();
              sizeController.clear();
              descriptionController.clear();
              ratingController.clear();
            });
            Get.to(AdminUploadItemsScreen());
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Fluttertoast.showToast(msg: "جارٍ تحميل المنتج...");
                uploadItemImage();
              }
            },
            child: const Text(
              "تم",
              style: TextStyle(color: Colors.green),
            ),
          )
        ],
      ),
      body: ListView(
        children: [
          // عرض الصورة
          Container(
            height: MediaQuery.of(context).size.height * 0.4,
            width: MediaQuery.of(context).size.width * 0.8,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: FileImage(
                  File(pickedImageXFile!.path),
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // نموذج تحميل المنتج
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.all(Radius.circular(60)),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black26,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 30, 30, 8),
                child: Column(
                  children: [
                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          buildTextField(
                            controller: nameController,
                            hint: "اسم المنتج...",
                            prefixIcon: Icons.title,
                            validatorMsg: "يرجى إدخال اسم المنتج",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: ratingController,
                            hint: "تقييم المنتج...",
                            prefixIcon: Icons.rate_review,
                            validatorMsg: "يرجى إدخال تقييم المنتج",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: tagsController,
                            hint: "الوسوم...",
                            prefixIcon: Icons.tag_sharp,
                            validatorMsg: "يرجى إدخال الوسوم",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: priceController,
                            hint: "سعر المنتج...",
                            prefixIcon: Icons.money,
                            validatorMsg: "يرجى إدخال سعر المنتج",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: sizeController,
                            hint: "أحجام المنتج...",
                            prefixIcon: Icons.picture_in_picture,
                            validatorMsg: "يرجى إدخال أحجام المنتج",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: colorController,
                            hint: "ألوان المنتج...",
                            prefixIcon: Icons.color_lens,
                            validatorMsg: "يرجى إدخال ألوان المنتج",
                          ),
                          const SizedBox(height: 18),
                          buildTextField(
                            controller: descriptionController,
                            hint: "وصف المنتج...",
                            prefixIcon: Icons.description,
                            validatorMsg: "يرجى إدخال وصف المنتج",
                          ),
                          const SizedBox(height: 18),

                          // زر التحميل
                          Material(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(30),
                            child: InkWell(
                              onTap: () {
                                if (formKey.currentState!.validate()) {
                                  Fluttertoast.showToast(
                                      msg: "جارٍ تحميل المنتج...");
                                  uploadItemImage();
                                }
                              },
                              borderRadius: BorderRadius.circular(30),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 28,
                                ),
                                child: Text(
                                  "تحميل الآن",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // حقل الإدخال
  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    required String validatorMsg,
  }) {
    return TextFormField(
      controller: controller,
      validator: (val) => val == "" ? validatorMsg : null,
      decoration: InputDecoration(
        prefixIcon: Icon(
          prefixIcon,
          color: Colors.black,
        ),
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Colors.white,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Colors.white,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(
            color: Colors.white,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        fillColor: Colors.white,
        filled: true,
      ),
    );
  }

  // رفع الصورة إلى Imgur
  uploadItemImage() async {
    var requestImgurApi = http.MultipartRequest(
      "POST",
      Uri.parse(API.imgurURL),
    );

    String imageName = DateTime.now().microsecondsSinceEpoch.toString();
    requestImgurApi.fields['title'] = imageName;
    requestImgurApi.headers['Authorization'] = API.clientImgurID;

    var imageFile = await http.MultipartFile.fromPath(
      'image',
      pickedImageXFile!.path,
      filename: imageName,
    );

    requestImgurApi.files.add(imageFile);
    var responseFromImgurApi = await requestImgurApi.send();

    var responseDataFromImgurApi =
        await responseFromImgurApi.stream.bytesToString();

    Map<String, dynamic> jsonResponse = jsonDecode(responseDataFromImgurApi);
    imageLink = (jsonResponse["data"]["link"]).toString();

    saveItemInfo();
  }

  // حفظ معلومات المنتج في قاعدة البيانات
  saveItemInfo() async {
    List<String> tagList = tagsController.text.split(',');
    List<String> sizeList = sizeController.text.split(',');
    List<String> colorList = colorController.text.split(',');

    try {
      var res = await http.post(
        Uri.parse(API.uploadItems),
        body: {
          'name': nameController.text.trim().toString(),
          'rating': ratingController.text.trim().toString(),
          'tags': tagList.toString(),
          'price': priceController.text.trim().toString(),
          'sizes': sizeList.toString(),
          'colors': colorList.toString(),
          'description': descriptionController.text.trim().toString(),
          'image': imageLink.toString(),
        },
      );

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);

        if (result['success'] == true) {
          Fluttertoast.showToast(msg: result['message']);

          setState(() {
            pickedImageXFile = null;
            nameController.clear();
            priceController.clear();
            tagsController.clear();
            colorController.clear();
            sizeController.clear();
            descriptionController.clear();
            ratingController.clear();
          });

          Get.to(AdminUploadItemsScreen());
        } else {
          Fluttertoast.showToast(msg: result['message']);
        }
      }
    } catch (e) {
      print("Error::" + e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return pickedImageXFile == null ? defaultScreen() : uploadItemFormScreen();
  }
}
