import 'package:material_ui/material_ui.dart';

import '../prism.dart';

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
    final dark = scheme.brightness == Brightness.dark;
    final (ink, icon) = warning
        ? (scheme.error, Icons.error_outline_rounded)
        : positive
        ? (
            dark ? const Color(0xff62e3b5) : const Color(0xff007759),
            Icons.auto_awesome_rounded,
          )
        : (scheme.onSurfaceVariant, Icons.tips_and_updates_outlined);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: TweenAnimationBuilder<double>(
          key: ValueKey((warning, positive)),
          duration: motionTime(context, 300),
          curve: Curves.easeOutBack,
          tween: Tween(begin: 0, end: 1),
          builder: (context, t, child) =>
              Transform.translate(offset: Offset(0, 6 * (1 - t)), child: child),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: ink),
              const SizedBox(width: 7),
              Flexible(
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
