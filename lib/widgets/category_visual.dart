import 'package:flutter/material.dart';

/// Icon + accent color derived from a category (or income category) name.
class CategoryVisual {
  const CategoryVisual({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

class CategoryIconOption {
  const CategoryIconOption({
    required this.key,
    required this.icon,
    required this.color,
  });

  final String key;
  final IconData icon;
  final Color color;

  CategoryVisual get visual => CategoryVisual(icon: icon, color: color);
}

/// Icons users can pick when creating a category.
const categoryIconCatalog = <CategoryIconOption>[
  CategoryIconOption(key: 'bolt', icon: Icons.bolt, color: Color(0xFFF9A825)),
  CategoryIconOption(
    key: 'flame',
    icon: Icons.local_fire_department,
    color: Color(0xFFE64A19),
  ),
  CategoryIconOption(
    key: 'water',
    icon: Icons.water_drop,
    color: Color(0xFF0288D1),
  ),
  CategoryIconOption(key: 'wifi', icon: Icons.wifi, color: Color(0xFF5E35B1)),
  CategoryIconOption(
    key: 'utilities',
    icon: Icons.electrical_services_outlined,
    color: Color(0xFF0277BD),
  ),
  CategoryIconOption(
    key: 'bills',
    icon: Icons.receipt_long_outlined,
    color: Color(0xFFF57F17),
  ),
  CategoryIconOption(
    key: 'cart',
    icon: Icons.shopping_cart_outlined,
    color: Color(0xFF2E7D32),
  ),
  CategoryIconOption(
    key: 'food',
    icon: Icons.restaurant_outlined,
    color: Color(0xFFD84315),
  ),
  CategoryIconOption(
    key: 'tv',
    icon: Icons.live_tv_outlined,
    color: Color(0xFFC2185B),
  ),
  CategoryIconOption(
    key: 'apps',
    icon: Icons.apps_outlined,
    color: Color(0xFF4527A0),
  ),
  CategoryIconOption(
    key: 'subscriptions',
    icon: Icons.subscriptions_outlined,
    color: Color(0xFF6A1B9A),
  ),
  CategoryIconOption(
    key: 'gym',
    icon: Icons.fitness_center,
    color: Color(0xFFC62828),
  ),
  CategoryIconOption(
    key: 'chart',
    icon: Icons.show_chart,
    color: Color(0xFF00695C),
  ),
  CategoryIconOption(
    key: 'savings',
    icon: Icons.savings,
    color: Color(0xFF1565C0),
  ),
  CategoryIconOption(
    key: 'car',
    icon: Icons.directions_car_outlined,
    color: Color(0xFFEF6C00),
  ),
  CategoryIconOption(
    key: 'fuel',
    icon: Icons.local_gas_station,
    color: Color(0xFFEF6C00),
  ),
  CategoryIconOption(
    key: 'transit',
    icon: Icons.directions_bus_filled_outlined,
    color: Color(0xFF1565C0),
  ),
  CategoryIconOption(
    key: 'home',
    icon: Icons.home_outlined,
    color: Color(0xFF5D4037),
  ),
  CategoryIconOption(
    key: 'key',
    icon: Icons.key_outlined,
    color: Color(0xFF6D4C41),
  ),
  CategoryIconOption(
    key: 'health',
    icon: Icons.local_hospital_outlined,
    color: Color(0xFFAD1457),
  ),
  CategoryIconOption(
    key: 'games',
    icon: Icons.sports_esports_outlined,
    color: Color(0xFF7B1FA2),
  ),
  CategoryIconOption(
    key: 'school',
    icon: Icons.school_outlined,
    color: Color(0xFF283593),
  ),
  CategoryIconOption(
    key: 'shopping',
    icon: Icons.shopping_bag_outlined,
    color: Color(0xFF00897B),
  ),
  CategoryIconOption(
    key: 'travel',
    icon: Icons.flight_takeoff,
    color: Color(0xFF0277BD),
  ),
  CategoryIconOption(
    key: 'phone',
    icon: Icons.smartphone_outlined,
    color: Color(0xFF3949AB),
  ),
  CategoryIconOption(key: 'pets', icon: Icons.pets, color: Color(0xFF8D6E63)),
  CategoryIconOption(
    key: 'kids',
    icon: Icons.child_care_outlined,
    color: Color(0xFFEC407A),
  ),
  CategoryIconOption(
    key: 'label',
    icon: Icons.label_outline,
    color: Color(0xFF607D8B),
  ),
];

CategoryVisual? categoryVisualForKey(String? iconKey) {
  if (iconKey == null || iconKey.isEmpty) return null;
  for (final option in categoryIconCatalog) {
    if (option.key == iconKey) return option.visual;
  }
  return null;
}

/// Maps common budget category names to a suggestive icon and color.
/// Unknown names get a stable hash-based accent so custom categories still
/// look distinct.
CategoryVisual categoryVisualFor(
  String name, {
  String? iconKey,
  Brightness? brightness,
}) {
  final stored = categoryVisualForKey(iconKey);
  if (stored != null) return stored;

  final key = name.trim().toLowerCase();
  // Prefer the leaf name when labels look like "Parent → Child".
  final leaf = key.contains('→')
      ? key.split('→').last.trim()
      : key.contains('›')
      ? key.split('›').last.trim()
      : key;
  final mapped = _lookup(leaf) ?? _lookup(key);
  if (mapped != null) return mapped;

  final palette = _fallbackPalette;
  final color = palette[key.hashCode.abs() % palette.length];
  return CategoryVisual(icon: Icons.label_outline, color: color);
}

CategoryVisual? _lookup(String key) {
  // Exact match first, then substring — more specific rules are listed first.
  for (final entry in _rules) {
    if (entry.exactMatch(key)) return entry.visual;
  }
  for (final entry in _rules) {
    if (entry.containsMatch(key)) return entry.visual;
  }
  return null;
}

class _Rule {
  const _Rule(this.needles, this.visual);
  final List<String> needles;
  final CategoryVisual visual;

  bool exactMatch(String key) => needles.any((n) => key == n);

  bool containsMatch(String key) {
    for (final n in needles) {
      if (n.length >= 3 && key.contains(n)) return true;
    }
    return false;
  }
}

const _rules = <_Rule>[
  // --- Specific utility / subcategory icons (before parent "Utilities") ---
  _Rule([
    'electricity',
    'electric',
    'power',
  ], CategoryVisual(icon: Icons.bolt, color: Color(0xFFF9A825))),
  _Rule(
    ['gas', 'heating'],
    CategoryVisual(icon: Icons.local_fire_department, color: Color(0xFFE64A19)),
  ),
  _Rule([
    'water',
    'sewage',
  ], CategoryVisual(icon: Icons.water_drop, color: Color(0xFF0288D1))),
  _Rule([
    'internet',
    'wifi',
    'broadband',
  ], CategoryVisual(icon: Icons.wifi, color: Color(0xFF5E35B1))),
  _Rule([
    'streaming',
    'netflix',
    'spotify',
    'youtube',
  ], CategoryVisual(icon: Icons.live_tv_outlined, color: Color(0xFFC2185B))),
  _Rule([
    'software',
    'saas',
    'app store',
  ], CategoryVisual(icon: Icons.apps_outlined, color: Color(0xFF4527A0))),
  _Rule([
    'news',
    'newspaper',
    'magazine',
  ], CategoryVisual(icon: Icons.newspaper_outlined, color: Color(0xFF455A64))),
  _Rule([
    'fuel',
    'petrol',
    'diesel',
    'gasoline',
  ], CategoryVisual(icon: Icons.local_gas_station, color: Color(0xFFEF6C00))),
  _Rule(
    ['public transit', 'transit', 'bus', 'metro', 'subway', 'train'],
    CategoryVisual(
      icon: Icons.directions_bus_filled_outlined,
      color: Color(0xFF1565C0),
    ),
  ),
  _Rule([
    'rent',
  ], CategoryVisual(icon: Icons.key_outlined, color: Color(0xFF6D4C41))),
  _Rule([
    'mortgage',
  ], CategoryVisual(icon: Icons.account_balance, color: Color(0xFF5D4037))),

  // --- Parent expense categories ---
  _Rule(
    ['utilities'],
    CategoryVisual(
      icon: Icons.electrical_services_outlined,
      color: Color(0xFF0277BD),
    ),
  ),
  _Rule(
    ['bills', 'bill', 'invoice', 'invoices'],
    CategoryVisual(icon: Icons.receipt_long_outlined, color: Color(0xFFF57F17)),
  ),
  _Rule(
    ['groceries', 'grocery', 'supermarket'],
    CategoryVisual(
      icon: Icons.shopping_cart_outlined,
      color: Color(0xFF2E7D32),
    ),
  ),
  _Rule([
    'food',
    'restaurant',
    'dining',
    'coffee',
    'café',
    'cafe',
  ], CategoryVisual(icon: Icons.restaurant_outlined, color: Color(0xFFD84315))),
  _Rule(
    ['subscription', 'subscriptions'],
    CategoryVisual(
      icon: Icons.subscriptions_outlined,
      color: Color(0xFF6A1B9A),
    ),
  ),
  _Rule([
    'gym',
    'fitness',
    'workout',
    'dumbbell',
  ], CategoryVisual(icon: Icons.fitness_center, color: Color(0xFFC62828))),
  _Rule([
    'investment',
    'investments',
    'invest',
    'stocks',
    'portfolio',
  ], CategoryVisual(icon: Icons.show_chart, color: Color(0xFF00695C))),
  _Rule([
    'saving',
    'savings',
    'piggy',
  ], CategoryVisual(icon: Icons.savings, color: Color(0xFF1565C0))),
  _Rule(
    ['transport', 'car', 'uber', 'taxi', 'parking'],
    CategoryVisual(
      icon: Icons.directions_car_outlined,
      color: Color(0xFFEF6C00),
    ),
  ),
  _Rule([
    'housing',
    'home',
  ], CategoryVisual(icon: Icons.home_outlined, color: Color(0xFF5D4037))),
  _Rule(
    ['health', 'medical', 'doctor', 'pharmacy', 'dental'],
    CategoryVisual(
      icon: Icons.local_hospital_outlined,
      color: Color(0xFFAD1457),
    ),
  ),
  _Rule(
    ['entertainment', 'hobby', 'games'],
    CategoryVisual(
      icon: Icons.sports_esports_outlined,
      color: Color(0xFF7B1FA2),
    ),
  ),
  _Rule([
    'education',
    'school',
    'course',
    'tuition',
  ], CategoryVisual(icon: Icons.school_outlined, color: Color(0xFF283593))),
  _Rule(
    ['insurance'],
    CategoryVisual(
      icon: Icons.health_and_safety_outlined,
      color: Color(0xFF455A64),
    ),
  ),
  _Rule(
    ['shopping', 'clothes', 'clothing'],
    CategoryVisual(icon: Icons.shopping_bag_outlined, color: Color(0xFF00897B)),
  ),
  _Rule([
    'travel',
    'vacation',
    'holiday',
    'flight',
    'hotel',
  ], CategoryVisual(icon: Icons.flight_takeoff, color: Color(0xFF0277BD))),
  _Rule([
    'phone',
    'mobile',
    'cellular',
  ], CategoryVisual(icon: Icons.smartphone_outlined, color: Color(0xFF3949AB))),
  _Rule([
    'pet',
    'vet',
    'dog',
    'cat',
  ], CategoryVisual(icon: Icons.pets, color: Color(0xFF8D6E63))),
  _Rule([
    'child',
    'kids',
    'baby',
    'daycare',
  ], CategoryVisual(icon: Icons.child_care_outlined, color: Color(0xFFEC407A))),

  // --- Income ---
  _Rule([
    'salary',
    'wage',
    'paycheck',
    'payroll',
    'cash',
  ], CategoryVisual(icon: Icons.payments, color: Color(0xFF2E7D32))),
  _Rule([
    'dividend',
    'dividends',
  ], CategoryVisual(icon: Icons.pie_chart_outline, color: Color(0xFF00838F))),
  _Rule([
    'freelance',
    'contract',
    'consult',
    'gig',
  ], CategoryVisual(icon: Icons.laptop_mac, color: Color(0xFF4527A0))),
  _Rule(
    ['interest'],
    CategoryVisual(
      icon: Icons.account_balance_outlined,
      color: Color(0xFF558B2F),
    ),
  ),
  _Rule([
    'rental',
    'landlord',
    'lease',
  ], CategoryVisual(icon: Icons.apartment, color: Color(0xFF6D4C41))),
  _Rule(
    ['bonus', 'commission'],
    CategoryVisual(
      icon: Icons.card_giftcard_outlined,
      color: Color(0xFF43A047),
    ),
  ),
  _Rule([
    'other',
    'misc',
    'uncategorized',
  ], CategoryVisual(icon: Icons.more_horiz, color: Color(0xFF607D8B))),
];

const _fallbackPalette = <Color>[
  Color(0xFF5C6BC0),
  Color(0xFF26A69A),
  Color(0xFFEF5350),
  Color(0xFFFFA726),
  Color(0xFFAB47BC),
  Color(0xFF42A5F5),
  Color(0xFF66BB6A),
  Color(0xFF8D6E63),
];

/// Circular tinted icon used in lists and category pickers.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    required this.name,
    this.iconKey,
    this.size = 40,
    this.iconSize,
  });

  final String name;
  final String? iconKey;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final visual = categoryVisualFor(name, iconKey: iconKey);
    final bg = Color.alphaBlend(
      visual.color.withValues(alpha: 0.16),
      Theme.of(context).colorScheme.surface,
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        visual.icon,
        size: iconSize ?? size * 0.5,
        color: visual.color,
      ),
    );
  }
}
