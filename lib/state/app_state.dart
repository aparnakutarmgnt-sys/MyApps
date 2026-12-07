import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// Single app-wide state object, persisted locally with SharedPreferences.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState I = AppState._();

  static const defaultModel = 'gemini-2.5-flash';
  static const _buildTimeKey = String.fromEnvironment('GEMINI_API_KEY');

  late SharedPreferences _p;

  UserProfile? user;
  List<UserProfile> accounts = [];
  List<SavedRecipe> history = [];
  List<String> pantry = [];
  String _apiKey = '';
  String model = defaultModel;
  String imageModel = defaultImageModel;
  bool aiImages = true;
  int searchResetToken = 0;

  static const defaultImageModel = 'gemini-2.5-flash-image';

  String get apiKey => _apiKey.isNotEmpty ? _apiKey : _buildTimeKey;
  bool get hasApiKey => apiKey.isNotEmpty;
  bool get usingBuildKey => _apiKey.isEmpty && _buildTimeKey.isNotEmpty;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    try {
      final u = _p.getString('user');
      if (u != null) user = UserProfile.fromJson(jsonDecode(u));
      accounts = (_p.getStringList('accounts') ?? [])
          .map((e) => UserProfile.fromJson(jsonDecode(e)))
          .toList();
      history = (_p.getStringList('history') ?? [])
          .map((e) => SavedRecipe.fromJson(jsonDecode(e)))
          .toList();
    } catch (_) {
      history = [];
    }
    pantry = _p.getStringList('pantry') ?? [];
    _apiKey = _p.getString('apiKey') ?? '';
    model = _p.getString('model') ?? defaultModel;
    imageModel = _p.getString('imageModel') ?? defaultImageModel;
    aiImages = _p.getBool('aiImages') ?? true;
  }

  Future<void> setImageModel(String m) async {
    imageModel = m.trim().isEmpty ? defaultImageModel : m.trim();
    await _p.setString('imageModel', imageModel);
    notifyListeners();
  }

  Future<void> setAiImages(bool v) async {
    aiImages = v;
    await _p.setBool('aiImages', v);
    notifyListeners();
  }

  SavedRecipe? savedById(String id) {
    for (final s in history) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<void> setSavedImage(String id, String path) async {
    savedById(id)?.imagePath = path;
    await _persistHistory();
  }

  // ---------- Auth ----------
  UserProfile? findAccount(String email) {
    final e = email.trim().toLowerCase();
    for (final a in accounts) {
      if (a.email.toLowerCase() == e) return a;
    }
    return null;
  }

  Future<void> signUp(UserProfile p) async {
    accounts.removeWhere((a) => a.email.toLowerCase() == p.email.toLowerCase());
    accounts.add(p);
    await _p.setStringList('accounts', accounts.map((a) => jsonEncode(a.toJson())).toList());
    await _setUser(p);
  }

  /// Returns null on success, or an error message.
  Future<String?> logIn(String email, String phone) async {
    final a = findAccount(email);
    if (a == null) return 'No account found for this email. Please sign up first.';
    String digits(String s) => s.replaceAll(RegExp(r'\D'), '');
    final p = digits(phone);
    final ap = digits(a.phone);
    if (p.length < 6 || !(ap.endsWith(p) || p.endsWith(ap))) {
      return 'Phone number does not match this account.';
    }
    await _setUser(a);
    return null;
  }

  Future<void> _setUser(UserProfile p) async {
    user = p;
    await _p.setString('user', jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> logOut() async {
    user = null;
    await _p.remove('user');
    notifyListeners();
  }

  // ---------- Settings ----------
  Future<void> setApiKey(String k) async {
    _apiKey = k.trim();
    await _p.setString('apiKey', _apiKey);
    notifyListeners();
  }

  Future<void> setModel(String m) async {
    model = m.trim().isEmpty ? defaultModel : m.trim();
    await _p.setString('model', model);
    notifyListeners();
  }

  Future<void> savePantry(List<String> items) async {
    pantry = [...items];
    await _p.setStringList('pantry', pantry);
  }

  void restartSearch() {
    searchResetToken++;
    notifyListeners();
  }

  // ---------- History ----------
  Future<SavedRecipe> saveRecipe(Recipe r, String mealType) async {
    final s = SavedRecipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      recipe: r,
      mealType: mealType,
      savedAt: DateTime.now(),
    );
    history.insert(0, s);
    await _persistHistory();
    return s;
  }

  Future<void> updateSaved(String id, Recipe r) async {
    for (final s in history) {
      if (s.id == id) s.recipe = r;
    }
    await _persistHistory();
  }

  Future<void> toggleFavorite(String id) async {
    for (final s in history) {
      if (s.id == id) s.favorite = !s.favorite;
    }
    await _persistHistory();
  }

  Future<void> deleteSaved(String id) async {
    history.removeWhere((s) => s.id == id);
    await _persistHistory();
  }

  Future<void> insertSaved(int index, SavedRecipe s) async {
    history.insert(index.clamp(0, history.length), s);
    await _persistHistory();
  }

  Future<void> clearHistory() async {
    for (final s in history) {
      final p = s.imagePath;
      if (p != null) {
        try {
          final f = File(p);
          if (f.existsSync()) f.deleteSync();
        } catch (_) {}
      }
    }
    history.clear();
    await _persistHistory();
  }

  Future<void> _persistHistory() async {
    await _p.setStringList('history', history.map((s) => jsonEncode(s.toJson())).toList());
    notifyListeners();
  }
}
