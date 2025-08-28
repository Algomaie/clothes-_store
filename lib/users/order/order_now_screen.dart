import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_now_controller.dart';

class OrderNowScreen extends StatelessWidget {
  final List<Map<String, dynamic>>? selectedCartListItemsInfo;
  final double? totalAmount;
  final List<int>? selectedCardIDs;
  // أسماء أنظمة التوصيل
  List<String> deliverySystemNameList = ['علي', 'صقر', 'سعيد', ''];
  List<String> paymentSystemNameList = [
    'Apple Pay',
    'الكريمي',
    'Google Pay',
    'PayPal'
  ];

  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController shipmentAddressController = TextEditingController();
  TextEditingController noteToSellerController = TextEditingController();

  OderNowController oderNowController = Get.put(OderNowController());

  OrderNowScreen(
      {super.key,
      this.selectedCartListItemsInfo,
      this.totalAmount,
      this.selectedCardIDs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("اطلب الآن"),
        titleSpacing: 0,
      ),
      body: ListView(
        children: [
          // عرض العناصر المختارة من سلة التسوق
          //    displaySelectedItemsFromUserCart(),

          const SizedBox(
            height: 30,
          ),

          // نظام التوصيل
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "نظام التوصيل",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: deliverySystemNameList.map((deliverySystemName) {
                return Obx(() => RadioListTile<String>(
                      tileColor: Colors.white24,
                      dense: true,
                      activeColor: Color.fromARGB(255, 0, 79, 190),
                      title: Text(
                        deliverySystemName,
                        style:
                            const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      value: deliverySystemName,
                      groupValue: oderNowController.deliverySys,
                      onChanged: (newDeliverySystem) {
                        oderNowController.setDeliverySystem(newDeliverySystem!);
                      },
                    ));
              }).toList(),
            ),
          ),

          const SizedBox(
            height: 30,
          ),
          // نظام الدفع

          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "نظام الدفع",
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 2,
                ),
                Text(
                  "رقم الحساب/هوية الشركة",
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.white38,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: paymentSystemNameList.map((paymentSystemName) {
                return Obx(() => RadioListTile<String>(
                      tileColor: Colors.white24,
                      dense: true,
                      activeColor: Color.fromARGB(255, 0, 79, 190),
                      title: Text(
                        paymentSystemName,
                        style:
                            const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      value: paymentSystemName,
                      groupValue: oderNowController.paymentSys,
                      onChanged: (newPaymentSystem) {
                        oderNowController.setPaymentSystem(newPaymentSystem!);
                      },
                    ));
              }).toList(),
            ),
          ),

          const SizedBox(
            height: 16,
          ),
          // رقم الهاتف
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "رقم الهاتف",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              style: TextStyle(color: Colors.white54),
              controller: phoneNumberController,
              decoration: InputDecoration(
                hintStyle: TextStyle(
                  color: Colors.white24,
                ),
                hintText: 'أي رقم تواصل...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Color.fromARGB(255, 0, 79, 190),
                    width: 2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white24,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          // عنوان الشحن
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "عنوان الشحن",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              style: const TextStyle(color: Colors.white54),
              controller: shipmentAddressController,
              decoration: InputDecoration(
                hintStyle: const TextStyle(
                  color: Colors.white24,
                ),
                hintText: 'عنوان الشحن الخاص بك...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 0, 79, 190),
                    width: 2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.white24,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          // ملاحظة للبائع
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "ملاحظة للبائع: ",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              style: TextStyle(color: Colors.white54),
              controller: noteToSellerController,
              decoration: InputDecoration(
                hintStyle: TextStyle(
                  color: Colors.white24,
                ),
                hintText: 'أي ملاحظة ترغب بإضافتها...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Color.fromARGB(255, 0, 79, 190),
                    width: 2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white24,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 30,
          ),

          // زر الدفع الآن
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Material(
              color: Color.fromARGB(255, 0, 79, 190),
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(30),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        "\$" + totalAmount!.toStringAsFixed(2),
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      Spacer(),
                      const Text(
                        "ادفع الآن",
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 30,
          ),
        ],
      ),
    );
  }
}
