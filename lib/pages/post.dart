import 'package:flutter/material.dart';
import 'package:dropxpress/service/database.dart';
import 'package:dropxpress/service/shared_pref.dart';
import 'package:dropxpress/service/widget_support.dart';
import 'package:random_string/random_string.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../service/constant.dart';
import 'bottomnav.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  int paymentAmount = 0;

  TextEditingController pickupaddress = TextEditingController();
  TextEditingController pickupusername = TextEditingController();
  TextEditingController pickupphone = TextEditingController();
  TextEditingController dropoffaddress = TextEditingController();
  TextEditingController dropoffusername = TextEditingController();
  TextEditingController dropoffphone = TextEditingController();
  String? email;

  getthesharedpref() async {
    email = await SharedpreferenceHelper().getUserEmail();
    setState(() {});
  }

  ontheload() async {
    await getthesharedpref();
    setState(() {});
  }

  late Razorpay _razorpay;
  int total = 0;

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(
          message,
          style: AppWidget.WhiteTextfeildstyle(18.0),
        ),
      ),
    );
  }

  void openCheckout() {
    paymentAmount = 50000;

    var options = {
      'key': RazorPayKey,
      'amount': paymentAmount,
      'currency': 'INR',
      'name': 'dropxpress',
      'description': 'Payment for your order',
      'timeout': 120,
      'prefill': {
        'contact': pickupphone.text.trim(),
        'email': email ?? 'test@example.com',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Open Error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    double amountInRupees = paymentAmount / 100;
    String tracknumber = randomAlphaNumeric(10);
    String orderId = randomAlphaNumeric(10);

    Map<String, dynamic> userOrderMap = {
      "PickUpAddress": pickupaddress.text,
      "PickUpUserName": pickupusername.text,
      "PickUpPhone": pickupphone.text,
      "DropOffAddress": dropoffaddress.text,
      "DropOffUserName": dropoffusername.text,
      "DropOffPhone": dropoffphone.text,
      "OrderId": orderId,
      "Track": tracknumber,
      "Tracker" : -1,
      "UserId": FirebaseAuth.instance.currentUser!.uid,
      "CreatedAt": FieldValue.serverTimestamp(),
    };

    await DatabaseMethods().addUserOrder(userOrderMap, orderId);
    await DatabaseMethods().addAdminOrder(userOrderMap, orderId);

    // Clear all TextFields
    pickupaddress.clear();
    pickupusername.clear();
    pickupphone.clear();
    dropoffaddress.clear();
    dropoffusername.clear();
    dropoffphone.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "Payment Successful! Amount: ₹$amountInRupees\nPayment ID: ${response.paymentId}"
        ),
        backgroundColor: Colors.green,
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Payment Successful"),
        content: Text(
            "Your payment of ₹$amountInRupees was successful.\nPayment ID: ${response.paymentId}"
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("Payment Error Code: ${response.code}");
    print("Payment Error Message: ${response.message}");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(
          "Payment Failed: ${response.message ?? 'Payment cancelled or failed'}",
        ),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  @override
  void initState() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    ontheload();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff6853f8),
      body: Container(
        margin: const EdgeInsets.only(top: 40.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const BottomNav()),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        "Add Package",
                        style: AppWidget.WhiteTextfeildstyle(20.0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 10.0),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: 20.0),
                width: MediaQuery.of(context).size.width,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 40.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.asset(
                          "images/delivery-truck.png",
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 40.0),

                      // ================= PICK-UP DETAILS =================
                      Container(
                        margin: const EdgeInsets.only(right: 20.0),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black45, width: 2.0),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Pick-up details",
                                style: AppWidget.normalTextfeildstyle(19.0)),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: pickupaddress,
                                    decoration: const InputDecoration(
                                      hintText: "Enter Pick-up Address",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.person,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: pickupusername,
                                    decoration: const InputDecoration(
                                      hintText: "Enter User Name",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.phone,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: pickupphone,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      hintText: "Enter Phone number",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20.0),

                      // ================= DROP-OFF DETAILS =================
                      Container(
                        margin: const EdgeInsets.only(right: 20.0),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black45, width: 2.0),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Drop-off details",
                                style: AppWidget.normalTextfeildstyle(19.0)),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: dropoffaddress,
                                    decoration: const InputDecoration(
                                      hintText: "Enter Drop-off Address",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.person,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: dropoffusername,
                                    decoration: const InputDecoration(
                                      hintText: "Enter Receiver Name",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              children: [
                                const Icon(Icons.phone,
                                    color: Color(0xff6853f8), size: 25.0),
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: TextField(
                                    controller: dropoffphone,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      hintText: "Enter Receiver Phone number",
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide:
                                        BorderSide(color: Colors.black26),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30.0),

                      // ================= TOTAL PRICE & PLACE ORDER =================
                      Container(
                        padding: const EdgeInsets.only(
                            left: 30.0, top: 10.0, bottom: 6.0),
                        margin: const EdgeInsets.only(right: 20.0),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          border:
                          Border.all(color: Colors.black45, width: 2.0),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Text("Total Price",
                                    style:
                                    AppWidget.normalTextfeildstyle(18.0)),
                                Text("₹500",
                                    style:
                                    AppWidget.HeadlineTextfeildstyle(25.0)),
                              ],
                            ),
                            const SizedBox(width: 20.0),
                            GestureDetector(
                              onTap: () {
                                final pickupAddress = pickupaddress.text.trim();
                                final pickupName = pickupusername.text.trim();
                                final pickupPhone = pickupphone.text.trim();
                                final dropAddress = dropoffaddress.text.trim();
                                final dropName = dropoffusername.text.trim();
                                final dropPhone = dropoffphone.text.trim();

                                if (pickupAddress.isEmpty ||
                                    pickupName.isEmpty ||
                                    pickupPhone.isEmpty ||
                                    dropAddress.isEmpty ||
                                    dropName.isEmpty ||
                                    dropPhone.isEmpty) {
                                  showError("Please fill all details");
                                  return;
                                }

                                if (pickupPhone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(pickupPhone)) {
                                  showError("Please enter valid 10 digit pickup phone number");
                                  return;
                                }

                                if (dropPhone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(dropPhone)) {
                                  showError("Please enter valid 10 digit receiver phone number");
                                  return;
                                }

                                openCheckout();
                              },
                              child: Container(
                                height: 50,
                                width: 150,
                                decoration: BoxDecoration(
                                  color: const Color(0xff6053f8),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text("Place Order",
                                      style:
                                      AppWidget.WhiteTextfeildstyle(19.0)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
