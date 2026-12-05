import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'settings_controller.dart';

/// Settings screen providing global audio mute (`FR-013`) and live ES/EN
/// language selection (`FR-014`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  static const Color _cardSurface = Color(0xffefeae0);
  static const Color _mint = Color(0xffd9f599);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final text = context.l10n;
      final activeCode = controller.locale?.languageCode;
      return Scaffold(
        appBar: AppBar(title: Text(text.common_settingsTitle)),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                children: [
                  Card(
                    color: _cardSurface,
                    margin: EdgeInsets.zero,
                    child: SwitchListTile(
                      key: const Key('settings-mute-switch'),
                      title: Text(text.common_soundLabel),
                      subtitle: Text(
                        controller.isMuted
                            ? text.common_soundMuted
                            : text.common_soundOn,
                      ),
                      value: controller.isMuted,
                      onChanged: controller.setMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: _cardSurface,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text.common_languageLabel,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                key: const Key('settings-lang-system'),
                                label: Text(text.common_languageSystem),
                                selected: activeCode == null,
                                selectedColor: _mint,
                                onSelected: (_) => controller.setLocale(null),
                              ),
                              ChoiceChip(
                                key: const Key('settings-lang-es'),
                                label: Text(text.common_languageSpanish),
                                selected: activeCode == 'es',
                                selectedColor: _mint,
                                onSelected: (_) =>
                                    controller.setLocale(const Locale('es')),
                              ),
                              ChoiceChip(
                                key: const Key('settings-lang-en'),
                                label: Text(text.common_languageEnglish),
                                selected: activeCode == 'en',
                                selectedColor: _mint,
                                onSelected: (_) =>
                                    controller.setLocale(const Locale('en')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
