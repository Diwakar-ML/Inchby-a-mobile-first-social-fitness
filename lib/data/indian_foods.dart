/// ICMR-NIN 2024 "My Plate for the Day" inspired balanced food groups.
/// Strictly zero calorie counting, zero weight-loss promises, zero red guilt bars.
library;

enum PlatePillar {
  grains('Grains / Energy', 'Roti, rice, poha, oats'),
  protein('Protein', 'Dal, paneer, curd, eggs'),
  produce('Sabzi / Fruit', 'Veggies, salad, fruit'),
  hydration('Hydration', 'Water, chaas, nimbu paani');

  const PlatePillar(this.label, this.shortHint);
  final String label;
  final String shortHint;
}

class QuickMealChip {
  const QuickMealChip({
    required this.label,
    required this.inputText,
    required this.emoji,
  });

  final String label;
  final String inputText;
  final String emoji;
}

/// Keyword dictionaries supporting natural English & Hinglish meal descriptions.
const Map<PlatePillar, List<String>> kPlateKeywordMap = {
  PlatePillar.grains: [
    'roti',
    'chapati',
    'chapathi',
    'phulka',
    'chawal',
    'rice',
    'poha',
    'upma',
    'idli',
    'dosa',
    'oats',
    'paratha',
    'millet',
    'ragi',
    'jowar',
    'bajra',
    'bread',
    'toast',
    'khichdi',
    'dalia',
    'bhakri',
    'pulao',
    'biryani',
  ],
  PlatePillar.protein: [
    'dal',
    'daal',
    'rajma',
    'chole',
    'chana',
    'paneer',
    'curd',
    'dahi',
    'chaas',
    'lassi',
    'egg',
    'eggs',
    'anda',
    'ande',
    'omelette',
    'chicken',
    'fish',
    'soya',
    'soy',
    'sprouts',
    'chilla',
    'besan',
    'tofu',
    'peanut',
    'peanuts',
    'moong',
    'sambar',
    'milk',
    'doodh',
  ],
  PlatePillar.produce: [
    'sabzi',
    'sabji',
    'bhindi',
    'palak',
    'spinach',
    'aloo-gobi',
    'gobi',
    'salad',
    'kheera',
    'cucumber',
    'fruit',
    'fruits',
    'apple',
    'banana',
    'kela',
    'papaya',
    'mango',
    'orange',
    'sambar',
    'veggies',
    'vegetables',
    'lauki',
    'tinda',
    'matar',
    'beans',
    'carrot',
    'gajar',
    'tomato',
    'tamatar',
    'methi',
    'baingan',
    'broccoli',
  ],
  PlatePillar.hydration: [
    'water',
    'paani',
    'pani',
    'nimbu paani',
    'nimbu pani',
    'lemon water',
    'coconut water',
    'nariyal paani',
    'chaas',
    'buttermilk',
    'lassi',
    'electrolyte',
    'hydration',
    'glass of water',
  ],
};

/// 8 one-tap everyday Indian home-meal chips.
const List<QuickMealChip> kQuickMealChips = [
  QuickMealChip(
    label: 'Dal + Roti',
    inputText: '2 roti, 1 katori dal',
    emoji: '🫓',
  ),
  QuickMealChip(
    label: 'Poha / Upma',
    inputText: 'poha with peanuts and lemon water',
    emoji: '🥣',
  ),
  QuickMealChip(
    label: '2 Eggs + Toast',
    inputText: '2 eggs with toast',
    emoji: '🍳',
  ),
  QuickMealChip(
    label: 'Rajma Chawal',
    inputText: 'rajma chawal with salad',
    emoji: '🍛',
  ),
  QuickMealChip(
    label: 'Paneer Bhurji + Roti',
    inputText: 'paneer bhurji, 2 roti and bhindi sabzi',
    emoji: '🧀',
  ),
  QuickMealChip(
    label: 'Curd + Fruit',
    inputText: 'dahi and banana fruit',
    emoji: '🍌',
  ),
  QuickMealChip(
    label: 'Idli Sambar',
    inputText: '2 idli with sambar',
    emoji: '🍚',
  ),
  QuickMealChip(
    label: 'Glass of Water',
    inputText: 'glass of water',
    emoji: '💧',
  ),
];
