import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../api/api_connect.dart';
import '../item/item_details_screen.dart';
import '../item/search_items.dart';
import '../model/Clothes.dart';
import '../cart/cart_list_screen.dart';

class HomeFragmentScreen extends StatelessWidget {
  HomeFragmentScreen({Key? key}) : super(key: key);
  final TextEditingController searchController = TextEditingController();

  Future<List<Clothes>> getTrendingClothItems() async {
    List<Clothes> trendingClothItemList = [];
    try {
      var res = await http.post(Uri.parse(API.getRatedClothes));
      if (res.statusCode == 200) {
        var responseBodyOfTrendingItems = jsonDecode(res.body);
        if (responseBodyOfTrendingItems["success"] == true) {
          (responseBodyOfTrendingItems["clothItemsData"] as List)
              .forEach((eachRecord) {
            trendingClothItemList.add(Clothes.fromJson(eachRecord));
          });
        }
      } else {
        Fluttertoast.showToast(msg: "Error on the server");
      }
    } catch (e) {
      print("Error::" + e.toString());
    }
    return trendingClothItemList;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildSearchBar(),
          const SizedBox(height: 20),
          _buildSectionTitle("الأكثر مبيعاً", Colors.blueAccent),
          _buildTrendingItems(context),
          const SizedBox(height: 20),
          _buildSectionTitle("آخر العروض", Colors.redAccent),
          _buildAllItems(context),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextFormField(
        controller: searchController,
        decoration: InputDecoration(
          prefixIcon: IconButton(
            onPressed: () {
              Get.to(SearchItems(typeKeywords: searchController.text));
            },
            icon: const Icon(Icons.search, color: Colors.blueAccent),
          ),
          suffixIcon: IconButton(
            onPressed: () {
              Get.to(CartListScreen());
            },
            icon: const Icon(Icons.shopping_cart, color: Colors.redAccent),
          ),
          hintText: "ابحث عن أفضل الملابس هنا...",
          hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
    );
  }

  Widget _buildTrendingItems(BuildContext context) {
    return FutureBuilder(
      future: getTrendingClothItems(),
      builder: (context, AsyncSnapshot<List<Clothes>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("لا توجد منتجات حالياً"));
        }
        return SizedBox(
          height: 260,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              Clothes item = snapshot.data![index];
              return _buildClothingCard(item);
            },
          ),
        );
      },
    );
  }

  Widget _buildClothingCard(Clothes item) {
    return GestureDetector(
      onTap: () {
        Get.to(ItemDetailsScreen(itemInfo: item));
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
          gradient: LinearGradient(
            colors: [Colors.pinkAccent.shade100, Colors.yellowAccent.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Image.network(
                item.image!,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.broken_image, size: 100);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: item.rating!,
                        itemBuilder: (context, index) =>
                            const Icon(Icons.star, color: Colors.amber),
                        itemCount: 5,
                        itemSize: 20,
                      ),
                      const SizedBox(width: 8),
                      Text("(${item.rating})",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${item.price} ريال",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllItems(BuildContext context) {
    return FutureBuilder(
      future:
          getTrendingClothItems(), // أو يمكن استخدام دالة أخرى لجلب كل المنتجات
      builder: (context, AsyncSnapshot<List<Clothes>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("لا توجد منتجات حالياً"));
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // عدد الأعمدة
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.7, // للتحكم في نسبة العرض إلى الارتفاع
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              Clothes item = snapshot.data![index];
              return _buildClothingGridItem(item);
            },
          ),
        );
      },
    );
  }

  Widget _buildClothingGridItem(Clothes item) {
    return GestureDetector(
      onTap: () {
        Get.to(ItemDetailsScreen(itemInfo: item));
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: Image.network(
                item.image!,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.broken_image, size: 80);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: item.rating!,
                        itemBuilder: (context, index) =>
                            const Icon(Icons.star, color: Colors.amber),
                        itemCount: 5,
                        itemSize: 16,
                      ),
                      const SizedBox(width: 6),
                      Text("(${item.rating})",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${item.price} ريال",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'dart:convert';
// import 'package:clothes/users/cart/cart_list_screen.dart';
// import 'package:clothes/users/item/item_details_screen.dart';
// import 'package:clothes/users/item/search_items.dart';
// import 'package:clothes/users/model/Clothes.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import '../../api/api_connect.dart';

// class HomeFragmentScreen extends StatelessWidget {
//   HomeFragmentScreen({Key? key}) : super(key: key);
//   final TextEditingController searchController = TextEditingController();
//   // Fetch trending clothes items
//   Future<List<Clothes>> getTrendingClothItems() async {
//     List<Clothes> trendingClothItemList = [];

//     try {
//       var res = await http.post(Uri.parse(API.getRatedClothes));

//       if (res.statusCode == 200) {
//         var responseBodyOfTrendingItems = jsonDecode(res.body);

//         if (responseBodyOfTrendingItems["success"] == true) {
//           (responseBodyOfTrendingItems["clothItemsData"] as List)
//               .forEach((eachRecord) {
//             trendingClothItemList.add(Clothes.fromJson(eachRecord));
//           });
//         }
//       } else {
//         Fluttertoast.showToast(msg: "Error on the server");
//       }
//     } catch (e) {
//       print("Error::" + e.toString());
//     }
//     return trendingClothItemList;
//   }

//   // Fetch all clothes items
//   Future<List<Clothes>> getAllClothItems() async {
//     List<Clothes> allClothItemList = [];

//     try {
//       var res = await http.post(Uri.parse(API.getAllClothes));

//       if (res.statusCode == 200) {
//         var responseBodyOfAllItems = jsonDecode(res.body);

//         if (responseBodyOfAllItems["success"] == true) {
//           (responseBodyOfAllItems["clothItemsData"] as List)
//               .forEach((eachRecord) {
//             allClothItemList.add(Clothes.fromJson(eachRecord));
//           });
//         }
//       } else {
//         Fluttertoast.showToast(msg: "Error on the server");
//       }
//     } catch (e) {
//       print("Error::" + e.toString());
//     }
//     return allClothItemList;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const SizedBox(height: 16),
//           showSearchBarWidget(),
//           const SizedBox(height: 16),
//           const Padding(
//             padding: EdgeInsets.symmetric(horizontal: 18),
//             child: Text(
//               "الاكثر مبيعاً",
//               style: TextStyle(
//                 color: Color.fromARGB(255, 0, 0, 0),
//                 fontWeight: FontWeight.bold,
//                 fontSize: 24,
//               ),
//             ),
//           ),
//           trendingMostPopularClothesItemWidget(context),
//           const SizedBox(height: 16),
//           const Padding(
//             padding: EdgeInsets.symmetric(horizontal: 18),
//             child: Text(
//               "اخر العروض",
//               style: TextStyle(
//                 color: Color.fromARGB(255, 0, 79, 190),
//                 fontWeight: FontWeight.bold,
//                 fontSize: 24,
//               ),
//             ),
//           ),
//           allItemsWidget(context),
//         ],
//       ),
//     );
//   }

//   // Search bar widget
//   Widget showSearchBarWidget() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 18),
//       child: TextFormField(
//         style: const TextStyle(color: Colors.white),
//         controller: searchController,
//         decoration: InputDecoration(
//           prefixIcon: IconButton(
//             onPressed: () {
//               Get.to(SearchItems(typeKeywords: searchController.text));
//             },
//             icon: const Icon(
//               Icons.search,
//               color: Color.fromRGBO(0, 53, 128, 1),
//             ),
//           ),
//           hintText: "Search best clothes here....",
//           hintStyle: const TextStyle(
//             color: Color.fromARGB(255, 35, 39, 255),
//             fontSize: 12,
//           ),
//           suffixIcon: IconButton(
//             onPressed: () {
//               Get.to(CartListScreen());
//             },
//             icon: const Icon(
//               Icons.shopping_cart,
//               color: Color.fromARGB(255, 0, 79, 190),
//             ),
//           ),
//           border: const OutlineInputBorder(
//               borderSide: BorderSide(
//             width: 2,
//             color: Color.fromARGB(255, 0, 79, 190),
//           )),
//           enabledBorder: const OutlineInputBorder(
//               borderSide: BorderSide(
//             width: 2,
//             color: Color.fromARGB(255, 0, 79, 190),
//           )),
//           focusedBorder: const OutlineInputBorder(
//               borderSide: BorderSide(
//             width: 2,
//             color: Color.fromARGB(255, 0, 0, 0),
//           )),
//           contentPadding:
//               const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//         ),
//       ),
//     );
//   }

//   // Trending clothes items widget
//   Widget trendingMostPopularClothesItemWidget(context) {
//     return FutureBuilder(
//       future: getTrendingClothItems(),
//       builder: (context, AsyncSnapshot<List<Clothes>> dataSnapShot) {
//         if (dataSnapShot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(),
//           );
//         }

//         if (dataSnapShot.data == null) {
//           return const Center(
//             child: Text("No Trending item found"),
//           );
//         }

//         if (dataSnapShot.data!.length > 0) {
//           return Container(
//             height: 260,
//             child: ListView.builder(
//                 itemCount: dataSnapShot.data!.length,
//                 scrollDirection: Axis.horizontal,
//                 itemBuilder: (context, index) {
//                   Clothes eachClothItemData = dataSnapShot.data![index];

//                   return GestureDetector(
//                     onTap: () {
//                       Get.to(ItemDetailsScreen(itemInfo: eachClothItemData));
//                     },
//                     child: Container(
//                       width: 200,
//                       margin: EdgeInsets.fromLTRB(index == 0 ? 16 : 8, 10,
//                           index == dataSnapShot.data!.length - 1 ? 16 : 8, 10),
//                       decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(20),
//                           gradient: LinearGradient(
//                             colors: [
//                               Color(0xFFFFB6C1),
//                               Color(0xFFFFEDC2),
//                             ],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           boxShadow: const [
//                             BoxShadow(
//                               offset: Offset(0, 3),
//                               blurRadius: 6,
//                               color: Colors.grey,
//                             ),
//                           ]),
//                       child: Column(
//                         children: [
//                           ClipRRect(
//                             borderRadius: const BorderRadius.only(
//                               topLeft: Radius.circular(22),
//                               topRight: Radius.circular(22),
//                             ),
//                             child: FadeInImage(
//                               height: 150,
//                               width: 200,
//                               fit: BoxFit.cover,
//                               placeholder:
//                                   const AssetImage("images/place_holder.jpg"),
//                               image: NetworkImage(
//                                 eachClothItemData.image!,
//                               ),
//                               imageErrorBuilder:
//                                   (context, error, stackTraceError) {
//                                 return const Center(
//                                   child: Icon(
//                                     Icons.broken_image_outlined,
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Text(
//                                         eachClothItemData.name!,
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           color: Colors.grey,
//                                           fontSize: 16,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                     const SizedBox(
//                                       width: 10,
//                                     ),
//                                     Text(
//                                       eachClothItemData.price.toString() +
//                                           " ريال ",
//                                       style: const TextStyle(
//                                         color: Color.fromARGB(255, 0, 79, 190),
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 SizedBox(
//                                   height: 8,
//                                 ),
//                                 Row(
//                                   children: [
//                                     RatingBar.builder(
//                                       initialRating: eachClothItemData.rating!,
//                                       minRating: 1,
//                                       direction: Axis.horizontal,
//                                       allowHalfRating: true,
//                                       itemCount: 5,
//                                       itemBuilder:
//                                           (BuildContext context, int index) =>
//                                               const Icon(
//                                         Icons.star,
//                                         color: Colors.amber,
//                                       ),
//                                       onRatingUpdate: (updatingRating) {},
//                                       ignoreGestures: true,
//                                       unratedColor: Colors.grey,
//                                       itemSize: 20,
//                                     ),
//                                     SizedBox(
//                                       width: 8,
//                                     ),
//                                     Text(
//                                       "(" +
//                                           eachClothItemData.rating.toString() +
//                                           ")",
//                                       style: TextStyle(
//                                         color: Colors.grey,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }),
//           );
//         } else {
//           return const Center(
//             child: Text("Empty, No data"),
//           );
//         }
//       },
//     );
//   }

//   // All items widget
//   Widget allItemsWidget(context) {
//     return FutureBuilder(
//         future: getAllClothItems(),
//         builder: (context, AsyncSnapshot<List<Clothes>> dataSnapShot) {
//           if (dataSnapShot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           if (dataSnapShot.data == null) {
//             return const Center(
//               child: Text("No item found"),
//             );
//           }

//           if (dataSnapShot.data!.length > 0) {
//             return ListView.builder(
//               itemCount: dataSnapShot.data!.length,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               scrollDirection: Axis.vertical,
//               itemBuilder: (context, index) {
//                 Clothes eachClothItemRecord = dataSnapShot.data![index];

//                 return GestureDetector(
//                   onTap: () {
//                     Get.to(ItemDetailsScreen(itemInfo: eachClothItemRecord));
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
//                         gradient: LinearGradient(
//                           colors: [
//                             Color.fromARGB(
//                                 200, 255, 182, 193), // وردي فاتح مع شفافية
//                             Color.fromARGB(200, 255, 237, 194), // كريمي م
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         boxShadow: const [
//                           BoxShadow(
//                             offset: Offset(0, 0),
//                             blurRadius: 6,
//                             color: Colors.grey,
//                           ),
//                         ]),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Padding(
//                             padding: const EdgeInsets.only(left: 15, right: 20),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Text(
//                                         eachClothItemRecord.name!,
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16,
//                                           color: Color.fromARGB(255, 0, 0, 0),
//                                         ),
//                                       ),
//                                     ),
//                                     Padding(
//                                       padding: const EdgeInsets.only(
//                                           left: 12, right: 12),
//                                       child: Text(
//                                         eachClothItemRecord.price.toString() +
//                                             " ريال ",
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 18,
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
//                                   "Tags:  " +
//                                       eachClothItemRecord.tags
//                                           .toString()
//                                           .replaceAll("[", "")
//                                           .replaceAll("]", ""),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 12,
//                                     color: Color.fromARGB(255, 0, 10, 23),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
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
//                               eachClothItemRecord.image!,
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
