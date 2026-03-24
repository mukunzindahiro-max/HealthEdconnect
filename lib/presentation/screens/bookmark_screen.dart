import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({Key? key}) : super(key: key);

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  static const String key = "bookmarks";

  List<Map<String, dynamic>> bookmarks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  // 🔹 Load bookmarks
  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(key) ?? [];

    setState(() {
      bookmarks = data.map((e) => jsonDecode(e)).toList();
      isLoading = false;
    });
  }

  // 🔹 Save bookmarks
  Future<void> saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = bookmarks.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(key, data);
  }

  // 🔹 Add bookmark
  Future<void> addBookmark(Map<String, dynamic> item) async {
    bookmarks.add(item);
    await saveBookmarks();
    setState(() {});
  }

  // 🔹 Remove bookmark
  Future<void> removeBookmark(String id) async {
    bookmarks.removeWhere((item) => item['id'] == id);
    await saveBookmarks();
    setState(() {});
  }

  // 🔹 Check if bookmarked
  bool isBookmarked(String id) {
    return bookmarks.any((item) => item['id'] == id);
  }

  // 🔹 Toggle bookmark
  void toggleBookmark(Map<String, dynamic> item) async {
    if (isBookmarked(item['id'])) {
      await removeBookmark(item['id']);
    } else {
      await addBookmark(item);
    }
  }

  // 🔹 Sample data (replace with Firestore later)
  final List<Map<String, dynamic>> listings = [
    {
      'id': '1',
      'title': 'Kigali Coffee Shop',
      'description': 'Best coffee in town'
    },
    {
      'id': '2',
      'title': 'Healthy Food Market',
      'description': 'Fresh organic foods'
    },
    {
      'id': '3',
      'title': 'Fitness Center',
      'description': 'Modern gym facilities'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookmarks App"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔹 LISTINGS SECTION
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "All Listings",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: listings.length,
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      final saved = isBookmarked(item['id']);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        child: ListTile(
                          title: Text(item['title']),
                          subtitle: Text(item['description']),
                          trailing: IconButton(
                            icon: Icon(
                              saved
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: saved ? Colors.blue : Colors.grey,
                            ),
                            onPressed: () => toggleBookmark(item),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Divider(),

                // 🔹 BOOKMARKS SECTION
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "My Bookmarks",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                Expanded(
                  child: bookmarks.isEmpty
                      ? const Center(child: Text("No bookmarks yet 😢"))
                      : ListView.builder(
                          itemCount: bookmarks.length,
                          itemBuilder: (context, index) {
                            final item = bookmarks[index];

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              child: ListTile(
                                leading: const Icon(Icons.bookmark,
                                    color: Colors.blue),
                                title: Text(item['title']),
                                subtitle: Text(item['description']),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () =>
                                      removeBookmark(item['id']),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}