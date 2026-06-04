import 'package:flutter/material.dart';
import 'package:dropxpress/pages/order.dart';
import 'package:dropxpress/pages/post.dart';
import 'package:dropxpress/service/widget_support.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController trackController = TextEditingController();

  Map<String, dynamic>? searchedOrder;
  bool isSearching = false;
  String? searchError;

  Future<void> searchOrderByTrack() async {
    FocusScope.of(context).unfocus();

    final trackNo = trackController.text.trim();

    if (trackNo.isEmpty) {
      setState(() {
        searchedOrder = null;
        searchError = "Please enter a tracking number";
      });
      return;
    }

    setState(() {
      isSearching = true;
      searchedOrder = null;
      searchError = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        setState(() {
          isSearching = false;
          searchError = "User not logged in";
        });
        return;
      }

      final querySnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("Order")
          .where("Track", isEqualTo: trackNo)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        setState(() {
          isSearching = false;
          searchedOrder = null;
          searchError = "No order found for this tracking number";
        });
        return;
      }

      setState(() {
        isSearching = false;
        searchedOrder = querySnapshot.docs.first.data();
        searchError = null;
      });
    } catch (e) {
      setState(() {
        isSearching = false;
        searchedOrder = null;
        searchError = "Something went wrong. Please try again.";
      });
    }
  }

  void clearSearch() {
    setState(() {
      trackController.clear();
      searchedOrder = null;
      searchError = null;
      isSearching = false;
    });
  }

  String getOrderStatus(int tracker) {
    switch (tracker) {
      case -1:
        return "Order placed, waiting for update";
      case 0:
        return "Driver on the way to Pickup Point";
      case 1:
        return "Driver arrived at pickup point";
      case 2:
        return "Parcel collected";
      case 3:
        return "On the way to delivery destination";
      case 4:
        return "Parcel delivered";
      default:
        return "Unknown status";
    }
  }

  @override
  void dispose() {
    trackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(top: 40.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Color(0xff6853f8),
                            size: 28.0,
                          ),
                          Text(
                            "Current Location",
                            style: AppWidget.SimpleTextfeildstyle(16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        "Kushalpur, Raipur, Chhattisgarh",
                        style: AppWidget.HeadlineTextfeildstyle(16.0),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20.0),

              Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 20.0),
                padding: const EdgeInsets.only(top: 20, bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xff6853f8),
                  borderRadius: BorderRadius.circular(30.0),
                ),
                child: Column(
                  children: [
                    Text(
                      "Track your shipment",
                      style: AppWidget.WhiteTextfeildstyle(20.0),
                    ),
                    const SizedBox(height: 5.0),
                    Text(
                      "Please enter your tracking number",
                      style: AppWidget.differentshadeWhiteTextfeildstyle(16.0),
                    ),

                    const SizedBox(height: 30.0),

                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      margin: const EdgeInsets.symmetric(horizontal: 20.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: TextField(
                        controller: trackController,
                        onChanged: (value) {
                          setState(() {
                            if (value.trim().isEmpty) {
                              searchedOrder = null;
                              searchError = null;
                            }
                          });
                        },
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter track number",
                          hintStyle: AppWidget.HeadlineTextfeildstyle(17.0),
                          prefixIcon: const Icon(
                            Icons.track_changes,
                            color: Colors.red,
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (trackController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                  onPressed: clearSearch,
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_forward,
                                  color: Colors.black,
                                ),
                                onPressed: searchOrderByTrack,
                              ),
                            ],
                          ),
                        ),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16.0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Image.asset(
                      "images/home.png",
                      height: 170,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              if (isSearching)
                const CircularProgressIndicator(
                  color: Color(0xff6853f8),
                ),

              if (searchError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Text(
                    searchError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              if (searchedOrder != null)
                buildSearchedOrderCard(searchedOrder!),

              const SizedBox(height: 30.0),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PostPage()),
                  );
                },
                child: buildHomeCard(
                  "Order a delivery",
                  "We'll pick it up and deliver it quickly",
                  "images/fast-delivery.png",
                ),
              ),

              const SizedBox(height: 20.0),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderPage(showPast: false),
                    ),
                  );
                },
                child: buildHomeCard(
                  "Track a delivery",
                  "Track your delivery in real time",
                  "images/parcel.png",
                ),
              ),

              const SizedBox(height: 20.0),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderPage(showPast: true),
                    ),
                  );
                },
                child: buildHomeCard(
                  "Check delivery history",
                  "View past deliveries and details",
                  "images/delivery-bike.png",
                ),
              ),

              const SizedBox(height: 30.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHomeCard(String title, String description, String image) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Material(
        elevation: 3.0,
        borderRadius: BorderRadius.circular(30.0),
        child: Container(
          padding: const EdgeInsets.all(10.0),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30.0),
            border: Border.all(color: Colors.black38, width: 2.0),
          ),
          child: Row(
            children: [
              Image.asset(
                image,
                height: 80,
                width: 80,
                fit: BoxFit.cover,
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppWidget.HeadlineTextfeildstyle(18.0),
                    ),
                    const SizedBox(height: 5.0),
                    Text(
                      description,
                      textAlign: TextAlign.start,
                      style: AppWidget.slowSimpleTextfeildstyle(14.0),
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

  Widget buildSearchedOrderCard(Map<String, dynamic> order) {
    final int tracker = order["Tracker"] ?? -1;
    final List<bool> completedSteps = _getCompletedStepsByTracker(tracker);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
              Text(
                "Order ID: ${order["OrderId"] ?? "N/A"}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                "Track No: ${order["Track"] ?? "N/A"}",
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),

              const Divider(height: 30),

              Row(
                children: [
                  const Icon(Icons.location_on, color: Color(0xff6853f8)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "From: ${order["PickUpAddress"] ?? "N/A"}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.flag, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "To: ${order["DropOffAddress"] ?? "N/A"}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const Divider(height: 30),

              buildSearchTimeline(completedSteps),
            ],
          ),
        ),
      ),
    );
  }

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

  Widget buildSearchTimeline(List<bool> completedSteps) {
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
                    height: 45,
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
                    fontSize: 14,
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