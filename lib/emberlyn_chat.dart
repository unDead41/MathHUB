part of 'main.dart';

class _ChatShortcut extends StatelessWidget {
  const _ChatShortcut(this.location);
  final String location;

  @override
  Widget build(BuildContext c) {
    final module = location.startsWith('/lesson/')
        ? (int.tryParse(location.split('/')[2]) ?? 2) - 1
        : location == '/lab'
        ? 0
        : 1;
    final wide =
        c.scale <= 1.2 &&
        MediaQuery.sizeOf(c).width >= 1260 * math.max(1, c.scale);
    final label = c.t('Tanya Emberlyn', 'Ask Emberlyn');
    void open() => _openChat(c, unit: module);
    const icon = MotionIcon(Icons.forum_outlined, size: 21);
    return Padding(
      padding: EdgeInsets.only(right: wide ? 10 : 0),
      child: wide
          ? TextButton.icon(
              key: const Key('emberlyn-chat'),
              onPressed: open,
              style: TextButton.styleFrom(
                backgroundColor: c.p.primaryContainer,
                foregroundColor: c.p.primary,
                minimumSize: const Size(44, 42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: icon,
              label: Text(
                c.t('Tanya AI', 'Ask AI'),
                style: style(14, weight: 660),
              ),
            )
          : IconButton(
              key: const Key('emberlyn-chat'),
              tooltip: label,
              onPressed: open,
              icon: icon,
              color: c.p.primary,
            ).withIconMotion(),
    );
  }
}

// An Activity is replaced on every account transition. Its conversations and
// unsent drafts stay in memory only and are never part of the progress sync.
final _chatBooks = Expando<_ChatBook>();

class _Thread {
  _Thread(this.session);
  final ember.EmberlynSession session;
  String draft = '';
  String? pending;
  List<ember.EmberlynMessage> messages = [];
  String get title => messages.isEmpty ? pending ?? draft : messages.first.text;
}

class _ChatBook extends ChangeNotifier {
  final references = StudyReferences.device(online: kIsWeb, fullChat: kIsWeb);
  bool acceptedGPT = false;
  void onReply() => notifyListeners();
  final threads = <_Thread>[];
  int serial = 0;
  _Thread start(String? owner, List<Question> questions, int unit) {
    final tutor = ChapterTutor(
      () => questions,
      initialUnit: unit,
      references: references,
    );
    final thread = _Thread(
      tutor.start(owner ?? 'guest', 'chapter13-${++serial}'),
    );
    threads.insert(0, thread);
    if (threads.length > 6) threads.removeLast().session.close();
    return thread;
  }
}

Future<void> _openChat(
  BuildContext c, {
  int unit = 1,
  int? question,
  List<Question>? catalog,
}) {
  final active = c.state.activity;
  final chats = _chatBooks[active] ??= _ChatBook();
  final questions = catalog ?? c.state.questions ?? bank;
  // An empty panel can follow the learner into a different lesson. A bank
  // question starts a separate chat so an existing draft isn't overwritten.
  final empty =
      chats.threads.isNotEmpty && chats.threads.first.title.trim().isEmpty;
  if (empty) chats.threads.removeAt(0).session.close();
  if (question != null || empty || chats.threads.isEmpty) {
    chats.start(
      c.state.owner,
      questions,
      question == null ? unit : question ~/ 6,
    );
  }
  final duration = AppMotion.duration(c, const Duration(milliseconds: 220));
  return showGeneralDialog<void>(
    context: c,
    barrierDismissible: true,
    barrierLabel: c.t('Tutup perbualan', 'Close chat'),
    barrierColor: const Color(0x2511203f),
    transitionDuration: duration,
    pageBuilder: (context, _, _) {
      if (context.state.activity != active) {
        final route = ModalRoute.of(context);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (route != null && route.isActive) {
            route.navigator?.removeRoute(route);
          }
        });
        return const SizedBox.shrink();
      }
      return _ChatPanel(
        book: chats,
        unit: unit,
        question: question,
        questions: questions,
      );
    },
    transitionBuilder: (context, animation, _, child) {
      if (duration == Duration.zero) return child;
      final curve = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween(
            begin: MediaQuery.sizeOf(context).width < 600
                ? const Offset(0, .05)
                : const Offset(.09, 0),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

class _ChatPanel extends StatefulWidget {
  const _ChatPanel({
    required this.book,
    required this.unit,
    required this.questions,
    this.question,
  });
  final _ChatBook book;
  final int unit;
  final int? question;
  final List<Question> questions;
  @override
  State<_ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<_ChatPanel> {
  final input = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  final lastReply = GlobalKey();
  Rect? visibleArea;

  void _onViewport(Rect? value) {
    if (mounted && value != visibleArea) {
      setState(() => visibleArea = value);
    }
  }

  _Thread get thread => widget.book.threads.first;
  bool? replyEnglish;
  String? error, copied;
  String? get pending => thread.pending;
  bool get hybrid => widget.book.references.online;
  bool get gpt => hybrid && widget.book.references.fullChat;
  bool confirming = false;
  bool get busy => pending != null;

  @override
  void initState() {
    super.initState();
    widget.book.addListener(_refresh);
    final index = widget.question;
    input.text = thread.draft;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (index != null) {
        _send(
          context.t(
            'Terangkan jalan kerja soalan ${index + 1}.',
            'Explain the working for question ${index + 1}.',
          ),
        );
      } else if (thread.messages.isNotEmpty) {
        _reveal();
      }
    });
  }

  @override
  void dispose() {
    widget.book.removeListener(_refresh);
    input.dispose();
    focus.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
    _reveal(answer: true);
  }

  void _reveal({bool answer = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final target = lastReply.currentContext;
      if (answer &&
          target != null &&
          target.size!.height > scroll.position.viewportDimension) {
        Scrollable.ensureVisible(target);
      } else {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send(String prompt) async {
    final text = prompt.trim();
    if (text.isEmpty || busy || confirming) return;
    final current = thread;
    final book = widget.book;
    final en = replyEnglish ?? context.en;
    final typed = text == input.text.trim();
    // Never display a blocked prompt or add it to the conversation. Keep
    // any outstanding practice question active for the next student answer.
    final notice = ChapterTutor.studentNotice(text, english: en);
    if (notice != null) {
      if (typed) {
        input.clear();
        current.draft = '';
      }
      setState(() => error = notice);
      return;
    }
    if (gpt && StudyReferences.privateMessage(text)) {
      setState(
        () => error = context.t(
          'Buang butiran peribadi atau nombor panjang dahulu. Mesej ini belum dihantar.',
          'Remove personal details or long numbers first. This message has not been sent.',
        ),
      );
      return;
    }
    if (gpt && !book.acceptedGPT) {
      confirming = true;
      focus.unfocus();
      final consent = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: Text(c.t('Guna GPT-6 Luna?', 'Use GPT-6 Luna?')),
          content: Text(
            c.t(
              'Untuk berbual dengan GPT, mesej awak, bahan soalan yang berkaitan dan sehingga dua pertukaran mesej GPT terakhir dalam chat ini dihantar ke OpenAI.\n\nJangan kongsi nama penuh, sekolah, alamat atau nombor telefon. Pilih luar talian untuk kekalkan mesej pada peranti.',
              'Your message, relevant exercise details and up to two recent GPT exchanges from this chat go to OpenAI.\n\nDo not share your full name, school, address or phone number. Choose offline to keep messages on this device.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(c.t('Luar talian', 'Offline')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.t('Guna GPT', 'Use GPT')),
            ),
          ],
        ),
      );
      confirming = false;
      if (!mounted || consent == null || current != thread) return;
      book.acceptedGPT = consent;
      book.references.online = consent;
    }
    if (typed) {
      input.clear();
      current.draft = '';
    }
    setState(() {
      current.pending = text;
      error = null;
      copied = null;
    });
    _reveal();
    try {
      await current.session.ask(
        text,
        language: en ? ember.EmberlynLanguage.en : ember.EmberlynLanguage.ms,
      );
      current.messages = await current.session.history();
      current.pending = null;
      book.onReply();
    } catch (_) {
      current.pending = null;
      book.onReply();
      if (!mounted) return;
      if (typed && input.text.isEmpty) input.text = current.draft = text;
      setState(() {
        error = context.t(
          'Mesej gagal dihantar. Cuba lagi.',
          'Message failed. Try again.',
        );
      });
    }
  }

  void _select(_Thread target) {
    final list = widget.book.threads;
    if (thread != target && thread.title.trim().isEmpty) {
      list.removeAt(0).session.close();
    }
    list.remove(target);
    list.insert(0, target);
    input.text = target.draft;
    setState(() {
      copied = null;
      error = null;
    });
    _reveal();
  }

  void _newChat() {
    if (thread.title.trim().isEmpty) return;
    _select(
      widget.book.start(context.state.owner, widget.questions, widget.unit),
    );
  }

  Future<void> _clear() async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.t('Kosongkan perbualan?', 'Clear this chat?')),
        content: Text(
          c.t(
            'Semua mesej dan draf dalam perbualan ini akan dipadam.',
            'All messages and drafts in this chat will be deleted.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.t('Batal', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.t('Padam', 'Delete')),
          ),
        ],
      ),
    );
    if (clear != true || !mounted) return;
    widget.book.threads.removeAt(0).session.close();
    _select(
      widget.book.start(context.state.owner, widget.questions, widget.unit),
    );
  }

  Future<void> _copy(ember.EmberlynMessage message) async {
    try {
      final text = [
        message.text,
        for (final ref in message.references) ...[
          if (ref['excerpt'] case final String excerpt) excerpt,
          "${ref['title']} · ${ref['url']}",
        ],
      ].join('\n\n');
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) setState(() => copied = message.id);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = context.t(
            'Tidak dapat menyalin mesej.',
            'Could not copy message.',
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    final size = MediaQuery.sizeOf(c);
    final phone = size.width < 600;
    final insets = MediaQuery.viewInsetsOf(c);
    // Some web renderers already resize the entire Flutter view. Only reserve
    // what still falls outside the visible Safari viewport.
    final viewport = visibleArea;
    final hidden = viewport == null
        ? 0.0
        : math.max(0.0, size.height - viewport.height);
    final top = (viewport?.top ?? 0.0).clamp(0.0, hidden);
    final radius = phone ? BorderRadius.zero : BorderRadius.circular(24);
    final panel = Material(
      key: const Key('emberlyn-panel'),
      color: c.p.surface,
      elevation: phone ? 0 : 14,
      shadowColor: navy.withValues(alpha: .32),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (c, box) {
          final short = box.maxHeight < 370 * c.scale;
          final tiny = box.maxHeight < 190 * c.scale;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!tiny) _header(c),
              const Divider(),
              Expanded(
                // Measure the space left by the actual editor and keyboard.
                // A fixed allowance clips the send button at large text sizes.
                child: LayoutBuilder(
                  builder: (c, space) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: thread.messages.isEmpty && !busy
                            ? _ChatWelcome(send: _send)
                            : _conversation(c),
                      ),
                      if (error != null)
                        Semantics(
                          liveRegion: true,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: math.min(90, space.maxHeight),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              child: Text(
                                error!,
                                textAlign: TextAlign.center,
                                style: style(13, color: c.p.onSurface),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (thread.messages.isNotEmpty &&
                  !short &&
                  !busy &&
                  thread.messages.last.toJson()['noSuggestions'] != true)
                _followUps(c),
              _composer(c, short: short, tiny: tiny),
            ],
          );
        },
      ),
    );
    return ColoredBox(
      color: phone ? c.p.surface : Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: top,
            bottom: math.max(insets.bottom, hidden - top),
          ),
          child: phone
              ? SizedBox.expand(child: panel)
              : Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 420,
                      height: math.max(520, size.height * 2 / 3),
                      child: panel,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _header(BuildContext c) {
    final list = widget.book.threads;
    final compact = MediaQuery.sizeOf(c).width < 365;
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 10 : 16, 10, compact ? 2 : 6, 10),
      child: Row(
        children: [
          _ChatPortrait(compact ? 32 : 40),
          space8,
          Expanded(
            child: Semantics(
              label: 'Emberlyn (AI Assistant MathHUB) · GPT-6 Luna',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _EmberlynName(header: true),
                  Text(
                    'AI Assistant MathHUB',
                    style: style(12, color: c.p.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            key: const Key('chat-new'),
            onPressed: busy ? null : _newChat,
            tooltip: c.t('Chat baharu', 'New chat'),
            icon: const MotionIcon(Icons.add_comment_outlined, size: 20),
          ).withIconMotion(),
          PopupMenuButton<int>(
            enabled: !busy,
            key: const Key('chat-menu'),
            tooltip: c.t('Pilihan perbualan', 'Chat options'),
            icon: const MotionIcon(Icons.more_horiz_rounded),
            onSelected: (index) {
              if (index == -1) {
                _clear();
              } else {
                _select(list[index]);
              }
            },
            itemBuilder: (context) => [
              for (var i = 1; i < list.length; i++)
                PopupMenuItem(
                  value: i,
                  child: Row(
                    children: [
                      const MotionIcon(Icons.history_rounded, size: 18),
                      space8,
                      Expanded(
                        child: Text(
                          list[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: -1,
                enabled: thread.title.isNotEmpty,
                child: Row(
                  children: [
                    const MotionIcon(Icons.delete_outline_rounded, size: 18),
                    space8,
                    Flexible(
                      child: Text(c.t('Kosongkan perbualan', 'Clear chat')),
                    ),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            key: const Key('chat-close'),
            tooltip: c.t('Tutup', 'Close'),
            onPressed: () => Navigator.pop(c),
            icon: const MotionIcon(Icons.close_rounded),
          ).withIconMotion(),
        ],
      ),
    );
  }

  Widget _conversation(BuildContext c) {
    final messages = thread.messages;
    return SingleChildScrollView(
      key: const Key('chat-messages'),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final message in messages)
            if (message.isUser)
              _UserBubble(message.text)
            else
              Padding(
                key: message == messages.last
                    ? lastReply
                    : ValueKey(message.id),
                padding: const EdgeInsets.only(top: 12, bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _ChatPortrait(25),
                        space8,
                        Expanded(
                          child: message.source == 'mathhub.luna'
                              ? const _EmberlynName()
                              : Text('Emberlyn', style: style(13, weight: 690)),
                        ),
                        IconButton(
                          onPressed: () => _copy(message),
                          tooltip: copied == message.id
                              ? c.t('Disalin', 'Copied')
                              : c.t('Salin jawapan', 'Copy answer'),
                          icon: MotionIcon(
                            copied == message.id
                                ? Icons.check_rounded
                                : Icons.copy_outlined,
                            size: 16,
                          ),
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 36,
                          ),
                        ).withIconMotion(),
                      ],
                    ),
                    if (message.toJson()['aiTopic'] case final String label)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          message.toJson()['studyEnglish'] == true
                              ? 'On-device AI · $label'
                              : 'AI pada peranti · $label',
                          style: style(12, weight: 670, color: c.p.primary),
                        ),
                      ),
                    if (message.source == 'mathhub.chapter13' ||
                        (message.source == 'mathhub.hybrid' &&
                            message.toJson()['aiTopic'] == null))
                      Text(
                        c.t('Pada peranti', 'On device'),
                        style: style(12, weight: 670, color: c.p.primary),
                      ),
                    if (message.source == 'mathhub.luna')
                      Text(
                        message.toJson()['savedLuna'] == true
                            ? c.t('Disimpan dalam tab ini', 'Saved in this tab')
                            : message.references.isEmpty
                            ? c.t('Jawapan GPT', 'GPT response')
                            : c.t('Carian web', 'Web search'),
                        style: style(12, weight: 670, color: c.p.primary),
                      ),
                    if (message.toJson()['fallbackNotice']
                        case final String reason)
                      Text(
                        '$reason ${c.t('Jawapan daripada peranti.', 'Answered on device.')}',
                        style: style(12, color: c.p.onSurfaceVariant),
                      ),
                    const SizedBox(height: 4),
                    if (message.source != 'mathhub.luna' ||
                        message.references.isEmpty)
                      SelectionArea(
                        child: MathCopy(
                          message.text,
                          style: style(
                            14.5,
                            weight: 450,
                            height: 1.55,
                            color: c.p.onSurface,
                          ),
                        ),
                      ),
                    if (message.source == 'mathhub.luna') ...[
                      if (message.references.isNotEmpty)
                        SelectionArea(
                          child: Text.rich(
                            TextSpan(
                              text: message.text,
                              children: [
                                for (final ref in message.references)
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: _ReferenceCard(ref, inline: true),
                                  ),
                              ],
                            ),
                            style: style(
                              14.5,
                              weight: 450,
                              height: 1.55,
                              color: c.p.onSurface,
                            ),
                          ),
                        ),
                      Text(
                        c.t(
                          'AI boleh tersilap. Semak sumber atau tanya guru.',
                          'AI can make mistakes. Check the source or ask your teacher.',
                        ),
                        style: style(11.5, color: c.p.onSurfaceVariant),
                      ),
                    ] else
                      for (final ref in message.references) _ReferenceCard(ref),
                    if (message.toJson()['lookupFailed'] == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          c.t(
                            'Rujukan tidak tersedia. Jawapan daripada peranti.',
                            'Reference unavailable. Answered on device.',
                          ),
                          style: style(12, color: c.p.onSurfaceVariant),
                        ),
                      ),
                  ],
                ),
              ),
          if (pending case final text?) ...[
            _UserBubble(text),
            gap12,
            Text(
              gpt
                  ? c.t('Emberlyn sedang menaip…', 'Emberlyn is typing…')
                  : hybrid
                  ? c.t(
                      'Emberlyn sedang menyemak rujukan…',
                      'Emberlyn is checking references…',
                    )
                  : c.t('Emberlyn sedang berfikir…', 'Emberlyn is thinking…'),
              style: style(14, color: c.p.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Widget _followUps(BuildContext c) {
    final data = thread.messages.last.toJson();
    final en = replyEnglish ?? c.en;
    final next = (data['step'] as int? ?? 0) + 1;
    final item = data['item'] as int?;
    final tip = data['tip'] == null
        ? ('Petunjuk', 'Hint')
        : ('Tip lain', 'Another tip');
    final prompts = <Copy>[
      if (data['studyTopic'] != null) ...[
        if (data['shortAnswer'] == true)
          ('Penerangan penuh', 'Full explanation')
        else
          ('Ringkaskan', 'Short answer'),
        if (data['studyEnglish'] == true)
          ('Dalam BM', 'In Malay')
        else
          ('Dalam BI', 'In English'),
      ] else if (data['pending'] == true) ...[
        for (final letter in 'ABCD'.split('')) (letter, letter),
        tip,
        ('Jalan kerja', 'Show steps'),
      ] else if (data['help'] == true && item == null) ...[
        ('Tips belajar', 'Study tips'),
        ('Ruang sampel', 'Sample space'),
        ('Uji saya', 'Quiz me'),
      ] else if (data['tipTopic'] != null) ...[
        tip,
        ('Uji saya', 'Quiz me'),
      ] else if (data['example'] != null) ...[
        ('Contoh lain', 'Another example'),
        ('Beri tip', 'Give me a tip'),
        ('Uji saya', 'Quiz me'),
      ] else if (item != null) ...[
        if (data['tip'] != null) tip,
        if (next <= widget.questions[item].steps.length)
          ('Terangkan langkah $next', 'Explain step $next')
        else
          ('Jalan kerja', 'Show steps'),
        ('Soalan lain', 'Another question'),
      ] else if (data['dialog'] == true) ...[
        ('Terangkan lagi', 'Explain more'),
        ('Beri contoh', 'Give an example'),
        ('Ringkaskan', 'Summarize'),
      ] else ...[
        if (data['tip'] != null) tip,
        ('Beri contoh', 'Give an example'),
        ('Formula', 'Formula'),
        ('Uji saya', 'Quiz me'),
      ],
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        spacing: 6,
        children: [
          for (final prompt in prompts)
            OutlinedButton(
              onPressed: () {
                if (data['studyTopic'] != null &&
                    prompt.$1.startsWith('Dalam ')) {
                  setState(() => replyEnglish = prompt.$1 == 'Dalam BI');
                }
                _send(prompt.inLanguage(en));
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: c.p.outline),
                minimumSize: const Size(40, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(
                prompt.inLanguage(en),
                style: style(12.5, weight: 620),
              ),
            ),
        ],
      ),
    );
  }

  Widget _composer(BuildContext c, {required bool short, required bool tiny}) {
    final en = replyEnglish ?? c.en;
    return Padding(
      key: const ValueKey('chat-composer'),
      padding: EdgeInsets.fromLTRB(12, short ? 0 : 4, 12, short ? 4 : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!short)
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Tooltip(
                      message: hybrid
                          ? c.t('Guna luar talian sahaja', 'Use offline only')
                          : c.t('Guna GPT dalam talian', 'Use GPT online'),
                      child: TextButton(
                        key: const Key('chat-mode'),
                        style: TextButton.styleFrom(
                          backgroundColor: hybrid
                              ? c.p.primaryContainer
                              : c.p.surfaceContainerLow,
                          minimumSize: const Size(44, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: busy
                            ? null
                            : () {
                                focus.unfocus();
                                setState(
                                  () => widget.book.references.online = !hybrid,
                                );
                              },
                        child: Text(
                          gpt
                              ? 'GPT'
                              : hybrid
                              ? c.t('Hibrid', 'Hybrid')
                              : c.t('Luar talian', 'Offline'),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: style(12, weight: 690),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final lang in [false, true])
                  TextButton(
                    key: Key(lang ? 'chat-en' : 'chat-ms'),
                    isSemanticButton: true,
                    onPressed: () => setState(() => replyEnglish = lang),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(42, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      foregroundColor: en == lang
                          ? c.p.primary
                          : c.p.onSurfaceVariant,
                      backgroundColor: en == lang ? c.p.primaryContainer : null,
                    ),
                    child: Semantics(
                      selected: en == lang,
                      child: Text(
                        lang ? 'BI' : 'BM',
                        style: style(12, weight: 700),
                      ),
                    ),
                  ),
              ],
            ),
          if (!short) gap8,
          Row(
            key: const ValueKey('chat-input-row'),
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (tiny)
                IconButton(
                  onPressed: () => Navigator.pop(c),
                  tooltip: c.t('Tutup', 'Close'),
                  icon: const MotionIcon(Icons.close_rounded),
                ).withIconMotion(),
              Expanded(
                key: const ValueKey('chat-editor'),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.p.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: c.p.outline),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: chatInput(
                          TextField(
                            key: const Key('chat-input'),
                            autofocus: MediaQuery.sizeOf(c).width >= 900,
                            controller: input,
                            focusNode: focus,
                            onChanged: (v) => thread.draft =
                                ChapterTutor.isRestricted(v) ? '' : v,
                            onSubmitted: _send,
                            minLines: 1,
                            maxLines: short ? 1 : 4,
                            maxLength: 1000,
                            textInputAction: TextInputAction.send,
                            keyboardType: TextInputType.multiline,
                            decoration: InputDecoration(
                              hintText: c.t('Tanya Emberlyn…', 'Ask Emberlyn…'),
                              hintStyle: style(14, color: c.p.onSurfaceVariant),
                              hintMaxLines: 1,
                              counterText: '',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                            ),
                            style: style(15, weight: 480),
                          ),
                          _onViewport,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: input,
                          builder: (c, value, _) => IconButton.filled(
                            key: const Key('chat-send'),
                            tooltip: c.t('Hantar', 'Send'),
                            onPressed: busy || value.text.trim().isEmpty
                                ? null
                                : () => _send(value.text),
                            icon: const MotionIcon(
                              Icons.arrow_upward_rounded,
                              size: 21,
                            ),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(38, 38),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ).withIconMotion(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!short) ...[
            gap8,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MotionIcon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: c.p.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    gpt
                        ? c.t(
                            'GPT menerima mesej dan konteks ringkas. Elakkan butiran peribadi.',
                            'GPT receives messages and recent context. Avoid personal details.',
                          )
                        : hybrid
                        ? c.t(
                            'Jika tiada jawapan, kata kunci dihantar ke OpenAI. Elakkan maklumat peribadi.',
                            'If no answer is found, keywords go to OpenAI. Avoid personal details.',
                          )
                        : c.t(
                            'Mesej kekal dalam tab ini sehingga dimuat semula.',
                            'Messages stay in this tab until you reload.',
                          ),
                    style: style(11.5, color: c.p.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard(this.ref, {this.inline = false});
  final Map<String, dynamic> ref;
  final bool inline;

  Future<void> _open(BuildContext c, String value) async {
    final uri = Uri.parse(value);
    if (!isStudySource(uri)) {
      return;
    }
    try {
      if (await launchUrl(uri, webOnlyWindowName: '_blank')) return;
    } on Exception {
      // Keep the citation usable with popups blocked.
    }
    if (!c.mounted) return;
    showDialog<void>(
      context: c,
      builder: (context) => AlertDialog(
        title: Text(c.t('Pautan rujukan', 'Reference link')),
        content: SelectableText(value),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(c.t('Tutup', 'Close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    Widget link(String title, String target) => TextButton(
      onPressed: () => _open(c, target),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(36, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(title, style: style(12, weight: 670)),
    );
    if (inline) return link("${ref['title']}  ↗", ref['url'] as String);
    return Container(
      key: const Key('chat-reference'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: c.p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ref['cached'] == true
                ? c.t('Rujukan tersimpan', 'Saved reference')
                : c.t('Rujukan MathHUB', 'MathHUB reference'),
            style: style(12, color: c.p.onSurfaceVariant, weight: 650),
          ),
          if (ref['excerpt'] case final String excerpt) ...[
            gap8,
            SelectionArea(child: Text(excerpt, style: style(14, height: 1.45))),
          ],
          link("${ref['title']}  ↗", ref['url'] as String),
        ],
      ),
    );
  }
}

class _EmberlynName extends StatelessWidget {
  const _EmberlynName({this.header = false});
  final bool header;

  @override
  Widget build(BuildContext c) => FittedBox(
    alignment: Alignment.centerLeft,
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Emberlyn',
          key: header ? const Key('chat-brand-name') : null,
          style: style(header ? 17 : 13, weight: header ? 740 : 690),
        ),
        const SizedBox(width: 7),
        DecoratedBox(
          key: header ? const Key('chat-brand-model') : null,
          decoration: BoxDecoration(
            color: c.p.primaryContainer,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Text(
              'GPT-6 Luna',
              style: style(header ? 11 : 10.5, weight: 700, color: c.p.primary),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ChatPortrait extends StatelessWidget {
  const _ChatPortrait(this.size);
  final double size;
  @override
  Widget build(BuildContext c) => CircleAvatar(
    radius: size / 2,
    backgroundColor: const Color(0xffffe2df),
    child: ClipOval(
      child: OverflowBox(
        maxWidth: size * 1.4,
        maxHeight: size * 1.4,
        alignment: Alignment.topCenter,
        child: Image(
          image: const AssetImage('assets/art/emberlyn_front.png'),
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

class _UserBubble extends StatelessWidget {
  const _UserBubble(this.text);
  final String text;
  @override
  Widget build(BuildContext c) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      constraints: BoxConstraints(
        maxWidth: math.min(332, MediaQuery.sizeOf(c).width * .8),
      ),
      decoration: BoxDecoration(
        color: c.p.primaryContainer,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(17),
          topRight: Radius.circular(17),
          bottomLeft: Radius.circular(17),
          bottomRight: Radius.circular(4),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: SelectionArea(
        child: Text(text, style: style(14, weight: 530, color: c.p.onSurface)),
      ),
    ),
  );
}

class _ChatWelcome extends StatelessWidget {
  const _ChatWelcome({required this.send});
  final ValueChanged<String> send;
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, box) {
      final paired = box.maxWidth - 32 >= 330 * c.scale;
      final space = box.maxHeight - (paired ? 320 : 472) * c.scale;
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (space > 80) _illustration(c, space.clamp(80.0, 180.0)),
              _topics(c, paired),
              gap16,
            ],
          ),
        ),
      );
    },
  );

  Widget _illustration(BuildContext c, double height) => ExcludeSemantics(
    child: SizedBox(
      width: height * 1.7,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: height * .46,
            backgroundColor: c.p.primaryContainer,
          ),
          Align(
            alignment: const Alignment(-.82, -.24),
            child: Transform.rotate(
              angle: -.32,
              child: MotionIcon(
                Icons.casino_rounded,
                size: height * .19,
                color: c.p.primary,
              ),
            ),
          ),
          Align(
            alignment: const Alignment(.8, -.56),
            child: MotionIcon(
              Icons.auto_awesome_rounded,
              size: height * .19,
              color: const Color(0xffefad33),
            ),
          ),
          Align(
            alignment: const Alignment(.63, .44),
            child: MotionIcon(
              Icons.percent_rounded,
              size: height * .15,
              color: _unitAccent(c, 1),
            ),
          ),
          Image(
            image: const AssetImage('assets/art/emberlyn_front.png'),
            height: height,
          ),
        ],
      ),
    ),
  );

  Widget _topics(BuildContext c, bool paired) {
    final name = c.state.profile?.displayName.split(' ').first;
    final prompts = [
      (
        Icons.casino_outlined,
        c.t('Ruang sampel', 'Sample space'),
        c.t('Apa itu ruang sampel?', 'What is a sample space?'),
      ),
      (
        Icons.track_changes_rounded,
        c.t('Kebarangkalian', 'Probability'),
        c.t(
          'Macam mana nak kira kebarangkalian mendapat nombor genap pada dadu?',
          'What is the probability of rolling an even number on a die?',
        ),
      ),
      (
        Icons.pie_chart_outline_rounded,
        c.t('Pelengkap', 'Complements'),
        c.t(
          'Bagaimana cara mencari kebarangkalian pelengkap?',
          'How do I find the probability of a complement?',
        ),
      ),
      (
        Icons.edit_note_rounded,
        c.t('Uji saya', 'Quiz me'),
        c.t(
          'Uji saya dengan satu soalan.',
          'Quiz me with a practice question.',
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap16,
        Text(
          name == null
              ? c.t('Apa yang boleh saya bantu?', 'How can I help?')
              : c.t('Hai, $name!', 'Hello, $name!'),
          style: style(20, weight: 730),
          textAlign: TextAlign.center,
        ),
        gap8,
        Text(
          c.t(
            'Tanya dengan ayat sendiri. Kita boleh belajar langkah demi langkah.',
            'Ask in your own words. We can work through it together.',
          ),
          style: style(14, color: c.p.onSurfaceVariant, weight: 460),
          textAlign: TextAlign.center,
        ),
        gap16,
        LayoutBuilder(
          builder: (c, box) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, prompt) in prompts.indexed)
                  SizedBox(
                    width: paired ? (box.maxWidth - 8) / 2 : box.maxWidth,
                    child: Material(
                      clipBehavior: Clip.antiAlias,
                      color: Color.alphaBlend(
                        _unitAccent(c, i).withValues(alpha: .035),
                        c.p.surface,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: _unitAccent(c, i).withValues(alpha: .24),
                        ),
                      ),
                      child: InkWell(
                        key: Key('chat-topic-$i'),
                        onTap: () => send(prompt.$3),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: _unitAccent(
                                    c,
                                    i,
                                  ).withValues(alpha: .1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: MotionIcon(
                                  prompt.$1,
                                  color: _unitAccent(c, i),
                                  size: 18,
                                ),
                              ),
                              space8,
                              Expanded(
                                child: Text(
                                  prompt.$2,
                                  style: style(13, weight: 650),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).withIconMotion(),
                    ),
                  ),
              ],
            );
          },
        ),
        gap8,
        TextButton(
          key: const Key('chat-ai-example'),
          onPressed: () => send(
            c.t(
              'Kenapa bola jatuh ke tanah?',
              'Why do objects fall to the ground?',
            ),
          ),
          child: Text(
            c.t(
              'Kenapa bola jatuh ke tanah?',
              'Why do objects fall to the ground?',
            ),
            textAlign: TextAlign.center,
            style: style(13, weight: 630),
          ),
        ),
      ],
    );
  }
}
