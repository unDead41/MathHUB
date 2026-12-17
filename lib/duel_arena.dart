part of 'main.dart';

// The opponent has already committed to an answer. Nothing in the pre-answer
// animation (including the moving cursor) depends on which option it chose.
class _DuelArena extends StatelessWidget {
  const _DuelArena({
    required this.data,
    required this.thought,
    required this.selection,
    required this.reaction,
    required this.pick,
    required this.user,
    required this.bot,
    required this.round,
    required this.onChoiceShown,
  });

  final RoundData data;
  final Animation<double> thought, selection;
  final AnimationController reaction;
  final int? pick;
  final int user, bot, round;
  final VoidCallback onChoiceShown;

  @override
  Widget build(BuildContext c) {
    final profile = c.state.profile;
    final viewport = MediaQuery.sizeOf(c);
    final width = viewport.width;
    final compact = width < 600 * c.scale;
    final desktop = width >= 1090 * math.max(1, c.scale);
    // Shrink the desktop card without scaling down its text or the controls.
    const desktopFactor = .9;
    const edge = 12.0;
    final cardHeight = (viewport.height < 800 ? 156.0 : 180.0) * desktopFactor;
    final portrait = cardHeight - 2 * edge;
    final portraitInset = desktop ? portrait : 0.0;
    final correct = data.botChoice == data.item.correct;
    final botAnswer = data.item.choice(data.botChoice, c.en);
    final scale = c.scale;
    final roomForLetters = width >= 370 * scale;
    final name = profile?.displayName ?? c.t('Anda', 'You');
    final avatar = StudentAvatar(
      avatar: profile?.avatar ?? 0,
      size: compact ? 32 : 40,
    );
    final reduced = MediaQuery.disableAnimationsOf(c);
    final card = _ChapterSurface(
      child: Padding(
        key: const Key('duel-scoreboard'),
        padding: desktop
            ? const EdgeInsets.fromLTRB(24, edge, edge, edge)
            : EdgeInsets.symmetric(
                horizontal: compact ? 14 : 24,
                vertical: compact ? 10 : 14,
              ),
        child: AnimatedBuilder(
          animation: Listenable.merge([thought, selection]),
          builder: (c, _) {
            final thinking = !thought.isCompleted;
            final answering = thinking || pick == null;
            final t = answering ? thought.value : selection.value;
            final revealed = !answering && t >= .75;
            final unsure = thinking && t >= .34 && t < .72;
            final mood = answering
                ? (unsure
                      ? _Mood.unsure
                      : thinking
                      ? _Mood.think
                      : _Mood.ready)
                : (!revealed
                      ? _Mood.choose
                      : correct
                      ? _Mood.yes
                      : _Mood.oops);
            final letter = 'ABCD'[data.botChoice];
            final message = switch (mood) {
              _Mood.think => c.t('AI sedang berfikir…', 'AI is thinking…'),
              _Mood.unsure =>
                round.isOdd
                    ? c.t('Hmm… yang mana satu?', 'Hmm… which one?')
                    : c.t('Susah juga. Kira lagi…', 'Tricky! Let me check…'),
              _Mood.ready => c.t('Jawapan AI dikunci', 'AI answer locked'),
              _Mood.choose => c.t('AI memilih…', 'AI is choosing…'),
              _Mood.yes || _Mood.oops => c.t(
                'AI pilih $letter · $botAnswer',
                'AI chose $letter · $botAnswer',
              ),
            };
            final score = style(
              compact ? 21 : 26,
              weight: 790,
              color: Colors.white,
            );
            final label = style(
              compact ? 14 : 16,
              weight: 660,
              color: Colors.white,
            );
            final aiScore =
                bot - (pick != null && !revealed && correct ? 1 : 0);
            final player = Row(
              children: [
                avatar,
                space8,
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: label,
                  ),
                ),
                if (pick != null && roomForLetters) ...[
                  space8,
                  Text(
                    'ABCD'[pick!],
                    style: style(14, weight: 710, color: ice),
                  ),
                ],
                space8,
                Text('$user', style: score),
              ],
            );
            final badge = _EmberlynBadge(
              reaction: reaction,
              size: desktop
                  ? portrait
                  : compact
                  ? 32
                  : 40,
              onChoiceShown: revealed ? onChoiceShown : null,
              sad: mood == _Mood.oops,
              view: reduced ? _PetView.front : _opponentView(mood, t),
            );
            final opponent = Row(
              children: [
                Text('$aiScore', style: score),
                space8,
                if (revealed && roomForLetters) ...[
                  Text(letter, style: style(14, weight: 710, color: ice)),
                  space8,
                ],
                Expanded(
                  child: Text(
                    compact ? 'AI' : 'Emberlyn',
                    style: label,
                    textAlign: TextAlign.end,
                  ),
                ),
                if (desktop)
                  SizedBox(width: portraitInset)
                else ...[
                  space8,
                  badge,
                ],
              ],
            );
            final keyboard = _BotKeys(
              progress: reduced ? 1 : t,
              choice: answering || (reduced && !revealed)
                  ? null
                  : data.botChoice,
              thinking: thinking && !reduced,
              revealed: revealed,
              correct: correct,
            );
            final status = Row(
              children: [
                if (mood == _Mood.ready || revealed) ...[
                  MotionIcon(
                    !revealed
                        ? Icons.lock_rounded
                        : correct
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 17,
                    color: !revealed
                        ? ice
                        : correct
                        ? const Color(0xff75f9ca)
                        : const Color(0xffffb9a6),
                  ),
                  space8,
                ],
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      key: const Key('ai-reaction'),
                      style: label,
                    ),
                  ),
                ),
              ],
            );
            final panel = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: player),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 12 : 28,
                      ),
                      child: Text(
                        c.t('LAWAN', 'VS'),
                        semanticsLabel: c.t('lawan', 'versus'),
                        style: style(12, weight: 800, color: ice, spacing: 1),
                      ),
                    ),
                    Expanded(child: opponent),
                  ],
                ),
                Divider(
                  height: desktop ? 36 : 16,
                  endIndent: portraitInset,
                  color: const Color(0x38ffffff),
                ),
                Row(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, box) => box.maxWidth >= 485 * scale
                            ? Row(
                                children: [
                                  Expanded(child: status),
                                  space12,
                                  SizedBox(width: 216, child: keyboard),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  status,
                                  gap8,
                                  SizedBox(width: 224, child: keyboard),
                                ],
                              ),
                      ),
                    ),
                    if (desktop) SizedBox(width: portraitInset),
                  ],
                ),
              ],
            );
            if (!desktop) return panel;
            return Stack(
              alignment: Alignment.centerRight,
              children: [
                // Balance the left inset so that the score stays centred.
                Padding(
                  padding: const EdgeInsets.only(right: 24 - edge),
                  child: panel,
                ),
                badge,
              ],
            );
          },
        ),
      ),
    );
    if (!desktop) return card;
    // This panel only reports game state. The cursor must not trigger the
    // decorative icon animations or compete with Emberlyn's answer reaction.
    return FractionallySizedBox(
      widthFactor: desktopFactor,
      child: IgnorePointer(child: card),
    );
  }
}

// Turn through the intermediate portraits as Emberlyn weighs both sides.
_PetView _opponentView(_Mood mood, double t) {
  if (mood == _Mood.think || mood == _Mood.unsure) {
    final angle = (-2 * math.sin(2 * math.pi * t)).round();
    return _PetView.values[angle % _PetView.values.length];
  }
  if (mood == _Mood.choose) {
    final angle = (-2 * math.sin(math.pi * t / .75)).round();
    return _PetView.values[angle % _PetView.values.length];
  }
  return _PetView.front;
}

class _BotKeys extends StatelessWidget {
  const _BotKeys({
    required this.progress,
    required this.choice,
    required this.thinking,
    required this.revealed,
    required this.correct,
  });
  final double progress;
  final int? choice;
  final bool thinking, revealed, correct;

  @override
  Widget build(BuildContext c) {
    final choosing = choice != null;
    final selection = correct
        ? const Color(0xff86ffe1)
        : const Color(0xffffb9a6);
    final pressing = choosing && progress >= .65 && progress < .95;
    // Sweep across the four keys, then ease back to the sampled choice.
    final cursor = !choosing
        ? 1.5 - 1.5 * math.cos(progress * math.pi * 5)
        : progress < .42
        ? 3 * Curves.easeInOut.transform(progress / .42)
        : 3 +
              (choice! - 3) *
                  Curves.easeOutCubic.transform(
                    ((progress - .42) / .33).clamp(0, 1),
                  );
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Transform.scale(
                      scale: pressing && choice == i
                          ? 1 - .13 * math.sin((progress - .65) * math.pi / .30)
                          : 1,
                      child: Container(
                        alignment: Alignment.center,
                        height: 33,
                        decoration: BoxDecoration(
                          color: revealed && choice == i
                              ? selection
                              : (thinking || choosing && !revealed) &&
                                    cursor.round() == i
                              ? const Color(0x664ddbff)
                              : const Color(0x19ffffff),
                          border: Border.all(
                            color: revealed && choice == i
                                ? Colors.white
                                : const Color(0x55ffffff),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ABCD'[i],
                          key: revealed && choice == i
                              ? Key('ai-picked-$i')
                              : null,
                          textScaler: TextScaler.noScaling,
                          style: style(
                            14,
                            weight: 750,
                            color: revealed && choice == i
                                ? navy
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (choosing && progress < .87)
            Positioned(
              bottom: pressing ? -6 : -12,
              left: 0,
              right: 0,
              child: FractionallySizedBox(
                widthFactor: .25,
                alignment: Alignment(cursor / 1.5 - 1, 0),
                child: const MotionIcon(
                  Icons.touch_app_rounded,
                  color: Colors.white,
                  size: 25,
                  shadows: [
                    Shadow(blurRadius: 5, color: navy, offset: Offset(1, 2)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _Mood { think, unsure, ready, choose, yes, oops }
