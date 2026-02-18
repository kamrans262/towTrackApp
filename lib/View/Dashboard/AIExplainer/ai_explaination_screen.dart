import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:image_picker/image_picker.dart';

class AiExplanationScreen extends StatefulWidget {
  final String prompt;
  final XFile? image;

  const AiExplanationScreen({
    super.key,
    required this.prompt,
    this.image,
  });

  @override
  State<AiExplanationScreen> createState() =>
      _AiExplanationScreenState();
}

class _AiExplanationScreenState extends State<AiExplanationScreen> {
  String fullResponse = """
This traffic sign indicates a pedestrian crossing ahead. 
Drivers must slow down and be prepared to stop for pedestrians.

The triangular shape with a red border is a warning sign.
The black symbol inside represents people crossing.

Always reduce speed and stay alert when approaching this sign.
""";

  String displayedText = "";
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTypingEffect();
  }

  void _startTypingEffect() {
    Future.delayed(Duration(milliseconds: 30), () {
      if (_currentIndex < fullResponse.length) {
        setState(() {
          displayedText += fullResponse[_currentIndex];
          _currentIndex++;
        });
        _startTypingEffect();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("AI Explanation"),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 Image Section
            if (widget.image != null)
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: FileImage(File(widget.image!.path)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            SizedBox(height: 20),

            /// 🔹 Prompt Section
            Text(
              "Your Prompt:",
              style: context.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              widget.prompt,
              style: context.textTheme.bodyMedium,
            ),

            SizedBox(height: 24),

            /// 🔹 AI Response Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                  )
                ],
              ),
              child: Text(
                displayedText,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
