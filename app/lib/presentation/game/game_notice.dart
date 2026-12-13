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
    final (background, border, ink, icon) = warning
        ? (
            const Color(0xffffe9dc),
            const Color(0xffe99c73),
            const Color(0xff82381c),
            Icons.error_outline,
          )
        : positive
        ? (
            const Color(0xffe6f7bd),
            const Color(0xff9bc85a),
            const Color(0xff214a26),
            Icons.check_circle_outline,
          )
        : (
            const Color(0xffe4efeb),
            const Color(0xff9fbfb6),
            const Color(0xff164d46),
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
