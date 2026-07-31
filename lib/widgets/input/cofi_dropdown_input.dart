import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════════════════════════════
//  MODELO DE ITEM
// ═══════════════════════════════════════════════════════════════
class CofiDropdownItem {
  final int id;
  final String label;
  final String? subtitle;
  final IconData? icon;

  const CofiDropdownItem({
    required this.id,
    required this.label,
    this.subtitle,
    this.icon,
  });

  static CofiDropdownItem fromJson(
    Map<String, dynamic> json, {
    required String idKey,
    required String labelKey,
    String? subtitleKey,
    IconData? icon,
  }) {
    return CofiDropdownItem(
      id: json[idKey] as int,
      label: json[labelKey]?.toString() ?? '',
      subtitle: subtitleKey != null ? json[subtitleKey]?.toString() : null,
      icon: icon,
    );
  }

  static List<CofiDropdownItem> fromJsonList(
    List<dynamic> jsonList, {
    required String idKey,
    required String labelKey,
    String? subtitleKey,
    IconData? icon,
  }) {
    return jsonList
        .map(
          (e) => CofiDropdownItem.fromJson(
            e as Map<String, dynamic>,
            idKey: idKey,
            labelKey: labelKey,
            subtitleKey: subtitleKey,
            icon: icon,
          ),
        )
        .toList();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is CofiDropdownItem && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

// ═══════════════════════════════════════════════════════════════
//  DROPDOWN INPUT CON BUSCADOR
// ═══════════════════════════════════════════════════════════════
class CofiDropdownInput extends FormField<int> {
  final List<CofiDropdownItem> items;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final bool showClearButton;
  final ValueChanged<int?>? onChanged;
  final ValueChanged<String>? onSearchChanged;
  final String Function(CofiDropdownItem item)? displayStringForItem;
  final double maxOverlayHeight;
  final bool isLoading;
  final String loadingHint;

  CofiDropdownInput({
    super.key,
    required this.items,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.enabled,
    this.label,
    this.hint,
    this.prefixIcon,
    this.showClearButton = true,
    this.onChanged,
    this.onSearchChanged,
    this.displayStringForItem,
    this.maxOverlayHeight = 280,
    this.isLoading = false,
    this.loadingHint = 'Cargando...',
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (field) => (field as _CofiDropdownInputState)._build(),
       );

  @override
  FormFieldState<int> createState() => _CofiDropdownInputState();
}

class _CofiDropdownInputState extends FormFieldState<int> {
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _keyboardFocusNode = FocusNode(skipTraversal: true);
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  OverlayEntry? _overlayEntry;
  OverlayEntry? _barrierEntry; // Barrera para detectar taps fuera
  bool _isOpen = false;
  List<CofiDropdownItem> _filtered = [];
  int _highlightedIndex = -1;
  bool _isSelecting = false;

  @override
  CofiDropdownInput get widget => super.widget as CofiDropdownInput;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _updateTextField();

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _openOverlay();
      } else {
        _closeOverlay();
        _updateTextField();
      }
    });
  }

  @override
  void didUpdateWidget(covariant CofiDropdownInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      _filtered = widget.items;
      _itemKeys.clear();
      _updateTextField();
    }
  }

  void _updateTextField() {
    if (_isSelecting) return;
    final selected = _findSelected();
    if (selected != null) {
      final text = _getLabel(selected);
      if (_searchController.text != text) {
        _searchController.text = text;
      }
    } else if (_searchController.text.isNotEmpty && !_focusNode.hasFocus) {
      _searchController.clear();
    }
  }

  String _getLabel(CofiDropdownItem item) =>
      widget.displayStringForItem?.call(item) ?? item.label;

  CofiDropdownItem? _findSelected() {
    if (value == null) return null;
    try {
      return widget.items.firstWhere((item) => item.id == value);
    } catch (_) {
      return null;
    }
  }

  @override
  void didChange(int? value) {
    super.didChange(value);
    widget.onChanged?.call(value);
    _updateTextField();
  }

  void _handleSearchChanged(String query) {
    widget.onSearchChanged?.call(query);

    final selected = _findSelected();
    if (selected != null && query != _getLabel(selected)) {
      _isSelecting = false;
      didChange(null);
    }

    setState(() {
      _filtered = query.isEmpty
          ? widget.items
          : widget.items.where((i) {
              final q = query.toLowerCase();
              return i.label.toLowerCase().contains(q) ||
                  (i.subtitle?.toLowerCase().contains(q) ?? false);
            }).toList();
      _highlightedIndex = -1;
      _itemKeys.clear();
    });

    _overlayEntry?.markNeedsBuild();
    if (!_isOpen) _openOverlay();
  }

  void _selectItem(CofiDropdownItem item) {
    _isSelecting = true;
    _searchController.text = _getLabel(item);
    didChange(item.id);
    _isSelecting = false;
    _focusNode.unfocus();
  }

  void _clear() {
    _isSelecting = true;
    _searchController.clear();
    didChange(null);
    setState(() {
      _filtered = widget.items;
      _highlightedIndex = -1;
      _itemKeys.clear();
    });
    _isSelecting = false;
    _overlayEntry?.markNeedsBuild();
  }

  void _openOverlay() {
    if (_isOpen || widget.isLoading) return;
    _isOpen = true;
    _highlightedIndex = -1;

    // Crear primero la barrera (se inserta debajo)
    _barrierEntry = _createBarrierEntry();
    _overlayEntry = _createOverlayEntry();

    final overlay = Overlay.of(context);
    overlay.insert(_barrierEntry!);
    overlay.insert(_overlayEntry!);
  }

  void _closeOverlay() {
    if (!_isOpen) return;
    _isOpen = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _barrierEntry?.remove();
    _barrierEntry = null;
    _highlightedIndex = -1;
  }

  void _handleKeyEvent(KeyEvent event) {
    if (!_isOpen || _filtered.isEmpty) return;

    if (event is KeyDownEvent) {
      final key = event.logicalKey;

      if (key == LogicalKeyboardKey.arrowDown) {
        _highlightedIndex = (_highlightedIndex + 1) % _filtered.length;
        _overlayEntry?.markNeedsBuild();
        _scrollToHighlighted();
      } else if (key == LogicalKeyboardKey.arrowUp) {
        _highlightedIndex = _highlightedIndex <= 0
            ? _filtered.length - 1
            : _highlightedIndex - 1;
        _overlayEntry?.markNeedsBuild();
        _scrollToHighlighted();
      } else if (key == LogicalKeyboardKey.enter) {
        if (_highlightedIndex >= 0 && _highlightedIndex < _filtered.length) {
          _selectItem(_filtered[_highlightedIndex]);
        }
      } else if (key == LogicalKeyboardKey.escape) {
        _focusNode.unfocus();
      }
    }
  }

  void _scrollToHighlighted() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _highlightedIndex < 0) return;
      final key = _itemKeys[_highlightedIndex];
      final itemContext = key?.currentContext;
      if (itemContext != null) {
        Scrollable.ensureVisible(
          itemContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _closeOverlay();
    _focusNode.dispose();
    _keyboardFocusNode.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Barrera táctil que captura taps fuera del dropdown
  OverlayEntry _createBarrierEntry() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // Cierra el dropdown cuando se toca fuera
          _focusNode.unfocus();
        },
        child: const SizedBox.expand(),
      ),
    );
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final width = renderBox.size.width;

    return OverlayEntry(
      builder: (overlayContext) {
        final theme = Theme.of(context);
        return Positioned(
          width: width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0, renderBox.size.height + 4),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.surface,
              child: Container(
                constraints: BoxConstraints(maxHeight: widget.maxOverlayHeight),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: _filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Sin resultados',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: _filtered.length,
                        itemBuilder: (_, index) {
                          final item = _filtered[index];
                          final isSelected = item.id == value;
                          final isHighlighted = index == _highlightedIndex;
                          final itemKey = _itemKeys.putIfAbsent(
                            index,
                            () => GlobalKey(),
                          );

                          return MouseRegion(
                            key: itemKey,
                            onEnter: (_) {
                              setState(() {
                                _highlightedIndex = index;
                              });
                            },
                            child: InkWell(
                              onTap: () => _selectItem(item),
                              child: Container(
                                color: isSelected
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: 0.08,
                                      )
                                    : isHighlighted
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: 0.04,
                                      )
                                    : Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    if (item.icon != null) ...[
                                      Icon(
                                        item.icon,
                                        size: 20,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 12),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _getLabel(item),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurface,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                ),
                                          ),
                                          if (item.subtitle != null)
                                            Text(
                                              item.subtitle!,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurface
                                                        .withValues(alpha: 0.6),
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check,
                                        size: 18,
                                        color: theme.colorScheme.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  final TextEditingController _searchController = TextEditingController();

  Widget _build() {
    final theme = Theme.of(context);

    return CompositedTransformTarget(
      link: _layerLink,
      child: KeyboardListener(
        focusNode: _keyboardFocusNode,
        onKeyEvent: _handleKeyEvent,
        child: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          enabled: widget.enabled && !widget.isLoading,
          onChanged: _handleSearchChanged,
          style: theme.textTheme.bodyMedium,
          // ═══════════════════════════════════════════════════════════════
          //  FIX: Desactivamos el auto-unfocus para que no interfiera
          //  con la selección por mouse.
          // ═══════════════════════════════════════════════════════════════
          onTapOutside: (_) {
            // No hacemos nada - el control de cierre lo maneja la barrera
          },
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.isLoading ? widget.loadingHint : widget.hint,
            errorText: errorText,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon)
                : null,
            suffixIcon: Row(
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
                    turns: _isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                  const SizedBox(width: 4),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
