import 'dart:convert';
import 'dart:developer';
import 'package:clothes/admin/admin_login.dart';
import 'package:clothes/users/authentication/signup_screen.dart';
import 'package:clothes/users/fragments/dashboard_of_fragments.dart';
import 'package:clothes/users/userPreferences/user_preferences.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:clothes/api/api_connect.dart';
import 'package:clothes/users/model/user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  var formKey = GlobalKey<FormState>();
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var isObsecure = true.obs;
  var isLoading = false.obs;

  loginUserNow() async {
    try {
      isLoading.value = true;
      var res = await http.post(
        Uri.parse(API.login),
        body: {
          'user_email': emailController.text.trim(),
          'user_password': passwordController.text.trim(),
        },
      );
      isLoading.value = false;

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);

        if (result['success'] == true) {
          Fluttertoast.showToast(msg: 'تم تسجيل الدخول بنجاح');

          User userInfo = User.fromJson(result["userData"]);
          RememberUserPrefs.storeUserInfo(userInfo);
          Future.delayed(const Duration(microseconds: 2000), () {
            Get.to(DashboardOfFragments());
          });
        } else {
          Fluttertoast.showToast(msg: 'حدث خطأ أثناء تسجيل الدخول');
        }
      }
    } catch (e) {
      isLoading.value = false;
      Fluttertoast.showToast(msg: 'حدث خطأ: ${e.toString()}');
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
                    // رأس شاشة تسجيل الدخول
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 285,
                      child: Image.asset("images/login.jpg"),
                    ),

                    // نص عنوان التطبيق
                    const Text(
                      "تطبيق التسوق",
                      style: TextStyle(
                        color: Color.fromARGB(255, 255, 255, 255),
                        fontSize: 26,
                      ),
                    ),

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
                            child: Column(
                              children: [
                                // نموذج تسجيل الدخول
                                Form(
                                  key: formKey,
                                  child: Column(
                                    children: [
                                      // حقل البريد الإلكتروني
                                      // البريد الإلكتروني
                                      TextFormField(
                                        style: TextStyle(color: Colors.black),
                                        controller: emailController,
                                        validator: (val) => val == ""
                                            ? "يرجى إدخال البريد الإلكتروني"
                                            : null,
                                        decoration: InputDecoration(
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

                                      const SizedBox(
                                        height: 18,
                                      ),

                                      // كلمة المرور
                                      Obx(
                                        () => TextFormField(
                                          style: TextStyle(color: Colors.black),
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

                                      const SizedBox(
                                        height: 18,
                                      ),

                                      // زر تسجيل الدخول
                                      Obx(
                                        () => Material(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          child: InkWell(
                                            onTap: isLoading.value
                                                ? null
                                                : () {
                                                    if (formKey.currentState!
                                                        .validate()) {
                                                      loginUserNow();
                                                    }
                                                  },
                                            borderRadius:
                                                BorderRadius.circular(30),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 28,
                                              ),
                                              child: Text(
                                                isLoading.value
                                                    ? "جاري تسجيل الدخول..."
                                                    : "تسجيل الدخول",
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 16,
                                ),

                                // رابط لا يحتوي على حساب
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "لا تملك حساب؟",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Get.to(SignupScreen());
                                      },
                                      child: const Text(
                                        "سجل هنا",
                                        style: TextStyle(
                                          color:
                                              Color.fromARGB(255, 0, 79, 190),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const Text(
                                  "أو",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                  ),
                                ),

                                // رابط للمشرفين
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "هل أنت مشرف؟",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Get.to(AdminLoginScreen());
                                      },
                                      child: const Text(
                                        "انقر هنا",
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
