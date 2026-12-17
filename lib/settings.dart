part of 'main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext c) {
    final store = c.state;
    final systemContrast = MediaQuery.highContrastOf(c);
    final guest = store.owner == null;
    return PageBody(
      width: 760,
      bottomPadding: 0,
      children: [
        Heading(
          c.t('Tetapan', 'Settings'),
          subtitle: store.localError
              ? c.t(
                  'Perubahan hanya untuk sesi ini.',
                  'Changes apply to this session only.',
                )
              : c.t(
                  'Pilihan anda disimpan dalam pelayar ini.',
                  'Your preferences are saved in this browser.',
                ),
        ),
        Paper(
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(c.t('Tema', 'Theme'), style: style(19, weight: 700)),
                gap12,
                _SettingsChoices(
                  first: Text(c.t('Cerah', 'Light')),
                  second: Text(c.t('Gelap', 'Dark')),
                  secondSelected: store.dark,
                  onChanged: (_) => store.toggleDark(),
                  previewTheme: true,
                ),
                gap16,
                const _MotionOption(),
                gap16,
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  inactiveThumbColor: c.p.onSurfaceVariant,
                  title: Text(
                    c.t('Kontras tinggi', 'High contrast'),
                    style: style(16, weight: 640),
                  ),
                  subtitle: Text(
                    systemContrast
                        ? c.t(
                            'Diaktifkan oleh peranti anda.',
                            'Enabled by your device.',
                          )
                        : c.t(
                            'Jadikan teks dan garisan lebih jelas.',
                            'Make text and borders easier to see.',
                          ),
                    style: style(14, color: c.p.onSurfaceVariant),
                  ),
                  value: systemContrast || store.highContrast,
                  onChanged: systemContrast ? null : store.setHighContrast,
                ),
                gap16,
                const Divider(),
                gap24,
                const _PalettePicker(),
                gap16,
                const _SoundOption(),
                gap16,
                SwitchListTile.adaptive(
                  key: const Key('emberlyn-switch'),
                  contentPadding: EdgeInsets.zero,
                  inactiveThumbColor: c.p.onSurfaceVariant,
                  title: Text(
                    c.t('Tunjukkan Emberlyn', 'Show Emberlyn'),
                    style: style(16, weight: 640),
                  ),
                  subtitle: Text(
                    c.t(
                      'Teman belajar dengan tip ringkas. Tekan sekali atau dua kali untuk lihat reaksinya. Tekan lama dan seret untuk mengalihkannya.',
                      'A study buddy with quick tips. Tap once or twice to see her react. Press and hold to drag her.',
                    ),
                    style: style(14, color: c.p.onSurfaceVariant),
                  ),
                  value: store.showEmberlyn,
                  onChanged: store.setShowEmberlyn,
                ),
                gap16,
                const Divider(),
                gap24,
                Text(c.t('Bahasa', 'Language'), style: style(19, weight: 700)),
                gap12,
                _SettingsChoices(
                  first: const _LanguageLabel(english: false),
                  second: const _LanguageLabel(english: true),
                  secondSelected: store.english,
                  onChanged: store.toggleEnglish,
                ),
              ],
            ),
          ),
        ),
        gap16,
        Paper(
          padding: 8,
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              onTap: () => c.go('/account'),
              leading: _SymbolBadge(
                Icons.person_outline_rounded,
                color: _unitAccent(c, 1),
              ),
              title: Text(
                c.t('Akaun saya', 'My account'),
                style: style(16, weight: 660),
              ),
              subtitle: Text(
                guest
                    ? c.t('Mod tetamu', 'Guest mode')
                    : store.client?.auth.currentUser?.email ??
                          c.t('Sudah log masuk', 'Signed in'),
                style: style(14, color: c.p.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const MotionIcon(Icons.chevron_right_rounded),
            ).withIconMotion(),
          ),
        ),
        if (appBuildName != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'MathHUB · v$appBuildName',
              semanticsLabel: c.t(
                'MathHUB · Versi $appBuildName',
                'MathHUB · Version $appBuildName',
              ),
              textAlign: TextAlign.center,
              style: style(12, weight: 550, color: c.p.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _MotionOption extends StatelessWidget {
  const _MotionOption();

  @override
  Widget build(BuildContext c) {
    final store = c.state;
    final reduced = MediaQuery.disableAnimationsOf(c);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.t('Animasi', 'Animations'), style: style(16, weight: 640)),
        const SizedBox(height: 4),
        Text(
          reduced
              ? c.t(
                  'Gerakan Emberlyn, ikon, halaman dan model 3D dikurangkan.',
                  'Motion is reduced for Emberlyn, icons, pages and 3D models.',
                )
              : c.t(
                  'Emberlyn, ikon, halaman dan model 3D bergerak seperti biasa.',
                  'Emberlyn, icons, pages and 3D models use full motion.',
                ),
          style: style(14, color: c.p.onSurfaceVariant),
        ),
        gap8,
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in HubMotion.values)
              ChoiceChip(
                key: ValueKey('motion-${option.name}'),
                label: Text(switch (option) {
                  HubMotion.system => c.t('Ikut peranti', 'Use device setting'),
                  HubMotion.full => c.t('Penuh', 'Full'),
                  HubMotion.reduced => c.t('Kurang', 'Reduced'),
                }),
                selected: option == store.motion,
                onSelected: (_) => store.setMotion(option),
              ).withIconMotion(selected: option == store.motion),
          ],
        ),
      ],
    );
  }
}

class _SettingsChoices extends StatelessWidget {
  const _SettingsChoices({
    required this.first,
    required this.second,
    required this.secondSelected,
    required this.onChanged,
    this.previewTheme = false,
  });
  final Widget first, second;
  final bool secondSelected, previewTheme;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext c) {
    Widget choice(bool value, {bool compact = false}) {
      final selected = value == secondSelected;
      final label = value ? second : first;
      final ink = previewTheme
          ? (value ? Colors.white : navy)
          : (selected ? c.p.primary : c.p.onSurface);
      final background = previewTheme
          ? (value ? navy : const Color(0xfff1f6ff))
          : (selected ? c.p.primaryContainer : c.p.surface);
      final checkColor = previewTheme
          ? c.state.palette.accent(value)
          : c.p.primary;
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: selected ? c.p.primary : c.p.outline,
          width: selected ? 2 : 1,
        ),
      );
      return Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: Ink(
          decoration: ShapeDecoration(color: background, shape: shape),
          child: InkWell(
            customBorder: shape,
            onTap: () {
              if (!selected) onChanged(value);
            },
            child: Padding(
              padding: EdgeInsets.all(compact ? 10 : 14),
              child: Row(
                children: [
                  if (previewTheme) ...[
                    _SymbolBadge(
                      value ? Icons.dark_mode_rounded : Icons.wb_sunny_rounded,
                      color: value
                          ? const Color(0xffadcaff)
                          : const Color(0xffc46a05),
                    ),
                    if (compact) space8 else space12,
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: style(15, weight: 640, color: ink),
                      child: label,
                    ),
                  ),
                  space8,
                  MotionIcon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected ? checkColor : ink.withValues(alpha: .6),
                  ),
                ],
              ),
            ),
          ).withIconMotion(selected: selected),
        ),
      );
    }

    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth / math.max(1, c.scale);
        if (width < (previewTheme ? 315 : 440)) {
          return Column(children: [choice(false), gap8, choice(true)]);
        }
        final compact = previewTheme && width < 380;
        return Row(
          children: [
            Expanded(child: choice(false, compact: compact)),
            space12,
            Expanded(child: choice(true, compact: compact)),
          ],
        );
      },
    );
  }
}
