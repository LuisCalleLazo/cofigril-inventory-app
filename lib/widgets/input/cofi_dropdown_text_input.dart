import 'package:cofigril_app/utils/upper_case_text_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════════════════════════════
//  DROPDOWN INPUT CON TEXTO LIBRE Y SUGERENCIAS
// ═══════════════════════════════════════════════════════════════
class CofiDropdownTextInput extends FormField<String> {
  final List<String> suggestions;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final bool showClearButton;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<String>? onSearchChanged;
  final double maxOverlayHeight;
  final bool isLoading;
  final String loadingHint;
  final int maxSuggestions;

  CofiDropdownTextInput({
    super.key,
    required this.suggestions,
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
    this.maxOverlayHeight = 280,
    this.isLoading = false,
    this.loadingHint = 'Cargando...',
    this.maxSuggestions = 50,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (field) => (field as _CofiDropdownTextInputState)._build(),
       );

  @override
  FormFieldState<String> createState() => _CofiDropdownTextInputState();
}

class _CofiDropdownTextInputState extends FormFieldState<String> {
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _keyboardFocusNode = FocusNode(skipTraversal: true);
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  OverlayEntry? _overlayEntry;
  OverlayEntry? _barrierEntry;
  bool _isOpen = false;
  List<String> _filteredSuggestions = [];
  int _highlightedIndex = -1;

  // Evita que un cambio de texto PROGRAMÁTICO (al seleccionar un item o
  // limpiar el campo) sea reinterpretado como si el usuario estuviera
  // escribiendo. Flutter llama onChanged del TextField también cuando
  // se asigna _searchController.text = ... , no solo cuando el usuario
  // teclea, así que sin este guard se reabría el overlay y se perdía
  // la selección justo después de elegirla.
  bool _isSelecting = false;

  @override
  CofiDropdownTextInput get widget => super.widget as CofiDropdownTextInput;

  @override
  void initState() {
    super.initState();
    _filteredSuggestions = widget.suggestions
        .take(widget.maxSuggestions)
        .toList();

    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      _searchController.text = widget.initialValue!;
    }

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _openOverlay();
      } else {
        _closeOverlay();
      }
    });
  }

  @override
  void didUpdateWidget(covariant CofiDropdownTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _isSelecting = true;
      _searchController.text = widget.initialValue ?? '';
      didChange(widget.initialValue);
      _isSelecting = false;
    }
    if (widget.suggestions != oldWidget.suggestions) {
      _updateSuggestions(_searchController.text);
    }
  }

  void _updateSuggestions(String query) {
    final filtered = query.isEmpty
        ? widget.suggestions
        : widget.suggestions.where((s) {
            final q = query.toLowerCase();
            return s.toLowerCase().contains(q);
          }).toList();

    setState(() {
      _filteredSuggestions = filtered.take(widget.maxSuggestions).toList();
      _highlightedIndex = -1;
      _itemKeys.clear();
    });

    _overlayEntry?.markNeedsBuild();
  }

  void _handleSearchChanged(String query) {
    // Cambio disparado por _selectSuggestion/_clear, no por el usuario:
    // ignóralo, esos métodos ya notifican lo que corresponde.
    if (_isSelecting) return;

    widget.onSearchChanged?.call(query);

    // Si el usuario está escribiendo, el valor actual no es una selección fija
    if (query != value) {
      didChange(query);
    }

    // FormField.onChanged (el callback del constructor, no el interno)
    widget.onChanged?.call(query);

    _updateSuggestions(query);
    if (!_isOpen) _openOverlay();
  }

  void _selectSuggestion(String suggestion) {
    _isSelecting = true;
    _searchController.text = suggestion;
    _searchController.selection = TextSelection.collapsed(
      offset: suggestion.length,
    );
    didChange(suggestion);
    widget.onChanged?.call(suggestion);
    _isSelecting = false;
    _focusNode.unfocus();
  }

  void _clear() {
    _isSelecting = true;
    _searchController.clear();
    didChange(null);
    widget.onChanged?.call(null);
    _isSelecting = false;
    _updateSuggestions('');
    _overlayEntry?.markNeedsBuild();
  }

  void _openOverlay() {
    if (_isOpen || widget.isLoading) return;
    _isOpen = true;
    _highlightedIndex = -1;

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
    if (!_isOpen || _filteredSuggestions.isEmpty) return;

    if (event is KeyDownEvent) {
      final key = event.logicalKey;

      if (key == LogicalKeyboardKey.arrowDown) {
        _highlightedIndex =
            (_highlightedIndex + 1) % _filteredSuggestions.length;
        _overlayEntry?.markNeedsBuild();
        _scrollToHighlighted();
      } else if (key == LogicalKeyboardKey.arrowUp) {
        _highlightedIndex = _highlightedIndex <= 0
            ? _filteredSuggestions.length - 1
            : _highlightedIndex - 1;
        _overlayEntry?.markNeedsBuild();
        _scrollToHighlighted();
      } else if (key == LogicalKeyboardKey.enter) {
        if (_highlightedIndex >= 0 &&
            _highlightedIndex < _filteredSuggestions.length) {
          _selectSuggestion(_filteredSuggestions[_highlightedIndex]);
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

  OverlayEntry _createBarrierEntry() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _focusNode.unfocus(),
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
        final hasSuggestions = _filteredSuggestions.isNotEmpty;
        final isTyping = _searchController.text.isNotEmpty;
        final showNoResults = isTyping && !hasSuggestions;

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
                child: showNoResults
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Sin sugerencias',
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
                        itemCount: _filteredSuggestions.length,
                        itemBuilder: (_, index) {
                          final suggestion = _filteredSuggestions[index];
                          final isSelected = suggestion == value;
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
                              onTap: () => _selectSuggestion(suggestion),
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
                                    Expanded(
                                      child: Text(
                                        suggestion,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color:
                                                  theme.colorScheme.onSurface,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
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
          onTapOutside: (_) {},
          inputFormatters: [UpperCaseTextFormatter()],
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
                  if (widget.showClearButton &&
                      (_searchController.text.isNotEmpty || value != null))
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
