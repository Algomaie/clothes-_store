import 'dart:convert';
import 'package:clothes/users/cart/cart_list_screen.dart';
import 'package:clothes/users/model/Clothes.dart';
import 'package:clothes/users/userPreferences/current_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../api/api_connect.dart';
import '../controllers/item_details_controller.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Clothes? itemInfo;
  const ItemDetailsScreen({this.itemInfo});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final itemDetailsController = Get.put(ItemDetailsController());
  final currentOnlineUser =
      Get.find<CurrentUser>(); // استخدم Get.find للحصول على النسخة

  // إضافة العنصر إلى السلة
  Future<void> addToCart() async {
    try {
      var res = await http.post(Uri.parse(API.addToCard), body: {
        'user_id': currentOnlineUser.user.user_id.toString(),
        'item_id': widget.itemInfo?.item_id.toString() ?? '',
        'size': widget.itemInfo?.sizes?[itemDetailsController.size] ?? '',
        'color': widget.itemInfo?.colors?[itemDetailsController.color] ?? '',
        'quantity': itemDetailsController.quantity.toString(),
      });

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);
        Get.snackbar("تم بنجاح", result['message'],
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar("خطأ", "فشل في إضافة العنصر إلى السلة",
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل في إضافة العنصر إلى السلة",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // التحقق مما إذا كان العنصر في قائمة المفضلة
  Future<void> validateFavoriteList() async {
    try {
      var res = await http.post(Uri.parse(API.validateFavourite), body: {
        'user_id': currentOnlineUser.user.user_id.toString(),
        'item_id': widget.itemInfo!.item_id.toString(),
      });
      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);
        itemDetailsController.setFavorite(result['favouriteFound'] == true);
      } else {
        Fluttertoast.showToast(msg: "فشل في التحقق من المفضلة");
      }
    } catch (e) {
      print("خطأ في validateFavoriteList: $e");
    }
  }

  // إضافة العنصر إلى المفضلة
  Future<void> addItemToFavoriteList() async {
    try {
      var res = await http.post(Uri.parse(API.addFavourite), body: {
        'user_id': currentOnlineUser.user.user_id.toString(),
        'item_id': widget.itemInfo!.item_id.toString(),
      });
      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);
        Fluttertoast.showToast(
            msg: result['success'] == true
                ? "تم إضافة العنصر إلى المفضلة"
                : "فشل في إضافة العنصر إلى المفضلة");
        validateFavoriteList();
      } else {
        Fluttertoast.showToast(msg: "فشل في إضافة العنصر إلى المفضلة");
      }
    } catch (e) {
      print("خطأ في addItemToFavoriteList: $e");
    }
  }

  // حذف العنصر من المفضلة
  Future<void> deleteItemFromFavoriteList() async {
    try {
      var res = await http.post(Uri.parse(API.deleteFavourite), body: {
        'user_id': currentOnlineUser.user.user_id.toString(),
        'item_id': widget.itemInfo!.item_id.toString(),
      });
      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);
        Fluttertoast.showToast(
            msg: result['success'] == true
                ? "تم حذف العنصر من المفضلة"
                : "فشل في حذف العنصر من المفضلة");
        validateFavoriteList();
      } else {
        Fluttertoast.showToast(msg: "فشل في حذف العنصر من المفضلة");
      }
    } catch (e) {
      print("خطأ في deleteItemFromFavoriteList: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    validateFavoriteList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: CustomScrollView(
        slivers: [
          // SliverAppBar للصورة والعنوان
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            actions: [
              Obx(
                () => IconButton(
                  icon: Icon(
                    itemDetailsController.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: Colors.pinkAccent,
                  ),
                  onPressed: () {
                    if (itemDetailsController.isFavorite) {
                      deleteItemFromFavoriteList();
                    } else {
                      addItemToFavoriteList();
                    }
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () => Get.to(CartListScreen()),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.itemInfo!.name!,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              background: Hero(
                tag: widget.itemInfo!.tags as Object,
                child: FadeInImage(
                  fit: BoxFit.cover,
                  placeholder: const AssetImage("images/place_holder.jpg"),
                  image: NetworkImage(widget.itemInfo!.image!),
                  imageErrorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.broken_image, color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          ),

          // SliverToBoxAdapter لعرض تفاصيل العنصر
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // اسم العنصر والسعر
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.itemInfo!.name!,
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            "${widget.itemInfo!.price} ريال ",
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 0, 79, 190)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // شريط التقييم
                      Row(
                        children: [
                          RatingBar.builder(
                            initialRating: widget.itemInfo!.rating!,
                            minRating: 1,
                            itemSize: 20,
                            allowHalfRating: true,
                            itemBuilder: (context, _) => const Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            onRatingUpdate: (rating) {},
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "(${widget.itemInfo!.rating!.toString()})",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // اختيار الحجم واللون
                      Row(
                        children: [
                          const Text("الحجم: ", style: TextStyle(fontSize: 16)),
                          DropdownButton<String>(
                            value: widget
                                .itemInfo?.sizes?[itemDetailsController.size],
                            items: widget.itemInfo?.sizes?.map((String size) {
                              return DropdownMenuItem<String>(
                                value: size,
                                child: Text(size),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              itemDetailsController
                                  .setSize(int.parse(newValue!));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text("اللون: ", style: TextStyle(fontSize: 16)),
                          DropdownButton<String>(
                            value: widget
                                .itemInfo?.colors?[itemDetailsController.color],
                            items: widget.itemInfo?.colors?.map((String color) {
                              return DropdownMenuItem<String>(
                                value: color,
                                child: Text(color),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              itemDetailsController
                                  .setColor(int.parse(newValue!));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // اختيار الكمية
                      Row(
                        children: [
                          const Text("الكمية: ",
                              style: TextStyle(fontSize: 16)),
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              if (itemDetailsController.quantity > 1) {
                                itemDetailsController.decrementQuantity();
                              }
                            },
                          ),
                          Obx(
                            () => Text(
                              "${itemDetailsController.quantity}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              itemDetailsController.incrementQuantity();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // زر إضافة إلى السلة
                      ElevatedButton(
                        onPressed: addToCart,
                        child: const Text("إضافة إلى السلة"),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Color.fromARGB(255, 255, 255, 255),
                          fixedSize: Size(200, 50),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: Color.fromARGB(255, 0, 79, 190),
                          textStyle: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'dart:convert';
// import 'package:clothes/users/cart/cart_list_screen.dart';
// import 'package:clothes/users/model/Clothes.dart';
// import 'package:clothes/users/userPreferences/current_user.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../../api/api_connect.dart';
// import '../controllers/item_details_controller.dart';

// class ItemDetailsScreen extends StatefulWidget {
//   final Clothes? itemInfo;
//   const ItemDetailsScreen({this.itemInfo});

//   @override
//   State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
// }

// class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
//   final itemDetailsController = Get.put(ItemDetailsController());
//   final currentOnlineUser = Get.put(CurrentUser());

//   Future<void> addToCart() async {
//     try {
//       var res = await http.post(Uri.parse(API.addToCard), body: {
//         'user_id': currentOnlineUser.user.user_id.toString(),
//         'item_id': widget.itemInfo!.item_id.toString(),
//         'size': widget.itemInfo!.sizes![itemDetailsController.size],
//         'color': widget.itemInfo!.colors![itemDetailsController.color],
//         'quantity': itemDetailsController.quantity.toString(),
//       });

//       if (res.statusCode == 200) {
//         var result = jsonDecode(res.body);
//         Fluttertoast.showToast(msg: result['message']);
//       }
//     } catch (e) {
//       print("addToCart error: " + e.toString());
//     }
//   }

//   Future<void> validateFavoriteList() async {
//     try {
//       var res = await http.post(Uri.parse(API.validateFavourite), body: {
//         'user_id': currentOnlineUser.user.user_id.toString(),
//         'item_id': widget.itemInfo!.item_id.toString(),
//       });
//       if (res.statusCode == 200) {
//         var result = jsonDecode(res.body);
//         itemDetailsController
//             .setFavorite(result['favouriteFound'] == true ? true : false);
//       } else {
//         Fluttertoast.showToast(msg: "Status is not 200");
//       }
//     } catch (e) {
//       print("validateFavoriteList error: " + e.toString());
//     }
//   }

//   Future<void> addItemToFavoriteList() async {
//     try {
//       var res = await http.post(Uri.parse(API.addFavourite), body: {
//         'user_id': currentOnlineUser.user.user_id.toString(),
//         'item_id': widget.itemInfo!.item_id.toString(),
//       });
//       if (res.statusCode == 200) {
//         var result = jsonDecode(res.body);
//         Fluttertoast.showToast(
//             msg: result['success'] == true
//                 ? "Favourite Item saved successfully"
//                 : "Item not saved to Favourite list");
//         validateFavoriteList();
//       } else {
//         Fluttertoast.showToast(msg: "Status is not 200");
//       }
//     } catch (e) {
//       print("addItemToFavoriteList error: " + e.toString());
//     }
//   }

//   Future<void> deleteItemFromFavoriteList() async {
//     try {
//       var res = await http.post(Uri.parse(API.deleteFavourite), body: {
//         'user_id': currentOnlineUser.user.user_id.toString(),
//         'item_id': widget.itemInfo!.item_id.toString(),
//       });
//       if (res.statusCode == 200) {
//         var result = jsonDecode(res.body);
//         Fluttertoast.showToast(
//             msg: result['success'] == true
//                 ? "Favourite Item deleted successfully"
//                 : "Item could not be deleted from Favourite list");
//         validateFavoriteList();
//       } else {
//         Fluttertoast.showToast(msg: "Status is not 200");
//       }
//     } catch (e) {
//       print("deleteItemFromFavoriteList error: " + e.toString());
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     validateFavoriteList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[200],
//       body: CustomScrollView(
//         slivers: [
//           // SliverAppBar مع صورة المنتج كخلفية وتأثير Hero
//           SliverAppBar(
//             pinned: true,
//             expandedHeight: 300,
//             backgroundColor: Colors.black,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Get.back(),
//             ),
//             actions: [
//               Obx(
//                 () => IconButton(
//                   icon: Icon(
//                     itemDetailsController.isFavorite
//                         ? Icons.favorite
//                         : Icons.favorite_border,
//                     color: Colors.pinkAccent,
//                   ),
//                   onPressed: () {
//                     if (itemDetailsController.isFavorite) {
//                       deleteItemFromFavoriteList();
//                     } else {
//                       addItemToFavoriteList();
//                     }
//                   },
//                 ),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.shopping_cart, color: Colors.white),
//                 onPressed: () => Get.to(CartListScreen()),
//               ),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               title: Text(
//                 widget.itemInfo!.name!,
//                 style: const TextStyle(color: Colors.white, fontSize: 16),
//               ),
//               background: Hero(
//                 tag: widget.itemInfo!.tags as Object,
//                 child: FadeInImage(
//                   fit: BoxFit.cover,
//                   placeholder: const AssetImage("images/place_holder.jpg"),
//                   image: NetworkImage(widget.itemInfo!.image!),
//                   imageErrorBuilder: (context, error, stackTrace) {
//                     return const Center(
//                       child: Icon(Icons.broken_image, color: Colors.white),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),

//           // تفاصيل المنتج في SliverToBoxAdapter
//           SliverToBoxAdapter(
//             child: Padding(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
//               child: Card(
//                 elevation: 4,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20)),
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // اسم المنتج والسعر
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               widget.itemInfo!.name!,
//                               style: const TextStyle(
//                                   fontSize: 24, fontWeight: FontWeight.bold),
//                             ),
//                           ),
//                           Text(
//                             "${widget.itemInfo!.price} ريال ",
//                             style: const TextStyle(
//                                 fontSize: 22,
//                                 fontWeight: FontWeight.bold,
//                                 color: Color.fromARGB(255, 0, 79, 190)),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),

//                       // تقييم المنتج
//                       Row(
//                         children: [
//                           RatingBar.builder(
//                             initialRating: widget.itemInfo!.rating!,
//                             minRating: 1,
//                             direction: Axis.horizontal,
//                             allowHalfRating: true,
//                             itemCount: 5,
//                             itemSize: 20,
//                             itemBuilder: (context, _) => const Icon(
//                               Icons.star,
//                               color: Color.fromARGB(255, 242, 166, 15),
//                             ),
//                             onRatingUpdate: (rating) {},
//                             ignoreGestures: true,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             "(${widget.itemInfo!.rating})",
//                             style: const TextStyle(color: Colors.grey),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),

//                       // العلامات (Tags)
//                       Text(
//                         widget.itemInfo!.tags!
//                             .toString()
//                             .replaceAll("[", "")
//                             .replaceAll("]", ""),
//                         style:
//                             const TextStyle(fontSize: 14, color: Colors.grey),
//                       ),
//                       const SizedBox(height: 16),

//                       // محدد الكمية والمقاس
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           // محدد الكمية
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 "الكمية",
//                                 style: TextStyle(
//                                     fontSize: 16, fontWeight: FontWeight.bold),
//                               ),
//                               const SizedBox(height: 8),
//                               Row(
//                                 children: [
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.remove_circle_outline,
//                                       color: Colors.grey,
//                                     ),
//                                     onPressed: () {
//                                       if (itemDetailsController.quantity > 1) {
//                                         itemDetailsController.setQuantity(
//                                             itemDetailsController.quantity - 1);
//                                       } else {
//                                         Fluttertoast.showToast(
//                                             msg: "Minimum quantity is 1");
//                                       }
//                                     },
//                                   ),
//                                   Obx(() => Text(
//                                         itemDetailsController.quantity
//                                             .toString(),
//                                         style: const TextStyle(
//                                             fontSize: 18,
//                                             fontWeight: FontWeight.bold),
//                                       )),
//                                   IconButton(
//                                     icon: const Icon(
//                                       Icons.add_circle_outline,
//                                       color: Colors.grey,
//                                     ),
//                                     onPressed: () {
//                                       itemDetailsController.setQuantity(
//                                           itemDetailsController.quantity + 1);
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           // محدد المقاس
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 "الحجم",
//                                 style: TextStyle(
//                                     fontSize: 16, fontWeight: FontWeight.bold),
//                               ),
//                               const SizedBox(height: 8),
//                               Wrap(
//                                 spacing: 8,
//                                 children: List.generate(
//                                     widget.itemInfo!.sizes!.length, (index) {
//                                   return Obx(() => GestureDetector(
//                                         onTap: () => itemDetailsController
//                                             .setSize(index),
//                                         child: Container(
//                                           padding: const EdgeInsets.symmetric(
//                                               horizontal: 12, vertical: 8),
//                                           decoration: BoxDecoration(
//                                             border: Border.all(
//                                                 color: itemDetailsController
//                                                             .size ==
//                                                         index
//                                                     ? Color.fromARGB(
//                                                         255, 0, 79, 190)
//                                                     : Colors.grey),
//                                             borderRadius:
//                                                 BorderRadius.circular(8),
//                                             color: itemDetailsController.size ==
//                                                     index
//                                                 ? Color.fromARGB(
//                                                         255, 0, 79, 190)
//                                                     .withOpacity(0.2)
//                                                 : Colors.transparent,
//                                           ),
//                                           child: Text(
//                                             widget.itemInfo!.sizes![index]
//                                                 .toString(),
//                                             style:
//                                                 const TextStyle(fontSize: 16),
//                                           ),
//                                         ),
//                                       ));
//                                 }),
//                               )
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),

//                       // محدد اللون
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             "اللون",
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 8),
//                           Wrap(
//                             spacing: 8,
//                             children: List.generate(
//                                 widget.itemInfo!.colors!.length, (index) {
//                               return Obx(() => GestureDetector(
//                                     onTap: () =>
//                                         itemDetailsController.setColor(index),
//                                     child: Container(
//                                       padding: const EdgeInsets.symmetric(
//                                           horizontal: 12, vertical: 8),
//                                       decoration: BoxDecoration(
//                                         border: Border.all(
//                                             color:
//                                                 itemDetailsController.color ==
//                                                         index
//                                                     ? Color.fromARGB(
//                                                         255, 0, 79, 190)
//                                                     : Colors.grey),
//                                         borderRadius: BorderRadius.circular(8),
//                                         color:
//                                             itemDetailsController.color == index
//                                                 ? Colors.yellow.withOpacity(0.3)
//                                                 : Colors.transparent,
//                                       ),
//                                       child: Text(
//                                         widget.itemInfo!.colors![index]
//                                             .toString(),
//                                         style: const TextStyle(fontSize: 16),
//                                       ),
//                                     ),
//                                   ));
//                             }),
//                           )
//                         ],
//                       ),
//                       const SizedBox(height: 16),

//                       // الوصف
//                       const Text(
//                         "الوصف",
//                         style: TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         widget.itemInfo!.description!,
//                         style: TextStyle(fontSize: 14, color: Colors.grey[700]),
//                         textAlign: TextAlign.justify,
//                       ),
//                       const SizedBox(height: 24),

//                       // زر "Add to Cart"
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           onPressed: () => addToCart(),
//                           style: ElevatedButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(vertical: 10),
//                             backgroundColor: Color.fromARGB(255, 3, 65, 151),
//                             shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12)),
//                           ),
//                           child: const Text(
//                             "إضافة الى السلة",
//                             style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
