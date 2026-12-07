import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models.dart';
import '../state/app_state.dart';
import 'gemini_service.dart';

/// Generates a photorealistic picture of the selected dish with a Gemini image model
/// (default: gemini-2.5-flash-image) and stores it on the device.
class RecipeImageService {
  static const _endpoint = 'https://generativelanguage.googleapis.com/v1beta/models';

  static Future<Uint8List> generate(Recipe r) async {
    final s = AppState.I;
    if (!s.hasApiKey) throw GeminiException('No Gemini API key set.', needsKey: true);

    final ingredients = (r.ingredients.isNotEmpty
            ? r.ingredients.map((i) => i.item)
            : r.uses)
        .take(8)
        .join(', ');
    final prompt = '''
Professional food photography of "${r.name}"${r.cuisine.isNotEmpty ? ', ${r.cuisine} cuisine' : ''}.
${r.description}
Key ingredients visible: $ingredients.
Plated beautifully as a home-cooked dish on a rustic ceramic plate, natural window light, shallow depth of field,
45-degree angle, appetising, vibrant colours, garnished, on a wooden table. No text, no watermark, no people.''';

    final uri = Uri.parse('$_endpoint/${s.imageModel}:generateContent');
    http.Response res;
    try {
      res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json', 'x-goog-api-key': s.apiKey},
            body: jsonEncode({
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'responseModalities': ['TEXT', 'IMAGE'],
              },
            }),
          )
          .timeout(const Duration(seconds: 120));
    } on TimeoutException {
      throw GeminiException('Image generation timed out.');
    } catch (_) {
      throw GeminiException('Could not reach Gemini for the image.');
    }

    if (res.statusCode != 200) {
      String msg = 'Image error ${res.statusCode}';
      try {
        msg = jsonDecode(res.body)['error']?['message']?.toString() ?? msg;
      } catch (_) {}
      throw GeminiException(msg);
    }

    final data = jsonDecode(res.body);
    final parts = (data['candidates'] as List?)?.firstOrNull?['content']?['parts'] as List? ?? [];
    for (final p in parts) {
      final inline = p['inlineData'] ?? p['inline_data'];
      if (inline is Map && inline['data'] is String) {
        return base64Decode(inline['data'] as String);
      }
    }
    throw GeminiException('The image model did not return a picture.');
  }

  /// Saves bytes under the app's documents folder and returns the file path.
  static Future<String> save(String id, Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/recipe_images');
    if (!await folder.exists()) await folder.create(recursive: true);
    final f = File('${folder.path}/$id.png');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  }

  static Future<void> delete(String? path) async {
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
