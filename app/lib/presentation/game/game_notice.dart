import 'package:material_ui/material_ui.dart';

class GameNotice extends StatelessWidget {
  const GameNotice({
    super.key,
    required this.warning,
    required this.positive,
    required this.child,
  });
  final bool warning;
  final bool positive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, border, ink, icon) = warning
        ? (
            scheme.errorContainer,
            scheme.error,
            scheme.onErrorContainer,
            Icons.error_outline,
          )
        : positive
        ? (
            scheme.tertiaryContainer,
            scheme.tertiary,
            scheme.onTertiaryContainer,
            Icons.check_circle_outline,
          )
        : (
            scheme.surfaceContainerHigh,
            scheme.outlineVariant,
            scheme.onSurface,
            Icons.info_outline,
          );
    return Semantics(
      liveRegion: true,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: ink),
            const SizedBox(width: 8),
            Flexible(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
