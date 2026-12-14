import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'settings_controller.dart';

/// Settings screen providing global audio mute (`FR-013`) and live ES/EN
/// language selection (`FR-014`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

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
                  SwitchListTile(
                    key: const Key('settings-mute-switch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: _SettingIcon(
                      controller.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.graphic_eq_rounded,
                    ),
                    title: Text(
                      text.common_soundLabel,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      controller.isMuted
                          ? text.common_soundMuted
                          : text.common_soundOn,
                    ),
                    value: controller.isMuted,
                    onChanged: controller.setMuted,
                  ),
                  const Divider(height: 40),
                  Row(
                    children: [
                      const _SettingIcon(Icons.translate_rounded),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          text.common_languageLabel,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final (code, label) in <(String?, String)>[
                    (null, text.common_languageSystem),
                    ('es', text.common_languageSpanish),
                    ('en', text.common_languageEnglish),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        key: Key('settings-lang-${code ?? "system"}'),
                        selected: activeCode == code,
                        selectedTileColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        selectedColor: Theme.of(context)
                            .colorScheme
                            .onPrimaryContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        leading: code == null
                            ? const Icon(Icons.public_rounded)
                            : Text(
                                code.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                        title: Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: activeCode == code
                            ? const Icon(Icons.check_circle_rounded)
                            : null,
                        onTap: () => controller.setLocale(
                          code == null ? null : Locale(code),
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

class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff8771ff), Color(0xff4234be)],
      ),
    ),
    child: Icon(icon, color: Colors.white),
  );
}
