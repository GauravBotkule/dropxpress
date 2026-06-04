import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home.dart';
import 'order.dart';
import 'profile.dart';
import 'post.dart' hide Order;

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late List<Widget> pages;

  late Home HomePage;
  late OrderPage order;
  late Profile profilePage;
  late PostPage postPage;

  int currentTabIndex = 0;

  @override
  void initState(){
    super.initState();
    HomePage = Home();
    postPage = PostPage();
    profilePage = Profile();

    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    order = OrderPage();

    pages = [HomePage, postPage , order, profilePage];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CurvedNavigationBar(
        height: 40,
        backgroundColor: Colors.white,
        color: Colors.black,
        animationDuration: Duration(milliseconds: 500),
        onTap: (int index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        items: const [
          Icon(Icons.home,color: Colors.white,size: 28.0,),
          Icon(Icons.post_add,color: Colors.white,size: 28.0,),
          Icon(Icons.shopping_bag,color: Colors.white,size: 28.0,),
          Icon(Icons.person,color: Colors.white,size: 28.0,)
        ],
      ),
      body: pages[currentTabIndex],
    );
  }
}
