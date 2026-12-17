part of 'main.dart';

typedef _PetView = EmberlynView;

enum _PetMood { watching, happy, angry, whistle, held, dizzy, sad }

class EmberlynAnswer extends Notification {
  const EmberlynAnswer(this.correct);
  final bool correct;
}

ImageProvider _petImage(_PetView view) {
  final original = AssetImage('assets/art/emberlyn_${view.name}.png');
  // WebKit can decode the original even when decoding at 320 px fails.
  // Choose the same provider here for both preloading and painting.
  if (kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) return original;
  return ResizeImage(original, width: 320);
}

// Some web decoders can display the original PNG but fail when asked to
// resize it. Keep the same pose and animation when retrying at native size.
Widget _petSprite(
  _PetView view, {
  double? size,
  ImageFrameBuilder? frameBuilder,
}) {
  final provider = _petImage(view);
  Image draw(ImageProvider image, {ImageErrorWidgetBuilder? onError}) => Image(
    image: image,
    width: size,
    height: size,
    fit: BoxFit.contain,
    gaplessPlayback: true,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    frameBuilder: frameBuilder,
    errorBuilder: onError,
  );
  return provider is ResizeImage
      ? draw(provider, onError: (_, _, _) => draw(provider.imageProvider))
      : draw(provider);
}

/// The score badge stays visible even when the floating pet is hidden.
class _EmberlynBadge extends StatefulWidget {
  const _EmberlynBadge({
    required this.reaction,
    required this.size,
    required this.view,
    required this.sad,
    this.onChoiceShown,
  });
  final double size;
  final AnimationController reaction;
  final _PetView view;
  final bool sad;
  final VoidCallback? onChoiceShown;

  @override
  State<_EmberlynBadge> createState() => _EmberlynBadgeState();
}

class _EmberlynBadgeState extends State<_EmberlynBadge> {
  @override
  void initState() {
    super.initState();
    if (widget.onChoiceShown != null) _notifyAfterFrame();
  }

  @override
  void didUpdateWidget(_EmberlynBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onChoiceShown == null && widget.onChoiceShown != null) {
      _notifyAfterFrame();
    }
  }

  // Follow the actual reveal frame, including when motion is disabled.
  void _notifyAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onChoiceShown?.call();
    });
  }

  @override
  Widget build(BuildContext c) {
    final face = _petSprite(widget.view, size: widget.size * 1.35);
    // Keep both feet and the hearts visible outside the portrait crop.
    final compact = widget.size <= 40;
    final size = compact ? widget.size + 12 : widget.size * .84;
    return Semantics(
      key: const Key('emberlyn-opponent'),
      label: 'Emberlyn',
      value: widget.onChoiceShown == null
          ? null
          : widget.sad
          ? c.t('Sedih', 'Sad')
          : c.t('Gembira', 'Happy'),
      image: true,
      child: CircleAvatar(
        radius: widget.size / 2,
        backgroundColor: const Color(0xffffdfdb),
        child: widget.onChoiceShown == null
            ? ClipOval(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxWidth: widget.size * 1.35,
                  maxHeight: widget.size * 1.35,
                  child: face,
                ),
              )
            : OverflowBox(
                alignment: compact ? Alignment.center : const Alignment(0, .66),
                minWidth: size,
                maxWidth: size,
                minHeight: size,
                maxHeight: size,
                child: _PetSprite(
                  key: Key(
                    widget.sad
                        ? 'emberlyn-opponent-sad'
                        : 'emberlyn-opponent-happy',
                  ),
                  motion: widget.reaction,
                  mood: widget.sad ? _PetMood.sad : _PetMood.happy,
                  size: size,
                  reduce: MediaQuery.disableAnimationsOf(c),
                  wave: false,
                  held: false,
                ),
              ),
      ),
    );
  }
}

/// Keep the router mounted when the student hides or restores the companion.
class _EmberlynLayer extends StatefulWidget {
  const _EmberlynLayer({
    required this.layout,
    required this.location,
    required this.dockLeft,
  });
  final Widget Function(bool docked) layout;
  final double? dockLeft;
  final String location;

  @override
  State<_EmberlynLayer> createState() => _EmberlynLayerState();
}

class _EmberlynLayerState extends State<_EmberlynLayer> {
  final pet = GlobalKey<_EmberlynPetState>();
  bool _moved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.state.showEmberlyn) _moved = false;
  }

  @override
  Widget build(BuildContext c) => NotificationListener<EmberlynAnswer>(
    onNotification: (answer) {
      final companion = pet.currentState;
      if (companion != null && !companion._dragging) {
        companion._react(answer.correct ? _PetMood.happy : _PetMood.sad);
      }
      return false;
    },
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.layout(
          c.state.showEmberlyn && widget.dockLeft != null && !_moved,
        ),
        if (c.state.showEmberlyn)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(c).bottom,
              ),
              child: _EmberlynPet(
                key: pet,
                location: widget.location,
                dockLeft: widget.dockLeft,
                onMoved: (value) => setState(() => _moved = value),
              ),
            ),
          ),
      ],
    ),
  );
}

class _EmberlynPet extends StatefulWidget {
  const _EmberlynPet({
    super.key,
    required this.location,
    required this.dockLeft,
    required this.onMoved,
  });
  final String location;
  final double? dockLeft;
  final ValueChanged<bool> onMoved;

  @override
  State<_EmberlynPet> createState() => _EmberlynPetState();
}

class _EmberlynPetState extends State<_EmberlynPet>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _trackingLimit = Duration(seconds: 10);
  static const _whistlePause = Duration(seconds: 7);
  final _tracking = clock.stopwatch();
  Timer? _trackingDeadline, _whistleBreak;
  Offset? _mousePosition;
  late final _motion = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _turn = AnimationController.unbounded(vsync: this);
  Timer? _breath, _glance;
  int _idleGesture = 0;
  final _random = math.Random();
  _PetMood _mood = _PetMood.watching;
  int _lookingAt = 0;
  Timer? _idle, _reaction, _tips, _dismiss;
  Future<String?>? _tip;
  String? _tipOwner;
  bool _tipEnglish = false;
  Offset? _position;
  Offset _grab = Offset.zero;
  bool _active = false, _reduce = false, _dragging = false;
  int _suggestion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.pointerRouter.addGlobalRoute(_watch);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    final owner = context.state.owner;
    final english = context.en;
    if (_tipOwner != owner) {
      _tipOwner = owner;
      _resetTips();
    }
    if (_tipEnglish != english) {
      _tipEnglish = english;
      if (_tip != null) _tip = _lookupTip(_suggestion - 1);
    }
    if (reduce != _reduce) {
      _pauseTracking();
      _mousePosition = null;
      _breath?.cancel();
      _glance?.cancel();
      _motion.stop();
      _faceFront();
      if (!reduce && _dragging && _active) _motion.repeat();
      if (_mood == _PetMood.watching) _scheduleIdle();
    }
    _reduce = reduce;
    didChangeAppLifecycleState(
      WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed,
    );
    if (_active &&
        !_reduce &&
        _mood == _PetMood.watching &&
        !_motion.isAnimating &&
        !(_breath?.isActive ?? false)) {
      _scheduleBreath(initial: true);
    }
  }

  @override
  void didUpdateWidget(_EmberlynPet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.location != oldWidget.location) {
      _resetTips();
      _scheduleIdle();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = _pageVisible(state) && TickerMode.valuesOf(context).enabled;
    if (_active == active) return;
    _active = active;
    if (active) {
      _scheduleBreath(initial: true);
      _scheduleIdle();
      _scheduleTip(first: true);
      for (final view in _PetView.values) {
        precacheImage(_petImage(view), context);
      }
    } else {
      _stop();
      setState(() {
        _mood = _PetMood.watching;
        _dragging = false;
        _tip = null;
      });
    }
  }

  void _stop() {
    _pauseTracking();
    _mousePosition = null;
    _whistleBreak?.cancel();
    _whistleBreak = null;
    _motion.stop();
    _faceFront();
    _breath?.cancel();
    _glance?.cancel();
    _idle?.cancel();
    _reaction?.cancel();
    _tips?.cancel();
    _dismiss?.cancel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.pointerRouter.removeGlobalRoute(_watch);
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    _turn.dispose();
    _motion.dispose();
    super.dispose();
  }

  // Short idle gestures with quiet gaps keep the ticker off between breaths.
  // Pointer movement can change the view without restarting the blink.
  void _scheduleBreath({bool initial = false}) {
    _breath?.cancel();
    if (!mounted || !_active || _reduce || _mood != _PetMood.watching) return;
    final pause = initial || _idleGesture == 0
        ? 690 + _random.nextInt(440)
        : 180 + _random.nextInt(170);
    _breath = Timer(Duration(milliseconds: pause), () {
      if (_mood != _PetMood.watching) return;
      setState(() => _idleGesture++);
      _motion.duration = Duration(
        milliseconds: _idleGesture.isOdd ? 2360 : 2680,
      );
      _motion.forward(from: 0).then((_) => _scheduleBreath());
    });
  }

  void _scheduleIdle({bool repeat = false}) {
    _idle?.cancel();
    if (!_active || _tracking.isRunning || _mood != _PetMood.watching) return;
    _idle = Timer(Duration(seconds: repeat ? 32 : 7), () {
      if (!_dragging &&
          _tip == null &&
          _mood == _PetMood.watching &&
          ModalRoute.isCurrentOf(context) == true) {
        _react(_PetMood.whistle);
        if (context.state.sounds) playWhistle();
      } else {
        _scheduleIdle();
      }
    });
  }

  void _resetTips() {
    _dismiss?.cancel();
    _tip = null;
    _suggestion = 0;
    _scheduleTip(first: true);
  }

  Future<String?> _lookupTip(int sequence) async {
    final message = await Chapter13Tips.lookup(
      location: widget.location,
      sequence: sequence,
      english: _tipEnglish,
      owner: _tipOwner,
    );
    return message.source == 'localKnowledge' ? message.text : null;
  }

  void _scheduleTip({bool first = false}) {
    _tips?.cancel();
    if (!_active) return;
    _tips = Timer(Duration(seconds: first ? 13 : 40 + _random.nextInt(21)), () {
      if (_mood == _PetMood.watching &&
          !_dragging &&
          MediaQuery.viewInsetsOf(context).bottom == 0 &&
          ModalRoute.isCurrentOf(context) == true) {
        final request = _lookupTip(_suggestion++);
        setState(() {
          _tip = request;
        });
        _dismiss?.cancel();
        _dismiss = Timer(const Duration(seconds: 8), _closeTip);
      }
      _scheduleTip(first: _suggestion == 0);
    });
  }

  void _closeTip() {
    _dismiss?.cancel();
    if (_tip != null) setState(() => _tip = null);
  }

  void _faceFront() {
    _lookingAt = 0;
    _turn.value = 0;
  }

  // Route via the nearest intermediate drawings, including across the back.
  // Reversals continue from the angle currently on screen.
  void _look(int eighths) {
    if (eighths == _lookingAt) return;
    _lookingAt = eighths;
    final current = _turn.value;
    var distance = (eighths - current + 4) % 8 - 4;
    if (distance == -4 && eighths > current) distance = 4;
    _turn.animateTo(
      current + distance,
      duration: Duration(milliseconds: (100 + 85 * distance.abs()).round()),
      curve: Curves.easeInOutSine,
    );
  }

  void _watch(PointerEvent event) {
    if (!_active || !mounted) return;
    final mouse = event.kind == PointerDeviceKind.mouse;
    if (mouse && event is PointerRemovedEvent) {
      _mousePosition = null;
      _pauseTracking();
      if (_mood == _PetMood.watching) {
        _look(0);
        _scheduleIdle();
      }
      return;
    }
    if (_dragging) return;
    if (event is! PointerDownEvent &&
        event is! PointerHoverEvent &&
        event is! PointerMoveEvent &&
        event is! PointerSignalEvent) {
      return;
    }
    if (event is PointerSignalEvent || event is PointerDownEvent) {
      _closeTip();
      if (_suggestion == 0) _scheduleTip(first: true);
    }
    // Remember the latest target even while a reaction owns the drawing.
    _mousePosition = mouse && !_reduce ? event.position : null;
    if (!mouse) _pauseTracking();
    if (_mood != _PetMood.watching) return;
    if (_mousePosition != null) {
      _followMouse();
      return;
    }
    _scheduleIdle();
    if (_reduce) return;
    _lookAt(event.position);
    _glance?.cancel();
    if (_lookingAt != 0) {
      _glance = Timer(const Duration(milliseconds: 1350), () => _look(0));
    }
  }

  void _pauseTracking() {
    _tracking.stop();
    _trackingDeadline?.cancel();
    _trackingDeadline = null;
  }

  void _followMouse() {
    final target = _mousePosition;
    if (target == null || !_active || _reduce || _whistleBreak != null) return;
    if (!_tracking.isRunning) {
      _glance?.cancel();
      _idle?.cancel();
      // Count time spent watching, across interruptions. Pointer events
      // update the target without postponing the deadline.
      _tracking.start();
      _trackingDeadline = Timer(_trackingLimit - _tracking.elapsed, () {
        _pauseTracking();
        _tracking.reset();
        _whistleBreak = Timer(_whistlePause, () {
          _whistleBreak = null;
          if (_mood == _PetMood.whistle) _resumeWatching();
        });
        _react(_PetMood.whistle);
        if (context.state.sounds) playWhistle();
      });
    }
    _lookAt(target);
  }

  void _lookAt(Offset position) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final d = box.globalToLocal(position) - _rect(box.size).center;
    final angle = math.atan2(d.dx, d.dy * .85) * 4 / math.pi;
    // A small dead band prevents jitter near the boundary between views.
    final gap = ((angle - _lookingAt + 4) % 8 - 4).abs();
    if (d.distance < 45) {
      _look(0);
    } else if (gap > .59) {
      _look(angle.round());
    }
  }

  void _react(_PetMood mood) {
    _pauseTracking();
    final resting = mood == _PetMood.whistle && _whistleBreak != null;
    final releasing = mood == _PetMood.dizzy && _mood == mood && !_dragging;
    final start = releasing && !_reduce ? _motion.value : 0.0;
    _motion.stop();
    if (resting && !_reduce) {
      _look(0);
    } else {
      _faceFront();
    }
    _breath?.cancel();
    _glance?.cancel();
    _reaction?.cancel();
    _idle?.cancel();
    _closeTip();
    setState(() => _mood = mood);
    final ms = _poseDuration(mood).inMilliseconds;
    final extraTurn = releasing && start > .8;
    _motion.duration = Duration(milliseconds: ms);
    if (!_reduce) {
      if (resting) {
        _motion.value = 0;
        _motion.repeat(period: _whistlePause ~/ 4);
      } else if (_dragging || extraTurn) {
        _motion.value = start;
        _motion.repeat();
      } else {
        _motion.forward(from: start);
      }
    }
    if (_dragging || resting) return;
    // On drop, finish the current turn without resetting stars or eyes.
    final remaining = (extraTurn ? 2 : 1) - start;
    _reaction = Timer(
      Duration(milliseconds: (ms * remaining).round()),
      _resumeWatching,
    );
  }

  void _resumeWatching() {
    // Answer feedback takes priority without restarting the seven seconds.
    if (_whistleBreak != null) {
      _react(_PetMood.whistle);
      return;
    }
    final wasWhistling = _mood == _PetMood.whistle;
    _motion.reset();
    setState(() => _mood = _PetMood.watching);
    _scheduleBreath();
    _followMouse();
    _scheduleIdle(repeat: wasWhistling);
  }

  // Store fractions of the available travel so resizing never loses the pet.
  Rect _travel(Size area) {
    final compact = widget.dockLeft != null;
    final top = compact ? 82.0 : 94.0;
    final bottom = compact ? 78.0 : 8.0;
    return Rect.fromLTRB(4, top, area.width - 4, area.height - bottom);
  }

  Rect _rect(Size area) {
    if (_position == null && widget.dockLeft != null) {
      return Rect.fromLTWH(widget.dockLeft!, 5, 54, 54);
    }
    final travel = _travel(area);
    final size = math.min(
      area.width < 600
          ? 74.0
          : area.width < 1100
          ? 90.0
          : 112.0,
      math.max(0.0, travel.shortestSide),
    );
    final x = _position?.dx ?? (area.width < 1100 ? 0 : 1);
    final y = _position?.dy ?? 1;
    return Rect.fromLTWH(
      travel.left + x * (travel.width - size),
      travel.top + y * (travel.height - size),
      size,
      size,
    );
  }

  void _move(LongPressMoveUpdateDetails event) {
    if (!_dragging) return;
    final box = context.findRenderObject()! as RenderBox;
    final area = box.size;
    final wasDocked = _position == null;
    final finger = box.globalToLocal(event.globalPosition);
    if (widget.dockLeft != null && finger.dy < 65) {
      if (!wasDocked) {
        setState(() => _position = null);
        widget.onMoved(false);
      }
      return;
    }
    final travel = _travel(area);
    if (wasDocked) {
      _position = Offset.zero;
      widget.onMoved(true);
      if (widget.dockLeft != null) _grab = _rect(area).size.center(Offset.zero);
    }
    final size = _rect(area).width;
    final p = finger - _grab - travel.topLeft;
    setState(() {
      _position = Offset(
        (p.dx / math.max(1, travel.width - size)).clamp(0, 1),
        (p.dy / math.max(1, travel.height - size)).clamp(0, 1),
      );
    });
    if (_mood == _PetMood.held) _react(_PetMood.dizzy);
  }

  void _drop() {
    if (!_dragging) return;
    _dragging = false;
    if (_suggestion == 0) _scheduleTip(first: true);
    _react(_mood == _PetMood.dizzy ? _PetMood.dizzy : _PetMood.happy);
  }

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, box) {
      final area = box.biggest;
      final rect = _rect(area);
      if (rect.width < 44 || area.height < 56) return const SizedBox.shrink();
      final label = switch (_mood) {
        _PetMood.happy => c.t('Gembira', 'Happy'),
        _PetMood.sad => c.t('Sedih', 'Sad'),
        _PetMood.angry => c.t('Marah', 'Angry'),
        _PetMood.whistle => c.t('Bersiul', 'Whistling'),
        _PetMood.dizzy => c.t('Pening', 'Dizzy'),
        _PetMood.held => c.t('Diangkat', 'Picked up'),
        _PetMood.watching => c.t('Memerhati', 'Watching'),
      };
      void happy() => _react(_PetMood.happy);
      void angry() => _react(_PetMood.angry);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: rect,
            child: Semantics(
              key: const Key('emberlyn-pet'),
              button: true,
              label: 'Emberlyn',
              value: label,
              hint: c.t(
                'Tekan dua kali untuk buat Emberlyn marah. Tekan lama dan seret untuk alih.',
                'Tap twice to make Emberlyn angry. Hold and drag to move.',
              ),
              onTap: happy,
              customSemanticsActions: {
                CustomSemanticsAction(
                  label: c.t('Usik Emberlyn', 'Tease Emberlyn'),
                ): angry,
              },
              child: MouseRegion(
                cursor: _dragging
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.grab,
                child: GestureDetector(
                  excludeFromSemantics: true,
                  behavior: HitTestBehavior.opaque,
                  onTap: happy,
                  onDoubleTap: angry,
                  onLongPressStart: (event) {
                    _dragging = true;
                    _grab = event.localPosition;
                    _react(_PetMood.held);
                  },
                  onLongPressMoveUpdate: _move,
                  onLongPressEnd: (_) => _drop(),
                  onLongPressCancel: _drop,
                  child: RepaintBoundary(
                    child: _PetSprite(
                      motion: _motion,
                      wave: _idleGesture % 4 == 1,
                      turn: _turn,
                      mood: _mood,
                      reduce: _reduce,
                      size: rect.width,
                      held: _dragging,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_tip != null && area.height > 290)
            FutureBuilder<String?>(
              key: ObjectKey(_tip),
              future: _tip,
              builder: (_, snapshot) => snapshot.hasData
                  ? _PetBubble(
                      area: area,
                      rect: rect,
                      message: snapshot.requireData!,
                      onClose: _closeTip,
                    )
                  : const SizedBox.shrink(),
            ),
        ],
      );
    },
  );
}

// Face drawings keep their exposure times. Positions use a 100-unit canvas.
enum _Face { smile, wave, laugh, open, frown, scowl, cry, spiral, whistle }

class _Pose {
  const _Pose(this.ms, this.face, {this.x = 0, this.lift = 0, this.tilt = 0});
  final int ms;
  final _Face face;
  final double x, lift, tilt;
}

const _poses = <_PetMood, List<_Pose>>{
  _PetMood.watching: [_Pose(0, _Face.smile)],
  _PetMood.held: [
    _Pose(140, _Face.open, tilt: -2, lift: 1),
    _Pose(210, _Face.open, tilt: -5, x: -1.4, lift: 2),
    _Pose(220, _Face.open, tilt: -3, x: -1, lift: .5),
    _Pose(170, _Face.open, tilt: 1, lift: -.7),
    _Pose(230, _Face.open, tilt: 5, x: 1.4, lift: .8),
    _Pose(240, _Face.open, tilt: 2, x: 1, lift: 1.7),
    _Pose(180, _Face.open, lift: .4),
  ],
  _PetMood.happy: [
    _Pose(80, _Face.smile, lift: -2),
    _Pose(80, _Face.open, lift: 6, tilt: -2),
    _Pose(90, _Face.laugh, lift: 13, tilt: -4),
    _Pose(160, _Face.laugh, lift: 16, tilt: -5),
    _Pose(80, _Face.laugh, lift: 13, tilt: -3),
    _Pose(80, _Face.open, lift: 6),
    _Pose(100, _Face.smile, lift: -1),
    _Pose(80, _Face.open, lift: 5, tilt: 2),
    _Pose(100, _Face.laugh, lift: 10, tilt: 4),
    _Pose(150, _Face.laugh, lift: 12, tilt: 5),
    _Pose(80, _Face.laugh, lift: 9, tilt: 4),
    _Pose(80, _Face.open, lift: 4, tilt: 2),
    _Pose(240, _Face.smile),
  ],
  _PetMood.angry: [
    _Pose(120, _Face.frown),
    _Pose(120, _Face.scowl, tilt: -3),
    _Pose(90, _Face.scowl, x: -3, tilt: -4),
    _Pose(90, _Face.scowl, x: 3, tilt: 3),
    _Pose(90, _Face.scowl, x: -3, tilt: -3),
    _Pose(90, _Face.scowl, x: 3, tilt: 3),
    _Pose(90, _Face.scowl, x: -2, tilt: -2),
    _Pose(90, _Face.scowl, x: 2, tilt: 2),
    _Pose(160, _Face.scowl, lift: -1),
    _Pose(380, _Face.scowl, tilt: -2),
    _Pose(240, _Face.frown),
    _Pose(90, _Face.smile),
  ],
  _PetMood.sad: [
    _Pose(180, _Face.frown, tilt: -1, lift: -.4),
    _Pose(150, _Face.frown, tilt: -3, lift: -1.2),
    _Pose(150, _Face.cry, tilt: -5, x: -.6, lift: -1.8),
    _Pose(160, _Face.cry, tilt: -6, x: -1, lift: -.3),
    _Pose(160, _Face.cry, tilt: -7, x: -1.5, lift: -1.7),
    _Pose(160, _Face.cry, tilt: -6, x: -1, lift: -.4),
    _Pose(160, _Face.cry, tilt: -5, x: -.8, lift: -1.7),
    _Pose(160, _Face.cry, tilt: -4, lift: -.7),
    _Pose(250, _Face.frown, tilt: -2, lift: -1),
    _Pose(220, _Face.frown, tilt: .8, lift: .5),
  ],
  _PetMood.dizzy: [
    _Pose(120, _Face.spiral, tilt: -4, x: -2),
    _Pose(120, _Face.spiral, tilt: -9, x: -4),
    _Pose(120, _Face.spiral, tilt: -6, x: -3),
    _Pose(120, _Face.spiral),
    _Pose(120, _Face.spiral, tilt: 6, x: 3),
    _Pose(120, _Face.spiral, tilt: 9, x: 4),
    _Pose(120, _Face.spiral, tilt: 5, x: 2),
    _Pose(120, _Face.spiral),
    _Pose(120, _Face.spiral, tilt: -4, x: -2),
    _Pose(120, _Face.spiral, tilt: -6, x: -3),
    _Pose(120, _Face.spiral, tilt: -3),
    _Pose(120, _Face.spiral, tilt: 2),
    _Pose(150, _Face.spiral, tilt: 4),
    _Pose(160, _Face.spiral),
  ],
  _PetMood.whistle: [
    _Pose(160, _Face.whistle),
    _Pose(160, _Face.whistle, tilt: -2),
    _Pose(160, _Face.whistle, lift: 1, tilt: -3),
    _Pose(160, _Face.whistle, lift: 2, tilt: -2),
    _Pose(160, _Face.whistle, lift: 1),
    _Pose(160, _Face.whistle),
    _Pose(160, _Face.whistle, tilt: 2),
    _Pose(160, _Face.whistle, lift: 1, tilt: 3),
    _Pose(160, _Face.whistle, lift: 2, tilt: 2),
    _Pose(160, _Face.whistle, lift: 1, tilt: 1),
    _Pose(160, _Face.whistle),
    _Pose(190, _Face.whistle),
  ],
};

Duration _poseDuration(_PetMood mood) => Duration(
  milliseconds: _poses[mood]!.fold<int>(0, (sum, pose) => sum + pose.ms),
);

class _PetSprite extends StatelessWidget {
  const _PetSprite({
    super.key,
    required this.motion,
    required this.wave,
    this.turn,
    required this.mood,
    required this.size,
    required this.reduce,
    required this.held,
  });
  final AnimationController motion;
  final bool wave;
  final AnimationController? turn;
  final _PetMood mood;
  final double size;
  final bool reduce, held;

  @override
  Widget build(BuildContext c) {
    final directPaint =
        MediaQuery.sizeOf(c).shortestSide < 600 ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: held && !reduce ? 7.0 : 0.0),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 190),
      curve: Curves.easeOutCubic,
      builder: (context, pickup, _) => AnimatedBuilder(
        animation: Listenable.merge([motion, turn]),
        builder: (context, _) => _draw(pickup, directPaint),
      ),
    );
  }

  (_Pose, int, double) _sample(double progress) {
    final frames = _poses[mood]!;
    if (reduce) {
      final index = frames.length ~/ 3;
      return (
        frames[index],
        index,
        mood == _PetMood.sad ? .5 : index / frames.length,
      );
    }
    if (mood == _PetMood.watching) {
      final breath = math.pow(math.sin(math.pi * progress), 2).toDouble();
      final pose = _Pose(
        0,
        wave ? _Face.wave : _Face.smile,
        tilt: (wave ? 5.0 : -3.8) * breath * math.sin(progress * math.pi * 2),
        lift: 2.9 * breath,
      );
      return (pose, 0, progress);
    }
    var ms = progress * motion.duration!.inMilliseconds;
    var index = 0;
    while (index < frames.length - 1 && ms >= frames[index].ms) {
      ms -= frames[index++].ms;
    }
    final fraction = ms / frames[index].ms;
    final phase = mood == _PetMood.sad || mood == _PetMood.angry
        ? (index + fraction) / frames.length
        : progress;
    return (_inBetween(frames, index, fraction), index, phase);
  }

  // Sample the same pose curve at two delays. A short ribbon changes
  // direction before the heavy curls; the skirt flares as the feet land.
  // Sampling by elapsed time keeps the response identical at 30 and 60 fps.
  EmberlynDrape _follow(_Pose pose, double t, double turning) {
    final ms = motion.duration?.inMilliseconds ?? 2360;
    _Pose behind(int delay) => _sample(math.max(0.0, t - delay / ms)).$1;
    final near = behind(65), far = behind(145);
    double drift(_Pose prev) => prev.x - pose.x + .68 * (pose.tilt - prev.tilt);
    final trailing = drift(far), leading = drift(near);
    final rise = pose.lift - far.lift;
    final settle = Curves.easeInOut.transform(
      ((1 - t) * ms / 135).clamp(0.0, 1.0),
    );
    final beat = 2 * math.pi * t;
    final breeze = math.sin(beat) * math.sin(math.pi * t);
    final ripple = math.sin(beat * 2) * math.sin(math.pi * t);
    final energy = switch (mood) {
      _PetMood.sad => .65,
      _PetMood.whistle || _PetMood.held => 1.55,
      _PetMood.watching => wave ? 1.3 : .95,
      _ => 1.0,
    };
    final sway = energy * (1.8 * breeze + .65 * ripple);
    final lift = .24 * rise + .15 * (pose.lift - near.lift);
    final flare =
        .24 * math.max(-rise, 0.0) +
        .11 * math.max(pose.lift, 0.0) +
        .65 * ripple.abs() * energy;
    final recoil = 2 * near.lift - pose.lift - far.lift;
    double limit(double v, double max) => v.clamp(-max, max) * settle;
    return (
      swing: limit(.91 * trailing + sway, 5.6) - 2.2 * turning,
      fall: limit(lift + energy * .85 * ripple, 3.8),
      flutter:
          limit(.55 * leading + .19 * rise + 1.35 * energy * ripple, 3.2) -
          .8 * turning,
      spread: limit(flare, 3.6),
      skirt: limit(.48 * leading + .45 * sway, 1.75) - .6 * turning,
      bounce: limit(-.17 * recoil + .48 * ripple - .1 * leading, 1.15),
    );
  }

  Widget _draw(double pickup, bool directPaint) {
    final progress = motion.value;
    final (pose, index, phase) = _sample(progress);
    final watching = mood == _PetMood.watching;
    final views = _PetView.values;
    final rotation = turn?.value ?? 0.0;
    final view = views[rotation.round() % views.length];
    final turning = turn?.isAnimating == true
        ? (turn!.velocity / 12).clamp(-1.0, 1.0)
        : 0.0;
    // The side drawings have off-centre shoes. Shift the pivot continuously
    // as she turns and soften the knees while transferring her weight.
    final shift = watching ? -4 * math.sin(rotation * math.pi / 4) : 0.0;
    final drape = reduce ? null : _follow(pose, progress, turning);
    final image = _petSprite(
      view,
      frameBuilder: (_, child, frame, _) {
        // The frame key belongs below Image. Replacing the Image element
        // while a new expression loads used to leave only the eyes and limbs.
        final decoded = child is RawImage ? child.image : null;
        Widget body = child;
        if (drape != null && decoded != null) {
          body = CustomPaint(
            painter: EmberlynMotion(
              decoded,
              view,
              drape,
              directPaint: directPaint,
            ),
          );
          if (view == _PetView.front) {
            body = ClipPath(clipper: const _SkirtHem(), child: body);
          }
        }
        return CustomPaint(
          key: ValueKey('emberlyn-${mood.name}-$index'),
          foregroundPainter: decoded == null
              ? null
              : _PetExpression(
                  mood,
                  view,
                  pose.face,
                  phase,
                  articulated: !reduce && view == _PetView.front,
                  airborne: (pickup / 7).clamp(0.0, 1.0),
                ),
          child: body,
        );
      },
    );
    // Leave room for the hearts above the smaller app-bar drawing.
    final lift = reduce || watching
        ? 0.0
        : (pose.lift + pickup) / (size <= 54 ? 225 : 100);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: const Alignment(0, .92),
            child: Container(
              width: size * (.55 - lift),
              height: size * .07,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x49371433),
                    blurRadius: size * .052,
                  ),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: reduce
                ? Offset.zero
                : Offset((pose.x + shift) * size / 100, -lift * size),
            child: Transform.rotate(
              alignment: watching ? Alignment.bottomCenter : Alignment.center,
              angle: reduce ? 0 : (pose.tilt + 3.2 * turning) * math.pi / 180,
              child: Transform.scale(
                alignment: Alignment.bottomCenter,
                scaleX: 1,
                scaleY: watching && !reduce
                    ? 1 + pose.lift / 100 - .024 * turning.abs()
                    : 1,
                child: image,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Pose centres are the keyframes. Ease through adjacent poses, keeping
  // the two jump peaks and the phone's travel limit even on slow displays.
  static _Pose _inBetween(List<_Pose> frames, int index, double fraction) {
    const rest = _Pose(0, _Face.smile);
    _Pose at(int i) => i < 0 || i >= frames.length ? rest : frames[i];
    final left = fraction < .5 ? index - 1 : index;
    final a = at(left - 1), b = at(left), c = at(left + 1), d = at(left + 2);
    final span = (b.ms + c.ms) / 2;
    final u =
        (fraction < .5 ? b.ms / 2 + fraction * c.ms : (fraction - .5) * b.ms) /
        span;
    double blend(double Function(_Pose) read) {
      final start = read(b), end = read(c);
      final change = end - start;
      if (change == 0) return start;
      // Stop at extrema. Match the incoming and outgoing slopes elsewhere.
      final before = b.ms == 0 ? 0.0 : (start - read(a)) / ((a.ms + b.ms) / 2);
      final after = c.ms == 0 ? 0.0 : (read(d) - end) / ((c.ms + d.ms) / 2);
      final slope = change / span;
      double tangent(double other) =>
          other * slope <= 0 ? 0 : 2 * other * slope / (other + slope);
      return start +
          change * u * u * (3 - 2 * u) +
          span * u * (1 - u) * ((1 - u) * tangent(before) - u * tangent(after));
    }

    return _Pose(
      frames[index].ms,
      frames[index].face,
      x: blend((p) => p.x),
      lift: blend((p) => p.lift),
      tilt: blend((p) => p.tilt),
    );
  }
}

// Separate the shoes from the original sprite along the underside of the
// skirt. The original hair tips on either side stay in front of the legs.
class _SkirtHem extends CustomClipper<Path> {
  const _SkirtHem();

  @override
  Path getClip(Size size) {
    final u = size.width / 100;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(59 * u, size.height)
      ..lineTo(59 * u, 81.2 * u)
      ..quadraticBezierTo(48 * u, 84.7 * u, 37.4 * u, 81.2 * u)
      ..lineTo(37.4 * u, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_SkirtHem oldClipper) => false;
}

/// The PNG stays intact. Draw moving limbs and details in its own coordinates.
class _PetExpression extends CustomPainter {
  const _PetExpression(
    this.mood,
    this.view,
    this.face,
    this.t, {
    this.articulated = false,
    this.airborne = 0,
  });
  final _Face face;
  final _PetMood mood;
  final _PetView view;
  final double t;
  final bool articulated;
  final double airborne;

  // The two feet have independent timing. During a jump the trailing leg
  // bends further; when lifted, the legs swing in opposite directions.
  void _feet(Canvas canvas) {
    final cycle = t * 2 * math.pi;
    final beat = math.sin(cycle);
    final envelope = math.sin(math.pi * t);
    final outline = Paint()
      ..color = const Color(0xff34080c)
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = .72
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(37.4, 81.3)
        ..quadraticBezierTo(48, 84.6, 59, 81.3)
        ..lineTo(59, 86.8)
        ..quadraticBezierTo(48, 89.5, 37.4, 86.8)
        ..close(),
      Paint()..color = const Color(0xff75091a),
    );
    for (final side in [-1, 1]) {
      final stride = side * beat;
      final jump = math.max(0.0, stride);
      final tap = math.max(0.0, side * math.sin(cycle * 3));
      final (angle, bend) = switch (mood) {
        _PetMood.happy => (.14 * beat.abs() + .23 * jump, 3.4 * jump * jump),
        _PetMood.held => (.16 * airborne + .22 * stride, 2.8 * jump),
        _PetMood.dizzy => (.15 * airborne + .19 * stride, 2.2 * jump),
        _PetMood.angry => (
          .08 * envelope,
          side == 1 ? 2.5 * tap * envelope : 0.0,
        ),
        _PetMood.whistle => (.07 * tap, 1.7 * tap * tap),
        _PetMood.watching when face == _Face.wave => (
          .09 * jump,
          1.4 * jump * jump,
        ),
        _ => (0.0, 0.0),
      };
      canvas.save();
      canvas.translate(48.2 + 5.6 * side, 82);
      if (side == 1) canvas.scale(-1, 1);
      canvas.rotate(angle);
      final sole = 12.9 - bend;
      final leg = Path()
        ..moveTo(-4.45, -.3)
        ..lineTo(4, .4)
        ..lineTo(3.3, sole - 3)
        ..cubicTo(3.1, sole + 1.1, -3.1, sole + 1.1, -3.55, sole - 3.1)
        ..close();
      canvas.drawPath(
        leg,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff744137), Color(0xffac7560), Color(0xff704032)],
          ).createShader(leg.getBounds()),
      );
      canvas.drawPath(leg, outline);
      canvas.translate(-.12, sole - 3.4);
      canvas.rotate(-.45 * angle);
      final shoe = Path()
        ..moveTo(-3.5, -.9)
        ..quadraticBezierTo(0, 1.2, 3.35, -.9)
        ..cubicTo(3.5, 5.2, -3.4, 5.2, -3.5, -.9)
        ..close();
      canvas.drawPath(shoe, Paint()..color = const Color(0xff603324));
      canvas.drawPath(shoe, outline);
      final strap = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2.05, -1.7, 4.1, 3.0),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(strap, Paint()..color = const Color(0xff995c43));
      canvas.drawRRect(strap, outline);
      canvas.drawLine(const Offset(-2, -.2), const Offset(2, -.2), outline);
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(37.3, 81.15)
        ..quadraticBezierTo(48, 84.85, 59.1, 81.15),
      outline,
    );
  }

  // Each view uses the same 100-unit registration as the supplied sprite.
  // The lids close over the eyes while the hair and cheeks stay in place.
  void _blink(Canvas canvas) {
    if (view.rear) return;
    final blinkAt = switch (mood) {
      _PetMood.held => .68,
      _PetMood.sad => .6,
      _PetMood.angry => .89,
      _ => .42,
    };
    final close = (1.0 - (t - blinkAt).abs() / .055).clamp(0.0, 1.0);
    if (close <= 0) return;
    final amount = Curves.easeOut.transform(close);
    void lid(double x, double y, double width, double height) {
      final eye = view.register(x, y);
      x = eye.dx;
      y = eye.dy;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(width, height);
      canvas.clipRect(Rect.fromLTRB(-1.1, -1.2, 1.1, -1.2 + 3.25 * amount));
      canvas.drawOval(
        const Rect.fromLTWH(-1.07, -1.11, 2.14, 2.22),
        Paint()..color = const Color(0xffffdfcc),
      );
      canvas.restore();
      final line = y + height * (amount * 3.25 - 1.2).clamp(-.92, .46);
      canvas.drawPath(
        Path()
          ..moveTo(x - width * .78, line)
          ..quadraticBezierTo(
            x,
            line + (amount - .5) * 5,
            x + width * .78,
            line,
          ),
        Paint()
          ..color = const Color(0xff48101a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..strokeCap = StrokeCap.round,
      );
    }

    switch (view) {
      case _PetView.front:
        lid(37.8, 42.1, 6.35, 5.7);
        lid(58.6, 41.7, 6.35, 5.7);
      case _PetView.left:
        lid(32, 43.7, 4.6, 6.2);
      case _PetView.right:
        lid(64, 43.7, 4.6, 6.2);
      case _PetView.frontLeft:
        lid(31.4, 42, 3.5, 5.8);
        lid(46.4, 42, 6, 5.8);
      case _PetView.frontRight:
        lid(53.6, 42, 6, 5.8);
        lid(68.1, 42, 3.5, 5.8);
      case _PetView.backRight:
      case _PetView.backLeft:
      case _PetView.back:
        break;
    }
  }

  // Sleeves and mitts pivot at the two shoulders. Keep the badge, ribbon
  // and hem fixed, and reveal the dark hair behind the resting hands.
  void _arms(Canvas canvas) {
    final beat = math.sin(math.pi * t);
    final wave = math.sin(4 * math.pi * t);
    final lift = switch (mood) {
      _PetMood.happy => 1.76 * math.pow(math.sin(2 * math.pi * t), 2),
      _PetMood.dizzy => .84 * beat + .28 * wave,
      _PetMood.angry => (.35 + .16 * math.cos(12 * math.pi * t)) * beat,
      _PetMood.held => .62 * airborne + .24 * wave,
      _PetMood.sad when articulated => .16 * beat,
      _PetMood.watching => .19 * beat * beat,
      _PetMood.whistle => (.23 + .1 * math.sin(6 * math.pi * t)) * beat,
      _ => 0.0,
    };
    if (lift.abs() < .01) return;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff38090f)
      ..strokeWidth = .76
      ..strokeJoin = StrokeJoin.round;
    void shape(Path path, int color) {
      canvas.drawPath(path, Paint()..color = Color(color));
      canvas.drawPath(path, outline);
    }

    for (final side in [-1, 1]) {
      canvas.save();
      if (side == 1) {
        canvas.translate(96.3, 0);
        canvas.scale(-1, 1);
      }
      final hair = Path()
        ..moveTo(28, 69)
        ..quadraticBezierTo(30, 65, 38.6, 64.5)
        ..lineTo(37, 72.1)
        ..lineTo(33.5, 77.2)
        ..quadraticBezierTo(26, 78, 28, 69)
        ..close();
      canvas.drawPath(
        hair,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xff810a21), Color(0xff670817)],
          ).createShader(hair.getBounds()),
      );
      canvas.translate(38.4, 62.4);
      final sway = switch (mood) {
        _PetMood.dizzy => side * .35 * wave + .62 * airborne,
        _PetMood.held => side * .32 * math.sin(2 * math.pi * t),
        _PetMood.happy => .14 * side * wave,
        _PetMood.whistle => side * .2 * wave * beat,
        _PetMood.sad when side == -1 =>
          Curves.easeInOut.transform(((t - .18) / .3).clamp(0.0, 1.0)) *
              Curves.easeInOut.transform(((.87 - t) / .2).clamp(0.0, 1.0)) *
              (2.20 + .16 * math.sin(12 * math.pi * t)),
        _PetMood.watching when face == _Face.wave && side == 1 =>
          Curves.easeInOut.transform((beat * 1.45).clamp(0.0, 1.0)) *
              (1.37 + .32 * math.sin(t * 10 * math.pi)),
        _ => 0.0,
      };
      canvas.rotate(.54 + lift + sway);
      shape(
        Path()
          ..moveTo(-2.55, 9.5)
          ..cubicTo(-3.5, 13.8, -1, 16.5, 1.1, 14)
          ..quadraticBezierTo(3.4, 14.8, 2.45, 10)
          ..close(),
        0xffffdfcc,
      );
      shape(
        Path()
          ..moveTo(-2.9, 9)
          ..lineTo(-2.9, 11)
          ..quadraticBezierTo(0, 11.9, 2.9, 11)
          ..lineTo(2.9, 9)
          ..close(),
        0xfff9eeee,
      );
      shape(
        Path()
          ..moveTo(-2.6, -.8)
          ..quadraticBezierTo(0, -3.2, 2.6, -.8)
          ..lineTo(3.25, 9.8)
          ..quadraticBezierTo(0, 10.8, -3.25, 9.8)
          ..close(),
        0xff363439,
      );
      canvas.drawPath(
        Path()
          ..moveTo(1.0, .6)
          ..lineTo(2.25, .2)
          ..lineTo(2.8, 9.45)
          ..lineTo(.7, 9.75)
          ..close(),
        Paint()..color = const Color(0xff25232a),
      );
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    if (mood == _PetMood.whistle && view != _PetView.front) return;
    if (articulated) _feet(canvas);
    if (view == _PetView.front) _arms(canvas);
    if (mood == _PetMood.watching ||
        mood == _PetMood.whistle ||
        mood == _PetMood.held ||
        (articulated && mood == _PetMood.sad) ||
        (mood == _PetMood.angry && face == _Face.frown)) {
      _blink(canvas);
      if (mood == _PetMood.watching) return;
    }
    // Ease back to the drawn smile. A held or looping pose has no exit
    // until the learner lets go, so keep its face visible across the seam.
    final strength = switch (mood) {
      _PetMood.whistle || _PetMood.sad => math.min(t * 14, (1 - t) * 12),
      _PetMood.angry => math.min(t * 14, (11 / 12 - t) * 12),
      _PetMood.dizzy => math.max(airborne, (1 - t) * 7),
      _ => 1.0,
    };
    if (articulated && strength < 1) {
      if (strength <= 0) return;
      canvas.saveLayer(
        const Rect.fromLTWH(-12, -22, 124, 100),
        Paint()
          ..color = Colors.white.withValues(
            alpha: Curves.easeInOut.transform(strength),
          ),
      );
      _features(canvas, size);
      canvas.restore();
    } else {
      _features(canvas, size);
    }
  }

  void _features(Canvas canvas, Size size) {
    void mark(Path path, Color color, [double? stroke]) {
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      void draw(Color ink, double width) {
        paint
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = width;
        canvas.drawPath(path, paint);
      }

      draw(const Color(0x550e1736), (stroke ?? 0) + 3.8);
      draw(Colors.white, (stroke ?? 0) + 2.6);
      if (stroke != null) {
        draw(color, stroke);
      } else {
        canvas.drawPath(
          path,
          paint
            ..style = PaintingStyle.fill
            ..color = color,
        );
      }
    }

    final ink = Paint()
      ..color = const Color(0xff48101a)
      ..strokeCap = StrokeCap.round;
    if (face == _Face.open || face == _Face.laugh || face == _Face.spiral) {
      final laugh = face == _Face.laugh;
      const mouth = Offset(48.5, 50.55);
      final opening = (laugh ? 5.8 : 3.4) + .65 * math.sin(t * 6 * math.pi);
      canvas.drawOval(
        Rect.fromCenter(center: mouth, width: 7, height: opening),
        ink,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: mouth + Offset(0, laugh ? 1 : .5),
          width: 4.6,
          height: laugh ? 2.6 : 1.4,
        ),
        Paint()..color = const Color(0xffff8380),
      );
      if (laugh) {
        // The open and closed eye drawings share the same cheek line.
        for (final x in [38.8, 57.8]) {
          canvas.save();
          canvas.translate(x, 42);
          if (x > 50) canvas.scale(-1, 1);
          canvas.drawPath(
            Path()
              ..moveTo(-8, -5.5)
              ..quadraticBezierTo(0, -7.5, 5.4, -2)
              ..lineTo(5.7, 4)
              ..quadraticBezierTo(1, 8, -5, 4.6)
              ..quadraticBezierTo(-8, 1, -8, -5.5)
              ..close(),
            Paint()..color = const Color(0xffffdfcc),
          );
          canvas.drawPath(
            Path()
              ..moveTo(-5.6, .7)
              ..quadraticBezierTo(-1, -5, 4, .5)
              ..moveTo(-4, -.5)
              ..lineTo(-6, -1.5),
            ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7,
          );
          canvas.restore();
        }
      }
    }

    switch (mood) {
      case _PetMood.happy:
        for (var i = 0; i < 3; i++) {
          // One burst per jump. Stagger the hearts and let each disappear
          // before its next ascent to avoid a visible wraparound.
          final u = ((t * 2) % 1 - i * .085) / .83;
          if (u <= 0 || u >= 1) continue;
          canvas.save();
          canvas.translate(
            const [12.0, 87.0, 28.0][i] +
                (i == 1 ? 3 : -3) * math.sin(math.pi * u),
            size.width <= 54 ? 33 - u * 23 : 32 - u * 36,
          );
          canvas.rotate(i == 1 ? .25 : -.24);
          canvas.scale(math.sin(u * math.pi) * 1.03);
          mark(
            Path()
              ..moveTo(0, 8)
              ..cubicTo(-20, -5, -6, -15, 0, -6)
              ..cubicTo(6, -15, 20, -5, 0, 8)
              ..close(),
            const Color(0xffff3972),
          );
          canvas.restore();
        }
      case _PetMood.sad:
      case _PetMood.angry:
        if (face == _Face.smile) break;
        final angry = mood == _PetMood.angry;
        final mouth = Paint()
          ..color = const Color(0xffffdfcc)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          const Offset(45, 50.6),
          const Offset(51.5, 50.6),
          mouth,
        );
        canvas.drawPath(
          Path()
            ..moveTo(45.5, 51)
            ..quadraticBezierTo(
              48.5,
              (angry ? 47.4 : 48) + .65 * math.sin(10 * math.pi * t),
              51.5,
              51,
            ),
          mouth
            ..color = const Color(0xff551522)
            ..strokeWidth = .8,
        );
        if (face == _Face.frown) break;
        if (angry) {
          // The artwork already has brows across the fringe. Narrow the
          // eyes at the upper lash line instead of drawing another pair.
          canvas.drawPath(
            Path()
              ..moveTo(33.4, 37.4)
              ..quadraticBezierTo(36.9, 34, 40.6, 36.2)
              ..lineTo(43.8, 39.8)
              ..lineTo(43.8, 41.1)
              ..close()
              ..moveTo(63.7, 37.1)
              ..quadraticBezierTo(58.4, 32.6, 53, 36.2)
              ..lineTo(53, 40.8)
              ..close(),
            Paint()..color = const Color(0xffffdfcc),
          );
          canvas.drawPath(
            Path()
              ..moveTo(32.8, 36.8)
              ..quadraticBezierTo(36.5, 37.4, 43.8, 40.8)
              ..quadraticBezierTo(37.1, 39.4, 33.4, 39.8)
              ..close()
              ..moveTo(64.3, 36.6)
              ..quadraticBezierTo(58.8, 37.8, 53, 40.6)
              ..quadraticBezierTo(59, 39, 63.6, 39.5)
              ..close(),
            Paint()..color = const Color(0xff40080c),
          );
        }
        if (!angry) {
          // The cry drawing spans poses 2 through 7. Drops start at the
          // eyes, accelerate down the cheeks and taper off before recovery.
          final elapsed = (t - .2) / .6;
          for (final x in [35.0, 62.0]) {
            final u = x == 35 && articulated
                ? elapsed / .59
                : (elapsed - (x == 35 ? 0 : .1)) / .9;
            if (u <= 0 || u >= 1) continue;
            canvas.save();
            canvas.translate(x, 46 + 16 * u * u);
            canvas.scale(math.sin(math.pi * u));
            mark(
              Path()
                ..moveTo(0, 0)
                ..relativeCubicTo(-8, 11, 8, 11, 0, 0),
              const Color(0xff49beff),
            );
            canvas.restore();
          }
          break;
        }
        final pulse = ((t * 12 - 1) / 9).clamp(0.0, 1.0);
        final swell = math.sin(pulse * math.pi);
        canvas.save();
        canvas.translate(79, 16);
        canvas.rotate(.24 + .14 * math.sin(6 * math.pi * pulse));
        canvas.scale(
          (1.03 + .13 * math.sin(pulse * math.pi * 6)) *
              math.min(1.0, 2.5 * swell),
        );
        final vein = Path();
        for (var i = 0; i < 4; i++) {
          mark(
            vein
              ..reset()
              ..moveTo(2.5, -10)
              ..quadraticBezierTo(1, -1, 10, -2.5),
            const Color(0xfff22e31),
            3.7,
          );
          canvas.rotate(math.pi / 2);
        }
        canvas.restore();
      case _PetMood.whistle:
        // Replace the front sprite's smile with two rounded, closed lip curves.
        canvas.drawLine(
          const Offset(45.5, 50.5),
          const Offset(51.4, 50.5),
          Paint()
            ..color = const Color(0xffffdfcc)
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
        final pucker = .22 * math.sin(6 * math.pi * t);
        canvas.drawPath(
          Path()
            ..moveTo(46.8, 48.4)
            ..cubicTo(49.8 + pucker, 47.5, 51.3 + pucker, 50, 47.9, 50.5)
            ..cubicTo(51.3 + pucker, 50.9, 50 + pucker, 53.6, 46.8, 52.7),
          ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.05
            ..strokeJoin = StrokeJoin.round,
        );
        for (var i = 0; i < 3; i++) {
          final u = (t - i * .24) / .52;
          if (u <= 0 || u >= 1) continue;
          final x = 73 + 13 * u + 3 * math.sin(2 * math.pi * u);
          final y = 53 - 38 * u;
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(.22 * math.sin(2 * math.pi * u));
          canvas.scale(math.min(1.0, 1.65 * math.sin(math.pi * u)));
          final note = Path()
            ..addOval(Rect.fromCenter(center: Offset.zero, width: 8, height: 6))
            ..moveTo(2, 0)
            ..relativeLineTo(0, -13)
            ..relativeLineTo(7, 3)
            ..relativeLineTo(0, 3)
            ..relativeLineTo(-5, -2)
            ..lineTo(4, 0)
            ..close();
          mark(
            note,
            i.isEven ? const Color(0xff5551dc) : const Color(0xff058a92),
          );
          canvas.restore();
        }
      case _PetMood.dizzy:
        for (final x in [39.0, 57.6]) {
          final center = Offset(x, 42.2);
          canvas.drawCircle(
            center,
            4.6,
            Paint()..color = const Color(0xfffff8e2),
          );
          final spiral = Path()..moveTo(center.dx, center.dy);
          for (var k = 0; k <= 40; k++) {
            final p =
                center +
                Offset.fromDirection(k * .31 + t * 2 * math.pi, k / 10);
            spiral.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(
            spiral,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = const Color(0xff491832)
              ..strokeWidth = 1.1,
          );
        }
        for (var i = 0; i < 3; i++) {
          final angle = (t + i / 3) * 2 * math.pi;
          final orbit = Offset(
            50 + 34 * math.cos(angle),
            (size.width <= 54 ? 15 : 5) + 8 * math.sin(angle),
          );
          final radius = 6.4 + 1.5 * math.sin(angle);
          final star = Path();
          for (var j = 0; j < 10; j++) {
            final p =
                Offset.fromDirection(
                  j * math.pi / 5 - math.pi / 2 + angle,
                  j.isEven ? radius : radius * .47,
                ) +
                orbit;
            if (j == 0) {
              star.moveTo(p.dx, p.dy);
            } else {
              star.lineTo(p.dx, p.dy);
            }
          }
          mark(star..close(), const Color(0xffffb600));
        }
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_PetExpression old) =>
      mood != old.mood ||
      view != old.view ||
      face != old.face ||
      t != old.t ||
      articulated != old.articulated ||
      airborne != old.airborne;
}

class _PetBubble extends StatelessWidget {
  const _PetBubble({
    required this.area,
    required this.rect,
    required this.message,
    required this.onClose,
  });
  final Size area;
  final Rect rect;
  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext c) {
    final above = rect.center.dy > area.height / 2;
    final left = rect.center.dx < area.width / 2;
    final width = math.min(260.0 * c.scale.clamp(1, 1.3), area.width - 20);
    final edge = left ? rect.center.dx - 24 : area.width - rect.center.dx - 24;
    final radius = BorderRadius.circular(20);
    const tail = Radius.circular(3);
    return Positioned(
      bottom: above ? area.height - rect.top + 4 : null,
      top: above ? null : rect.bottom + 5,
      left: left ? edge.clamp(10.0, area.width - width - 10) : null,
      right: left ? null : edge.clamp(10.0, area.width - width - 10),
      width: width,
      child: TweenAnimationBuilder<double>(
        key: const Key('emberlyn-bubble'),
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.duration(c, const Duration(milliseconds: 230)),
        builder: (c, t, body) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * (above ? 6 : -6)),
            child: body,
          ),
        ),
        child: Stack(
          children: [
            IgnorePointer(
              child: Material(
                color: c.p.surface,
                elevation: 6,
                shadowColor: const Color(0x60321641),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: _highContrast(c) ? c.p.onSurface : c.p.outline,
                  ),
                  borderRadius: radius.copyWith(
                    bottomLeft: above && left ? tail : null,
                    bottomRight: above && !left ? tail : null,
                    topLeft: !above && left ? tail : null,
                    topRight: !above && !left ? tail : null,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: area.height / 2 - 18),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 5, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              MotionIcon(
                                Icons.auto_awesome_rounded,
                                color: c.p.primary,
                                size: 17,
                              ),
                              space8,
                              Expanded(
                                child: Text(
                                  'Emberlyn',
                                  style: style(
                                    14,
                                    weight: 740,
                                    color: c.p.primary,
                                  ),
                                ),
                              ),
                              const SizedBox.square(dimension: 40),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Text(
                              message,
                              style: style(14, weight: 510, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 5,
              child: IconButton(
                tooltip: c.t('Tutup tip', 'Dismiss tip'),
                onPressed: onClose,
                visualDensity: VisualDensity.compact,
                icon: const MotionIcon(Icons.close_rounded, size: 17),
              ).withIconMotion(),
            ),
          ],
        ),
      ),
    );
  }
}
