part of '../../main.dart';

class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key("lines-guide"),
    appBar: AppBar(
      backgroundColor: _paper,
      foregroundColor: _ink,
      title: const Text('Hexa Lines'),
    ),
    body: const _PageBody(
      children: [
        Text(
          'Cómo jugar',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: _ink,
            letterSpacing: -1.8,
          ),
        ),
        SizedBox(height: 18),
        ColoredBox(color: _field, child: _BoardPrint()),
        SizedBox(height: 20),
        Text(
          'Completa líneas en tres direcciones',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Gira una pieza de la bandeja y colócala en un espacio libre. Cuando llenas una línea de borde a borde, sus fichas desaparecen.',
          style: TextStyle(fontSize: 18, height: 1.5),
        ),
        SizedBox(height: 24),
        Divider(color: Color(0xffcccfc3)),
        Text(
          'Partida próximamente disponible.',
          style: TextStyle(color: Color(0xff53605b)),
        ),
      ],
    ),
  );
}
