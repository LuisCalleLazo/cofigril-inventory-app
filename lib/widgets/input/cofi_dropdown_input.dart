import 'package:flutter/material.dart';
import 'cofi_dropdown_base.dart';

// ═══════════════════════════════════════════════════════════════
//  DROPDOWN DE SELECCIÓN ÚNICA
// ═══════════════════════════════════════════════════════════════
class CofiDropdownInput extends CofiDropdownConfig<int> {
  final bool showClearButton;

  CofiDropdownInput({
    super.key,
    required super.items,
    super.initialValue,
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
    this.showClearButton = true,
  }) : super(builder: (field) => (field as _CofiDropdownInputState)._build());

  @override
  FormFieldState<int> createState() => _CofiDropdownInputState();
}

class _CofiDropdownInputState extends CofiDropdownStateBase<int> {
  @override
  CofiDropdownInput get widget => super.widget as CofiDropdownInput;

  CofiDropdownItem? _findSelected() {
    if (value == null) return null;
    try {
      return widget.items.firstWhere((item) => item.id == value);
    } catch (_) {
      return null;
    }
  }

  @override
  void onItemSelected(CofiDropdownItem item) {
    isSelecting = true;
    searchController.text = getLabel(item);
    didChange(item.id);
    isSelecting = false;
    focusNode.unfocus();
  }

  @override
  bool isItemSelected(CofiDropdownItem item) => item.id == value;

  @override
  void syncSearchText() {
    if (isSelecting) return;
    final selected = _findSelected();
    if (selected != null) {
      final text = getLabel(selected);
      if (searchController.text != text) {
        searchController.text = text;
      }
    } else if (searchController.text.isNotEmpty && !focusNode.hasFocus) {
      searchController.clear();
    }
  }

  @override
  void onSearchTextChanged(String query) {
    final selected = _findSelected();
    if (selected != null && query != getLabel(selected)) {
      isSelecting = false;
      didChange(null);
    }
  }

  void _clear() {
    isSelecting = true;
    searchController.clear();
    didChange(null);
    setState(() {
      filtered = widget.items;
      highlightedIndex = -1;
      itemKeys.clear();
    });
    isSelecting = false;
    overlayEntry?.markNeedsBuild();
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
          if (widget.showClearButton && value != null)
            IconButton(
              icon: const Icon(Icons.clear, size: 18),
              onPressed: widget.enabled ? _clear : null,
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

  Widget _build() => buildSearchField();
}
