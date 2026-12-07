import 'data/images.dart';

String _s(dynamic v, [String d = '']) => v == null ? d : v.toString().trim();

int _i(dynamic v, [int d = 0]) {
  if (v is num) return v.round();
  if (v is String) {
    final m = RegExp(r'\d+').firstMatch(v);
    if (m != null) return int.parse(m.group(0)!);
  }
  return d;
}

List<String> _ls(dynamic v) {
  if (v is List) {
    return v.map((e) => e is Map ? e.values.join(' ') : _s(e)).where((e) => e.isNotEmpty).toList();
  }
  if (v is String && v.trim().isNotEmpty) return [v.trim()];
  return [];
}

class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String provider;
  final DateTime createdAt;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.provider,
    required this.createdAt,
  });

  String get firstName => name.trim().isEmpty ? 'Chef' : name.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'NB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'provider': provider,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: _s(j['name']),
        email: _s(j['email']),
        phone: _s(j['phone']),
        provider: _s(j['provider'], 'Email'),
        createdAt: DateTime.tryParse(_s(j['createdAt'])) ?? DateTime.now(),
      );
}

class SearchCriteria {
  String mealType;
  List<String> ingredients;
  List<String> methods;
  List<String> spices;
  List<String> dairy;
  List<String> extras;
  List<String> goals;
  List<String> allergies;
  String cuisine;
  String diet;
  String spiceLevel;
  String skill;
  String notes;
  int servings;
  int maxMinutes;

  SearchCriteria({
    required this.mealType,
    required this.ingredients,
    required this.methods,
    required this.spices,
    required this.dairy,
    required this.extras,
    required this.goals,
    required this.allergies,
    required this.cuisine,
    required this.diet,
    required this.spiceLevel,
    required this.skill,
    required this.notes,
    required this.servings,
    required this.maxMinutes,
  });

  factory SearchCriteria.initial(String meal, List<String> pantry) => SearchCriteria(
        mealType: meal,
        ingredients: [...pantry],
        methods: [],
        spices: [],
        dairy: [],
        extras: [],
        goals: [],
        allergies: [],
        cuisine: 'Any',
        diet: 'No preference',
        spiceLevel: 'Medium',
        skill: 'Beginner',
        notes: '',
        servings: 2,
        maxMinutes: 30,
      );

  SearchCriteria copy() => SearchCriteria(
        mealType: mealType,
        ingredients: [...ingredients],
        methods: [...methods],
        spices: [...spices],
        dairy: [...dairy],
        extras: [...extras],
        goals: [...goals],
        allergies: [...allergies],
        cuisine: cuisine,
        diet: diet,
        spiceLevel: spiceLevel,
        skill: skill,
        notes: notes,
        servings: servings,
        maxMinutes: maxMinutes,
      );

  String toPrompt() {
    String list(List<String> l, [String none = 'none specified']) => l.isEmpty ? none : l.join(', ');
    return '''
- Meal type: $mealType
- Ingredients available at home: ${list(ingredients)}
- Preferred cooking method(s): ${list(methods, 'any method')}
- Spices available: ${list(spices, 'basic salt & pepper only')}
- Dairy available: ${list(dairy, 'none')}
- Sauces, oils & extras: ${list(extras, 'basic cooking oil')}
- Cuisine preference: $cuisine
- Diet: $diet
- Spice level: $spiceLevel
- Cooking skill: $skill
- Servings: $servings
- Maximum total time: $maxMinutes minutes
- Goals: ${list(goals, 'none')}
- Allergies / avoid: ${list(allergies, 'none')}
- Extra notes from the cook: ${notes.trim().isEmpty ? 'none' : notes.trim()}''';
  }
}

class IngredientLine {
  final String item;
  final String quantity;
  const IngredientLine(this.item, this.quantity);

  Map<String, dynamic> toJson() => {'item': item, 'quantity': quantity};

  factory IngredientLine.fromJson(dynamic j) {
    if (j is Map) return IngredientLine(_s(j['item'] ?? j['name']), _s(j['quantity'] ?? j['amount']));
    return IngredientLine(_s(j), '');
  }
}

class Recipe {
  final String name;
  final String description;
  final String cuisine;
  final String difficulty;
  final String imageCategory;
  final String method;
  final int minutes;
  final int calories;
  final List<String> uses;
  final List<String> missing;
  // Detail fields (filled after the recipe is selected)
  final int servings;
  final int prepMinutes;
  final int cookMinutes;
  final List<IngredientLine> ingredients;
  final List<String> steps;
  final List<String> tips;
  final List<String> pairings;
  final Map<String, String> nutrition;
  final String storage;

  const Recipe({
    required this.name,
    this.description = '',
    this.cuisine = '',
    this.difficulty = 'Easy',
    this.imageCategory = 'plate',
    this.method = '',
    this.minutes = 30,
    this.calories = 0,
    this.uses = const [],
    this.missing = const [],
    this.servings = 2,
    this.prepMinutes = 0,
    this.cookMinutes = 0,
    this.ingredients = const [],
    this.steps = const [],
    this.tips = const [],
    this.pairings = const [],
    this.nutrition = const {},
    this.storage = '',
  });

  bool get hasDetail => steps.isNotEmpty;
  String get imageUrl => FoodImages.forRecipe(this);

  factory Recipe.fromJson(Map<String, dynamic> j) {
    final nut = <String, String>{};
    if (j['nutrition'] is Map) {
      (j['nutrition'] as Map).forEach((k, v) => nut[_s(k)] = _s(v));
    }
    return Recipe(
      name: _s(j['name'], 'Chef\'s special'),
      description: _s(j['description']),
      cuisine: _s(j['cuisine']),
      difficulty: _s(j['difficulty'], 'Easy'),
      imageCategory: _s(j['imageCategory'], 'plate').toLowerCase(),
      method: _s(j['method']),
      minutes: _i(j['minutes'] ?? j['totalMinutes'], 30),
      calories: _i(j['calories']),
      uses: _ls(j['uses']),
      missing: _ls(j['missing']),
      servings: _i(j['servings'], 2),
      prepMinutes: _i(j['prepMinutes']),
      cookMinutes: _i(j['cookMinutes']),
      ingredients: j['ingredients'] is List
          ? (j['ingredients'] as List).map(IngredientLine.fromJson).where((e) => e.item.isNotEmpty).toList()
          : const [],
      steps: _ls(j['steps']),
      tips: _ls(j['tips']),
      pairings: _ls(j['pairings']),
      nutrition: nut,
      storage: _s(j['storage']),
    );
  }

  /// Keeps the summary fields from the suggestion and adds the detailed fields.
  Recipe withDetail(Recipe d) => Recipe(
        name: name,
        description: d.description.isNotEmpty ? d.description : description,
        cuisine: cuisine.isNotEmpty ? cuisine : d.cuisine,
        difficulty: difficulty,
        imageCategory: imageCategory,
        method: method.isNotEmpty ? method : d.method,
        minutes: d.prepMinutes + d.cookMinutes > 0 ? d.prepMinutes + d.cookMinutes : minutes,
        calories: d.calories > 0 ? d.calories : calories,
        uses: uses,
        missing: missing,
        servings: d.servings,
        prepMinutes: d.prepMinutes,
        cookMinutes: d.cookMinutes,
        ingredients: d.ingredients,
        steps: d.steps,
        tips: d.tips,
        pairings: d.pairings,
        nutrition: d.nutrition,
        storage: d.storage,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'cuisine': cuisine,
        'difficulty': difficulty,
        'imageCategory': imageCategory,
        'method': method,
        'minutes': minutes,
        'calories': calories,
        'uses': uses,
        'missing': missing,
        'servings': servings,
        'prepMinutes': prepMinutes,
        'cookMinutes': cookMinutes,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
        'tips': tips,
        'pairings': pairings,
        'nutrition': nutrition,
        'storage': storage,
      };

  String toShareText() {
    final b = StringBuffer()
      ..writeln(name)
      ..writeln(description)
      ..writeln()
      ..writeln('Serves $servings · $minutes min · $difficulty')
      ..writeln()
      ..writeln('INGREDIENTS');
    for (final i in ingredients) {
      b.writeln('• ${i.quantity.isEmpty ? '' : '${i.quantity} '}${i.item}');
    }
    b
      ..writeln()
      ..writeln('STEPS');
    for (var k = 0; k < steps.length; k++) {
      b.writeln('${k + 1}. ${steps[k]}');
    }
    if (tips.isNotEmpty) {
      b
        ..writeln()
        ..writeln('TIPS');
      for (final t in tips) {
        b.writeln('• $t');
      }
    }
    b
      ..writeln()
      ..writeln('— Shared from NextBite');
    return b.toString();
  }
}

class SavedRecipe {
  final String id;
  Recipe recipe;
  final String mealType;
  final DateTime savedAt;
  bool favorite;

  /// Local file path of the AI-generated dish photo (null until generated).
  String? imagePath;

  SavedRecipe({
    required this.id,
    required this.recipe,
    required this.mealType,
    required this.savedAt,
    this.favorite = false,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipe': recipe.toJson(),
        'mealType': mealType,
        'savedAt': savedAt.toIso8601String(),
        'favorite': favorite,
        'imagePath': imagePath,
      };

  factory SavedRecipe.fromJson(Map<String, dynamic> j) => SavedRecipe(
        id: _s(j['id']),
        recipe: Recipe.fromJson(Map<String, dynamic>.from(j['recipe'] as Map)),
        mealType: _s(j['mealType']),
        savedAt: DateTime.tryParse(_s(j['savedAt'])) ?? DateTime.now(),
        favorite: j['favorite'] == true,
        imagePath: j['imagePath'] as String?,
      );
}
