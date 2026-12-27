import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_color_picker.dart';
import 'package:kantong_kita/core/marker/marker_name_row.dart';
import 'package:kantong_kita/core/marker/marker_picker.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_tree.dart';
import 'package:kantong_kita/features/categories/presentation/categories_screen.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Form tambah / ubah kategori — halaman penuh (Tahap 2c-4, keputusan Fillian
/// 27 Des): penanda + nama (1:5), "Sub dari", warna; Arsipkan & Hapus di bawah.
/// Hapus boleh kapan pun (transaksi lama tetap memakai kategorinya); sub dari
/// induk yang dihapus naik jadi kategori utama. [categoryId] `null` = baru,
/// dengan jenis [kind] (dari tab yang sedang dibuka).
class CategoryFormScreen extends ConsumerWidget {
  const CategoryFormScreen({
    this.categoryId,
    this.kind = CategoryKind.expense,
    this.initialParentId,
    super.key,
  });

  final String? categoryId;
  final CategoryKind kind;

  /// Kategori baru dari halaman sub-kategori: "Sub dari" sudah terisi.
  final String? initialParentId;

  static const nameKey = Key('categoryForm.name');
  static const markerKey = Key('categoryForm.marker');
  static const parentKey = Key('categoryForm.parent');
  static const saveKey = Key('categoryForm.save');
  static const archiveKey = Key('categoryForm.archive');
  static const deleteKey = Key('categoryForm.delete');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider);
    final id = categoryId;
    final title = id == null ? l10n.categoryNewTitle : l10n.categoryEditTitle;

    // Form dibangun sekali dari data pertama; muat ulang di latar tidak
    // mengganti isian yang sedang diketik.
    final all = categories.value;
    if (all == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: categories.hasError
              ? EmptyState(
                  icon: AppIcon.warning,
                  message: l10n.errorLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(categoriesProvider),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    Category? category;
    if (id != null) {
      category = all.where((c) => c.id == id).firstOrNull;
      if (category == null) {
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: EmptyState(
              icon: AppIcon.empty,
              message: l10n.categoryNotFound,
            ),
          ),
        );
      }
    }
    final categoryKind = category?.kind ?? kind;
    final ofKind = all.where((c) => c.kind == categoryKind);
    final nextSortOrder = ofKind.isEmpty
        ? 0
        : ofKind.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

    return _CategoryForm(
      key: ValueKey(id ?? 'new-${categoryKind.name}'),
      title: '$title · ${categoryKindLabel(categoryKind, l10n)}',
      kind: categoryKind,
      category: category,
      // Kategori bawaan tampil dengan nama terjemahan; nama itulah yang diisi.
      initialName: category == null ? '' : categoryDisplayName(category, l10n),
      parents: parentOptions(all, categoryKind, category: category),
      childCount: category == null ? 0 : childCount(all, category.id),
      nextSortOrder: nextSortOrder,
      initialParentId: category == null ? initialParentId : null,
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({
    required this.title,
    required this.kind,
    required this.category,
    required this.initialName,
    required this.parents,
    required this.childCount,
    required this.nextSortOrder,
    this.initialParentId,
    super.key,
  });

  final String title;
  final CategoryKind kind;
  final Category? category;
  final String initialName;
  final List<Category> parents;

  /// Sub-kategori milik kategori ini; > 0 = tidak bisa dijadikan sub.
  final int childCount;
  final int nextSortOrder;
  final String? initialParentId;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

/// Nilai dropdown "Sub dari" untuk kategori utama.
const _noParent = '';

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _parent;
  Marker? _marker;
  ColorRole? _color;

  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _name = TextEditingController(text: widget.initialName);
    final parentId = category?.parentId ?? widget.initialParentId;
    _parent = parentId != null && widget.parents.any((c) => c.id == parentId)
        ? parentId
        : _noParent;
    _marker = category?.marker;
    _color = markerColorFromToken(category?.colorToken);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Satu permintaan ke server dengan status "sedang memproses"; dialog tidak
  /// dibuka di dalamnya. `false` bila gagal (pesan sudah tampil).
  Future<bool> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      return true;
    } on RepositoryException catch (error) {
      if (mounted) {
        final l10n = context.l10n;
        setState(
          () => _error = error.failure == RepositoryFailure.network
              ? l10n.errorNetwork
              : l10n.errorSaveFailed,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _done() {
    ref.invalidate(categoriesProvider);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(MoreFeature.categories.path);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final category = widget.category;
    final typed = _name.text.trim();
    // Kategori bawaan yang namanya tidak diubah tetap bawaan (ikut bahasa app);
    // begitu diganti, nama user yang tampil (ROADMAP 2c-4).
    final keepSystem =
        category?.systemKey != null && typed == widget.initialName;
    final input = CategoryInput(
      kind: widget.kind,
      name: keepSystem ? category!.name : typed,
      parentId: _parent == _noParent ? null : _parent,
      marker: _marker,
      colorToken: markerColorToken(_color),
      systemKey: keepSystem ? category!.systemKey : null,
      sortOrder: category == null ? widget.nextSortOrder : null,
    );
    final repository = ref.read(categoryRepositoryProvider);
    final saved = await _run(() async {
      if (category == null) {
        await repository.createCategory(input);
      } else {
        await repository.updateCategory(category.id, input);
      }
    });
    if (saved) _done();
  }

  Future<void> _toggleArchive() async {
    final category = widget.category!;
    final repository = ref.read(categoryRepositoryProvider);
    final changed = await _run(
      () => repository.setArchived(category.id, archived: !category.archived),
    );
    if (changed) _done();
  }

  Future<void> _delete() async {
    final category = widget.category!;
    final confirmed = await confirmDeleteCategory(context, widget.childCount);
    if (!confirmed || !mounted) return;
    final repository = ref.read(categoryRepositoryProvider);
    final deleted = await _run(() => repository.deleteCategory(category.id));
    if (deleted) _done();
  }

  Future<void> _pickMarker() async {
    final choice = await showMarkerPicker(
      context,
      current: _marker,
      color: _color,
    );
    if (choice != null && mounted) setState(() => _marker = choice.marker);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final category = widget.category;
    final parentLocked = widget.childCount > 0;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              MarkerNameRow(
                markerKey: CategoryFormScreen.markerKey,
                marker: _marker,
                fallback: AppIcon.category,
                color: _color,
                onPickMarker: _busy ? null : _pickMarker,
                nameField: TextFormField(
                  key: CategoryFormScreen.nameKey,
                  controller: _name,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.categoryNameRequired
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: CategoryFormScreen.parentKey,
                initialValue: _parent,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.categoryParentLabel,
                  helperText: parentLocked ? l10n.categoryParentLocked : null,
                ),
                items: [
                  DropdownMenuItem(
                    value: _noParent,
                    child: Text(l10n.categoryParentNone),
                  ),
                  for (final parent in widget.parents)
                    DropdownMenuItem(
                      value: parent.id,
                      child: Text(
                        categoryDisplayName(parent, l10n),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _busy || parentLocked
                    ? null
                    : (value) => setState(() => _parent = value ?? _noParent),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 4),
                child: Text(l10n.markerColorLabel, style: textTheme.titleSmall),
              ),
              MarkerColorPicker(
                value: _color,
                onChanged: (role) {
                  if (!_busy) setState(() => _color = role);
                },
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                key: CategoryFormScreen.saveKey,
                label: l10n.save,
                loading: _busy,
                onPressed: _save,
              ),
              if (category != null) ...[
                const SizedBox(height: 32),
                Divider(color: tokens.colors.line),
                const SizedBox(height: 16),
                AppButton(
                  key: CategoryFormScreen.archiveKey,
                  label: category.archived
                      ? l10n.unarchiveAction
                      : l10n.archiveAction,
                  variant: AppButtonVariant.secondary,
                  onPressed: _busy ? null : _toggleArchive,
                ),
                if (!category.archived)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: Text(
                      l10n.categoryArchiveHelper,
                      style: textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
                AppButton(
                  key: CategoryFormScreen.deleteKey,
                  label: l10n.categoryDelete,
                  variant: AppButtonVariant.danger,
                  onPressed: _busy ? null : _delete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog "Hapus kategori?" (dipakai form & tombol 🗑 di daftar). `true` =
/// user menekan Hapus.
Future<bool> confirmDeleteCategory(BuildContext context, int childCount) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.categoryDeleteTitle),
      content: Text(l10n.categoryDeleteBody(childCount)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: context.tokens.colors.danger,
          ),
          child: Text(l10n.deleteAction),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
