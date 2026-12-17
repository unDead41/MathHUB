part of 'main.dart';

extension _PaletteColors on HubPalette {
  Copy get label => switch (this) {
    HubPalette.ocean => ('Biru laut', 'Ocean Blue'),
    HubPalette.emerald => ('Hijau zamrud', 'Emerald'),
    HubPalette.lavender => ('Ungu lembut', 'Lavender'),
    HubPalette.midnight => ('Biru malam', 'Midnight'),
  };

  Color accent(bool dark) => switch (this) {
    HubPalette.ocean => dark ? const Color(0xff97bdff) : blue,
    HubPalette.emerald =>
      dark ? const Color(0xff59e5bf) : const Color(0xff00735d),
    HubPalette.lavender =>
      dark ? const Color(0xffcfb4ff) : const Color(0xff7138c6),
    HubPalette.midnight =>
      dark ? const Color(0xffaebaff) : const Color(0xff323f85),
  };

  List<Color> get banner => switch (this) {
    HubPalette.ocean => const [
      Color(0xff091b42),
      Color(0xff143680),
      Color(0xff0c2152),
    ],
    HubPalette.emerald => const [
      Color(0xff042c32),
      Color(0xff006053),
      Color(0xff03383e),
    ],
    HubPalette.lavender => const [
      Color(0xff261443),
      Color(0xff532791),
      Color(0xff30195f),
    ],
    HubPalette.midnight => const [
      Color(0xff060b20),
      Color(0xff20295c),
      Color(0xff0f1435),
    ],
  };
}

class _PalettePicker extends StatelessWidget {
  const _PalettePicker();

  @override
  Widget build(BuildContext c) {
    final store = c.state;
    Widget choice(HubPalette palette, double width) {
      final active = store.palette == palette;
      final color = palette.accent(c.night);
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: active ? color : c.p.outline,
          width: active ? 2 : 1,
        ),
      );
      return SizedBox(
        width: width,
        child: Semantics(
          checked: active,
          inMutuallyExclusiveGroup: true,
          child: Material(
            color: active ? c.p.primaryContainer : c.p.surface,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              onTap: () => store.setPalette(palette),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 10,
                ),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [palette.accent(false), palette.accent(true)],
                        ),
                      ),
                      child: SizedBox.square(
                        dimension: 25,
                        child: active
                            ? const MotionIcon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 19,
                              )
                            : null,
                      ),
                    ),
                    space8,
                    Expanded(
                      child: Text(
                        c.tr(palette.label),
                        style: style(
                          14,
                          weight: active ? 710 : 560,
                          color: active ? color : c.p.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).withIconMotion(selected: active),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(c.t('Warna tema', 'Theme colour'), style: style(19, weight: 700)),
        gap12,
        LayoutBuilder(
          builder: (c, box) {
            final min = 62 + 85 * c.scale;
            final columns = box.maxWidth >= 4 * min + 30
                ? 4
                : box.maxWidth >= 2 * min + 10
                ? 2
                : 1;
            final width = (box.maxWidth - (columns - 1) * 10) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final palette in HubPalette.values) choice(palette, width),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SoundOption extends StatelessWidget {
  const _SoundOption();

  @override
  Widget build(BuildContext c) {
    final store = c.state;
    void change(bool value) {
      store.setSounds(value);
      if (value) playChime(success: true);
    }

    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(
        c.t('Kesan bunyi', 'Sound effects'),
        style: style(16, weight: 640),
      ),
      subtitle: Text(
        c.t(
          'Nada lembut untuk roda, jawapan dan siulan Emberlyn.',
          'Soft tones for the wheel, answers and Emberlyn’s whistle.',
        ),
        style: style(14, color: c.p.onSurfaceVariant),
      ),
      value: store.sounds,
      inactiveThumbColor: c.p.onSurfaceVariant,
      onChanged: change,
    );
  }
}

class _ProfileMilestones extends StatelessWidget {
  const _ProfileMilestones();

  @override
  Widget build(BuildContext c) {
    final a = c.state.activity;
    final entries = [
      if (a.count > 0)
        (
          Icons.task_alt_rounded,
          c.t('${a.count}/4 modul', '${a.count}/4 modules'),
        ),
      if (a.attempts.isNotEmpty)
        (
          Icons.emoji_events_outlined,
          c.t(
            'Kuiz terbaik ${a.best}/${quiz.length}',
            'Best quiz ${a.best}/${quiz.length}',
          ),
        ),
      if (a.wins > 0)
        (
          Icons.bolt_rounded,
          c.t('${a.wins} kemenangan', a.wins == 1 ? '1 win' : '${a.wins} wins'),
        ),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          for (final (icon, label) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MotionIcon(icon, size: 17, color: c.p.primary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    style: style(13, weight: 650, color: c.p.primary),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext c) {
    final profile = c.state.profile;
    final name = profile?.displayName ?? 'PenggunaA';
    final hour = DateTime.now().hour;
    final (label, icon) = switch (hour) {
      >= 5 && < 12 => (
        c.t('Selamat pagi', 'Good morning'),
        Icons.wb_sunny_outlined,
      ),
      >= 12 && < 14 => (
        c.t('Selamat tengah hari', 'Good afternoon'),
        Icons.light_mode_outlined,
      ),
      >= 14 && < 19 => (
        c.t('Selamat petang', hour < 18 ? 'Good afternoon' : 'Good evening'),
        Icons.wb_twilight_rounded,
      ),
      _ => (c.t('Selamat malam', 'Good evening'), Icons.nightlight_round),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          if (profile == null)
            MotionIcon(icon, color: c.p.primary, size: 24)
          else
            StudentAvatar(avatar: profile.avatar, size: 34),
          space8,
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label, ',
                children: [
                  TextSpan(text: '$name!', style: style(27.6, weight: 820)),
                ],
              ),
              style: style(20.4, weight: 665),
            ),
          ),
        ],
      ),
    );
  }
}
