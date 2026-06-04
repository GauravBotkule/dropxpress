  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:flutter/material.dart';
  import '../pages/login.dart';
  import '../service/database.dart';
  import '../service/widget_support.dart';

  class AdminOrder extends StatefulWidget {
    const AdminOrder({super.key});

    @override
    State<AdminOrder> createState() => _AdminOrderState();
  }

  class _AdminOrderState extends State<AdminOrder> {
    Stream<QuerySnapshot>? orderStream;

    @override
    void initState() {
      super.initState();
      getOrders();
    }

    void getOrders() async {
      orderStream = await DatabaseMethods().getAdminOrders();
      setState(() {});
    }

    Future<void> _updateTracker(String docId, String userId, int updatedTracker) async {
      await DatabaseMethods().updateTrackerBoth(docId, userId, updatedTracker);
    }


    Widget orderStatusButton({
      required int tracker,
      required int step,
      required String text,
      required String docId,
      required String userId,
    }) {
      bool completed = tracker >= step;
      bool nextStep = step == tracker + 1;

      Color buttonColor;
      IconData icon;
      String actionText = text;

      if (completed) {
        buttonColor = Colors.green;
        icon = Icons.done;
      } else if (nextStep) {
        buttonColor = Colors.black;
        icon = Icons.arrow_forward;
      } else {
        buttonColor = Colors.grey;
        icon = Icons.lock;
      }

      return GestureDetector(
        onTap: completed
            ? () async {
          try {
            int newTracker = step - 1;

            await _updateTracker(docId, userId, newTracker);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.orange,
                content: Text("Tracker reverted successfully"),
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                content: Text("Undo failed: $e"),
              ),
            );
          }
        }
            : nextStep
            ? () async {
          try {
            await _updateTracker(docId, userId, step);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.green,
                content: Text("Tracker updated successfully"),
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                content: Text("Update failed: $e"),
              ),
            );
          }
        }
            : null,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            width: MediaQuery.of(context).size.width / 1.35,
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: buttonColor.withOpacity(0.28),
                  blurRadius: 8,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(icon, color: Colors.black, size: 20),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    actionText,
                    textAlign: TextAlign.center,
                    style: AppWidget.WhiteTextfeildstyle(15.0),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }


    Widget allOrder() {
      return StreamBuilder<QuerySnapshot>(
        stream: orderStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Container();
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds = snapshot.data!.docs[index];
              final data = ds.data() as Map<String, dynamic>;
              final userId = data["UserId"] ?? "";

              if (userId.isEmpty) return Container();

              if (ds["Tracker"] == 4) return Container();

              return Container(
                margin: const EdgeInsets.only(bottom: 22),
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
                        Center(
                          child: Image.asset(
                            "images/parcel.png",
                            height: 95,
                            width: 95,
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text("Drop-Off Details:",
                            style: AppWidget.HeadlineTextfeildstyle(18.0)),
                        const SizedBox(height: 8),
                        Text("Address: ${ds["DropOffAddress"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),
                        Text("Name: ${ds["DropOffUserName"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),
                        Text("Phone: ${ds["DropOffPhone"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),

                        const SizedBox(height: 18),

                        Text("Pick Up Details:",
                            style: AppWidget.HeadlineTextfeildstyle(18.0)),
                        const SizedBox(height: 8),
                        Text("Address: ${ds["PickUpAddress"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),
                        Text("Name: ${ds["PickUpUserName"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),
                        Text("Phone: ${ds["PickUpPhone"]}",
                            style: AppWidget.normalTextfeildstyle(16.0)),

                        const SizedBox(height: 22),

                        orderStatusButton(
                          tracker: ds["Tracker"],
                          step: 0,
                          text: "Driver on the way to Pickup Point",
                          docId: ds.id,
                          userId: userId,
                        ),
                        const SizedBox(height: 14),
                        orderStatusButton(
                          tracker: ds["Tracker"],
                          step: 1,
                          text: "Driver has Arrived to pickup point",
                          docId: ds.id,
                          userId: userId,
                        ),
                        const SizedBox(height: 14),
                        orderStatusButton(
                          tracker: ds["Tracker"],
                          step: 2,
                          text: "Parcel Collected",
                          docId: ds.id,
                          userId: userId,
                        ),
                        const SizedBox(height: 14),
                        orderStatusButton(
                          tracker: ds["Tracker"],
                          step: 3,
                          text: "Driver on the way to delivery destination",
                          docId: ds.id,
                          userId: userId,
                        ),
                        const SizedBox(height: 14),
                        orderStatusButton(
                          tracker: ds["Tracker"],
                          step: 4,
                          text: "Parcel has been delivered",
                          docId: ds.id,
                          userId: userId,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: const Color(0xff6053f8),
        body: Container(
          margin: const EdgeInsets.only(top: 40.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LogIn(),
                          ),
                        );
                      },
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      "All Orders",
                      style: AppWidget.WhiteTextfeildstyle(20.0),
                    ),

                    const Spacer(),
                  ],
                ),
              ),            const SizedBox(height: 20.0),
              Expanded(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: allOrder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
