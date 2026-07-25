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

  /// Tamaño del logo en píxeles.
  final double logoSize;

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
    this.collapsed = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget logoContent = _buildLogo(colorScheme);

    if (!collapsed && (title != null || subtitle != null)) {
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

  Widget _buildLogo(ColorScheme colorScheme) {
    // Widget personalizado tiene máxima prioridad
    if (logoWidget != null) {
      return SizedBox(width: logoSize, height: logoSize, child: logoWidget!);
    }

    // URL provista
    if (logoUrl != null) {
      final isAsset = !logoUrl!.startsWith('http');
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: isAsset
            ? Image.asset(
                logoUrl!,
                width: logoSize,
                height: logoSize,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _buildFallback(colorScheme),
              )
            : Image.network(
                logoUrl!,
                width: logoSize,
                height: logoSize,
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
