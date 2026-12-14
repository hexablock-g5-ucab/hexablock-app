import 'package:material_ui/material_ui.dart';

ThemeData prismTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xff5656e8),
    brightness: brightness,
    surface: dark ? const Color(0xff171c32) : Colors.white,
    primary: dark ? const Color(0xffb5baff) : const Color(0xff4743c9),
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: dark
        ? const Color(0xff0b1022)
        : const Color(0xfff7f9ff),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: dark ? const Color(0xff0b1022) : const Color(0xfff7f9ff),
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 23,
        letterSpacing: -.7,
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: scheme.primaryContainer,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      labelStyle: TextStyle(
        fontFamily: 'Roboto',
        color: scheme.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: "Roboto",
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

Duration motionTime(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

class BoardPreview extends StatelessWidget {
  const BoardPreview({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: motionTime(context, 820),
    curve: Curves.easeOutBack,
    builder: (context, t, child) => Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, .002)
        ..rotateX(.95 - .65 * t)
        ..rotateZ(-.48 + .36 * t)
        ..scaleByDouble(.82 + .23 * t, .82 + .23 * t, 1, 1),
      child: child,
    ),
    child: child,
  );
}

class VariantPanel extends StatelessWidget {
  const VariantPanel({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  static const tones = [
    [Color(0xff138e9a), Color(0xff114165), Color(0xff102746)],
    [Color(0xff9560ed), Color(0xff512ea5), Color(0xff291d65)],
    [Color(0xfff48547), Color(0xffa53457), Color(0xff541942)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = tones[index % tones.length];
    final radius = BorderRadius.circular(26);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motionTime(context, 420 + index * 95),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) =>
          Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colors[1].withValues(alpha: .22),
              offset: const Offset(0, 8),
              blurRadius: 16,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Material(
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          color: colors.last,
          child: Ink(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-.78, -.86),
                radius: 2.5,
                colors: colors,
              ),
              borderRadius: radius,
              border: Border.all(color: const Color(0x35ffffff)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(
                  right: -40,
                  bottom: -55,
                  child: IgnorePointer(
                    child: Icon(
                      Icons.hexagon_outlined,
                      size: 180,
                      color: Color(0x0fffffff),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AwardStar extends StatelessWidget {
  const AwardStar({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: motionTime(context, 660),
    tween: Tween(begin: 0, end: 1),
    curve: Curves.easeOutBack,
    builder: (context, t, child) => Transform.rotate(
      angle: (t - 1) * 1.2,
      child: Transform.scale(scale: t, child: child),
    ),
    child: Icon(
      Icons.star_rounded,
      color: const Color(0xffffc83d),
      size: size,
      shadows: const [
        Shadow(color: Color(0xffad6412), offset: Offset(0, 2)),
        Shadow(color: Color(0x66ffbd00), blurRadius: 10),
      ],
    ),
  );
}

class ScorePanel extends StatelessWidget {
  const ScorePanel({super.key, required this.score, required this.child});
  final int score;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.emoji_events_rounded,
            color: scheme.onPrimaryContainer,
            size: 26,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(score),
              duration: motionTime(context, 380),
              tween: Tween(begin: .84, end: 1),
              curve: Curves.easeOutBack,
              builder: (context, t, child) => Transform.scale(
                scale: t,
                alignment: Alignment.centerLeft,
                child: child,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
