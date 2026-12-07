import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/images.dart';
import '../models.dart';
import '../state/app_state.dart';

class GeminiException implements Exception {
  final String message;
  final bool needsKey;
  GeminiException(this.message, {this.needsKey = false});
  @override
  String toString() => message;
}

/// Talks to the Google Gemini API (generativelanguage.googleapis.com).
class GeminiService {
  static const _endpoint = 'https://generativelanguage.googleapis.com/v1beta/models';

  static Future<dynamic> _generate(String prompt, {double temperature = 0.9}) async {
    final s = AppState.I;
    if (!s.hasApiKey) {
      throw GeminiException(
        'Add your free Gemini API key in Profile → AI settings to start getting recipes.',
        needsKey: true,
      );
    }
    final uri = Uri.parse('$_endpoint/${s.model}:generateContent');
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
                'temperature': temperature,
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw GeminiException('The chef is taking too long. Check your connection and try again.');
    } catch (_) {
      throw GeminiException('Could not reach Gemini. Please check your internet connection.');
    }

    if (res.statusCode != 200) {
      String msg = 'Gemini error ${res.statusCode}';
      try {
        final e = jsonDecode(res.body);
        msg = e['error']?['message']?.toString() ?? msg;
      } catch (_) {}
      final bad = res.statusCode == 400 && msg.toLowerCase().contains('api key') ||
          res.statusCode == 401 ||
          res.statusCode == 403;
      throw GeminiException(bad ? 'Your Gemini API key was rejected: $msg' : msg, needsKey: bad);
    }

    final data = jsonDecode(res.body);
    final parts = (data['candidates'] as List?)?.firstOrNull?['content']?['parts'] as List?;
    final text = parts?.map((p) => p['thought'] == true ? '' : (p['text'] ?? '')).join() ?? '';
    if (text.trim().isEmpty) {
      throw GeminiException('Gemini returned an empty answer. Try again.');
    }
    try {
      return jsonDecode(_clean(text));
    } catch (_) {
      throw GeminiException('Could not read the recipe ideas. Please try again.');
    }
  }

  static String _clean(String t) {
    var s = t.trim();
    if (s.startsWith('```')) {
      s = s.replaceFirst(RegExp(r'^```[a-zA-Z]*'), '');
      if (s.endsWith('```')) s = s.substring(0, s.length - 3);
    }
    final first = s.indexOf(RegExp(r'[\{\[]'));
    if (first > 0) s = s.substring(first);
    return s.trim();
  }

  /// 3–5 recipe ideas that fit the criteria, avoiding names in [exclude].
  static Future<List<Recipe>> suggest(SearchCriteria c, {Set<String> exclude = const {}}) async {
    final avoid = exclude.isEmpty
        ? ''
        : '\nDo NOT suggest any of these (the user already saw them): ${exclude.join('; ')}. Offer genuinely different dishes.';
    final prompt = '''
You are NextBite, a warm, creative home-cooking assistant and expert chef.
Suggest 5 recipes the user can realistically cook at home right now.

User's situation:
${c.toPrompt()}

Rules:
- Rely mainly on the listed ingredients, spices and dairy. Assume salt, water and a basic cooking oil are always available.
- Respect diet, allergies and maximum time strictly.
- Prefer the chosen cooking method(s).
- Each idea must be a distinct dish (vary style, texture and flavour).
- "missing" lists at most 2 small optional items the user may not have (empty if none).$avoid

Respond ONLY with JSON in exactly this shape:
{"recipes":[{"name":"","description":"one appetising sentence","cuisine":"","minutes":25,"difficulty":"Easy|Medium|Hard","calories":350,"method":"main cooking method","imageCategory":"one of: ${FoodImages.categories.join(', ')}","uses":["ingredients from the user's list used"],"missing":["optional extras"]}]}''';

    final j = await _generate(prompt, temperature: 1.0);
    final list = (j is Map ? j['recipes'] : j) as List? ?? [];
    final recipes = list
        .whereType<Map>()
        .map((m) => Recipe.fromJson(Map<String, dynamic>.from(m)))
        .where((r) => !exclude.contains(r.name))
        .take(5)
        .toList();
    if (recipes.isEmpty) throw GeminiException('No recipes came back. Try adding a few more ingredients.');
    return recipes;
  }

  /// Full step-by-step recipe for the selected idea.
  static Future<Recipe> detail(Recipe r, SearchCriteria? c) async {
    final ctx = c == null ? '' : '\nThe cook\'s situation:\n${c.toPrompt()}\n';
    final prompt = '''
You are NextBite, an expert chef writing a clear, reliable home recipe.
Write the complete recipe for "${r.name}" (${r.description}).$ctx
Use precise quantities (metric + Indian household measures like tsp/tbsp/cup where helpful) for ${c?.servings ?? r.servings} servings.
Steps must be detailed and beginner-friendly: include heat level, timings and visual cues of doneness. 6–12 steps.

Respond ONLY with JSON in exactly this shape:
{"name":"","description":"two appetising sentences","servings":2,"prepMinutes":10,"cookMinutes":20,"calories":400,"ingredients":[{"item":"","quantity":""}],"steps":["..."],"tips":["3-4 pro chef tips"],"nutrition":{"Protein":"20 g","Carbs":"45 g","Fat":"12 g","Fiber":"6 g"},"pairings":["2-3 things to serve with it"],"storage":"how to store / reheat leftovers"}''';
    final j = await _generate(prompt, temperature: 0.6);
    if (j is! Map) throw GeminiException('Could not read the recipe. Please try again.');
    final d = Recipe.fromJson(Map<String, dynamic>.from(j));
    if (d.steps.isEmpty) throw GeminiException('The recipe came back incomplete. Please try again.');
    return r.withDetail(d);
  }
}
