import 'package:cofigril_app/widgets/input/cofi_object_dropdown_base.dart';
import 'package:flutter/material.dart';

/// Dropdown de selección única cuyo valor es el item completo
/// (`CofiObjectDropdownItem<T>`), no solo un id.
///
/// - `item.id`      -> siempre disponible.
/// - `item.object`  -> el objeto original de tipo T que le pasaste.
///
/// Ejemplo de uso con una lista de objetos ya existente:
/// ```dart
/// CofiObjectDropdownInput<ProductModel>(
///   items: CofiObjectDropdownItem.fromObjectList<ProductModel>(
///     products,
///     idSelector: (p) => p.id,
///     labelSelector: (p) => p.name,
///     subtitleSelector: (p) => p.sku,
///   ),
///   label: 'Producto',
///   onChanged: (item) {
///     final ProductModel? product = item?.object;
///     final int? productId = item?.id;
///   },
/// )
/// ```
class CofiObjectDropdownInput<T> extends CofiObjectDropdownConfig<T> {
  final bool showClearButton;

  CofiObjectDropdownInput({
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
  }) : super(
         builder: (field) =>
             (field as _CofiObjectDropdownInputState<T>)._build(),
       );

  @override
  FormFieldState<CofiObjectDropdownItem<T>> createState() =>
      _CofiObjectDropdownInputState<T>();
}

class _CofiObjectDropdownInputState<T> extends CofiObjectDropdownStateBase<T> {
  @override
  CofiObjectDropdownInput<T> get widget =>
      super.widget as CofiObjectDropdownInput<T>;

  bool _isUpdatingFromOutside = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSearchTextFromValue();
    });
  }

  @override
  void didUpdateWidget(CofiObjectDropdownInput<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    final initialValueChanged = widget.initialValue != oldWidget.initialValue;
    final itemsChanged = widget.items != oldWidget.items;
    final loadingChanged = oldWidget.isLoading != widget.isLoading;

    if (initialValueChanged || itemsChanged || loadingChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (initialValueChanged || (value == null && widget.initialValue != null)) {
          setValue(widget.initialValue);
        }
        _syncSearchTextFromValue();
      });
    }
  }

  void _syncSearchTextFromValue() {
    if (value != null) {
      try {
        final current = widget.items.firstWhere((item) => item.id == value!.id);
        final text = getLabel(current);
        if (searchController.text != text) {
          _isUpdatingFromOutside = true;
          searchController.text = text;
          _isUpdatingFromOutside = false;
        }
        return;
      } catch (_) {}

      final text = getLabel(value!);
      if (searchController.text != text) {
        _isUpdatingFromOutside = true;
        searchController.text = text;
        _isUpdatingFromOutside = false;
      }
    } else if (searchController.text.isNotEmpty && !focusNode.hasFocus) {
      _isUpdatingFromOutside = true;
      searchController.clear();
      _isUpdatingFromOutside = false;
    }
  }

  @override
  void onItemSelected(CofiObjectDropdownItem<T> item) {
    isSelecting = true;
    searchController.text = getLabel(item);
    didChange(item); // Guarda el item completo (id + object)
    isSelecting = false;
    focusNode.unfocus();
  }

  @override
  bool isItemSelected(CofiObjectDropdownItem<T> item) =>
      value != null && item.id == value!.id;

  @override
  void syncSearchText() {
    if (isSelecting || _isUpdatingFromOutside) return;
    if (value != null) {
      final text = getLabel(value!);
      if (searchController.text != text) {
        searchController.text = text;
      }
    } else if (searchController.text.isNotEmpty && !focusNode.hasFocus) {
      searchController.clear();
    }
  }

  @override
  void onSearchTextChanged(String query) {
    if (_isUpdatingFromOutside) return;

    // Si el usuario escribe manualmente y ya no coincide con el
    // item seleccionado, se limpia la selección (igual que en
    // CofiDropdownInput).
    if (!isSelecting) {
      if (value != null && query != getLabel(value!)) {
        didChange(null);
      }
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
