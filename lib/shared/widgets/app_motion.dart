import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/design/app_design.dart';
import 'app_matrix_safe_zone.dart';

/// Shared motion for MathHUB. Geometry stays fixed during interaction.
abstract final class AppMotion {
  static const double pressScale = .963;
  static const double strongPressScale = .925;
  static const double hoverScale = 1.013;
  static const double strongHoverScale = 1.035;
  static const double routeTravel = 40;
  static const double backgroundTravel = 14;

  static const Offset hoverOffset = Offset(0, -0.006);
  static const Offset strongHoverOffset = Offset(0, -0.010);
  static const Offset entranceOffset = Offset(0, 0.02);

  static const Curve standardCurve = AppCurves.decelerate;
  static const Curve emphasizedCurve = AppCurves.spatial;
  static const Curve snappyCurve = AppCurves.snappy;
  static const Curve accelerateCurve = AppCurves.accelerate;

  /// A short visual press remains perceptible even for a quick tap. Actions
  /// still execute immediately in the owning button/InkWell.
  static const Duration pressDuration = Duration(milliseconds: 90);

  /// Native Material buttons use the same interaction owner. Shared controls
  /// already wrapped in AppInteractiveMotion must not receive a second pulse.
  static Widget controlMotion(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final content = child ?? const SizedBox.shrink();
    if (context
            .dependOnInheritedWidgetOfExactType<_InteractionOwner>()
            ?.enabled ==
        true) {
      return content;
    }
    return AppInteractiveMotion(
      entrance: null,
      enabled: !states.contains(WidgetState.disabled),
      highlighted:
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.hovered),
      activated: states.contains(WidgetState.pressed),
      pressScale: strongPressScale,
      hoverScale: strongHoverScale,
      hoverOffset: const Offset(0, -.035),
      child: content,
    );
  }

  /// Use the route clock for both effects, including a cancelled back gesture.
  /// Only the content moves. The app frame and navigation keep their position.
  static Widget pageFade(Animation<double> animation, Widget child) {
    return FadeTransition(
      opacity: animation.drive(
        CurveTween(curve: const Interval(0, .62, curve: Curves.easeOut)),
      ),
      child: child,
    );
  }

  static Widget pageContent(BuildContext context, Widget child) {
    if (!AppReadingScope.of(context)) return child;
    final route = ModalRoute.of(context);
    final enter = route?.animation;
    if (enter == null) return child;
    final cover = route?.secondaryAnimation;
    final forward = Directionality.of(context) == TextDirection.rtl
        ? -1.0
        : 1.0;
    final travel = (MediaQuery.sizeOf(context).width * .115).clamp(36.0, 72.0);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: Listenable.merge([enter, cover]),
      child: child,
      builder: (context, body) {
        // Keep a readable part of the movement after the page has faded in.
        // Scrubbing the back gesture reverses this same motion.
        final arrival = Curves.easeOutQuad.transform(enter.value);
        final departure = Curves.easeInOut.transform(cover?.value ?? 0);
        if (reduce) return body!;
        // The outgoing panel recedes a little as the next layer arrives.
        // Both layers follow the same clock on a reversed back gesture.
        return Transform.translate(
          offset: Offset(
            forward * (travel * (1 - arrival) - 16 * departure),
            20 * (1 - arrival) - backgroundTravel * departure,
          ),
          child: Transform.scale(
            scale: 1 - .018 * departure,
            alignment: Alignment.topCenter,
            child: body,
          ),
        );
      },
    );
  }

  /// Respects the operating system reduced-motion preference.
  static Duration duration(BuildContext context, Duration preferred) {
    final mediaQuery = MediaQuery.maybeOf(context);

    if (mediaQuery?.disableAnimations ?? false) {
      return Duration.zero;
    }

    return preferred;
  }

  /// Bounded staggered delay for cascading cards and section headers.
  static Duration staggerDelay(int index, {int maxSteps = 5}) {
    final clamped = index < 0
        ? 0
        : index > maxSteps
        ? maxSteps
        : index;
    return AppDurations.staggerStep * clamped;
  }

  /// Consistent slide-and-decelerate animation for modal bottom sheets.
  static AnimationStyle sheetAnimation(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    return AnimationStyle(
      duration: disabled ? Duration.zero : AppDurations.routeEnter,
      reverseDuration: disabled ? Duration.zero : AppDurations.routeExit,
      curve: AppCurves.decelerate,
      reverseCurve: AppCurves.accelerate,
    );
  }

  /// Shared dialog motion, while DialogRoute retains Material focus, safe-area,
  /// barrier and typed-result behavior. Feature builders keep their own UI.
  static Future<T?> showDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    Color? barrierColor,
    bool useSafeArea = true,
    bool useRootNavigator = true,
  }) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    return navigator.push<T>(
      _MotionDialogRoute<T>(
        context: context,
        builder: builder,
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        barrierDismissible: barrierDismissible,
        barrierColor:
            barrierColor ??
            DialogTheme.of(context).barrierColor ??
            Colors.black54,
        useSafeArea: useSafeArea,
        reduceMotion: MediaQuery.disableAnimationsOf(context),
      ),
    );
  }
}

class _MotionDialogRoute<T> extends DialogRoute<T> {
  _MotionDialogRoute({
    required super.context,
    required super.builder,
    required super.themes,
    required super.barrierDismissible,
    required super.barrierColor,
    required super.useSafeArea,
    required this.reduceMotion,
  }) : super(
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
         animationStyle: AnimationStyle(
           duration: reduceMotion ? Duration.zero : AppDurations.dialog,
         ),
       );
  final bool reduceMotion;
  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : AppDurations.fast;
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final progress = animation.drive(CurveTween(curve: AppCurves.decelerate));
    final fade = animation.drive(
      CurveTween(curve: const Interval(0.0, 0.72, curve: Curves.easeOut)),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.016),
          end: Offset.zero,
        ).animate(progress),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.955, end: 1).animate(progress),
          child: child,
        ),
      ),
    );
  }
}

/// A parent can coordinate the arrival and departure of an entire collection.
/// Outside a sequence each newly mounted component owns its own entrance.
class AppMotionSequence extends InheritedWidget {
  const AppMotionSequence({
    super.key,
    required this.progress,
    required super.child,
  });

  final Animation<double> progress;
  static Animation<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppMotionSequence>()?.progress;

  @override
  bool updateShouldNotify(AppMotionSequence oldWidget) =>
      progress != oldWidget.progress;
}

/// Animate the part that communicates the change, retaining layout, focus,
/// semantics and hit targets. The bounded stagger never grows with a long list.
enum AppMotionPart {
  heading,
  panel,
  field,
  row,
  incoming,
  outgoing,
  metric,
  badge,
  action,
  chart;

  Widget reveal(Widget child, {int index = 0}) =>
      _PartReveal(part: this, index: index, child: child);
}

class _PartReveal extends StatelessWidget {
  const _PartReveal({
    required this.part,
    required this.index,
    required this.child,
  });
  final AppMotionPart part;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sequence = AppMotionSequence.of(context);
    final enabled =
        (AppReadingScope.of(context) || sequence != null) &&
        !MediaQuery.disableAnimationsOf(context);
    final delay =
        switch (part) {
          AppMotionPart.heading => 0,
          AppMotionPart.panel => 30,
          AppMotionPart.field ||
          AppMotionPart.row ||
          AppMotionPart.incoming ||
          AppMotionPart.outgoing => 64,
          AppMotionPart.metric || AppMotionPart.chart => 76,
          AppMotionPart.action => 92,
          AppMotionPart.badge => 116,
        } +
        AppMotion.staggerDelay(index).inMilliseconds;
    const span = 520;
    final interval = Interval(
      delay / span,
      math.min(1, (delay + (part == AppMotionPart.chart ? 410 : 280)) / span),
    );

    Widget frame(double position, Widget? content) {
      final t = enabled ? interval.transform(position) : 1.0;
      final remaining = 1 - Curves.easeOutCubic.transform(t);
      final lift = switch (part) {
        AppMotionPart.heading => const Offset(0, -7),
        AppMotionPart.panel => const Offset(0, 12),
        AppMotionPart.field => const Offset(0, 6),
        AppMotionPart.row => const Offset(16, 0),
        AppMotionPart.incoming => const Offset(-12, 6),
        AppMotionPart.outgoing => const Offset(12, 6),
        AppMotionPart.metric => const Offset(0, 9),
        _ => Offset.zero,
      };
      final pop = part == AppMotionPart.badge || part == AppMotionPart.action;
      final scale = pop ? .84 + .16 * Curves.easeOutBack.transform(t) : 1.0;
      return Opacity(
        alwaysIncludeSemantics: true,
        opacity: Curves.easeOut.transform((t * 1.35).clamp(0, 1)),
        child: Transform(
          transformHitTests: false,
          alignment: part == AppMotionPart.chart
              ? Alignment.bottomCenter
              : Alignment.center,
          transform:
              Matrix4.translationValues(
                lift.dx * remaining,
                lift.dy * remaining,
                0,
              )..scaleByDouble(
                scale,
                part == AppMotionPart.chart ? 1 - .92 * remaining : scale,
                1,
                1,
              ),
          child: content,
        ),
      );
    }

    // A newly mounted tab or message also enters after the page has settled.
    final local = enabled && (sequence == null || sequence.isCompleted);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: local ? 0.0 : 1.0, end: 1),
      duration: local ? const Duration(milliseconds: span) : Duration.zero,
      builder: (_, t, content) => sequence == null
          ? frame(t, content)
          : AnimatedBuilder(
              animation: sequence,
              builder: (_, content) =>
                  frame(math.min(t, sequence.value), content),
              child: content,
            ),
      child: child,
    );
  }
}

/// Adds subtle tactile press feedback and desktop/web hover feedback.
///
/// The widget does not own the actual tap callback. Existing InkWell,
/// button and navigation behaviour stays unchanged.
class AppInteractiveMotion extends StatefulWidget {
  final Widget child;
  final AppMotionPart? entrance;

  final bool enabled;
  final bool highlighted, activated;

  /// Set for selectable controls. Feedback can outlive the tap that locks
  /// the answer, without making a disabled control interactive again.
  final bool? selected;
  final bool incorrect;
  final Color? accent;
  final double radius;

  final double pressScale;
  final double hoverScale;

  final Offset hoverOffset;
  final Offset pressOffset;

  final Duration duration;

  const AppInteractiveMotion({
    super.key,
    required this.child,
    this.enabled = true,
    this.highlighted = false,
    this.activated = false,
    this.selected,
    this.incorrect = false,
    this.accent,
    this.radius = 14,
    this.entrance = AppMotionPart.action,
    this.pressScale = AppMotion.pressScale,
    this.hoverScale = AppMotion.hoverScale,
    this.hoverOffset = AppMotion.hoverOffset,
    this.pressOffset = Offset.zero,
    this.duration = const Duration(milliseconds: 340),
  });

  @override
  State<AppInteractiveMotion> createState() => _AppInteractiveMotionState();
}

class _AppInteractiveMotionState extends State<AppInteractiveMotion> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _reduceMotion = false;
  bool _releasePending = false;
  int? _pointer;
  Offset? _pointerStart;
  Timer? _minimumPressTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    if (_reduceMotion) _clearPress(notify: false);
  }

  @override
  void didUpdateWidget(covariant AppInteractiveMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.duration == Duration.zero) {
      _clearPress(notify: false);
      _hovered = false;
    }
  }

  void _clearPress({bool notify = true}) {
    _minimumPressTimer?.cancel();
    _minimumPressTimer = null;
    _pointer = null;
    _pointerStart = null;
    _releasePending = false;
    if (notify) {
      _setPressed(false);
    } else {
      _pressed = false;
    }
  }

  void _pointerDown(PointerDownEvent event) {
    if (!widget.enabled ||
        _reduceMotion ||
        widget.duration == Duration.zero ||
        _pointer != null ||
        (event.buttons & kPrimaryButton) == 0) {
      return;
    }
    _minimumPressTimer?.cancel();
    _pointer = event.pointer;
    _pointerStart = event.position;
    _releasePending = false;
    _setPressed(true);
    _minimumPressTimer = Timer(AppMotion.pressDuration, () {
      _minimumPressTimer = null;
      if (mounted && _releasePending) _setPressed(false);
    });
  }

  void _pointerMove(PointerMoveEvent event) {
    if (event.pointer == _pointer &&
        (event.position - _pointerStart!).distance > kTouchSlop) {
      // Scrolling a card list must not leave a card looking held down.
      _clearPress();
    }
  }

  void _pointerUp(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _pointerStart = null;
    _releasePending = true;
    if (_minimumPressTimer?.isActive != true) _setPressed(false);
  }

  @override
  void dispose() {
    _minimumPressTimer?.cancel();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }

    setState(() {
      _pressed = value;
    });
  }

  void _setHovered(bool value) {
    if (!widget.enabled || _reduceMotion || _hovered == value) {
      return;
    }

    setState(() {
      _hovered = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final motionEnabled =
        widget.enabled && !_reduceMotion && widget.duration != Duration.zero;
    final press = motionEnabled && (_pressed || widget.activated);
    final lift = motionEnabled && (_hovered || _focused || widget.highlighted);
    final duration = !motionEnabled
        ? Duration.zero
        : press
        ? AppMotion.pressDuration
        : widget.duration;
    final content = widget.selected == null
        ? widget.child
        : _SelectionPulse(
            selected: widget.selected!,
            incorrect: widget.incorrect,
            reduced: _reduceMotion || widget.duration == Duration.zero,
            accent: widget.accent ?? Theme.of(context).colorScheme.primary,
            radius: widget.radius,
            child: widget.child,
          );

    final interactive = _InteractionOwner(
      enabled: widget.enabled,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) => _setHovered(true),
        onExit: (_) {
          _setHovered(false);
          _clearPress();
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _pointerDown,
          onPointerMove: _pointerMove,
          onPointerUp: _pointerUp,
          onPointerCancel: (event) {
            if (event.pointer == _pointer) _clearPress();
          },
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (value) {
              final show =
                  value &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional;
              if (mounted && show != _focused) setState(() => _focused = show);
            },
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                end: press
                    ? -1.0
                    : lift
                    ? 1.0
                    : 0.0,
              ),
              duration: duration,
              curve: press ? AppCurves.snappy : const Cubic(.2, 1.46, .37, 1),
              child: content,
              builder: (_, value, child) {
                final v = motionEnabled ? value : 0.0;
                final offset = v < 0
                    ? widget.pressOffset * -v
                    : widget.hoverOffset * v;
                final scale =
                    1 +
                    (v < 0
                        ? (1 - widget.pressScale) * v
                        : (widget.hoverScale - 1) * v);
                // Keep the original hit area even at the peak of a bounce.
                return FractionalTranslation(
                  translation: offset,
                  transformHitTests: false,
                  child: Transform.scale(
                    scale: scale,
                    transformHitTests: false,
                    child: child,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    return widget.entrance?.reveal(interactive) ?? interactive;
  }
}

/// One colour sweep on selection, with a short nudge for an incorrect answer.
/// Changes to labels, theme or the parent do not restart the animation.
class _SelectionPulse extends StatelessWidget {
  const _SelectionPulse({
    required this.selected,
    required this.incorrect,
    required this.reduced,
    required this.accent,
    required this.radius,
    required this.child,
  });

  final bool selected, incorrect, reduced;
  final Color accent;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: selected && !reduced
        ? const Duration(milliseconds: 480)
        : Duration.zero,
    tween: Tween(end: selected ? 1.0 : 0.0),
    child: child,
    builder: (_, t, body) {
      final playing = selected && !reduced && t > 0 && t < 1;
      final pulse = playing ? math.sin(math.pi * t) : 0.0;
      final dx = incorrect ? 5 * pulse * math.sin(6 * math.pi * t) : 0.0;
      final dy = incorrect ? 0.0 : -2.6 * pulse * math.sin(2 * math.pi * t);
      return Transform.translate(
        offset: Offset(dx, dy),
        transformHitTests: false,
        child: CustomPaint(
          foregroundPainter: playing
              ? _SelectionSweep(accent, radius, t)
              : null,
          child: body,
        ),
      );
    },
  );
}

class _SelectionSweep extends CustomPainter {
  const _SelectionSweep(this.color, this.radius, this.progress);
  final Color color;
  final double progress, radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final intensity = math.sin(math.pi * progress);
    final center = -0.5 + 2 * Curves.easeOutQuad.transform(progress);
    final band = Rect.fromCenter(
      center: Offset(size.width * center, size.height / 2),
      width: size.width * .86,
      height: size.height,
    );
    final clear = color.withValues(alpha: 0);
    canvas.save();
    canvas.clipRRect(path);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -.28),
          end: const Alignment(1, .28),
          colors: [
            clear,
            color.withValues(alpha: .19 * intensity),
            clear,
          ],
        ).createShader(band),
    );
    canvas.drawRRect(
      path.deflate(1),
      Paint()
        ..color = color.withValues(alpha: .52 * intensity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SelectionSweep old) =>
      old.progress != progress || old.color != color || old.radius != radius;
}

class _InteractionOwner extends InheritedWidget {
  const _InteractionOwner({required this.enabled, required super.child});
  final bool enabled;
  @override
  bool updateShouldNotify(_InteractionOwner oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Professional fade-and-settle entrance for major page content.
///
/// This intentionally runs once when the content enters the widget tree.
class AppEntranceMotion extends StatefulWidget {
  final Widget child;

  final Duration duration;
  final Duration delay;
  final Offset beginOffset;

  const AppEntranceMotion({
    super.key,
    required this.child,
    this.duration = AppDurations.normal,
    this.delay = Duration.zero,
    this.beginOffset = AppMotion.entranceOffset,
  });

  @override
  State<AppEntranceMotion> createState() => _AppEntranceMotionState();
}

class _AppEntranceMotionState extends State<AppEntranceMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
    duration: widget.duration,
  );
  bool _scheduled = false;
  Timer? _delayTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final effectiveDuration = AppMotion.duration(context, widget.duration);
    if (effectiveDuration == Duration.zero) {
      _delayTimer?.cancel();
      _delayTimer = null;
      _controller.value = 1.0;
      _scheduled = true;
      return;
    }
    _controller.duration = effectiveDuration;
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _controller.isCompleted) return;
      if (widget.delay <= Duration.zero) {
        _controller.forward();
      } else {
        _delayTimer = Timer(widget.delay, () {
          if (mounted) _controller.forward();
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AppEntranceMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = AppMotion.duration(context, widget.duration);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A stable wrapper keeps a tap or focus alive as the entrance settles.
    final sequence = MediaQuery.disableAnimationsOf(context)
        ? null
        : AppMotionSequence.of(context);
    final keepTransform = AppReadingScope.of(context) || sequence != null;
    final start = (widget.delay.inMilliseconds / 520).clamp(0.0, .45);
    return AnimatedBuilder(
      animation: sequence ?? _controller,
      child: widget.child,
      builder: (context, child) {
        final t = sequence == null
            ? _controller.value
            : Interval(start, start + .55).transform(sequence.value);
        if (t >= 1.0 && !keepTransform) {
          return AnimatedOpacity(
            opacity: 1.0,
            duration: Duration.zero,
            child: child!,
          );
        }
        final spatialT =
            (keepTransform ? Curves.easeOutCubic : AppCurves.spatial).transform(
              t,
            );
        final opacityT = const Interval(
          0.0,
          0.68,
          curve: Curves.easeOut,
        ).transform(t);
        final dx = widget.beginOffset.dx * 120.0 * (1.0 - spatialT);
        final dy =
            (widget.beginOffset.dy > 0
                ? (keepTransform ? 22.0 : 10.0)
                : widget.beginOffset.dy * 120.0) *
            (1.0 - spatialT);
        final scale = 1 - (keepTransform ? .018 : .008) * (1 - spatialT);
        return AnimatedOpacity(
          opacity: opacityT,
          alwaysIncludeSemantics: sequence != null,
          duration: Duration.zero,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}

/// Visual layout modes for [AppPixelMatrixOverlay].
enum AppPixelMatrixVariant {
  /// Full-width dithered pixel grid with horizontal shimmer pulses (CodeRabbit
  /// banners, toast popups, and status alerts).
  banner,

  /// Top-right corner fade pixel cluster (focus cards, bento tiles, auth hero).
  corner,

  /// Dialog decoration occupies the right half of the header at every width.
  dialogHeader,

  /// Subtle full-area twinkling pixel matrix (empty states & upload targets).
  ambient,
}

/// Telemetry snapshot emitted to [AppPixelMatrixOverlay.debugPaintObserver]
/// during painter-level regression tests (unused in production).
typedef PixelMatrixPaintRecord = ({
  AppPixelMatrixVariant variant,
  Size size,
  List<Rect> squares,
  List<Rect> obstacles,
});

/// Shared rainbow branding for Tutorials and every Emberlyn surface.
/// The decoration follows the existing matrix motion and foreground safe zones.
class AppRainbowSurface extends StatelessWidget {
  const AppRainbowSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      AppPixelMatrixOverlay(
        color: AppPixelMatrixOverlay.rainbowPalette.first,
        paletteColors: AppPixelMatrixOverlay.rainbowPalette,
        variant: AppPixelMatrixVariant.corner,
        child: child,
      ),
      const Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: SizedBox(
            height: AppPixelMatrixOverlay.rainbowEdgeHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppPixelMatrixOverlay.rainbowPalette,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// CodeRabbit-inspired animated micro-square pixel matrix overlay.
///
/// Uses a periodic finite fade pulse so animations stay alive on screen while
/// settling cleanly without blocking `pumpAndSettle()` in widget tests.
/// Respects reduced motion (`MediaQuery.disableAnimations`) and `TickerMode`.
///
/// Every variant (`banner`, `corner`, `ambient`) renders the unified
/// `AppDesignContract.boxMatrixCellSize` (5.0 dp) × `boxMatrixPitch` (10.0 dp)
/// grid and strictly excludes squares intersecting any foreground obstacle rect
/// inflated by `AppDesignContract.boxMatrixSafeZone` (3.0 dp).
class AppPixelMatrixOverlay extends StatefulWidget {
  static const rainbowEdgeHeight = 3.0;
  static const rainbowPalette = [
    Color(0xFF465EFF),
    Color(0xFF923BFF),
    Color(0xFFE82778),
    Color(0xFFE5A745),
    Color(0xFF00A884),
  ];
  const AppPixelMatrixOverlay({
    super.key,
    required this.color,
    this.paletteColors,
    this.endColor,
    this.variant = AppPixelMatrixVariant.banner,
    this.intensity = 1.0,
    this.child,
  });

  /// Optional test-only observer invoked on each paint pass with the exact
  /// painted square rects and collected safe-zone obstacle rects.
  @visibleForTesting
  static void Function(PixelMatrixPaintRecord record)? debugPaintObserver;

  final Color color;
  final Color? endColor;
  final List<Color>? paletteColors;
  final AppPixelMatrixVariant variant;
  final double intensity;
  final Widget? child;

  @override
  State<AppPixelMatrixOverlay> createState() => _AppPixelMatrixOverlayState();
}

class _PixelMatrixClock {
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);
  static Timer? _timer;
  static int _listeners = 0;

  static void attach(VoidCallback listener) {
    tick.addListener(listener);
    _listeners++;
    _timer ??= Timer.periodic(
      const Duration(milliseconds: 1400),
      (_) => tick.value++,
    );
  }

  static void detach(VoidCallback listener) {
    tick.removeListener(listener);
    _listeners = math.max(0, _listeners - 1);
    if (_listeners == 0) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

class _AppPixelMatrixOverlayState extends State<AppPixelMatrixOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
    duration: const Duration(milliseconds: 920),
  );
  bool _subscribed = false;
  int _batch = 0;
  bool _motion = false;
  bool _visible = true;

  static bool _isVisible(AppLifecycleState? state) =>
      state == null ||
      state == AppLifecycleState.resumed ||
      state == AppLifecycleState.inactive;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _visible = _isVisible(WidgetsBinding.instance.lifecycleState);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = _isVisible(state);
    _syncSchedule();
  }

  void _onClockTick() {
    if (!mounted || !_motion || !_visible) return;
    setState(() => _batch = _PixelMatrixClock.tick.value);
    _pulse.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    final nextMotion = !disable && tickerEnabled;
    if (nextMotion != _motion) {
      _motion = nextMotion;
      _syncSchedule();
    }
  }

  void _syncSchedule() {
    if (!_motion || !_visible) {
      if (_subscribed) {
        _PixelMatrixClock.detach(_onClockTick);
        _subscribed = false;
      }
      _pulse.stop();
      return;
    }
    if (_subscribed) return;
    _subscribed = true;
    _batch = _PixelMatrixClock.tick.value;
    _PixelMatrixClock.attach(_onClockTick);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_subscribed) {
      _PixelMatrixClock.detach(_onClockTick);
      _subscribed = false;
    }
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final host = _PixelMatrixPaintHost(
      color: widget.color,
      endColor: widget.endColor,
      paletteColors: widget.paletteColors,
      variant: widget.variant,
      intensity: widget.intensity,
      pulse: _pulse,
      batch: _batch,
      motion: _motion,
      child: widget.child,
    );
    if (widget.child == null) {
      return IgnorePointer(child: ExcludeSemantics(child: host));
    }
    return host;
  }
}

class _PixelMatrixPaintHost extends SingleChildRenderObjectWidget {
  const _PixelMatrixPaintHost({
    required this.color,
    required this.endColor,
    required this.paletteColors,
    required this.variant,
    required this.intensity,
    required this.pulse,
    required this.batch,
    required this.motion,
    super.child,
  });

  final Color color;
  final Color? endColor;
  final List<Color>? paletteColors;
  final AppPixelMatrixVariant variant;
  final double intensity;
  final Animation<double> pulse;
  final int batch;
  final bool motion;

  @override
  _RenderPixelMatrixOverlay createRenderObject(BuildContext context) =>
      _RenderPixelMatrixOverlay(
        color: color,
        endColor: endColor,
        paletteColors: paletteColors,
        variant: variant,
        intensity: intensity,
        pulse: pulse,
        batch: batch,
        motion: motion,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPixelMatrixOverlay renderObject,
  ) {
    renderObject
      ..endColor = endColor
      ..color = color
      ..paletteColors = paletteColors
      ..variant = variant
      ..intensity = intensity
      ..pulse = pulse
      ..batch = batch
      ..motion = motion;
  }
}

class _RenderPixelMatrixOverlay extends RenderProxyBox {
  _RenderPixelMatrixOverlay({
    required this._color,
    required this._endColor,
    required this._paletteColors,
    required this._variant,
    required this._intensity,
    required this._pulse,
    required this._batch,
    required this._motion,
  });

  Color _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  Color? _endColor;
  set endColor(Color? value) {
    if (_endColor == value) return;
    _endColor = value;
    markNeedsPaint();
  }

  List<Color>? _paletteColors;
  set paletteColors(List<Color>? value) {
    if (listEquals(_paletteColors, value)) return;
    _paletteColors = value;
    markNeedsPaint();
  }

  AppPixelMatrixVariant _variant;
  set variant(AppPixelMatrixVariant value) {
    if (_variant == value) return;
    _variant = value;
    markNeedsPaint();
  }

  double _intensity;
  set intensity(double value) {
    if (_intensity == value) return;
    _intensity = value;
    markNeedsPaint();
  }

  Animation<double> _pulse;
  set pulse(Animation<double> value) {
    if (_pulse == value) return;
    if (attached) {
      _pulse.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _pulse = value;
    markNeedsPaint();
  }

  int _batch;
  set batch(int value) {
    if (_batch == value) return;
    _batch = value;
    markNeedsPaint();
  }

  bool _motion;
  set motion(bool value) {
    if (_motion == value) return;
    _motion = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _pulse.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _pulse.removeListener(markNeedsPaint);
    super.detach();
  }

  static int _hash(int col, int row, int seed) {
    var h =
        (col * 374761393 + row * 668265263 + seed * 1442695041) & 0x7fffffff;
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
    return (h ^ (h >> 16)) & 255;
  }

  Color _cellColor(int col, int row) {
    final palette = _paletteColors;
    if (palette == null || palette.isEmpty) return _color;
    return palette[_hash(col, row, 97) % palette.length];
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!size.isEmpty) {
      final obstacles = collectMatrixSafeZoneObstacles(
        this,
        safeZone: AppDesignContract.boxMatrixSafeZone,
        includeBoxes: true,
      );
      final observer = AppPixelMatrixOverlay.debugPaintObserver;
      final paintedSquares = observer != null ? <Rect>[] : null;

      final canvas = context.canvas;
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      _paintMatrix(canvas, size, obstacles, paintedSquares);
      canvas.restore();

      if (observer != null && paintedSquares != null) {
        observer((
          variant: _variant,
          size: size,
          squares: paintedSquares,
          obstacles: obstacles,
        ));
      }
    }
    super.paint(context, offset);
  }

  void _paintMatrix(
    Canvas canvas,
    Size size,
    List<Rect> obstacles,
    List<Rect>? paintedSquares,
  ) {
    const cell = AppDesignContract.boxMatrixCellSize;
    const pitch = AppDesignContract.boxMatrixPitch;
    if (size.width < cell + 8.0 || size.height < cell + 8.0) return;

    final paint = Paint()..isAntiAlias = false;
    final hasPalette = _paletteColors != null && _paletteColors!.isNotEmpty;
    final t = _motion ? Curves.easeInOut.transform(_pulse.value) : 0.0;
    final breathe = _motion ? math.sin(_pulse.value * math.pi) : 0.0;

    void drawIfClear(Rect square, Color cellColor, double alpha, double maxA) {
      final clamped = alpha.clamp(0.0, maxA);
      if (clamped <= 0.004) return;
      if (!AppDesignContract.isPixelSquareOutsideSafeZones(square, obstacles)) {
        return;
      }
      final spatialColor = _endColor == null
          ? cellColor
          : Color.lerp(
              _color,
              _endColor,
              (square.center.dx / size.width).clamp(0.0, 1.0),
            )!;
      paint.color = spatialColor.withValues(alpha: clamped);
      canvas.drawRect(square, paint);
      paintedSquares?.add(square);
    }

    switch (_variant) {
      case AppPixelMatrixVariant.banner:
        final cols = ((size.width - 8.0 - cell) / pitch).floor() + 1;
        final rows = ((size.height - 8.0 - cell) / pitch).floor() + 1;
        if (cols <= 0 || rows <= 0) return;
        final gridW = (cols - 1) * pitch + cell;
        final gridH = (rows - 1) * pitch + cell;
        final startX = (size.width - 4.0 - gridW).clamp(4.0, size.width);
        final startY = ((size.height - gridH) / 2.0).floorToDouble().clamp(
          4.0,
          size.height,
        );
        for (var c = 0; c < cols; c++) {
          final x = startX + c * pitch;
          final normX = cols > 1 ? c / (cols - 1) : 1.0;
          final readingZone = 0.24 + 0.76 * Curves.easeOut.transform(normX);
          for (var r = 0; r < rows; r++) {
            final y = startY + r * pitch;
            final baseH = _hash(c, r, 11);
            var alpha = baseH < 105
                ? 0.032
                : baseH < 195
                ? 0.072
                : 0.125;
            if (_motion) {
              final prevSpark = _hash(c, r, _batch + 96) > 226 ? 1.0 : 0.0;
              final nextSpark = _hash(c, r, _batch + 97) > 226 ? 1.0 : 0.0;
              final spark = prevSpark * (1.0 - t) + nextSpark * t;
              alpha += spark * 0.14 + breathe * nextSpark * 0.06;
            }
            drawIfClear(
              Rect.fromLTWH(x, y, cell, cell),
              _cellColor(c, r),
              alpha * readingZone * _intensity,
              hasPalette ? 0.44 : 0.30,
            );
          }
        }

      case AppPixelMatrixVariant.dialogHeader:
      case AppPixelMatrixVariant.corner:
        final span = _variant == AppPixelMatrixVariant.dialogHeader
            ? size.width / 2
            : (size.width * 0.46).clamp(cell + 8.0, 176.0);
        final minX = math.max(4.0, size.width - span);
        final rightX = size.width - 5.0 - cell;
        if (rightX < minX) return;
        final rows = ((size.height - 8.0 - cell) / pitch).floor() + 1;
        if (rows <= 0) return;
        final gridH = (rows - 1) * pitch + cell;
        final startY = ((size.height - gridH) / 2.0).floorToDouble().clamp(
          4.0,
          size.height,
        );
        var col = 0;
        for (var x = rightX; x >= minX; x -= pitch) {
          final ratio = (1.0 - ((rightX - x) / math.max(1.0, span))).clamp(
            0.0,
            1.0,
          );
          for (var r = 0; r < rows; r++) {
            final y = startY + r * pitch;
            final baseH = _hash(col, r, 23);
            var alpha = baseH < 110 ? 0.048 : 0.112;
            if (_motion) {
              final prevSpark = _hash(col, r, _batch + 40) > 218 ? 1.0 : 0.0;
              final nextSpark = _hash(col, r, _batch + 41) > 218 ? 1.0 : 0.0;
              final spark = prevSpark * (1.0 - t) + nextSpark * t;
              alpha += spark * 0.18 + breathe * nextSpark * 0.07;
            }
            drawIfClear(
              Rect.fromLTWH(x, y, cell, cell),
              _cellColor(col, r),
              alpha * ratio * _intensity,
              hasPalette ? 0.56 : 0.40,
            );
          }
          col++;
        }

      case AppPixelMatrixVariant.ambient:
        final cols = ((size.width - 12.0 - cell) / pitch).floor() + 1;
        final rows = ((size.height - 12.0 - cell) / pitch).floor() + 1;
        if (cols <= 0 || rows <= 0) return;
        final gridW = (cols - 1) * pitch + cell;
        final gridH = (rows - 1) * pitch + cell;
        final startX = ((size.width - gridW) / 2.0).floorToDouble().clamp(
          6.0,
          size.width,
        );
        final startY = ((size.height - gridH) / 2.0).floorToDouble().clamp(
          6.0,
          size.height,
        );
        // Dual-edge fade: crisp 5dp/10dp squares along left and right borders
        // fading smoothly inward while the center stays calm and clear.
        final edgeSpan = (size.width * 0.34).clamp(42.0, 220.0);
        for (var c = 0; c < cols; c++) {
          final x = startX + c * pitch;
          final distLeft = x - startX;
          final distRight = (startX + gridW - cell) - x;
          final edgeDist = math.min(distLeft, distRight);
          if (edgeDist > edgeSpan) continue;
          final edgeFade = Curves.easeOut.transform(
            (1.0 - edgeDist / edgeSpan).clamp(0.0, 1.0),
          );
          for (var r = 0; r < rows; r++) {
            final y = startY + r * pitch;
            final baseH = _hash(c, r, 5);
            var alpha = baseH < 130 ? 0.052 : 0.098;
            if (_motion) {
              final prevSpark = _hash(c, r, _batch + 70) > 232 ? 1.0 : 0.0;
              final nextSpark = _hash(c, r, _batch + 71) > 232 ? 1.0 : 0.0;
              final spark = prevSpark * (1.0 - t) + nextSpark * t;
              alpha += spark * 0.16 + breathe * nextSpark * 0.06;
            }
            drawIfClear(
              Rect.fromLTWH(x, y, cell, cell),
              _cellColor(c, r),
              alpha * edgeFade * _intensity,
              hasPalette ? 0.50 : 0.36,
            );
          }
        }
    }
  }
}

/// Interactive cursor-following radial spotlight sheen for studio cards.
class AppSpotlightSurface extends StatefulWidget {
  const AppSpotlightSurface({
    super.key,
    required this.color,
    required this.child,
    this.enabled = true,
    this.radius = 220,
    this.maxAlpha = 0.14,
    this.borderRadius = AppRadius.card,
  });

  final Color color;
  final Widget child;
  final bool enabled;
  final double radius;
  final double maxAlpha;
  final double borderRadius;

  @override
  State<AppSpotlightSurface> createState() => _AppSpotlightSurfaceState();
}

class _AppSpotlightSurfaceState extends State<AppSpotlightSurface> {
  Offset? _pointer;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final disable =
        !widget.enabled ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    if (disable) return widget.child;

    return MouseRegion(
      opaque: false,
      onEnter: (event) => setState(() {
        _hovered = true;
        _pointer = event.localPosition;
      }),
      onHover: (event) {
        final next = event.localPosition;
        if (_pointer == null || (next - _pointer!).distanceSquared > 1.5) {
          setState(() => _pointer = next);
        }
      },
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _hovered ? 1.0 : 0.0,
                duration: AppMotion.duration(context, AppDurations.fast),
                curve: AppCurves.decelerate,
                child: CustomPaint(
                  painter: _SpotlightPainter(
                    center: _pointer,
                    color: widget.color,
                    radius: widget.radius,
                    maxAlpha: widget.maxAlpha,
                    borderRadius: widget.borderRadius,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.center,
    required this.color,
    required this.radius,
    required this.maxAlpha,
    required this.borderRadius,
  });

  final Offset? center;
  final Color color;
  final double radius;
  final double maxAlpha;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final c = center;
    if (c == null || size.isEmpty) return;
    final rect = Offset.zero & size;
    final normX = (c.dx / size.width) * 2 - 1;
    final normY = (c.dy / size.height) * 2 - 1;
    final maxDim = math.max(size.width, size.height).clamp(1.0, 9999.0);
    final fillPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(normX, normY),
        radius: radius / maxDim,
        colors: [
          color.withValues(alpha: maxAlpha),
          color.withValues(alpha: maxAlpha * 0.28),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, fillPaint);

    final rimRect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(borderRadius),
    );
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = RadialGradient(
        center: Alignment(normX, normY),
        radius: (radius * 0.65) / maxDim,
        colors: [
          color.withValues(alpha: (maxAlpha * 2.6).clamp(0.0, 0.42)),
          color.withValues(alpha: (maxAlpha * 0.9).clamp(0.0, 0.18)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rimRect, rimPaint);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.center != center ||
      old.color != color ||
      old.radius != radius ||
      old.maxAlpha != maxAlpha ||
      old.borderRadius != borderRadius;
}

/// Staggers major page sections with a bounded cascade delay.
class AppStaggeredItem extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration duration;
  final Offset beginOffset;

  const AppStaggeredItem({
    super.key,
    required this.index,
    required this.child,
    this.duration = AppDurations.normal,
    this.beginOffset = AppMotion.entranceOffset,
  });

  @override
  Widget build(BuildContext context) => AppEntranceMotion(
    delay: AppMotion.staggerDelay(index),
    duration: duration,
    beginOffset: beginOffset,
    child: child,
  );
}

/// A single, settling gesture for the module glyph. The layout, hit area and
/// semantic node stay fixed as the surrounding ticks fan out and disappear.
class AppModuleReveal extends StatelessWidget {
  const AppModuleReveal({super.key, required this.color, required this.child});
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppReadingScope.of(context) ||
        MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    Widget draw(BuildContext context, double t, Widget? glyph) {
      final phase = const Interval(
        .08,
        .91,
        curve: Curves.easeOutBack,
      ).transform(t);
      return CustomPaint(
        foregroundPainter: _ModuleTicks(color, t),
        child: Transform.rotate(
          angle: -.28 * (1 - phase),
          child: Transform.scale(scale: .68 + .32 * phase, child: glyph),
        ),
      );
    }

    final sequence = AppMotionSequence.of(context);
    if (sequence != null) {
      return AnimatedBuilder(
        animation: sequence,
        builder: (context, glyph) => draw(context, sequence.value, glyph),
        child: child,
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.slow + AppDurations.tabSwitch,
      builder: draw,
      child: child,
    );
  }
}

class _ModuleTicks extends CustomPainter {
  const _ModuleTicks(this.color, this.t);
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final progress = Curves.easeOutQuad.transform(t);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = color.withValues(alpha: .78 * math.sin(math.pi * t));
    final radius = size.shortestSide * (.44 + .19 * progress);
    final center = size.center(Offset.zero);
    for (var i = 0; i < 8; i++) {
      final angle = (i + progress * .45) * math.pi / 4;
      final axis = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + axis * radius,
        center + axis * (radius + 4 * (1 - t)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ModuleTicks old) => color != old.color || t != old.t;
}

/// Shared transition for UI whose semantic state changes in-place,
/// such as status badges and compact state indicators.
class AppAnimatedSwap extends StatelessWidget {
  final Object switchKey;
  final Widget child;

  final Duration duration;

  const AppAnimatedSwap({
    super.key,
    required this.switchKey,
    required this.child,
    this.duration = AppDurations.fast,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = AppMotion.duration(context, duration);

    return AnimatedSwitcher(
      duration: effectiveDuration,
      reverseDuration: effectiveDuration,
      switchInCurve: AppCurves.decelerate,
      switchOutCurve: AppCurves.accelerate,
      transitionBuilder: (child, animation) {
        final scaleAnimation = Tween<double>(
          begin: 0.985,
          end: 1,
        ).animate(animation);
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slideAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey<Object>(switchKey), child: child),
    );
  }
}

/// Shared fade-and-settle transition for replacing larger content states.
///
/// Use this for loading/error/content swaps rather than for every small text
/// update. The transition respects the operating system reduced-motion
/// preference through [AppMotion.duration].
class AppContentTransition extends StatelessWidget {
  final Object switchKey;
  final Widget child;

  final Duration duration;
  final Offset beginOffset;

  const AppContentTransition({
    super.key,
    required this.switchKey,
    required this.child,
    this.duration = AppDurations.normal,
    this.beginOffset = const Offset(0, 0.012),
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = AppMotion.duration(context, duration);

    return AnimatedSwitcher(
      duration: effectiveDuration,
      reverseDuration: effectiveDuration,
      switchInCurve: AppCurves.decelerate,
      switchOutCurve: AppCurves.accelerate,
      transitionBuilder: (child, animation) {
        final slideAnimation = Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slideAnimation, child: child),
        );
      },
      child: KeyedSubtree(key: ValueKey<Object>(switchKey), child: child),
    );
  }
}

/// Animates numeric values while keeping their existing prefix/suffix.
///
/// Examples:
/// 49% -> animated number + %
/// 128 -> animated integer
/// RM 42.5 -> prefix and decimal precision remain intact.
///
/// Non-numeric strings fall back to a normal Text widget.
class AppAnimatedValueText extends StatelessWidget {
  final String value;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final Duration duration;

  const AppAnimatedValueText({
    super.key,
    required this.value,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.duration = AppDurations.slow,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(value);

    if (match == null) {
      return Text(
        value,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final rawNumber = match.group(0)!;
    final target = double.tryParse(rawNumber);

    if (target == null) {
      return Text(
        value,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final decimalIndex = rawNumber.indexOf('.');
    final decimalPlaces = decimalIndex < 0
        ? 0
        : rawNumber.length - decimalIndex - 1;

    final prefix = value.substring(0, match.start);
    final suffix = value.substring(match.end);

    return Semantics(
      label: value,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: target),
          duration: AppMotion.duration(context, duration),
          curve: AppMotion.emphasizedCurve,
          builder: (context, animatedValue, child) {
            return Text(
              '$prefix${animatedValue.toStringAsFixed(decimalPlaces)}$suffix',
              style: effectiveStyle,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
            );
          },
        ),
      ),
    );
  }
}
