import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseMethods {

  // Add user details with UID as document ID
  Future addUserDetail(Map<String, dynamic> userInfoMap) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set(userInfoMap);
    }
  }

  // Add user order under UID -> Order -> orderId
  Future addUserOrder(Map<String, dynamic> orderInfoMap, String orderId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("Order")
          .doc(orderId)
          .set(orderInfoMap);
    }
  }

  // Admin order collection
  Future addAdminOrder(Map<String, dynamic> orderInfoMap, String orderId) async {
    return await FirebaseFirestore.instance
        .collection("Order")
        .doc(orderId)
        .set(orderInfoMap);
  }

  Future<Stream<QuerySnapshot>> getAdminOrders() async {
    return FirebaseFirestore.instance.collection("Order").snapshots();
  }

  Future updateAdminTracker(String orderId, int updatedTracker) async {
    try {
      print("Updating Firestore Order ID: $orderId");
      print("New Tracker Value: $updatedTracker");

      await FirebaseFirestore.instance
          .collection("Order")
          .doc(orderId)
          .update({
        "Tracker": updatedTracker,
      });

      print("Firestore update success");
    } catch (e, s) {
      print("Firestore update failed");
      print(e);
      print(s);

      rethrow;
    }
  }

  Stream<QuerySnapshot> getUserOrders() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("Order")
          .orderBy("CreatedAt", descending: true)
          .snapshots();
    } else {
      throw Exception("No user logged in");
    }
  }

  Future updateTrackerBoth(String orderId, String userId, int updatedTracker) async {
    await FirebaseFirestore.instance
        .collection("Order")
        .doc(orderId)
        .update({"Tracker": updatedTracker});

    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("Order")
        .doc(orderId)
        .update({"Tracker": updatedTracker});
  }
}
