part of '../../main.dart';

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _PageBody(
      children: [
        const Text(
          'HexaBlock',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 46,
            letterSpacing: -2.8,
            color: _ink,
          ),
        ),
        const Divider(color: _ink),
        const SizedBox(height: 18),
        const Text(
          'Elige un juego',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Material(
          color: _field,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key("open-lines"),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const _Lines())),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BoardPrint(),
                Padding(
                  padding: EdgeInsets.fromLTRB(22, 8, 18, 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Hexa Lines',
                          style: TextStyle(
                            fontSize: 32,
                            color: _paper,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward, color: _mint),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final game in ['Hexa Sort', 'Hexa Merge'])
          ListTile(
            key: Key(game == "Hexa Sort" ? "sort-option" : "merge-option"),
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: Icon(
              game == 'Hexa Sort'
                  ? Icons.layers_outlined
                  : Icons.filter_2_outlined,
            ),
            title: Text(
              game,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            trailing: const Text(
              'Próximamente',
              style: TextStyle(color: Color(0xff586461)),
            ),
            shape: const Border(bottom: BorderSide(color: Color(0xffcccfc3))),
          ),
      ],
    ),
  );
}
