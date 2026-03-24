import 'package:flutter/material.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({Key? key}) : super(key: key);

  @override
  _BookmarkPageState createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  // Sample bookmarked data
  List<Map<String, String>> bookmarks = [
    {
      'title': 'Kigali Coffee Shop',
      'description': 'A nice place to relax and enjoy coffee'
    },
    {
      'title': 'Healthy Foods Market',
      'description': 'Fresh and organic foods available'
    },
    {
      'title': 'Fitness Center',
      'description': 'Best gym in town'
    },
  ];

  void removeBookmark(int index) {
    setState(() {
      bookmarks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookmarks"),
        centerTitle: true,
      ),
      body: bookmarks.isEmpty
          ? const Center(
              child: Text(
                "No bookmarks yet",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final item = bookmarks[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.bookmark, color: Colors.blue),
                    title: Text(item['title']!),
                    subtitle: Text(item['description']!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removeBookmark(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}