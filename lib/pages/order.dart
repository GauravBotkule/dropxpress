import 'package:flutter/material.dart';
import '../service/widget_support.dart';
import 'bottomnav.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/database.dart';

class OrderPage extends StatefulWidget {
  final bool showPast;
  final String? trackNumber;

  const OrderPage({
    super.key,
    this.showPast = false,
    this.trackNumber,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  bool current = true, past = false;
  Stream<QuerySnapshot>? userOrdersStream;

  final userId = FirebaseAuth.instance.currentUser!.uid;

  Stream<QuerySnapshot> getUserOrders() {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("Order")
        .snapshots();
  }

  @override
  void initState() {
    super.initState();

    current = !widget.showPast;
    past = widget.showPast;

    userOrdersStream = DatabaseMethods().getUserOrders();
  }

  // ================= Status Text by Step =================
  String _getStatusText(int index) {
    switch (index) {
      case 0:
        return "Driver on the way to Pickup Point";
      case 1:
        return "Driver has Arrived to pickup point";
      case 2:
        return "Parcel Collected";
      case 3:
        return "Driver on the way to delivery destination";
      case 4:
        return "Parcel has been delivered";
      default:
        return "";
    }
  }

  // ================= Switch to Mark Completed Steps =================
  List<bool> _getCompletedStepsByTracker(int tracker) {
    switch (tracker) {
      case -1:
        return [false, false, false, false, false];

      case 0:
        return [true, false, false, false, false];

      case 1:
        return [true, true, false, false, false];

      case 2:
        return [true, true, true, false, false];

      case 3:
        return [true, true, true, true, false];

      case 4:
        return [true, true, true, true, true];

      default:
        return [false, false, false, false, false];
    }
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
              padding: const EdgeInsets.symmetric(horizontal: 15),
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
                        "Order Page",
                        style: AppWidget.WhiteTextfeildstyle(20.0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 20.0),

            // ================= Current / Past Order Toggle =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                current
                    ? Material(
                  elevation: 5,
                  borderRadius: BorderRadius.circular(20.0),
                  child: buildOrderCard(
                      "images/currentorder.png", "Current\nOrders", true),
                )
                    : GestureDetector(
                  onTap: () {
                    setState(() {
                      current = true;
                      past = false;
                    });
                  },
                  child: buildOrderCard(
                      "images/currentorder.png", "Current\nOrders", false),
                ),
                past
                    ? Material(
                  elevation: 5,
                  borderRadius: BorderRadius.circular(20.0),
                  child: buildOrderCard(
                      "images/delivery-man.png", "Past\nOrders", true),
                )
                    : GestureDetector(
                  onTap: () {
                    setState(() {
                      current = false;
                      past = true;
                    });
                  },
                  child: buildOrderCard(
                      "images/delivery-man.png", "Past\nOrders", false),
                ),
              ],
            ),

            const SizedBox(height: 20.0),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: userOrdersStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No orders found",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    );
                  }

                  final orders = snapshot.data!.docs;

                  final filteredOrders = widget.trackNumber == null
                      ? orders
                      : orders.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data["Track"].toString().toLowerCase() ==
                        widget.trackNumber!.toLowerCase();
                  }).toList();

                  if (filteredOrders.isEmpty) {
                    return const Center(
                      child: Text(
                        "No order found for this tracking number",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        if (current)
                          Column(
                            children: orders.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;

                              if ((data["Tracker"] ?? -1) == 4) {
                                return const SizedBox();
                              }

                              return buildCurrentOrderCard(data);
                            }).toList(),
                          ),

                        if (past)
                          Column(
                            children: filteredOrders.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;

                              if ((data["Tracker"] ?? -1) != 4) {
                                return const SizedBox();
                              }

                              return buildPastOrderSimple(data);
                            }).toList(),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= Toggle Card Builder =================
  Widget buildOrderCard(String imgPath, String title, bool selected) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black45, width: 2.0),
        borderRadius: BorderRadius.circular(20.0),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          Image.asset(
            imgPath,
            height: selected ? 130 : 110,
            width: selected ? 130 : 110,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 10.0),
          Text(
            title,
            textAlign: TextAlign.center,
            style: selected
                ? AppWidget.HeadlineTextfeildstyle(20.0)
                : AppWidget.normalTextfeildstyle(16.0),
          ),
        ],
      ),
    );
  }

  // ================= Current Order Card =================
  Widget buildCurrentOrderCard(Map<String, dynamic> order) {
    int tracker = order["Tracker"] ?? -1;
    List<bool> completedSteps = _getCompletedStepsByTracker(tracker);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Material(
        elevation: 10,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xfffff8ff),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Order ID: ${order["OrderId"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text("Track No: ${order["Track"] ?? "N/A"}",
                  style: const TextStyle(fontSize: 14, color: Colors.black54)),

              const Divider(height: 30),

              Row(
                children: [
                  const Icon(Icons.location_on, color: Color(0xff6853f8)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text("From: ${order["PickUpAddress"] ?? "N/A"}",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.flag, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text("To: ${order["DropOffAddress"] ?? "N/A"}",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),

              const Divider(height: 30),

              buildTimeline(completedSteps),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Past Order Simple Card =================
  Widget buildPastOrderSimple(Map<String, dynamic> order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Material(
        elevation: 8,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xfffff8ff),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            children: [
              Image.asset("images/delivery-man.png", width: 45, height: 45),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Order ID: ${order["OrderId"] ?? "N/A"}",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text("Track: ${order["Track"] ?? "N/A"}",
                        style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 18, color: Color(0xff6853f8)),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            "${order["PickUpAddress"] ?? "N/A"} → ${order["DropOffAddress"] ?? "N/A"}",
                            style: const TextStyle(fontSize: 13),
                            maxLines: 2,
                            softWrap: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Timeline Builder =================
  Widget buildTimeline(List<bool> completedSteps) {
    int totalSteps = 5;

    return Column(
      children: List.generate(totalSteps, (index) {
        bool isCompleted = completedSteps[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Icon(
                  isCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isCompleted ? Colors.green : Colors.grey,
                  size: 25,
                ),
                if (index != totalSteps - 1)
                  Container(
                    width: 2,
                    height: 50,
                    color: Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  _getStatusText(index),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                    isCompleted ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
