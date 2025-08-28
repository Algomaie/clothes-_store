import 'dart:convert';
import 'package:clothes/api/api_connect.dart';
import 'package:clothes/users/model/Clothes.dart';
import 'package:clothes/users/model/favorite.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../item/item_details_screen.dart';
import '../userPreferences/current_user.dart';

class FavoritesFragmentScreen extends StatelessWidget {
  FavoritesFragmentScreen({Key? key}) : super(key: key);
  final currentUserOnline = Get.put(CurrentUser());

  Future<List<Favorite>> readFavourite() async {
    List<Favorite> favoriteList = [];
    try {
      var res = await http.post(
        Uri.parse(API.readFavourite),
        body: {"user_id": currentUserOnline.user.user_id.toString()},
      );

      if (res.statusCode == 200) {
        var responseBody = jsonDecode(res.body);
        if (responseBody['success'] == true) {
          for (var item in responseBody['data']) {
            favoriteList.add(Favorite.fromJson(item));
          }
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
    return favoriteList;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text(
            "القائمة المفضلة",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color.fromARGB(255, 0, 79, 190),
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "اطلب أفضل الملابس لنفسك الآن",
            style: TextStyle(
              color: Color.fromARGB(255, 7, 49, 188),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          allFavoriteItemsWidget(),
        ],
      ),
    );
  }

  Widget allFavoriteItemsWidget() {
    return FutureBuilder(
      future: readFavourite(),
      builder: (context, AsyncSnapshot<List<Favorite>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data == null || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "لا توجد عناصر مفضلة",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: snapshot.data!.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            Favorite item = snapshot.data![index];
            return _buildFavoriteItem(context, item);
          },
        );
      },
    );
  }

  Widget _buildFavoriteItem(BuildContext context, Favorite item) {
    Clothes clickedClotheItem = Clothes(
      item_id: item.item_id,
      image: item.image,
      description: item.description,
      colors: item.colors,
      price: item.price,
      tags: item.tags,
      rating: item.rating,
      name: item.name,
      sizes: item.sizes,
    );

    return GestureDetector(
      onTap: () => Get.to(ItemDetailsScreen(itemInfo: clickedClotheItem)),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 5,
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              item.image!,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.broken_image, size: 50);
              },
            ),
          ),
          title: Text(
            item.name!,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              Text(
                "${item.price} ريال",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "التصنيفات: ${item.tags.toString().replaceAll(RegExp(r'[\[\]]'), '')}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          trailing: const Icon(Icons.favorite, color: Colors.redAccent),
        ),
      ),
    );
  }
}

// import 'dart:convert';

// import 'package:clothes/api/api_connect.dart';
// import 'package:clothes/users/model/Clothes.dart';
// import 'package:clothes/users/model/favorite.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:get/get.dart';

// import '../item/item_details_screen.dart';
// import '../userPreferences/current_user.dart';

// class FavoritesFragmentScreen extends StatelessWidget {
//   FavoritesFragmentScreen({Key? key}) : super(key: key);
//   final currentUserOnline = Get.put(CurrentUser());

//   Future<List<Favorite>> readFavourite() async {
//     List<Favorite> favoriteList = [];

//     try {
//       var res = await http.post(Uri.parse(API.readFavourite),
//           body: {"user_id": currentUserOnline.user.user_id.toString()});

//       if (res.statusCode == 200) {
//         var responseBodyOfGetCurrentUserFavoriteItems = jsonDecode(res.body);
//         if (responseBodyOfGetCurrentUserFavoriteItems['success'] == true) {
//           (responseBodyOfGetCurrentUserFavoriteItems['data'] as List)
//               .forEach((eachCurrentFavoriteItemData) {
//             Fluttertoast.showToast(
//                 msg: eachCurrentFavoriteItemData["name"].toString());

//             favoriteList.add(Favorite.fromJson(eachCurrentFavoriteItemData));
//           });
//         } else {
//           Fluttertoast.showToast(msg: "Error Occurred while executing query");
//         }
//       } else {
//         Fluttertoast.showToast(msg: "Status Code is not 200");
//       }
//     } catch (e) {
//       debugPrint(e.toString());
//     }

//     return favoriteList;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const Padding(
//             padding: EdgeInsets.fromLTRB(16, 24, 8, 8),
//             child: Text(
//               textAlign: TextAlign.center,
//               "القائمة المفضلة",
//               style: TextStyle(
//                 color: Color.fromARGB(255, 0, 79, 190),
//                 fontSize: 30,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),

//           const Padding(
//             padding: EdgeInsets.fromLTRB(16, 24, 8, 8),
//             child: Text(
//               "اطلب أفضل الملابس لنفسك الآن",
//               style: TextStyle(
//                 color: Color.fromARGB(255, 7, 49, 188),
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           const SizedBox(
//             height: 24,
//           ),

//           //displaying favourite
//           allFavoriteItemsWidget(context),
//         ],
//       ),
//     );
//   }

//   Widget allFavoriteItemsWidget(context) {
//     return FutureBuilder(
//         future: readFavourite(),
//         builder: (context, AsyncSnapshot<List<Favorite>> dataSnapShot) {
//           //check of we have network
//           if (dataSnapShot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           //check if data is empty
//           if (dataSnapShot.data == null) {
//             return const Center(
//               child: Text(
//                 "No favorite found",
//                 style: TextStyle(
//                   color: Colors.grey,
//                 ),
//               ),
//             );
//           }

//           if (dataSnapShot.data!.length > 0) {
//             return ListView.builder(
//               itemCount: dataSnapShot.data!.length,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               scrollDirection: Axis.vertical,
//               itemBuilder: (context, index) {
//                 Favorite eachFavoriteItemRecord = dataSnapShot.data![index];
//                 Clothes clickedlotheItem = Clothes(
//                     item_id: eachFavoriteItemRecord.item_id,
//                     image: eachFavoriteItemRecord.image,
//                     description: eachFavoriteItemRecord.description,
//                     colors: eachFavoriteItemRecord.colors,
//                     price: eachFavoriteItemRecord.price,
//                     tags: eachFavoriteItemRecord.tags,
//                     rating: eachFavoriteItemRecord.rating,
//                     name: eachFavoriteItemRecord.name,
//                     sizes: eachFavoriteItemRecord.sizes);

//                 return GestureDetector(
//                   onTap: () {
//                     Get.to(ItemDetailsScreen(itemInfo: clickedlotheItem));
//                   },
//                   child: Container(
//                     margin: EdgeInsets.fromLTRB(
//                       16,
//                       index == 0 ? 16 : 8,
//                       16,
//                       index == dataSnapShot.data!.length - 1 ? 16 : 8,
//                     ),
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         color: Colors.black,
//                         boxShadow: const [
//                           BoxShadow(
//                             offset: Offset(0, 0),
//                             blurRadius: 6,
//                             color: Colors.grey,
//                           ),
//                         ]),
//                     child: Row(
//                       children: [
//                         //name + price + tags
//                         Expanded(
//                           child: Padding(
//                             padding: const EdgeInsets.only(left: 15),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 //name and price
//                                 Row(
//                                   children: [
//                                     //name
//                                     Expanded(
//                                       child: Text(
//                                         eachFavoriteItemRecord.name!,
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16,
//                                           color: Colors.grey,
//                                         ),
//                                       ),
//                                     ),
//                                     Padding(
//                                       padding: const EdgeInsets.only(
//                                           left: 12, right: 12),
//                                       child: Text(
//                                         eachFavoriteItemRecord.price
//                                                 .toString() +
//                                             " ريال ",
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16,
//                                           color:
//                                               Color.fromARGB(255, 0, 79, 190),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(
//                                   height: 16,
//                                 ),
//                                 Text(
//                                   "Tags: \n " +
//                                       eachFavoriteItemRecord.tags
//                                           .toString()
//                                           .replaceAll("[", "")
//                                           .replaceAll("]", ""),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 12,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),

//                         //images clothes
//                         ClipRRect(
//                           borderRadius: const BorderRadius.only(
//                             bottomRight: Radius.circular(20),
//                             topRight: Radius.circular(20),
//                           ),
//                           child: FadeInImage(
//                             height: 130,
//                             width: 130,
//                             fit: BoxFit.cover,
//                             placeholder:
//                                 const AssetImage("images/place_holder.jpg"),
//                             image: NetworkImage(
//                               eachFavoriteItemRecord.image!,
//                             ),
//                             imageErrorBuilder:
//                                 (context, error, stackTraceError) {
//                               return const Center(
//                                 child: Icon(
//                                   Icons.broken_image_outlined,
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           } else {
//             return const Center(
//               child: Text("Empty, No data"),
//             );
//           }
//         });
//   }
// }
