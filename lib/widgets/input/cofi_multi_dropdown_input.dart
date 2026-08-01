import 'package:flutter/material.dart';
import 'cofi_dropdown_base.dart';

// ═══════════════════════════════════════════════════════════════
//  DROPDOWN DE SELECCIÓN MÚLTIPLE
//  Mismo buscador/overlay que CofiDropdownInput, pero permite
//  elegir varios items. Debajo del campo se muestra la lista de
//  seleccionados (chips), con ancho/alto configurables y scroll.
// ═══════════════════════════════════════════════════════════════
class CofiMultiDropdownInput extends CofiDropdownConfig<Set<int>> {
  /// Alto máximo del área de seleccionados (hace scroll si se excede).
  final double? selectedListHeight;

  /// Ancho del área de seleccionados. Si es null, ocupa todo el ancho.
  final double? selectedListWidth;

  /// Muestra un botón para quitar todos los seleccionados.
  final bool showClearAllButton;

  CofiMultiDropdownInput({
    super.key,
    required super.items,
    Set<int>? initialValue,
    super.onSaved,
    super.validator,
    super.enabled,
    super.label,
    super.hint,
    super.prefixIcon,
    super.onChanged,
    super.onSearchChanged,
    super.displayStringForItem,
    super.maxOverlayHeight,
    super.isLoading,
    super.loadingHint,
    this.selectedListHeight,
    this.selectedListWidth,
    this.showClearAllButton = true,
  }) : super(
         initialValue: initialValue ?? const <int>{},
         builder: (field) => (field as _CofiMultiDropdownInputState)._build(),
       );

  @override
  FormFieldState<Set<int>> createState() => _CofiMultiDropdownInputState();
}

class _CofiMultiDropdownInputState extends CofiDropdownStateBase<Set<int>> {
  final ScrollController _selectedListScrollController = ScrollController();

  @override
  CofiMultiDropdownInput get widget => super.widget as CofiMultiDropdownInput;

  Set<int> get _selectedIds => value ?? const <int>{};

  @override
  void onItemSelected(CofiDropdownItem item) {
    final current = Set<int>.from(_selectedIds);
    if (!current.remove(item.id)) {
      current.add(item.id);
    }
    didChange(current);
    // No cerramos el overlay ni quitamos el foco: en multi-select
    // se debe poder seguir eligiendo más opciones.
    overlayEntry?.markNeedsBuild();
  }

  @override
  bool isItemSelected(CofiDropdownItem item) => _selectedIds.contains(item.id);

  @override
  void syncSearchText() {
    // El campo de búsqueda en multi-select es solo un filtro; no
    // refleja la selección. Lo limpiamos al perder el foco.
    if (!focusNode.hasFocus && searchController.text.isNotEmpty) {
      searchController.clear();
      filtered = widget.items;
    }
  }

  void _removeItem(CofiDropdownItem item) {
    final current = Set<int>.from(_selectedIds)..remove(item.id);
    didChange(current);
    overlayEntry?.markNeedsBuild();
  }

  void _clearAll() {
    didChange(<int>{});
    overlayEntry?.markNeedsBuild();
  }

  @override
  void dispose() {
    _selectedListScrollController.dispose();
    super.dispose();
  }

  @override
  Widget buildSuffixIcon(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isLoading)
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primary,
              ),
            ),
          )
        else ...[
          if (_selectedIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: CircleAvatar(
                radius: 10,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  '${_selectedIds.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (widget.showClearAllButton && _selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, size: 18),
              onPressed: widget.enabled ? _clearAll : null,
            ),
          AnimatedRotation(
            turns: isOpen ? 0.5 : 0,
            duration: const Duration(milliseconds: 180),
            child: const Icon(Icons.keyboard_arrow_down),
          ),
          const SizedBox(width: 4),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  LISTA DE SELECCIONADOS (chips) — alto/ancho configurables,
  //  con scroll cuando el contenido excede el alto disponible.
  // ─────────────────────────────────────────────────────────────
  Widget _buildSelectedList(ThemeData theme) {
    final selectedItems = widget.items
        .where((i) => _selectedIds.contains(i.id))
        .toList();

    if (selectedItems.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        width: widget.selectedListWidth,
        constraints: BoxConstraints(
          maxHeight: widget.selectedListHeight ?? 120,
        ),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Scrollbar(
          controller: _selectedListScrollController,
          child: SingleChildScrollView(
            controller: _selectedListScrollController,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: selectedItems.map((item) {
                return InputChip(
                  avatar: item.icon != null ? Icon(item.icon, size: 16) : null,
                  label: Text(getLabel(item)),
                  onDeleted: widget.enabled ? () => _removeItem(item) : null,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _build() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [buildSearchField(), _buildSelectedList(theme)],
    );
  }
}
