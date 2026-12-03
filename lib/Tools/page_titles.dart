import 'package:flutter/material.dart';

class CustomHeadingTitle extends StatelessWidget{

  const CustomHeadingTitle({super.key, required this.titleText}); 
  final String titleText; 

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0),
        child: Text(
          titleText,
          style: const TextStyle(
            color: Colors.black,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 26,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

