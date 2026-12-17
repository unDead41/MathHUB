part of 'main.dart';

const _royaleTitle = 'Zon Peluang Royale';

class _RoyaleInvite extends StatelessWidget {
  const _RoyaleInvite();

  @override
  Widget build(BuildContext c) {
    final compact = MediaQuery.sizeOf(c).width < 650 * c.scale;
    final accent = c.p.primary;
    return _SurfaceMotion(
      radius: 18,
      child: Material(
        color: c.p.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.p.outline),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('royale-invite'),
          onTap: () => c.go('/royale'),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: .11),
                  accent.withValues(alpha: .015),
                ],
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 22,
              vertical: 12,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: compact ? 52 : 88,
                  height: compact ? 54 : 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (!compact)
                        Positioned(
                          left: 0,
                          bottom: 2,
                          child: Transform.rotate(
                            angle: -.2,
                            child: _runner(3, 55),
                          ),
                        ),
                      Positioned(
                        right: 0,
                        child: _runner(0, compact ? 52 : 64),
                      ),
                    ],
                  ),
                ),
                space12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _royaleTitle,
                        style: style(compact ? 16 : 19, weight: 750),
                      ),
                      Text(
                        c.t(
                          '3 pusingan  •  Lawan AI atau kawan',
                          '3 rounds  •  Play against AI or friends',
                        ),
                        style: style(13, color: c.p.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                space8,
                if (!compact) ...[
                  Text(
                    c.t('Masuk arena', 'Enter arena'),
                    style: style(15, weight: 680, color: accent),
                  ),
                  space8,
                ],
                MotionIcon(
                  Icons.arrow_forward_rounded,
                  color: accent,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _runner(int index, double size) => Image.asset(
  'assets/art/royale_$index.png',
  width: size,
  height: size,
  excludeFromSemantics: true,
  filterQuality: FilterQuality.medium,
);

class RoyalePage extends StatefulWidget {
  const RoyalePage({super.key});
  @override
  State<RoyalePage> createState() => _RoyalePageState();
}

class _RoyalePageState extends State<RoyalePage> {
  int avatar = 0;
  final name = TextEditingController();
  final code = TextEditingController();
  bool friends = false;
  bool scanMode = false;
  bool invalidCode = false;
  String? inviteLink;
  RoyaleQr? invite;
  Timer? expiry;
  bool checking = false;
  bool unavailable = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final link = GoRouterState.of(context).uri.queryParameters['invite'];
    if (link == inviteLink) return;
    expiry?.cancel();
    inviteLink = link;
    checking = unavailable = false;
    invite = link == null ? null : RoyaleQr.parse(link);
    if (link == null) return;
    friends = true;
    scanMode = true;
    final remaining = invite?.until.difference(DateTime.now());
    if (remaining != null &&
        remaining > Duration.zero &&
        remaining <= RoyaleQr.lifetime) {
      expiry = Timer(remaining, () => setState(() {}));
    }
  }

  Future<void> joinQr() async {
    final invitation = invite;
    if (checking || invitation == null || invitation.expired) return;
    final db = context.state.client;
    setState(() {
      checking = true;
      unavailable = false;
    });
    String? room;
    try {
      if (db != null) room = await invitation.redeem(db);
    } catch (_) {
      room = null;
    }
    if (!mounted || invite != invitation) return;
    setState(() {
      checking = false;
      unavailable = room == null;
    });
    if (room != null &&
        !invitation.expired &&
        friends &&
        ModalRoute.isCurrentOf(context) == true) {
      start(joining: true, fromQr: room);
    }
  }

  @override
  void dispose() {
    expiry?.cancel();
    name.dispose();
    code.dispose();
    super.dispose();
  }

  void start({bool joining = false, String? fromQr}) {
    final c = context;
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = math.Random.secure();
    final room = !friends
        ? ''
        : joining
        ? fromQr ?? code.text.trim().toUpperCase()
        : List.generate(
            8,
            (_) => alphabet[random.nextInt(alphabet.length)],
          ).join();
    if (joining && !RegExp('^[$alphabet]{8}\$').hasMatch(room)) {
      setState(() => invalidCode = true);
      return;
    }
    FocusScope.of(c).unfocus();
    final english = c.en;
    final client = c.state.client;
    final config = jsonEncode({
      'room': room,
      'host': !joining,
      'english': c.en,
      'dark': c.night,
      'contrast': _highContrast(c),
      'reduce': MediaQuery.disableAnimationsOf(c),
      'sound': c.state.sounds,
      'palette': avatar,
      'accent': '#${c.p.primary.toARGB32().toRadixString(16).substring(2)}',
      'name': name.text.trim().isEmpty && !friends
          ? c.t('Anda', 'You')
          : name.text.trim(),
    });
    Navigator.of(c, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (route) => Scaffold(
          backgroundColor: navy,
          body: SafeArea(
            child: RoyaleView(
              options: config,
              client: client,
              room: room,
              english: english,
              onExit: () {
                if (route.mounted && ModalRoute.of(route)?.isCurrent == true) {
                  Navigator.of(route).pop();
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    final narrow = MediaQuery.sizeOf(c).width < 600 * c.scale;
    return PageBody(
      width: 970,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => c.go('/'),
            icon: const MotionIcon(Icons.arrow_back_rounded, size: 18),
            label: Text(c.t('Belajar', 'Learn')),
          ),
        ),
        gap8,
        _ChapterSurface(
          mobile: narrow,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: narrow ? 18 : 32,
              vertical: narrow ? 18 : 22,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.t('ARKED MATEMATIK', 'MATH ARCADE'),
                        style: style(
                          12,
                          weight: 750,
                          spacing: 1.3,
                          color: const Color(0xffffdc79),
                        ),
                      ),
                      gap8,
                      Text(
                        _royaleTitle,
                        style: style(
                          narrow ? 24 : 36,
                          weight: 780,
                          height: 1.1,
                          color: Colors.white,
                        ),
                      ),
                      gap8,
                      Text(
                        friends && inviteLink != null
                            ? c.t(
                                'Jemputan bilik melalui kod QR',
                                'QR room invitation',
                              )
                            : friends
                            ? c.t(
                                'Cipta bilik atau sertai kawan.',
                                'Create a room or join a friend.',
                              )
                            : c.t(
                                'Kalahkan 19 lawan AI untuk merebut mahkota.',
                                'Outplay 19 AI opponents to win the crown.',
                              ),
                        style: style(
                          narrow ? 13 : 16,
                          color: const Color(0xffedf4ff),
                        ),
                      ),
                    ],
                  ),
                ),
                space8,
                if (c.scale < 1.6 || !narrow)
                  _RoyaleSpotlight(avatar, narrow ? 82 : 140),
              ],
            ),
          ),
        ),
        gap16,
        LayoutBuilder(
          builder: (c, b) {
            final setup = _playerSetup(c);
            const rules = _RoundGuide();
            if (b.maxWidth < 740 * c.scale) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [setup, gap16, rules],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(flex: 11, child: setup),
                const Expanded(flex: 10, child: rules),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _playerSetup(BuildContext c) {
    final labels = [
      c.t('Kuning Kilat', 'Flash Yellow'),
      c.t('Sian Neon', 'Neon Cyan'),
      'Magenta Pop',
      c.t('Ungu Galaksi', 'Galaxy Purple'),
      c.t('Hijau Turbo', 'Turbo Green'),
      c.t('Oren Api', 'Blaze Orange'),
      c.t('Biru Royale', 'Royale Blue'),
      c.t('Merah Juara', 'Champion Red'),
      c.t('Kucing Malam', 'Midnight Cat'),
      c.t('Arnab Salji', 'Snow Bunny'),
      c.t('Beruang Madu', 'Honey Bear'),
      c.t('Dino Limau', 'Lime Dino'),
    ];
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: c.p.primary,
              selectedForegroundColor: c.p.onPrimary,
              minimumSize: const Size(48, 44),
            ),
            showSelectedIcon: false,
            selected: {friends},
            onSelectionChanged: (s) => setState(() {
              friends = s.first;
              if (!friends && inviteLink == null) scanMode = false;
            }),
            segments: [
              ButtonSegment(
                value: false,
                label: Text(c.t('Lawan AI', 'Play AI')),
              ),
              ButtonSegment(
                value: true,
                label: Text(
                  c.t('Main dengan kawan', 'Play with friends'),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          gap16,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                c.t('Pilih avatar', 'Choose an avatar'),
                style: style(19, weight: 730),
              ),
              Text(
                labels[avatar],
                style: style(13, weight: 650, color: c.p.primary),
              ),
            ],
          ),
          gap16,
          LayoutBuilder(
            builder: (c, b) {
              final width = (b.maxWidth - 24) / 4;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < labels.length; i++)
                    Semantics(
                      button: true,
                      selected: i == avatar,
                      label: labels[i],
                      child: Material(
                        color: c.p.primary.withValues(
                          alpha: i == avatar ? .11 : .035,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(
                            color: i == avatar ? c.p.primary : c.p.outline,
                            width: i == avatar ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: Key('royale-avatar-$i'),
                          onTap: () => setState(() => avatar = i),
                          child: SizedBox(
                            width: width,
                            height: width.clamp(54, 82).toDouble(),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                _runner(i, width.clamp(42, 75).toDouble()),
                                if (i == avatar)
                                  Positioned(
                                    right: 5,
                                    top: 5,
                                    child: MotionIcon(
                                      Icons.check_circle_rounded,
                                      color: c.p.primary,
                                      size: 16,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          gap24,
          TextField(
            key: const Key('royale-name'),
            controller: name,
            maxLength: 10,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            decoration: InputDecoration(
              labelText: c.t('Nama pemain', 'Player name'),
              hintText: friends
                  ? c.t('Nama samaran', 'Nickname')
                  : c.t('Anda', 'You'),
              prefixIcon: const MotionIcon(Icons.person_outline_rounded),
              suffixIcon: ValueListenableBuilder(
                valueListenable: name,
                builder: (c, value, _) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      '${value.text.characters.length}/10',
                      style: style(12, color: c.p.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
              counterText: '',
            ),
          ),
          gap16,
          if (!friends)
            FilledButton.icon(
              key: const Key('royale-start'),
              onPressed: () => start(),
              icon: const MotionIcon(Icons.play_arrow_rounded),
              label: Text(c.t('Mula bermain', 'Start game')),
            )
          else ...[
            if (inviteLink == null) ...[
              Text(
                c.t(
                  '2–20 pemain termasuk hos. Kongsi kod dengan kawan sahaja.',
                  '2–20 players including the host. Share the code only with friends.',
                ),
                style: style(13, color: c.p.onSurfaceVariant),
              ),
              gap12,
              FilledButton.icon(
                onPressed: () {
                  if (scanMode) setState(() => scanMode = false);
                  start();
                },
                icon: const MotionIcon(Icons.group_add_outlined),
                label: Text(c.t('Cipta bilik', 'Create room')),
              ),
              gap16,
            ],
            SegmentedButton<bool>(
              key: const Key('royale-join-mode'),
              showSelectedIcon: false,
              selected: {scanMode},
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: c.p.primary,
                selectedForegroundColor: c.p.onPrimary,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              ),
              onSelectionChanged: (s) {
                FocusScope.of(c).unfocus();
                setState(() => scanMode = s.first);
                if (!scanMode && inviteLink != null) c.go('/royale');
              },
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(
                    c.t('Masukkan kod bilik', 'Enter room code'),
                    textAlign: TextAlign.center,
                  ),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(
                    c.t('Imbas QR', 'Scan QR'),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            gap12,
            if (scanMode && inviteLink == null)
              RoyaleScanner(
                english: c.en,
                onScan: (value) {
                  if (mounted && friends && scanMode) {
                    c.go('/royale?invite=$value');
                  }
                },
              )
            else if (scanMode) ...[
              if (invite == null || invite!.expired)
                Text(
                  c.t(
                    'Kod QR tidak sah atau sudah tamat tempoh. Minta kod baharu daripada hos.',
                    'This QR code is invalid or has expired. Ask the host for a new one.',
                  ),
                  style: style(14, color: c.p.onSurfaceVariant),
                )
              else ...[
                if (unavailable) ...[
                  Text(
                    c.t(
                      'Jemputan tidak tersedia. Minta kod QR baharu daripada hos.',
                      'Invitation unavailable. Ask the host for a new QR code.',
                    ),
                  ),
                  gap12,
                ],
                FilledButton.icon(
                  key: const Key('royale-qr-join'),
                  onPressed: checking ? null : joinQr,
                  icon: const MotionIcon(Icons.qr_code_rounded),
                  label: Text(
                    checking
                        ? c.t('Menyemak jemputan…', 'Checking invitation…')
                        : c.t('Sertai bilik', 'Join room'),
                  ),
                ).withIconMotion(),
              ],
              gap8,
              TextButton(
                onPressed: checking ? null : () => c.go('/royale'),
                child: Text(c.t('Imbas semula', 'Scan again')),
              ),
            ] else ...[
              TextField(
                key: const Key('royale-code'),
                controller: code,
                autocorrect: false,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
                  LengthLimitingTextInputFormatter(8),
                ],
                onChanged: (_) {
                  if (invalidCode) setState(() => invalidCode = false);
                },
                onSubmitted: (_) => start(joining: true),
                decoration: InputDecoration(
                  labelText: c.t('Kod bilik', 'Room code'),
                  hintText: 'ABCD2345',
                  prefixIcon: const MotionIcon(Icons.tag),
                  errorText: invalidCode
                      ? c.t(
                          'Masukkan kod 8 aksara yang sah.',
                          'Enter a valid 8-character code.',
                        )
                      : null,
                ),
              ),
              gap12,
              OutlinedButton.icon(
                onPressed: () => start(joining: true),
                icon: const MotionIcon(Icons.login_rounded),
                label: Text(c.t('Sertai bilik', 'Join room')),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RoundGuide extends StatelessWidget {
  const _RoundGuide();
  @override
  Widget build(BuildContext c) {
    final rounds = [
      (
        Icons.route_rounded,
        c.t('Jambatan Bom', 'Bomb Bridge'),
        15,
        c.t(
          'Bandingkan pecahan petak selamat. Lari ke garisan penamat di atas.',
          'Compare safe tile fractions. Run to the finish line at the top.',
        ),
      ),
      (
        Icons.radar_rounded,
        c.t('Zon Laser', 'Laser Zones'),
        7,
        c.t(
          'Cari zon dengan peluang laser terendah. Peluang selamat ialah 1 − P(laser).',
          'Find the lowest laser risk. Your chance of safety is 1 − P(laser).',
        ),
      ),
      (
        Icons.emoji_events_outlined,
        c.t('Mesin Gacha Royale', 'Royale Gacha'),
        25,
        c.t(
          'Bandingkan rekod putaran. Berdiri di atas pad mesin dan kutip mahkota terbanyak.',
          'Compare spin histories. Stand on a machine pad and collect the most crowns.',
        ),
      ),
    ];
    return Paper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.t('Cara bermain', 'How to play'),
            style: style(19, weight: 730),
          ),
          for (final (icon, title, time, tip) in rounds) ...[
            gap16,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SymbolBadge(icon),
                space12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: style(16, weight: 700)),
                          Text(
                            '${time}s',
                            style: style(13, weight: 700, color: c.p.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(tip, style: style(14, color: c.p.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          gap16,
          const Divider(height: 1),
          gap16,
          Text(
            c.t(
              'Gerak dengan kayu bedik atau kekunci anak panah. Gunakan perisai sekali setiap permainan.',
              'Move with the joystick or arrow keys. Use your shield once per match.',
            ),
            style: style(13, weight: 580, color: c.p.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _RoyaleSpotlight extends StatelessWidget {
  const _RoyaleSpotlight(this.avatar, this.size);
  final int avatar;
  final double size;
  @override
  Widget build(BuildContext c) => CustomPaint(
    painter: const _RoyaleCrown(),
    child: SizedBox(
      width: size * 1.1,
      height: size,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: _runner(avatar, size * .79),
      ),
    ),
  );
}

class _RoyaleCrown extends CustomPainter {
  const _RoyaleCrown();
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / 140;
    canvas.save();
    canvas.scale(s);
    canvas.drawCircle(
      const Offset(77, 81),
      62,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x946adcff), Color(0x006adcff)],
        ).createShader(const Rect.fromLTWH(15, 19, 124, 124)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(20, 121, 114, 18),
      Paint()..color = const Color(0x6654d9ff),
    );
    canvas.drawOval(
      const Rect.fromLTWH(20, 121, 114, 18),
      Paint()
        ..color = const Color(0xff88edff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.translate(77, 22);
    canvas.rotate(-.12);
    final path = Path()
      ..moveTo(-19, 12)
      ..lineTo(-25, -12)
      ..lineTo(-10, -4)
      ..lineTo(0, -20)
      ..lineTo(10, -4)
      ..lineTo(25, -12)
      ..lineTo(19, 12)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffff59b), Color(0xffffcb32), Color(0xffff9019)],
        ).createShader(path.getBounds()),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xffffe9a1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-21, 9, 42, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xffffdc65),
    );
    canvas.drawCircle(
      const Offset(0, 1),
      4,
      Paint()..color = const Color(0xffed4853),
    );
    for (final p in const [Offset(-25, -12), Offset(0, -20), Offset(25, -12)]) {
      canvas.drawCircle(p, 3, Paint()..color = const Color(0xffffed91));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoyaleCrown oldDelegate) => false;
}
