import 'package:flutter/material.dart';
import 'images.dart';

class MealType {
  final String name;
  final String emoji;
  final String window;
  final String blurb;
  final String imageId;
  const MealType(this.name, this.emoji, this.window, this.blurb, this.imageId);
  String get image => FoodImages.url(imageId, w: 1000);
}

const mealTypes = <MealType>[
  MealType('Short breakfast', '🥐', '6 – 8 AM', 'A quick, light bite before you head out.', '1482049016688-2d3e1b311543'),
  MealType('Breakfast', '🍳', '7 – 10 AM', 'A wholesome start to fuel your morning.', '1533089860892-a7c6f0a88666'),
  MealType('Brunch', '🥞', '10 AM – 12 PM', 'Lazy, indulgent and in-between.', '1484723091739-30a097e8f929'),
  MealType('Lunch', '🍛', '12 – 3 PM', 'A balanced, satisfying midday meal.', '1512621776951-a57141f2eefd'),
  MealType('Early dinner', '🥗', '5 – 7 PM', 'Light and early — easy on digestion.', '1546069901-ba9599a7e63c'),
  MealType('Dinner', '🍲', '7 – 10 PM', 'The comforting main event of the day.', '1585937421612-70a008356fbe'),
  MealType('Midnight meal', '🌙', '10 PM – 2 AM', 'Low-effort cravings for late nights.', '1551183053-bf91a1d81141'),
];

String mealForNow([DateTime? t]) {
  final h = (t ?? DateTime.now()).hour;
  if (h >= 5 && h < 7) return 'Short breakfast';
  if (h >= 7 && h < 10) return 'Breakfast';
  if (h >= 10 && h < 12) return 'Brunch';
  if (h >= 12 && h < 16) return 'Lunch';
  if (h >= 16 && h < 19) return 'Early dinner';
  if (h >= 19 && h < 22) return 'Dinner';
  return 'Midnight meal';
}

MealType mealByName(String n) => mealTypes.firstWhere((m) => m.name == n, orElse: () => mealTypes[3]);

class CookMethod {
  final String name;
  final IconData icon;
  final String hint;
  const CookMethod(this.name, this.icon, this.hint);
}

const cookMethods = <CookMethod>[
  CookMethod('Fry with Oil', Icons.local_fire_department, 'Deep fry, crisp & golden'),
  CookMethod('Sauté / Shallow fry', Icons.soup_kitchen, 'Pan, little oil'),
  CookMethod('Air Fry', Icons.air, 'Crispy, low oil'),
  CookMethod('Boil', Icons.water_drop, 'Simple & clean'),
  CookMethod('Steam', Icons.cloud, 'Light & healthy'),
  CookMethod('Bake', Icons.bakery_dining, 'Oven / OTG'),
  CookMethod('Tandoor', Icons.fireplace, 'Smoky, charred'),
  CookMethod('Grill / BBQ', Icons.outdoor_grill, 'Grill pan or BBQ'),
  CookMethod('Pressure Cook', Icons.speed, 'Fast, one pot'),
  CookMethod('Stir-fry / Wok', Icons.ramen_dining, 'High heat, quick'),
  CookMethod('Roast', Icons.whatshot, 'Dry heat, deep flavour'),
  CookMethod('Slow Cook', Icons.hourglass_bottom, 'Low & slow'),
  CookMethod('Microwave', Icons.microwave, 'Minimal effort'),
  CookMethod('No-cook / Raw', Icons.eco, 'Salads, bowls'),
];

typedef Opt = ({String label, String emoji});

const ingredientGroups = <String, List<Opt>>{
  'Vegetables': [
    (label: 'Onion', emoji: '🧅'), (label: 'Tomato', emoji: '🍅'), (label: 'Potato', emoji: '🥔'),
    (label: 'Garlic', emoji: '🧄'), (label: 'Ginger', emoji: '🫚'), (label: 'Green chili', emoji: '🌶️'),
    (label: 'Capsicum', emoji: '🫑'), (label: 'Carrot', emoji: '🥕'), (label: 'Spinach', emoji: '🥬'),
    (label: 'Cauliflower', emoji: '🥦'), (label: 'Broccoli', emoji: '🥦'), (label: 'Green peas', emoji: '🫛'),
    (label: 'Mushroom', emoji: '🍄'), (label: 'Brinjal', emoji: '🍆'), (label: 'Corn', emoji: '🌽'),
    (label: 'Cucumber', emoji: '🥒'), (label: 'Cabbage', emoji: '🥬'), (label: 'Okra', emoji: '🫛'),
    (label: 'Coriander leaves', emoji: '🌿'), (label: 'Lemon', emoji: '🍋'),
  ],
  'Proteins': [
    (label: 'Eggs', emoji: '🥚'), (label: 'Chicken', emoji: '🍗'), (label: 'Paneer', emoji: '🧀'),
    (label: 'Tofu', emoji: '⬜'), (label: 'Fish', emoji: '🐟'), (label: 'Prawns', emoji: '🦐'),
    (label: 'Mutton', emoji: '🍖'), (label: 'Chickpeas', emoji: '🫘'), (label: 'Rajma', emoji: '🫘'),
    (label: 'Moong dal', emoji: '🟡'), (label: 'Toor dal', emoji: '🟠'), (label: 'Soya chunks', emoji: '🟤'),
  ],
  'Grains & staples': [
    (label: 'Rice', emoji: '🍚'), (label: 'Wheat flour (atta)', emoji: '🌾'), (label: 'Bread', emoji: '🍞'),
    (label: 'Pasta', emoji: '🍝'), (label: 'Noodles', emoji: '🍜'), (label: 'Oats', emoji: '🥣'),
    (label: 'Poha', emoji: '🍚'), (label: 'Semolina (rava)', emoji: '🌾'), (label: 'Besan', emoji: '🟨'),
    (label: 'Quinoa', emoji: '🌾'), (label: 'Tortilla', emoji: '🫓'),
  ],
  'Fruits & nuts': [
    (label: 'Banana', emoji: '🍌'), (label: 'Apple', emoji: '🍎'), (label: 'Mango', emoji: '🥭'),
    (label: 'Coconut', emoji: '🥥'), (label: 'Cashews', emoji: '🥜'), (label: 'Almonds', emoji: '🌰'),
    (label: 'Raisins', emoji: '🍇'), (label: 'Peanuts', emoji: '🥜'), (label: 'Avocado', emoji: '🥑'),
  ],
};

const spiceOptions = <Opt>[
  (label: 'Salt', emoji: '🧂'), (label: 'Turmeric', emoji: '🟡'), (label: 'Red chili powder', emoji: '🌶️'),
  (label: 'Cumin', emoji: '🟤'), (label: 'Coriander powder', emoji: '🌿'), (label: 'Garam masala', emoji: '✨'),
  (label: 'Black pepper', emoji: '⚫'), (label: 'Mustard seeds', emoji: '🟠'), (label: 'Curry leaves', emoji: '🍃'),
  (label: 'Asafoetida (hing)', emoji: '🟫'), (label: 'Cardamom', emoji: '🟢'), (label: 'Cinnamon', emoji: '🪵'),
  (label: 'Cloves', emoji: '🌰'), (label: 'Bay leaf', emoji: '🍂'), (label: 'Fenugreek (methi)', emoji: '🌱'),
  (label: 'Kasuri methi', emoji: '🌿'), (label: 'Ajwain', emoji: '🌾'), (label: 'Chaat masala', emoji: '⭐'),
  (label: 'Paprika', emoji: '🔴'), (label: 'Chili flakes', emoji: '🌶️'), (label: 'Oregano', emoji: '🌿'),
  (label: 'Basil', emoji: '🌱'), (label: 'Thyme', emoji: '🌿'), (label: 'Rosemary', emoji: '🌲'),
  (label: 'Star anise', emoji: '⭐'), (label: 'Nutmeg', emoji: '🟤'), (label: 'Saffron', emoji: '🧡'),
];

const dairyOptions = <Opt>[
  (label: 'Milk', emoji: '🥛'), (label: 'Butter', emoji: '🧈'), (label: 'Ghee', emoji: '🫙'),
  (label: 'Curd / Yogurt', emoji: '🥣'), (label: 'Paneer', emoji: '🧀'), (label: 'Cheese', emoji: '🧀'),
  (label: 'Mozzarella', emoji: '🧀'), (label: 'Parmesan', emoji: '🧀'), (label: 'Fresh cream', emoji: '🍶'),
  (label: 'Buttermilk', emoji: '🥛'), (label: 'Condensed milk', emoji: '🥫'), (label: 'Khoa', emoji: '⬜'),
  (label: 'Cream cheese', emoji: '🧀'), (label: 'Plant milk', emoji: '🌱'),
];

const extraOptions = <Opt>[
  (label: 'Olive oil', emoji: '🫒'), (label: 'Mustard oil', emoji: '🟡'), (label: 'Coconut oil', emoji: '🥥'),
  (label: 'Soy sauce', emoji: '🥢'), (label: 'Tomato ketchup', emoji: '🍅'), (label: 'Vinegar', emoji: '🍶'),
  (label: 'Chili sauce', emoji: '🌶️'), (label: 'Honey', emoji: '🍯'), (label: 'Tamarind', emoji: '🟤'),
  (label: 'Coconut milk', emoji: '🥥'), (label: 'Mayonnaise', emoji: '🥚'), (label: 'Peanut butter', emoji: '🥜'),
  (label: 'Jaggery', emoji: '🟫'), (label: 'Sugar', emoji: '🍬'), (label: 'Pesto', emoji: '🌿'),
  (label: 'Ginger-garlic paste', emoji: '🧄'),
];

/// Type of recipe (cuisine), grouped by region.
const cuisineGroups = <String, List<Opt>>{
  'Popular': [
    (label: 'Any', emoji: '🌍'), (label: 'Indian', emoji: '🇮🇳'), (label: 'Continental', emoji: '🍽️'),
    (label: 'Indo-Chinese', emoji: '🥡'), (label: 'Italian', emoji: '🇮🇹'), (label: 'Chinese', emoji: '🇨🇳'),
    (label: 'Mexican', emoji: '🇲🇽'), (label: 'Street food', emoji: '🛺'), (label: 'Fusion', emoji: '✨'),
  ],
  'Indian regional': [
    (label: 'North Indian', emoji: '🫓'), (label: 'South Indian', emoji: '🥥'), (label: 'Punjabi', emoji: '🧈'),
    (label: 'Mughlai', emoji: '🍢'), (label: 'Hyderabadi', emoji: '🍛'), (label: 'Bengali', emoji: '🐟'),
    (label: 'Gujarati', emoji: '🥘'), (label: 'Rajasthani', emoji: '🏜️'), (label: 'Maharashtrian', emoji: '🌶️'),
    (label: 'Kerala', emoji: '🌴'), (label: 'Chettinad', emoji: '🔥'), (label: 'Goan', emoji: '🏖️'),
    (label: 'Kashmiri', emoji: '🏔️'), (label: 'Udupi', emoji: '🍚'), (label: 'Awadhi', emoji: '👑'),
    (label: 'Sindhi', emoji: '🫕'), (label: 'Andhra', emoji: '🌶️'), (label: 'Northeast Indian', emoji: '🎋'),
  ],
  'Asian': [
    (label: 'Thai', emoji: '🇹🇭'), (label: 'Japanese', emoji: '🇯🇵'), (label: 'Korean', emoji: '🇰🇷'),
    (label: 'Vietnamese', emoji: '🇻🇳'), (label: 'Malaysian', emoji: '🇲🇾'), (label: 'Indonesian', emoji: '🇮🇩'),
    (label: 'Sri Lankan', emoji: '🇱🇰'), (label: 'Nepali / Tibetan', emoji: '🥟'), (label: 'Burmese', emoji: '🍜'),
    (label: 'Pan-Asian', emoji: '🥢'),
  ],
  'Continental & European': [
    (label: 'French', emoji: '🇫🇷'), (label: 'Spanish', emoji: '🇪🇸'), (label: 'Greek', emoji: '🇬🇷'),
    (label: 'Mediterranean', emoji: '🫒'), (label: 'British', emoji: '🇬🇧'), (label: 'German', emoji: '🇩🇪'),
    (label: 'Portuguese', emoji: '🇵🇹'), (label: 'Eastern European', emoji: '🥟'),
  ],
  'Middle East & Africa': [
    (label: 'Middle Eastern', emoji: '🧆'), (label: 'Lebanese', emoji: '🇱🇧'), (label: 'Turkish', emoji: '🇹🇷'),
    (label: 'Persian', emoji: '🍚'), (label: 'Moroccan', emoji: '🇲🇦'), (label: 'Ethiopian', emoji: '🇪🇹'),
  ],
  'Americas': [
    (label: 'American', emoji: '🇺🇸'), (label: 'BBQ / Grill house', emoji: '🍖'), (label: 'Tex-Mex', emoji: '🌮'),
    (label: 'Caribbean', emoji: '🏝️'), (label: 'Brazilian', emoji: '🇧🇷'), (label: 'Peruvian', emoji: '🇵🇪'),
  ],
  'Style': [
    (label: 'Healthy bowls', emoji: '🥗'), (label: 'Comfort / Home-style', emoji: '🏠'), (label: 'Café / Bistro', emoji: '☕'),
    (label: 'Dhaba style', emoji: '🚚'), (label: 'Restaurant style', emoji: '🍷'), (label: 'Desserts & sweets', emoji: '🍰'),
  ],
};

List<String> get cuisines => [for (final g in cuisineGroups.values) for (final o in g) o.label];

String cuisineEmoji(String label) {
  for (final g in cuisineGroups.values) {
    for (final o in g) {
      if (o.label == label) return o.emoji;
    }
  }
  return '🍽️';
}

const diets = [
  'No preference', 'Vegetarian', 'Vegan', 'Eggetarian', 'Non-vegetarian', 'Jain (no onion/garlic)',
  'Keto', 'Gluten-free', 'Diabetic-friendly',
];

const timeOptions = [10, 20, 30, 45, 60, 90];
const spiceLevels = ['Mild', 'Medium', 'Hot', 'Extra hot'];
const skillLevels = ['Beginner', 'Intermediate', 'Pro'];

const goalOptions = <Opt>[
  (label: 'High protein', emoji: '💪'), (label: 'Low carb', emoji: '🥩'), (label: 'Low calorie', emoji: '🪶'),
  (label: 'Kid-friendly', emoji: '🧒'), (label: 'Comfort food', emoji: '🛋️'), (label: 'One-pot, easy clean-up', emoji: '🍲'),
  (label: 'Meal-prep friendly', emoji: '📦'), (label: 'Party / guests', emoji: '🎉'), (label: 'Light on stomach', emoji: '🍃'),
  (label: 'Budget friendly', emoji: '💰'),
];

const allergyOptions = <Opt>[
  (label: 'Nuts', emoji: '🌰'), (label: 'Peanuts', emoji: '🥜'), (label: 'Gluten', emoji: '🌾'),
  (label: 'Lactose', emoji: '🥛'), (label: 'Soy', emoji: '🫘'), (label: 'Shellfish', emoji: '🦐'),
  (label: 'Eggs', emoji: '🥚'), (label: 'Sesame', emoji: '⚪'),
];

/// Emoji lookup for any chip label (falls back to a neutral bullet).
String emojiFor(String label) {
  final all = <Opt>[
    for (final g in ingredientGroups.values) ...g,
    ...spiceOptions, ...dairyOptions, ...extraOptions, ...goalOptions, ...allergyOptions,
  ];
  for (final o in all) {
    if (o.label.toLowerCase() == label.toLowerCase()) return o.emoji;
  }
  return '🍽️';
}
