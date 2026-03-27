import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AiService {
  static Future<String> generateContent({
    required String title,
    required String category,
    required String type,
  }) async {
    final apiKey = dotenv.env['OPENAI_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      throw Exception('OPENAI_API_KEY not found in .env');
    }

    final prompt = type == 'video'
        ? 'Write a concise video script description for a health education video titled "$title" in the "$category" category. Keep it informative, 150-250 words.'
        : type == 'infographic'
            ? 'Write concise bullet-point text for a health infographic titled "$title" in the "$category" category. Use short, clear points. 100-200 words.'
            : 'Write a well-structured health article titled "$title" in the "$category" category. Make it educational, evidence-based, and easy to understand. 200-400 words.';

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a medical content writer for a health education app called HealthEdConnect. Write clear, accurate, patient-friendly content.',
          },
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 600,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      throw Exception('Failed to generate content: ${response.statusCode}');
    }
  }
}
