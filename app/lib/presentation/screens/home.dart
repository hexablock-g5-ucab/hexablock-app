part of '../../main.dart';

class _Home extends StatefulWidget {
  const _Home({required this.providers});

  final AppProviders providers;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  Score _linesBest = const Score();

  @override
  void initState() {
    super.initState();
    _refreshLinesBest();
  }

  @override
  void didUpdateWidget(covariant _Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.providers != widget.providers) {
      _refreshLinesBest();
    }
  }

  Future<void> _refreshLinesBest() async {
    final best = await widget.providers.loadBestScore(HexaLinesFactory.gameId);
    if (!mounted) return;
    setState(() {
      _linesBest = best;
    });
  }

  Future<void> _openLines() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _Lines(providers: widget.providers),
      ),
    );
    await _refreshLinesBest();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _PageBody(
      children: [
        Text(
          context.l10n.common_appTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 46,
            letterSpacing: -2.8,
            color: _ink,
          ),
        ),
        const Divider(color: _ink),
        const SizedBox(height: 18),
        Text(
          context.l10n.common_chooseGame,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Material(
          color: _field,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key("open-lines"),
            onTap: _openLines,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _BoardPrint(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 18, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.lines_title,
                              style: const TextStyle(
                                fontSize: 32,
                                color: _paper,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.l10n.common_bestScore(_linesBest.value),
                              key: const Key('lines-best-score'),
                              style: const TextStyle(
                                fontSize: 15,
                                color: _mint,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward, color: _mint),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final (key, title, icon) in [
          ('sort-option', context.l10n.sort_title, Icons.layers_outlined),
          ('merge-option', context.l10n.merge_title, Icons.filter_2_outlined),
        ])
          ListTile(
            key: Key(key),
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: Icon(icon),
            title: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            trailing: Text(
              context.l10n.common_comingSoon,
              style: const TextStyle(color: Color(0xff586461)),
            ),
            shape: const Border(bottom: BorderSide(color: Color(0xffcccfc3))),
          ),
      ],
    ),
  );
}
