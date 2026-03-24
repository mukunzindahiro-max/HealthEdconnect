import 'package:flutter/material.dart';

class ContactUsPage extends StatefulWidget {
  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  String selectedSubject = "General Inquiry";
  bool isLoading = false;

  final List<String> subjects = [
    "General Inquiry",
    "Technical Support",
    "Feedback",
    "Partnership",
  ];

  void submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      // Simulate network delay
      await Future.delayed(Duration(seconds: 2));

      setState(() => isLoading = false);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Success"),
          content: Text("Your message has been sent successfully!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("OK"),
            ),
          ],
        ),
      );

      // Clear fields
      nameController.clear();
      emailController.clear();
      messageController.clear();
      setState(() => selectedSubject = "General Inquiry");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Contact Us"), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                "We'd love to hear from you 👋",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "Fill out the form below and our team will get back to you.",
                style: TextStyle(color: Colors.grey[700]),
              ),
              SizedBox(height: 25),

              // Name
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Full Name",
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? "Enter your name" : null,
              ),
              SizedBox(height: 15),

              // Email
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email Address",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value!.isEmpty) return "Enter your email";
                  if (!value.contains("@")) return "Enter a valid email";
                  return null;
                },
              ),
              SizedBox(height: 15),

              // Subject Dropdown
              DropdownButtonFormField<String>(
                value: selectedSubject,
                decoration: InputDecoration(
                  labelText: "Subject",
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: subjects.map((subject) {
                  return DropdownMenuItem(value: subject, child: Text(subject));
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedSubject = value!);
                },
              ),
              SizedBox(height: 15),

              // Message
              TextFormField(
                controller: messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: "Your Message",
                  prefixIcon: Icon(Icons.message),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter your message" : null,
              ),
              SizedBox(height: 25),

              // Button
              ElevatedButton(
                onPressed: isLoading ? null : submitForm,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Send Message"),
              ),

              SizedBox(height: 20),

              // Extra Contact Info
              Divider(),
              ListTile(
                leading: Icon(Icons.email),
                title: Text("support@example.com"),
              ),
              ListTile(
                leading: Icon(Icons.phone),
                title: Text("+250 700 000 000"),
              ),
              ListTile(
                leading: Icon(Icons.location_on),
                title: Text("Kigali, Rwanda"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
