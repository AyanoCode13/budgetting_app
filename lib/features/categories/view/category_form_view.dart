import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/category.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/category_visual.dart';
import '../../home/view_model/home_view_model.dart';
import '../view_model/category_list_view_model.dart';

/// Full-screen create flow for a main category or subcategory.
Future<BudgetCategory?> showCategoryForm(
  BuildContext context, {
  String? initialParentId,
}) {
  return Navigator.of(context, rootNavigator: true).push<BudgetCategory>(
    MaterialPageRoute(
      builder: (context) => CategoryFormView(initialParentId: initialParentId),
    ),
  );
}

class CategoryFormView extends ConsumerStatefulWidget {
  const CategoryFormView({super.key, this.initialParentId});

  final String? initialParentId;

  @override
  ConsumerState<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends ConsumerState<CategoryFormView> {
  final _name = TextEditingController();
  String _iconKey = 'label';
  String? _parentId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _parentId = widget.initialParentId;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.required)));
      return;
    }
    setState(() => _saving = true);
    final created = await ref
        .read(categoryListViewModelProvider.notifier)
        .add(name: name, parentId: _parentId, iconKey: _iconKey);
    if (!mounted) return;
    setState(() => _saving = false);
    if (created != null) {
      try {
        await ref.read(categoriesModelProvider.future);
      } catch (_) {}
      if (!mounted) return;
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories =
        ref.watch(categoriesModelProvider).valueOrNull ??
        const <BudgetCategory>[];
    final parents = categories.where((c) => c.isTopLevel).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_parentId == null ? l10n.newCategory : l10n.newSubcategory),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.name,
              hintText: _parentId == null
                  ? l10n.categoryHintTop
                  : l10n.categoryHintChild,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.parentCategory,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          RadioGroup<String?>(
            groupValue: _parentId,
            onChanged: (value) => setState(() => _parentId = value),
            child: Column(
              children: [
                RadioListTile<String?>(
                  value: null,
                  title: Text(l10n.mainCategory),
                ),
                for (final parent in parents)
                  RadioListTile<String?>(
                    value: parent.id,
                    secondary: CategoryIconBadge(
                      name: parent.name,
                      iconKey: parent.iconKey,
                      size: 32,
                    ),
                    title: Text(parent.name),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.chooseIcon, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final option in categoryIconCatalog)
                InkWell(
                  onTap: () => setState(() => _iconKey = option.key),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _iconKey == option.key
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: CategoryIconBadge(
                      name: option.key,
                      iconKey: option.key,
                      size: 44,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.add),
          ),
        ],
      ),
    );
  }
}
