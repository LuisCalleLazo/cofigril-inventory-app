import 'package:cofigril_app/utils/upper_case_text_formatter.dart';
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
//  CONFIGURACIÓN COMPARTIDA (widget base)
//  Cualquier dropdown "hijo" (single-select, multi-select, etc.)
//  extiende esta clase para heredar los parámetros comunes.
// ═══════════════════════════════════════════════════════════════
abstract class CofiDropdownConfig<T> extends FormField<T> {
  final List<CofiDropdownItem> items;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final void Function(T? value)? onChanged;
  final ValueChanged<String>? onSearchChanged;
  final String Function(CofiDropdownItem item)? displayStringForItem;
  final double maxOverlayHeight;
  final bool isLoading;
  final String loadingHint;

  CofiDropdownConfig({
    super.key,
    required this.items,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.enabled,
    required super.builder,
    this.label,
    this.hint,
    this.prefixIcon,
    this.onChanged,
    this.onSearchChanged,
    this.displayStringForItem,
    this.maxOverlayHeight = 280,
    this.isLoading = false,
    this.loadingHint = 'Cargando...',
  }) : super(autovalidateMode: AutovalidateMode.onUserInteraction);
}

// ═══════════════════════════════════════════════════════════════
//  ESTADO BASE — toda la mecánica de overlay/búsqueda/teclado
//  compartida. Las subclases solo definen QUÉ pasa al
//  seleccionar un item y CÓMO se ve el texto/ícono del campo.
// ═══════════════════════════════════════════════════════════════
abstract class CofiDropdownStateBase<T> extends FormFieldState<T> {
  final LayerLink layerLink = LayerLink();
  final FocusNode focusNode = FocusNode();
  final FocusNode keyboardFocusNode = FocusNode(skipTraversal: true);
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final Map<int, GlobalKey> itemKeys = {};

  OverlayEntry? overlayEntry;
  OverlayEntry? barrierEntry;
  bool isOpen = false;
  List<CofiDropdownItem> filtered = [];
  int highlightedIndex = -1;
  bool isSelecting = false;

  @override
  CofiDropdownConfig<T> get widget => super.widget as CofiDropdownConfig<T>;

  // ─────────────────────────────────────────────────────────────
  //  MÉTODOS QUE CADA SUBCLASE DEBE IMPLEMENTAR
  // ─────────────────────────────────────────────────────────────

  /// Qué ocurre al tocar/confirmar un item (seleccionar, togglear, etc.)
  @protected
  void onItemSelected(CofiDropdownItem item);

  /// Si el item debe pintarse como "seleccionado" (check + resaltado).
  @protected
  bool isItemSelected(CofiDropdownItem item);

  /// Sincroniza el texto del campo de búsqueda con el estado actual.
  /// Ej: en single-select muestra el label elegido; en multi-select
  /// puede limpiarse al perder el foco.
  @protected
  void syncSearchText();

  /// Ícono(s) al final del campo (clear button, contador, chevron...).
  @protected
  Widget buildSuffixIcon(ThemeData theme);

  /// Hook opcional: reacciona cuando el texto de búsqueda cambia.
  @protected
  void onSearchTextChanged(String query) {}

  // ─────────────────────────────────────────────────────────────
  //  CICLO DE VIDA
  // ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    filtered = widget.items;
    syncSearchText();

    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        openOverlay();
      } else {
        closeOverlay();
        syncSearchText();
      }
    });
  }

  @override
  void didUpdateWidget(covariant CofiDropdownConfig<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      filtered = widget.items;
      itemKeys.clear();
      syncSearchText();
    }
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    widget.onChanged?.call(value);
    syncSearchText();
  }

  @override
  void dispose() {
    closeOverlay();
    focusNode.dispose();
    keyboardFocusNode.dispose();
    searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  //  BÚSQUEDA
  // ─────────────────────────────────────────────────────────────

  String getLabel(CofiDropdownItem item) =>
      widget.displayStringForItem?.call(item) ?? item.label;

  void handleSearchChanged(String query) {
    widget.onSearchChanged?.call(query);
    onSearchTextChanged(query);

    setState(() {
      filtered = query.isEmpty
          ? widget.items
          : widget.items.where((i) {
              final q = query.toLowerCase();
              return i.label.toLowerCase().contains(q) ||
                  (i.subtitle?.toLowerCase().contains(q) ?? false);
            }).toList();
      highlightedIndex = -1;
      itemKeys.clear();
    });

    overlayEntry?.markNeedsBuild();
    if (!isOpen) openOverlay();
  }

  // ─────────────────────────────────────────────────────────────
  //  OVERLAY (abrir/cerrar + barrera para detectar taps afuera)
  // ─────────────────────────────────────────────────────────────

  void openOverlay() {
    if (isOpen || widget.isLoading) return;
    isOpen = true;
    highlightedIndex = -1;

    barrierEntry = _createBarrierEntry();
    overlayEntry = createOverlayEntry();

    final overlay = Overlay.of(context);
    overlay.insert(barrierEntry!);
    overlay.insert(overlayEntry!);
  }

  void closeOverlay() {
    if (!isOpen) return;
    isOpen = false;
    overlayEntry?.remove();
    overlayEntry = null;
    barrierEntry?.remove();
    barrierEntry = null;
    highlightedIndex = -1;
  }

  // Barrera táctil de pantalla completa, insertada DEBAJO del menú.
  // Captura los taps fuera del dropdown sin interferir con los taps
  // sobre las opciones (que están encima y absorben el hit primero).
  OverlayEntry _createBarrierEntry() {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => focusNode.unfocus(),
        child: const SizedBox.expand(),
      ),
    );
  }

  OverlayEntry createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final targetOffset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;

    final spaceBelow = screenSize.height - (targetOffset.dy + size.height);
    final spaceAbove = targetOffset.dy;

    // Desplegar hacia arriba si no hay suficiente espacio abajo y hay más espacio arriba
    final bool showAbove =
        spaceBelow < widget.maxOverlayHeight && spaceAbove > spaceBelow;

    final targetAnchor = showAbove ? Alignment.topLeft : Alignment.bottomLeft;
    final followerAnchor = showAbove ? Alignment.bottomLeft : Alignment.topLeft;
    final followerOffset = showAbove ? const Offset(0, -4) : const Offset(0, 4);

    final availableSpace = showAbove ? spaceAbove - 12 : spaceBelow - 12;
    final effectiveMaxHeight = availableSpace.clamp(
      100.0,
      widget.maxOverlayHeight,
    );

    return OverlayEntry(
      builder: (overlayContext) {
        final theme = Theme.of(context);
        return Positioned(
          width: size.width,
          child: CompositedTransformFollower(
            link: layerLink,
            showWhenUnlinked: false,
            targetAnchor: targetAnchor,
            followerAnchor: followerAnchor,
            offset: followerOffset,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.surface,
              child: Container(
                constraints: BoxConstraints(maxHeight: effectiveMaxHeight),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: filtered.isEmpty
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
                        controller: scrollController,
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: filtered.length,
                        itemBuilder: (_, index) =>
                            buildOverlayItem(theme, index),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildOverlayItem(ThemeData theme, int index) {
    final item = filtered[index];
    final selected = isItemSelected(item);
    final isHighlighted = index == highlightedIndex;
    final itemKey = itemKeys.putIfAbsent(index, () => GlobalKey());

    return MouseRegion(
      key: itemKey,
      onEnter: (_) => setState(() => highlightedIndex = index),
      child: InkWell(
        onTap: () => onItemSelected(item),
        child: Container(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.08)
              : isHighlighted
              ? theme.colorScheme.primary.withValues(alpha: 0.04)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getLabel(item),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    if (item.subtitle != null)
                      Text(
                        item.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check, size: 18, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  TECLADO
  // ─────────────────────────────────────────────────────────────

  void handleKeyEvent(KeyEvent event) {
    if (!isOpen || filtered.isEmpty) return;
    if (event is! KeyDownEvent) return;

    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowDown) {
      setHighlighted((highlightedIndex + 1) % filtered.length);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      setHighlighted(
        highlightedIndex <= 0 ? filtered.length - 1 : highlightedIndex - 1,
      );
    } else if (key == LogicalKeyboardKey.enter) {
      if (highlightedIndex >= 0 && highlightedIndex < filtered.length) {
        onItemSelected(filtered[highlightedIndex]);
      }
    } else if (key == LogicalKeyboardKey.escape) {
      focusNode.unfocus();
    }
  }

  void setHighlighted(int index) {
    highlightedIndex = index;
    overlayEntry?.markNeedsBuild();
    scrollToHighlighted();
  }

  void scrollToHighlighted() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || highlightedIndex < 0) return;
      final itemContext = itemKeys[highlightedIndex]?.currentContext;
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

  // ─────────────────────────────────────────────────────────────
  //  CAMPO DE TEXTO (reutilizable por las subclases)
  // ─────────────────────────────────────────────────────────────

  Widget buildSearchField() {
    final theme = Theme.of(context);
    return CompositedTransformTarget(
      link: layerLink,
      child: KeyboardListener(
        focusNode: keyboardFocusNode,
        onKeyEvent: handleKeyEvent,
        child: TextField(
          controller: searchController,
          focusNode: focusNode,
          inputFormatters: [UpperCaseTextFormatter()],
          enabled: widget.enabled && !widget.isLoading,
          onChanged: handleSearchChanged,
          style: theme.textTheme.bodyMedium,
          // Evita el auto-unfocus nativo: el cierre "tap afuera" lo
          // maneja la barrera del overlay, así el click sobre las
          // opciones sí llega a registrarse.
          onTapOutside: (_) {},
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.isLoading ? widget.loadingHint : widget.hint,
            errorText: errorText,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon)
                : null,
            suffixIcon: buildSuffixIcon(theme),
          ),
        ),
      ),
    );
  }
}
