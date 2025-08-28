import 'dart:convert';
import 'dart:developer';

import 'package:clothes/api/api_connect.dart';
import 'package:clothes/users/authentication/login_screen.dart';
import 'package:clothes/users/model/user.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  var formKey = GlobalKey<FormState>();
  var nameController = TextEditingController();
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var isObsecure = true.obs;

  validateUserEmail() async {
    try {
      var res = await http.post(
        Uri.parse(API.validate_email),
        body: {
          'email': emailController.text.trim(),
        },
      );

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);

        if (result['emailFound'] == true) {
          Fluttertoast.showToast(
              msg: "البريد الإلكتروني مسجل مسبقًا، حاول مرة أخرى");
        } else {
          // حفظ المستخدم في قاعدة البيانات
          registerUserRecord();
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  registerUserRecord() async {
    User userModel = User(1, nameController.text.trim(),
        emailController.text.trim(), passwordController.text.trim());

    try {
      var res = await http.post(
        Uri.parse(API.signUp),
        body: userModel.toJson(),
      );

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);

        if (result['success'] == true) {
          Fluttertoast.showToast(msg: "تم إنشاء الحساب بنجاح");

          setState(() {
            nameController.clear();
            emailController.clear();
            passwordController.clear();
          });
        }
      } else {
        Fluttertoast.showToast(msg: "حدث خطأ أثناء إنشاء الحساب");
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color.fromARGB(255, 11, 99, 161),
        body: LayoutBuilder(
          builder: (context, cons) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: cons.maxHeight,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // صورة رأس الصفحة
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: 285,
                      child: Image.asset("images/register.jpg"),
                    ),

                    const Text(
                      "تطبيق التسوق",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 26,
                      ),
                    ),

                    // نموذج تسجيل الحساب
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.all(
                              Radius.circular(60),
                            ),
                            boxShadow: [
                              BoxShadow(
                                  blurRadius: 8,
                                  color: Colors.black26,
                                  offset: Offset(0, -3)),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(30, 30, 30, 8),
                            child: Directionality(
                              textDirection: TextDirection.rtl,
                              child: Column(
                                children: [
                                  // نموذج البيانات
                                  Form(
                                    key: formKey,
                                    child: Column(
                                      children: [
                                        // الاسم
                                        TextFormField(
                                          style: TextStyle(color: Colors.black),
                                          controller: nameController,
                                          validator: (val) => val == ""
                                              ? "يرجى إدخال الاسم"
                                              : null,
                                          decoration: InputDecoration(
                                            prefixIcon: const Icon(
                                              Icons.person,
                                              color: Colors.black,
                                            ),
                                            hintText: "الاسم ...",
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                          ),
                                        ),

                                        const SizedBox(height: 18),

                                        // البريد الإلكتروني
                                        TextFormField(
                                          style: TextStyle(color: Colors.black),
                                          controller: emailController,
                                          validator: (val) => val == ""
                                              ? "يرجى إدخال البريد الإلكتروني"
                                              : null,
                                          decoration: InputDecoration(
                                            counterStyle:
                                                TextStyle(color: Colors.black),
                                            prefixIcon: const Icon(
                                              Icons.email,
                                              color: Colors.black,
                                            ),
                                            hintText: "البريد الإلكتروني ...",
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                          ),
                                        ),

                                        const SizedBox(height: 18),

                                        // كلمة المرور
                                        Obx(
                                          () => TextFormField(
                                            style:
                                                TextStyle(color: Colors.black),
                                            controller: passwordController,
                                            obscureText: isObsecure.value,
                                            validator: (val) => val == ""
                                                ? "يرجى إدخال كلمة المرور"
                                                : null,
                                            decoration: InputDecoration(
                                              prefixIcon: const Icon(
                                                Icons.vpn_key_sharp,
                                                color: Colors.black,
                                              ),
                                              suffixIcon: Obx(
                                                () => GestureDetector(
                                                  onTap: () {
                                                    isObsecure.value =
                                                        !isObsecure.value;
                                                  },
                                                  child: Icon(
                                                    isObsecure.value
                                                        ? Icons.visibility_off
                                                        : Icons.visibility,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                              hintText: "كلمة المرور ...",
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                              fillColor: Colors.white,
                                              filled: true,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 18),

                                        // زر التسجيل
                                        Material(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          child: InkWell(
                                            onTap: () {
                                              if (formKey.currentState!
                                                  .validate()) {
                                                validateUserEmail();
                                              }
                                            },
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 28,
                                              ),
                                              child: Text(
                                                "إنشاء حساب",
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

                                  const SizedBox(height: 16),

                                  // التنقل إلى صفحة تسجيل الدخول
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "لديك حساب بالفعل؟",
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Get.to(LoginScreen());
                                        },
                                        child: const Text(
                                          "تسجيل الدخول",
                                          style: TextStyle(
                                            color:
                                                Color.fromARGB(255, 0, 79, 190),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )),
                    ),
                  ],
                ),
              ),
            );
          },
        ));
  }
}
