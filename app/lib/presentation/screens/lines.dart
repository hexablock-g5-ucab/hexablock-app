part of '../../main.dart';

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key("lines-guide"),
    appBar: AppBar(
      backgroundColor: _paper,
      foregroundColor: _ink,
      title: Text(context.l10n.lines_title),
    ),
    body: _PageBody(
      children: [
        Text(
          context.l10n.lines_guideTitle,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: _ink,
            letterSpacing: -1.8,
          ),
        ),
        FilledButton(
          key: const Key('lines-play'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const _LinesGame(
                loadRecord: LoadHighScoreUseCase(_highScoreStore),
                saveRecord: SaveHighScoreUseCase(_highScoreStore),
              ),
            ),
          ),
          child: Text(context.l10n.lines_play),
        ),
        const SizedBox(height: 18),
        const ColoredBox(color: _field, child: _BoardPrint()),
        const SizedBox(height: 20),
        Text(
          context.l10n.lines_guideGoal,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.lines_guideInstructions,
          style: const TextStyle(fontSize: 18, height: 1.5),
        ),
        const SizedBox(height: 24),
        const Divider(color: Color(0xffcccfc3)),
      ],
    ),
  );
}
