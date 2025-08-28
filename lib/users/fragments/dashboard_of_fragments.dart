import 'package:clothes/users/fragments/home_fragrament_screen.dart';
import 'package:clothes/users/fragments/profile_fragment_screen.dart';
import 'package:clothes/users/userPreferences/current_user.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'favorites_fragment_screen.dart';
import 'order_fragment_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DashboardOfFragments extends StatelessWidget {
  DashboardOfFragments({Key? key}) : super(key: key);

  final CurrentUser _rememberCurrentUser = Get.put(CurrentUser());
  final RxInt _indexNumber = 0.obs;

  final List<Widget> _fragmentScreens = [
    HomeFragmentScreen(),
    FavoritesFragmentScreen(),
    OrderFragmentScreen(),
    ProfileFragmentScreen(),
  ];

  final List<Map<String, dynamic>> _navigationButtonsProperties = const [
    {
      "active_icon": Icons.home,
      "non_active_icon": Icons.home_outlined,
      "label": "الرئيسية",
    },
    {
      "active_icon": Icons.favorite,
      "non_active_icon": Icons.favorite_border,
      "label": "المفضلة",
    },
    {
      "active_icon": FontAwesomeIcons.boxOpen,
      "non_active_icon": FontAwesomeIcons.box,
      "label": "طلباتي",
    },
    {
      "active_icon": Icons.person,
      "non_active_icon": Icons.person_outline,
      "label": "بياناتي",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFAF0E6),
      body: Obx(() => SafeArea(child: _fragmentScreens[_indexNumber.value])),
      bottomNavigationBar: Obx(
        () => Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF262D31),
                Color(0xFF004FBE),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BottomNavigationBar(
              backgroundColor: Colors.transparent,
              currentIndex: _indexNumber.value,
              onTap: (value) => _indexNumber.value = value,
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 16,
              unselectedFontSize: 14,
              selectedItemColor: Colors.amber,
              unselectedItemColor: Colors.grey[400],
              showSelectedLabels: true,
              showUnselectedLabels: true,
              items: List.generate(
                _fragmentScreens.length,
                (index) {
                  var navBtnProperty = _navigationButtonsProperties[index];
                  return BottomNavigationBarItem(
                    icon: Icon(navBtnProperty['non_active_icon']),
                    activeIcon: Icon(navBtnProperty["active_icon"]),
                    label: navBtnProperty["label"],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// class DashboardOfFragments extends StatelessWidget {
//   DashboardOfFragments({Key? key}) : super(key: key);

//   final CurrentUser _rememberCurrentUser = Get.put(CurrentUser());
//   final RxInt _indexNumber = 0.obs;

//   final List<Widget> _fragmentScreens = [
//     HomeFragmentScreen(),
//     FavoritesFragmentScreen(),
//     OrderFragmentScreen(),
//     ProfileFragmentScreen(),
//   ];

//   final List _navigationButtonsProperties = [
//     {
//       "active_icon": Icons.home,
//       "non_active_icon": Icons.home_outlined,
//       "label": "الرئيسية",
//     },
//     {
//       "active_icon": Icons.favorite,
//       "non_active_icon": Icons.favorite_border,
//       "label": "المفضلة",
//     },
//     {
//       "active_icon": FontAwesomeIcons.boxOpen,
//       "non_active_icon": FontAwesomeIcons.box,
//       "label": "طلباتي",
//     },
//     {
//       "active_icon": Icons.person,
//       "non_active_icon": Icons.person_outline,
//       "label": "بياناتي",
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: Color(0xFFFAF0E6), // لون خلفية موحد بدلاً من التدرج
//       body: Obx(() => _fragmentScreens[_indexNumber.value]),
//       bottomNavigationBar: Obx(
//         () => Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             gradient: LinearGradient(
//               colors: [
//                 Color.fromARGB(255, 38, 45, 49),
//                 Color.fromARGB(255, 0, 79, 190),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.3),
//                 spreadRadius: 2,
//                 blurRadius: 5,
//                 offset: Offset(0, 3),
//               ),
//             ],
//           ),
//           margin: EdgeInsets.all(10),
//           child: BottomNavigationBar(
//             backgroundColor: Colors.transparent,
//             currentIndex: _indexNumber.value,
//             onTap: (value) => _indexNumber.value = value,
//             type: BottomNavigationBarType
//                 .fixed, // تغييرها لجعل الأيقونات أكثر استقرارًا
//             selectedFontSize: 18,
//             unselectedFontSize: 16,
//             selectedItemColor: Colors.white,
//             unselectedItemColor: Colors.grey[400],
//             showSelectedLabels: true,
//             showUnselectedLabels: true,
//             items: List.generate(
//               _fragmentScreens.length,
//               (index) {
//                 var navBtnProperty = _navigationButtonsProperties[index];
//                 return BottomNavigationBarItem(
//                   icon: Icon(navBtnProperty['non_active_icon']),
//                   activeIcon: Icon(
//                     navBtnProperty["active_icon"],
//                     color: Colors.amber,
//                   ),
//                   label: navBtnProperty["label"],
//                 );
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
