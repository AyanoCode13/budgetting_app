import 'package:flutter/material.dart';

import 'category_visual.dart';

class CategoryDropdownOption {
  const CategoryDropdownOption({
    required this.id,
    required this.label,
    this.iconKey,
  });

  final String id;
  final String label;
  final String? iconKey;
}

/// Category picker that uses a bottom sheet instead of [DropdownButtonFormField].
/// Dropdown overlays inside [AlertDialog] were freezing the expense/income forms.
class CategoryDropdownField extends FormField<String> {
  CategoryDropdownField({
    super.key,
    required String labelText,
    required List<CategoryDropdownOption> options,
    required String? value,
    required ValueChanged<String> onChanged,
    Future<void> Function()? onAddCategory,
    String? addCategoryLabel,
    super.validator,
  }) : super(
         initialValue: value != null && options.any((o) => o.id == value)
             ? value
             : null,
         builder: (state) {
           CategoryDropdownOption? selected;
           for (final option in options) {
             if (option.id == state.value) {
               selected = option;
               break;
             }
           }
           final theme = Theme.of(state.context);
           final canOpen = options.isNotEmpty || onAddCategory != null;

           Future<void> openPicker() async {
             if (!canOpen) return;
             final picked = await showModalBottomSheet<String>(
               context: state.context,
               showDragHandle: true,
               isScrollControlled: true,
               builder: (context) {
                 final maxHeight = MediaQuery.sizeOf(context).height * 0.6;
                 final extra = onAddCategory != null ? 1 : 0;
                 return SafeArea(
                   child: SizedBox(
                     height: maxHeight,
                     child: ListView.builder(
                       itemCount: options.length + extra,
                       itemBuilder: (context, index) {
                         if (onAddCategory != null && index == options.length) {
                           return ListTile(
                             leading: const Icon(Icons.add),
                             title: Text(addCategoryLabel ?? 'Add category'),
                             onTap: () =>
                                 Navigator.of(context).pop('__add_category__'),
                           );
                         }
                         final option = options[index];
                         final isSelected = option.id == state.value;
                         return ListTile(
                           leading: CategoryIconBadge(
                             name: option.label,
                             iconKey: option.iconKey,
                             size: 36,
                           ),
                           title: Text(option.label),
                           selected: isSelected,
                           trailing: isSelected
                               ? Icon(
                                   Icons.check,
                                   color: theme.colorScheme.primary,
                                 )
                               : null,
                           onTap: () => Navigator.of(context).pop(option.id),
                         );
                       },
                     ),
                   ),
                 );
               },
             );
             if (picked == null) return;
             if (picked == '__add_category__') {
               await onAddCategory?.call();
               return;
             }
             state.didChange(picked);
             onChanged(picked);
           }

           // InkWell must wrap the whole [InputDecorator]. Putting it only on
           // the inner child misses taps on the label, padding, and arrow.
           return InkWell(
             onTap: canOpen ? openPicker : null,
             borderRadius: BorderRadius.circular(12),
             child: InputDecorator(
               decoration: InputDecoration(
                 labelText: labelText,
                 errorText: state.errorText,
                 suffixIcon: IconButton(
                   icon: const Icon(Icons.arrow_drop_down),
                   tooltip: labelText,
                   onPressed: canOpen ? openPicker : null,
                 ),
               ),
               isEmpty: selected == null,
               child: selected == null
                   ? const SizedBox(height: 24, width: double.infinity)
                   : Row(
                       children: [
                         CategoryIconBadge(
                           name: selected.label,
                           iconKey: selected.iconKey,
                           size: 24,
                         ),
                         const SizedBox(width: 8),
                         Expanded(
                           child: Text(
                             selected.label,
                             overflow: TextOverflow.ellipsis,
                             maxLines: 1,
                           ),
                         ),
                       ],
                     ),
             ),
           );
         },
       );
}
