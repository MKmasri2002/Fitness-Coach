import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AiService {
  static final String? _apiKey = dotenv.env['GEMINI_API_KEY'];

  // أسرع موديل مستقر
  static const String _model = "gemini-2.0-flash";

  // أسرع system prompt (مختصر لكنه قوي)
  static const String systemInstruction = """
أنت مدرب لياقة وتغذية.
قدّم الردود بشكل نقاط قصيرة جداً.
تجنب أي شرح طويل.
ساعد المستخدم في تحقيق أهدافه الصحية واللياقية.
  حاول كون مستشار ودود وداعم.
  """;

  static Future<String> ask(String message) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('GEMINI_API_KEY غير موجود في .env');
    }

    final url =
        "https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent";

    final body = {
      "system_instruction": {
        "parts": [
          {"text": systemInstruction},
        ],
      },
      "contents": [
        {
          "parts": [
            {"text": message},
          ],
        },
      ],
      "generationConfig": {
        "maxOutputTokens": 120,
        "thinkingConfig": {"thinkingBudget": 0},
      },
    };

    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json", "x-goog-api-key": _apiKey!},
      body: jsonEncode(body),
    );

    // 🔥 اطبع نتيجة الـ API كاملة
    print("===== RAW RESPONSE =====");
    print("Status: ${response.statusCode}");
    print("Body: ${response.body}");

    if (response.statusCode != 200) {
      return "حدثت مشكلة: ${response.statusCode}";
    }

    final data = jsonDecode(response.body);

    return data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"] ??
        "تعذّر الحصول على رد، حاول مرة أخرى.";
  }
}
