import 'dart:io';

import 'package:flutter/material.dart';


class ImageView extends StatelessWidget {
  final String imagePath;

  const ImageView({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visualizza Immagine'),
      ),
      body: Center(
        //if multimedia belongs to asset
        child: imagePath.startsWith('assets/Images/securityEvents/') ?
        Image.asset(
          imagePath,
          fit: BoxFit.contain,  
        )
        //otherwise belongs to file
        :Image.file(
          File(imagePath),
          fit: BoxFit.contain, 
        ),
      ),
    );
  }
}