import 'package:pecunia/util/app_snackbars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/base_field.dart';

/// Модальный лист создания или редактирования пользовательской категории / подкатегории.
class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({
    super.key,
    required this.type,
    this.parentId,
    this.parentName,
    this.existing,
  });

  final TransactionType type;
  final int? parentId;
  final String? parentName;
  final FinanceCategory? existing;

  static Future<FinanceCategory?> show(
    BuildContext context, {
    required TransactionType type,
    int? parentId,
    String? parentName,
    FinanceCategory? existing,
  }) => appBottomSheet<FinanceCategory>(
    context,
    CategoryFormSheet(
      type: type,
      parentId: parentId,
      parentName: parentName,
      existing: existing,
    ),
  );

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  late final TextEditingController _nameController;
  late String _selectedIconKey;
  String? _nameError;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  Color get _accentColor => widget.type == TransactionType.income
      ? AppColors.income
      : AppColors.expense;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIconKey =
        widget.existing?.iconKey ?? CategoryIconHelper.defaultIconKey;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context);
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _nameError = l10n.categoriesNameEmptyError);
      return;
    }

    setState(() {
      _isSaving = true;
      _nameError = null;
    });

    final notifier = ref.read(categoryNotifierProvider.notifier);
    FinanceCategory? result;
    if (_isEditing) {
      final ok = await notifier.updateCategory(
        id: widget.existing!.id,
        name: trimmed,
        iconKey: _selectedIconKey,
      );
      if (ok) {
        result = widget.existing!.copyWith(
          name: trimmed,
          iconKey: _selectedIconKey,
        );
      }
    } else {
      result = await notifier.createCategory(
        name: trimmed,
        type: widget.type,
        iconKey: _selectedIconKey,
        parentId: widget.parentId,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (result != null) {
      Navigator.of(context).pop(result);
    }
  }

  Future<void> _toggleArchive() async {
    if (_isSaving) return;
    final existing = widget.existing;
    if (existing == null) return;

    setState(() => _isSaving = true);
    final notifier = ref.read(categoryNotifierProvider.notifier);
    final children = ref
        .read(categoryNotifierProvider)
        .customSubcategoriesOf(existing.id);
    final ok = await notifier.setArchived(
      existing.id,
      archived: !existing.isArchived,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      final l = AppLocalizations.of(context);
      showAppUndoSnackBar(
        context,
        message:
            '${existing.isArchived ? l.undoRestored : l.undoArchived} · ${existing.name}',
        onUndo: () async {
          await notifier.restoreArchiveStatus(existing, children);
        },
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;

    final title = _isEditing
        ? (widget.parentId != null
              ? l10n.categoriesEditSubcategory
              : l10n.categoriesEdit)
        : widget.parentId != null
        ? l10n.categoriesAddSubcategory
        : l10n.categoriesAdd;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (widget.parentName != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.parentName!,
              style: AppTextStyle.bodySm(
                color: AppColors.neutralSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
          AppSpaces.v16,
          BaseField(
            controller: _nameController,
            labelText: l10n.categoriesNameHint,
            errorText: _nameError,
            autofocus: !_isEditing,
            maxLength: 50,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            onFieldSubmitted: (_) => _save(),
          ),
          AppSpaces.v16,
          Text(
            l10n.categoriesIconLabel,
            style: AppTextStyle.labelMd(
              color: AppColors.neutralSecondary(context),
            ),
          ),
          AppSpaces.v8,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in CategoryIconHelper.iconCatalog.entries)
                _IconTile(
                  iconKey: entry.key,
                  icon: entry.value,
                  isSelected: _selectedIconKey == entry.key,
                  accentColor: _accentColor,
                  brightness: brightness,
                  onTap: () => setState(() => _selectedIconKey = entry.key),
                ),
            ],
          ),
          AppSpaces.v20,
          Row(
            children: [
              if (_isEditing) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _toggleArchive,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      textStyle: AppTextStyle.button(),
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                      backgroundColor: AppBorderStyle.fillColor(brightness),
                      side: BorderSide(
                        color: AppBorderStyle.borderColor(brightness),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorderStyle.borderRadius,
                      ),
                    ),
                    icon: Icon(
                      widget.existing!.isArchived
                          ? Icons.unarchive_rounded
                          : Icons.archive_outlined,
                      size: 18,
                    ),
                    label: Text(
                      widget.existing!.isArchived
                          ? l10n.categoriesRestore
                          : l10n.categoriesArchive,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                AppSpaces.h12,
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: Text(l10n.settingTranSave),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.iconKey,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.brightness,
    required this.onTap,
  });

  final String iconKey;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? accentColor.withValues(alpha: 0.16)
        : AppBorderStyle.fillColor(brightness);
    final border = isSelected
        ? accentColor
        : AppBorderStyle.borderColor(brightness);
    final fg = isSelected
        ? accentColor
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8);

    return Semantics(
      button: true,
      selected: isSelected,
      label: iconKey,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: border, width: isSelected ? 1.5 : 1),
            ),
            child: Icon(icon, size: 22, color: fg),
          ),
        ),
      ),
    );
  }
}
