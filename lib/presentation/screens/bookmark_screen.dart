import 'package:flutter/material.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({Key? key}) : super(key: key);

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  // 🔹 Sample listings (replace later with your real data)
  final List<Map<String, String>> listings = [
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

  // 🔹 Bookmarked items (stored in memory only)
  List<Map<String, String>> bookmarks = [];

  // 🔹 Check if item is bookmarked
  bool isBookmarked(String id) {
    return bookmarks.any((item) => item['id'] == id);
  }

  // 🔹 Toggle bookmark
  void toggleBookmark(Map<String, String> item) {
    setState(() {
      if (isBookmarked(item['id']!)) {
        bookmarks.removeWhere((b) => b['id'] == item['id']);
      } else {
        bookmarks.add(item);
      }
    });
  }

  // 🔹 Remove bookmark
  void removeBookmark(String id) {
    setState(() {
      bookmarks.removeWhere((item) => item['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookmarks"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 ALL LISTINGS
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "All Listings",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: listings.length,
              itemBuilder: (context, index) {
                final item = listings[index];
                final saved = isBookmarked(item['id']!);

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(item['title']!),
                    subtitle: Text(item['description']!),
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

          // 🔹 BOOKMARKED ITEMS
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "My Bookmarks",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                          title: Text(item['title']!),
                          subtitle: Text(item['description']!),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                removeBookmark(item['id']!),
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