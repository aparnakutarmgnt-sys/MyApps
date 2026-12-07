import '../models.dart';

/// Curated food photography from Unsplash (free to use under the Unsplash License).
class FoodImages {
  static const _base = 'https://images.unsplash.com/photo-';

  static String url(String id, {int w = 900}) => '$_base$id?w=$w&q=70&auto=format&fit=crop';

  static const Map<String, List<String>> _byCategory = {
    'curry': ['1585937421612-70a008356fbe', '1596797038530-2c107229654b', '1588166524941-3bf61a9c41db'],
    'pasta': ['1563379926898-05f4575a45d8', '1551183053-bf91a1d81141', '1473093295043-cdd812d0e601'],
    'noodles': ['1551183053-bf91a1d81141', '1563379926898-05f4575a45d8'],
    'salad': ['1543339308-43e59d6b73a6', '1546069901-ba9599a7e63c', '1512621776951-a57141f2eefd'],
    'eggs': ['1533089860892-a7c6f0a88666'],
    'pancakes': ['1484723091739-30a097e8f929', '1567620905732-2d1ec7ab7445'],
    'toast': ['1482049016688-2d3e1b311543', '1533089860892-a7c6f0a88666'],
    'soup': ['1547592180-85f173990554', '1559847844-5315695dadae'],
    'rice': ['1559847844-5315695dadae', '1588166524941-3bf61a9c41db'],
    'grill': ['1555939594-58d7cb561ad1'],
    'fish': ['1574484284002-952d92456975'],
    'pizza': ['1565299624946-b28f40a0ae38'],
    'burger': ['1499028344343-cd173ffc68a9'],
    'bowl': ['1490645935967-10de6ba17061', '1512621776951-a57141f2eefd'],
    'bread': ['1606491956689-2ea866880c84'],
    'meat': ['1529042410759-befb1204b468', '1555939594-58d7cb561ad1'],
    'dessert': ['1484723091739-30a097e8f929', '1567620905732-2d1ec7ab7445'],
    'plate': ['1504674900247-0877df9cc836', '1540189549336-e6e99c3679fe', '1476224203421-9ac39bcb3327'],
  };

  static const List<String> categories = [
    'curry', 'pasta', 'noodles', 'salad', 'eggs', 'pancakes', 'toast', 'soup', 'rice',
    'grill', 'fish', 'pizza', 'burger', 'bowl', 'bread', 'meat', 'dessert', 'plate',
  ];

  static const _keywords = <String, List<String>>{
    'curry': ['curry', 'masala', 'dal', 'korma', 'sabzi', 'paneer', 'makhani', 'chole', 'rajma', 'kadai', 'gravy', 'vindaloo'],
    'noodles': ['noodle', 'ramen', 'chow', 'hakka', 'udon', 'lo mein', 'pad thai'],
    'pasta': ['pasta', 'spaghetti', 'penne', 'macaroni', 'fettuccine', 'lasagna', 'alfredo'],
    'salad': ['salad', 'slaw', 'chaat', 'kachumber'],
    'eggs': ['egg', 'omelette', 'omelet', 'bhurji', 'frittata', 'shakshuka', 'scramble'],
    'pancakes': ['pancake', 'french toast', 'crepe', 'waffle', 'cheela', 'chilla'],
    'toast': ['toast', 'sandwich', 'wrap', 'roll', 'quesadilla', 'taco'],
    'soup': ['soup', 'stew', 'rasam', 'broth', 'shorba'],
    'rice': ['rice', 'biryani', 'pulao', 'khichdi', 'risotto', 'poha', 'upma'],
    'grill': ['tikka', 'kebab', 'kabab', 'grill', 'tandoori', 'skewer', 'bbq', 'barbecue'],
    'fish': ['fish', 'salmon', 'prawn', 'shrimp', 'tuna', 'seafood'],
    'pizza': ['pizza', 'flatbread'],
    'burger': ['burger', 'slider', 'patty', 'tikki', 'cutlet'],
    'bowl': ['bowl', 'oats', 'porridge', 'smoothie', 'muesli', 'granola', 'yogurt'],
    'bread': ['paratha', 'roti', 'bread', 'pav', 'naan', 'kulcha', 'puri', 'bhaji', 'pakora', 'samosa'],
    'meat': ['chicken', 'mutton', 'lamb', 'meatball', 'keema', 'steak', 'pork', 'beef'],
    'dessert': ['halwa', 'kheer', 'cake', 'pudding', 'dessert', 'sweet', 'ladoo', 'brownie', 'cookie'],
  };

  static String forRecipe(Recipe r) {
    final name = r.name.toLowerCase();
    String cat = '';
    for (final e in _keywords.entries) {
      if (e.value.any(name.contains)) {
        cat = e.key;
        break;
      }
    }
    if (cat.isEmpty) cat = _byCategory.containsKey(r.imageCategory) ? r.imageCategory : 'plate';
    final list = _byCategory[cat]!;
    final idx = name.codeUnits.fold<int>(0, (a, b) => a + b) % list.length;
    return url(list[idx]);
  }

  // Hero imagery
  static String get welcome => url('1504674900247-0877df9cc836', w: 1200);
  static String get discoverHero => url('1540189549336-e6e99c3679fe', w: 1000);
  static String get ingredientsHero => url('1512621776951-a57141f2eefd', w: 1000);
  static String get emptyHistory => url('1476224203421-9ac39bcb3327', w: 800);
  static String get profileHero => url('1414235077428-338989a2e8c0', w: 1000);
}
