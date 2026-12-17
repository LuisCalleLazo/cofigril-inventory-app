import 'package:flutter/material.dart';

class LogoSidebar extends StatelessWidget {
  /// URL del logo. Puede ser:
  /// - URL remota: `https://...`
  /// - Asset local: `assets/images/logo.png`
  /// - Null: muestra el [fallbackIcon]
  final String? logoUrl;

  /// Widget completamente personalizado. Si se provee, ignora [logoUrl].
  final Widget? logoWidget;

  /// Ícono de fallback cuando [logoUrl] es null y [logoWidget] es null.
  final IconData fallbackIcon;

  /// Texto principal del sidebar (nombre del sistema/empresa).
  final String? title;

  /// Subtítulo opcional (versión, slogan, etc.).
  final String? subtitle;

  /// Tamaño del logo en píxeles (cuadrado, se usa con texto o colapsado).
  final double logoSize;

  /// Alto del logo cuando se muestra solo (sin título ni subtítulo) y el
  /// sidebar está expandido. Ocupa todo el ancho disponible, ideal para
  /// logos horizontales.
  final double fullLogoHeight;

  /// Si el sidebar está colapsado (solo muestra el logo/ícono, sin texto).
  final bool collapsed;

  /// Padding alrededor de todo el área del logo.
  final EdgeInsetsGeometry padding;

  /// Callback al tocar el área del logo.
  final VoidCallback? onTap;

  const LogoSidebar({
    super.key,
    this.logoUrl,
    this.logoWidget,
    this.fallbackIcon = Icons.dashboard_rounded,
    this.title,
    this.subtitle,
    this.logoSize = 36,
    this.fullLogoHeight = 90,
    this.collapsed = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget logoContent = _buildLogo(colorScheme);
    final hasText = title != null || subtitle != null;

    if (!collapsed && !hasText && (logoUrl != null || logoWidget != null)) {
      // Solo logo: grande, a todo el ancho del sidebar
      logoContent = SizedBox(
        width: double.infinity,
        height: fullLogoHeight,
        child: _buildLogo(colorScheme, fill: true),
      );
    } else if (!collapsed && hasText) {
      logoContent = Row(
        children: [
          _buildLogo(colorScheme),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      );
    } else if (collapsed) {
      logoContent = Center(child: _buildLogo(colorScheme));
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(padding: padding, child: logoContent),
    );
  }

  /// [fill] = true: el logo ocupa todo el espacio del padre (manteniendo
  /// proporción) en vez del cuadrado de [logoSize].
  Widget _buildLogo(ColorScheme colorScheme, {bool fill = false}) {
    final width = fill ? double.infinity : logoSize;
    final height = fill ? double.infinity : logoSize;

    // Widget personalizado tiene máxima prioridad
    if (logoWidget != null) {
      return SizedBox(width: width, height: height, child: logoWidget!);
    }

    // URL provista
    if (logoUrl != null) {
      final isAsset = !logoUrl!.startsWith('http');
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: isAsset
            ? Image.asset(
                logoUrl!,
                width: width,
                height: height,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _buildFallback(colorScheme),
              )
            : Image.network(
                logoUrl!,
                width: width,
                height: height,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _buildFallback(colorScheme),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return SizedBox(
                    width: logoSize,
                    height: logoSize,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
      );
    }

    // Fallback ícono
    return _buildFallback(colorScheme);
  }

  Widget _buildFallback(ColorScheme colorScheme) {
    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        fallbackIcon,
        size: logoSize * 0.6,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}
