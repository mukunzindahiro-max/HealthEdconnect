import 'package:flutter/material.dart';

void main() {
  runApp(FAQApp());
}

class FAQApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: FAQPage());
  }
}

class FAQPage extends StatelessWidget {
  final List<Map<String, String>> faqs = [
    {
      "question": "What is this app about?",
      "answer": "This app helps users explore and learn easily.",
    },
    {
      "question": "How do I create an account?",
      "answer": "Click on the sign-up button and fill in your details.",
    },
    {
      "question": "Is the app free to use?",
      "answer": "Yes, the app is completely free.",
    },
    {
      "question": "How can I contact support?",
      "answer": "Go to the Help section and tap on Contact Us.",
    },
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Help & FAQ")),
      body: ListView.builder(
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          return ExpansionTile(
            title: Text(
              faqs[index]["question"]!,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(faqs[index]["answer"]!),
              ),
            ],
          );
        },
      ),
    );
  }
}
