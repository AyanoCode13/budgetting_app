import 'models/category.dart';

/// Main categories seeded for new accounts. Users add their own subcategories.
const defaultCategorySeeds = <CategorySeed>[
  CategorySeed('Utilities'),
  CategorySeed('Groceries'),
  CategorySeed('Subscriptions'),
  CategorySeed('Gym'),
  CategorySeed('Investments'),
  CategorySeed('Savings'),
  CategorySeed('Transport'),
  CategorySeed('Housing'),
];

/// Former default children, keyed by parent name. Used to clean existing accounts.
const legacySeededSubcategories = <String, List<String>>{
  'Utilities': ['Gas', 'Electricity', 'Water', 'Internet'],
  'Subscriptions': ['Streaming', 'Software', 'News'],
  'Transport': ['Fuel', 'Public transit'],
  'Housing': ['Rent', 'Mortgage'],
};

bool isLegacySeededSubcategory({
  required String parentName,
  required String childName,
}) {
  final children = legacySeededSubcategories[parentName];
  if (children == null) return false;
  return children.contains(childName);
}
