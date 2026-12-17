import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'shared/widgets/app_motion.dart';

/// Icons react to their whole control, even if the pointer is over its label.
/// The control still owns activation, focus traversal, semantics and hit tests.
class _IconStates extends InheritedWidget {
  const _IconStates({
    required this.engaged,
    required this.disabled,
    required this.press,
    required super.child,
  });

  final bool engaged, disabled;
  final int press;

  @override
  bool updateShouldNotify(_IconStates oldWidget) =>
      engaged != oldWidget.engaged ||
      press != oldWidget.press ||
      disabled != oldWidget.disabled;
}

Widget iconButtonLayer(
  BuildContext c,
  Set<WidgetState> states,
  Widget? child,
) => _IconStates(
  engaged:
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused),
  disabled: states.contains(WidgetState.disabled),
  press: states.contains(WidgetState.pressed) ? 1 : 0,
  child: child ?? const SizedBox.shrink(),
);

extension IconInteraction on Widget {
  /// For InkWell, list rows, menus and other controls without a ButtonStyle.
  Widget withIconMotion({bool? selected}) {
    final disabled = switch (this) {
      InkWell w => w.onTap == null && w.onLongPress == null,
      IconButton w => w.onPressed == null,
      ListTile w => !w.enabled,
      ChoiceChip w => w.onSelected == null,
      FilterChip w => w.onSelected == null,
      _ => false,
    };
    final active =
        selected ??
        switch (this) {
          ChoiceChip w => w.selected,
          FilterChip w => w.selected,
          _ => null,
        };
    final region = _IconRegion(disabled: disabled, child: this);
    // Cards already have one motion owner surrounding their material.
    if (active == null && this is! IconButton && this is! ListTile) {
      return region;
    }
    return AppInteractiveMotion(
      entrance: null,
      enabled: !disabled,
      selected: active,
      pressScale: this is ListTile ? .98 : .94,
      hoverOffset: this is ListTile
          ? const Offset(.008, 0)
          : const Offset(0, -.035),
      hoverScale: this is ListTile ? 1 : 1.018,
      child: region,
    );
  }
}

class _IconRegion extends StatefulWidget {
  const _IconRegion({required this.child, required this.disabled});
  final Widget child;
  final bool disabled;

  @override
  State<_IconRegion> createState() => _IconRegionState();
}

class _IconRegionState extends State<_IconRegion> {
  bool _hover = false, _focus = false;
  int _press = 0;

  @override
  Widget build(BuildContext c) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (v) {
      if (mounted && _focus != v) setState(() => _focus = v);
    },
    child: MouseRegion(
      opaque: false,
      hitTestBehavior: HitTestBehavior.deferToChild,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Listener(
        onPointerDown: widget.disabled ? null : (_) => setState(() => _press++),
        child: _IconStates(
          engaged: _hover || _focus,
          disabled: widget.disabled,
          press: _press,
          child: widget.child,
        ),
      ),
    ),
  );
}

enum IconMove {
  forward,
  back,
  up,
  down,
  rotate,
  gear,
  book,
  flask,
  chart,
  nod,
  confirm,
  shake,
  sparkle,
  blink,
  write,
  rock,
  twist,
  flip,
  fly,
  press,
  bolt,
  lift;

  static IconMove forGlyph(IconData? icon) => switch (icon) {
    Icons.arrow_forward_rounded ||
    Icons.chevron_right_rounded ||
    Icons.play_arrow_rounded ||
    Icons.play_circle_fill_rounded ||
    Icons.login_rounded ||
    Icons.logout_rounded => forward,
    Icons.arrow_back ||
    Icons.arrow_back_rounded ||
    Icons.chevron_left_rounded => back,
    Icons.expand_less || Icons.arrow_upward_rounded => up,
    Icons.expand_more || Icons.expand_more_rounded => down,
    Icons.sync ||
    Icons.history_rounded ||
    Icons.track_changes_rounded ||
    Icons.refresh_rounded ||
    Icons.replay_rounded ||
    Icons.rotate_right_rounded ||
    Icons.threed_rotation_rounded ||
    Icons.language_rounded ||
    Icons.radar_rounded ||
    Icons.donut_large_rounded => rotate,
    Icons.settings_rounded || Icons.settings_outlined => gear,
    Icons.menu_book_rounded ||
    Icons.menu_book_outlined ||
    Icons.auto_stories_outlined ||
    Icons.description_outlined ||
    Icons.layers_outlined ||
    Icons.article_outlined ||
    Icons.school_outlined => book,
    Icons.science_outlined ||
    Icons.casino_rounded ||
    Icons.casino_outlined => flask,
    Icons.insights_rounded ||
    Icons.pie_chart_outline_rounded ||
    Icons.account_tree_outlined ||
    Icons.route_rounded ||
    Icons.auto_graph_rounded ||
    Icons.bar_chart_rounded ||
    Icons.show_chart_rounded => chart,
    Icons.person_outline_rounded ||
    Icons.person_rounded ||
    Icons.manage_accounts_outlined ||
    Icons.group_add_outlined ||
    Icons.person_add_alt_1_rounded => nod,
    Icons.check_circle ||
    Icons.check_rounded ||
    Icons.check_circle_rounded ||
    Icons.check_circle_outline ||
    Icons.check_circle_outline_rounded ||
    Icons.mark_email_read_outlined ||
    Icons.cloud_done_outlined ||
    Icons.task_alt_rounded => confirm,
    Icons.cancel_rounded ||
    Icons.cancel_outlined ||
    Icons.delete_outline ||
    Icons.delete_outline_rounded ||
    Icons.lock_outline_rounded ||
    Icons.lock_rounded ||
    Icons.cloud_off_outlined => shake,
    Icons.tips_and_updates_outlined ||
    Icons.lightbulb_outline_rounded ||
    Icons.light_mode_outlined ||
    Icons.wb_sunny_rounded ||
    Icons.wb_sunny_outlined ||
    Icons.wb_twilight_rounded ||
    Icons.auto_awesome_rounded ||
    Icons.emoji_events_outlined => sparkle,
    Icons.visibility_outlined || Icons.visibility_off_outlined => blink,
    Icons.add_comment_outlined ||
    Icons.edit_note_rounded ||
    Icons.edit_outlined => write,
    Icons.schedule_rounded ||
    Icons.dark_mode_outlined ||
    Icons.dark_mode_rounded ||
    Icons.nightlight_round => rock,
    Icons.hub_outlined ||
    Icons.percent_rounded ||
    Icons.change_history_rounded ||
    Icons.close_rounded ||
    Icons.hexagon_outlined ||
    Icons.tag => twist,
    Icons.view_in_ar_outlined ||
    Icons.view_in_ar_rounded ||
    Icons.toll_rounded => flip,
    Icons.mail_outline_rounded || Icons.devices_rounded => fly,
    Icons.touch_app_rounded ||
    Icons.more_horiz_rounded ||
    Icons.circle_outlined ||
    Icons.save_outlined => press,
    Icons.bolt_rounded => bolt,
    Icons.forum_outlined ||
    Icons.image_outlined ||
    Icons.qr_code_rounded ||
    Icons.videocam_outlined ||
    Icons.copy_outlined ||
    Icons.quiz_outlined ||
    Icons.info_outline_rounded => lift,
    _ => lift,
  };
}

/// Keeps the actual Material Icon in the tree for inherited styling and labels.
class MotionIcon extends StatelessWidget {
  const MotionIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.shadows,
    this.semanticLabel,
    this.active = false,
  });
  final IconData? icon;
  final double? size;
  final Color? color;
  final List<Shadow>? shadows;
  final String? semanticLabel;
  final bool active;

  @override
  Widget build(BuildContext c) => IconMotion(
    move: IconMove.forGlyph(icon),
    identity: icon,
    active: active,
    child: Icon(
      icon,
      size: size,
      color: color,
      shadows: shadows,
      semanticLabel: semanticLabel,
    ),
  );
}

/// One finite impulse per interaction. The artwork returns to its exact
/// resting position. No ticker runs while reading or when motion is reduced.
class IconMotion extends StatefulWidget {
  const IconMotion({
    super.key,
    required this.move,
    this.identity,
    this.active = false,
    required this.child,
  }) : draw = null;

  const IconMotion.draw({
    super.key,
    required this.move,
    required this.identity,
    required this.active,
    required Widget Function(double amount) this.draw,
  }) : child = null;

  final IconMove move;
  final Object? identity;
  final bool active;
  final Widget? child;
  final Widget Function(double amount)? draw;

  @override
  State<IconMotion> createState() => _IconMotionState();
}

enum _Cue { appear, highlight, press, change }

class _IconMotionState extends State<IconMotion>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    value: 1,
    animationBehavior: AnimationBehavior.preserve,
  );
  _Cue _cue = _Cue.appear;
  bool _ready = false, _off = false, _inside = false;
  _IconStates? _states;

  void _start(_Cue cue) {
    if (_off) return;
    _cue = cue;
    _progress.duration = switch (cue) {
      _Cue.appear => const Duration(milliseconds: 340),
      _Cue.press => const Duration(milliseconds: 450),
      _Cue.change => const Duration(milliseconds: 580),
      _Cue.highlight => const Duration(milliseconds: 560),
    };
    _progress.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final old = _states;
    final next = context.dependOnInheritedWidgetOfExactType<_IconStates>();
    _states = next;
    _off =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled ||
        (next?.disabled ?? false);
    if (_off) {
      if (_progress.value != 1) _progress.value = 1;
    } else if (!_ready) {
      _start(_Cue.appear);
    } else if (next != null && old != null) {
      if (next.press != old.press && next.press > 0) {
        _start(_Cue.press);
      } else if (next.engaged && !old.engaged) {
        _start(_Cue.highlight);
      }
    }
    _ready = true;
  }

  @override
  void didUpdateWidget(IconMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identity != widget.identity ||
        oldWidget.move != widget.move ||
        (!oldWidget.active && widget.active)) {
      _start(_Cue.change);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final art = AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (_, child) {
        final t = _progress.value;
        final body = child ?? widget.draw!(t);
        if (t == 1 || _off) {
          return Transform(
            alignment: Alignment.center,
            transformHitTests: false,
            transform: Matrix4.identity(),
            child: body,
          );
        }
        // Take off, cross the rest position, then settle. The press leads
        // with a short compression so a tap reads differently from a hover.
        final appear = _cue == _Cue.appear;
        final pressed = _cue == _Cue.press;
        final beat = pressed ? ((t - .1) / .9).clamp(0.0, 1.0) : t;
        final wave = beat < .64
            ? math.sin(math.pi * beat / .64)
            : -.19 * math.sin(math.pi * (beat - .64) / .36);
        final amount = appear ? wave * .54 : wave;
        final tap = pressed ? math.sin(math.pi * math.min(1.0, t * 5)) : 0.0;
        final scale = 1 - (appear ? .32 * math.pow(1 - t, 3) : 0) - .24 * tap;
        final (x, y, angle, grow) = switch (widget.move) {
          IconMove.forward => (5.8, 0.0, 0.0, .15),
          IconMove.back => (-5.8, 0.0, 0.0, .15),
          IconMove.up => (0.0, -4.8, 0.0, .16),
          IconMove.down => (0.0, 4.8, 0.0, .16),
          IconMove.gear => (0.0, 0.0, 1.65, .19),
          IconMove.rotate => (0.0, 0.0, 2.25, .15),
          IconMove.book => (0.0, -3.6, -.23, .18),
          IconMove.flask => (0.0, -3.4, .55 * math.cos(t * math.pi * 3), .16),
          IconMove.chart => (0.0, -2.8, 0.0, .17),
          IconMove.nod => (1.2, -3.3, -.30, .21),
          IconMove.confirm => (0.0, -2.6, -.15, .31),
          IconMove.shake => (4.0 * math.sin(7 * math.pi * t), 0.0, .12, .12),
          IconMove.sparkle => (0.0, -3.8, .48, .24),
          IconMove.blink => (0.0, -.8, 0.0, .10),
          IconMove.write => (4 * math.sin(5 * math.pi * t), -2.5, .24, .16),
          IconMove.rock => (-1.6, -3.2, .68 * math.cos(4 * math.pi * t), .15),
          IconMove.twist => (0.0, -1.7, -.92, .19),
          IconMove.flip => (0.0, -3.6, .13, .12),
          IconMove.fly => (4.1, -4.1, -.24, .1),
          IconMove.press => (0.0, 2.4, -.14, -.17),
          IconMove.bolt => (4 * math.cos(5 * math.pi * t), -4.6, .21, .2),
          IconMove.lift => (0.0, -4.2, 0.0, .19),
        };
        final size = scale + grow * amount;
        final blink = widget.move == IconMove.blink
            ? .84 * math.pow(math.max(0.0, amount), 4)
            : 0.0;
        final turn = widget.move == IconMove.flip ? 1.31 * amount : 0.0;
        return Transform(
          alignment: Alignment.center,
          transformHitTests: false,
          transform: Matrix4.identity()
            ..translateByDouble(x * amount, y * amount, 0, 1)
            ..rotateZ(angle * amount)
            ..rotateY(turn)
            ..scaleByDouble(size, size * (1 - blink), 1, 1),
          child: body,
        );
      },
    );
    if (_states != null || _off) return art;
    // Decorative icons have no enclosing button. Observe direct hover/touch
    // without installing a recogniser or creating another tab stop.
    return MouseRegion(
      opaque: false,
      onEnter: (_) {
        if (!_inside) _start(_Cue.highlight);
        _inside = true;
      },
      onExit: (_) => _inside = false,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _start(_Cue.press),
        child: art,
      ),
    );
  }
}
