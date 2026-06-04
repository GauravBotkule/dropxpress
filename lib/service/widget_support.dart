import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class AppWidget{
  static TextStyle HeadlineTextfeildstyle(double size){
    return TextStyle(
      color: Colors.black,
      fontSize: size,
      fontWeight: FontWeight.bold
    );
  }

  static TextStyle SimpleTextfeildstyle(double size){
    return TextStyle(
        color: Colors.black38,
        fontSize: size,
        fontWeight: FontWeight.w500
    );
  }

  static TextStyle WhiteTextfeildstyle(double size){
    return TextStyle(
        color: Colors.white,
        fontSize: size,
        fontWeight: FontWeight.bold
    );
  }

  static TextStyle differentshadeWhiteTextfeildstyle(double size){
    return TextStyle(
        color: Colors.white54,
        fontSize: size,
        fontWeight: FontWeight.bold
    );
  }

  static TextStyle slowSimpleTextfeildstyle(double size){
    return TextStyle(
        color: Colors.black38,
        fontSize: size,
        fontWeight: FontWeight.w500
    );
  }

  static TextStyle normalTextfeildstyle(double size){
    return TextStyle(
        color: Colors.black,
        fontSize: size,
        fontWeight: FontWeight.w500
    );
  }
}