import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Explicitly marks a foreground widget (such as a status pill, animated
/// connection dot, or custom vector icon) as a protected safe-zone obstacle for
/// both Tier 1 (`TraineeGridBackdrop`, 5.0 dp) and Tier 2
/// (`AppPixelMatrixOverlay`, 3.0 dp) matrix renderers.
class AppMatrixSafeZoneObstacle extends SingleChildRenderObjectWidget {
  const AppMatrixSafeZoneObstacle({
    super.key,
    this.enabled = true,
    this.extraPadding = 0.0,
    super.child,
  });

  final bool enabled;
  final double extraPadding;

  @override
  RenderMatrixSafeZoneObstacle createRenderObject(BuildContext context) =>
      RenderMatrixSafeZoneObstacle(
        enabled: enabled,
        extraPadding: extraPadding,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMatrixSafeZoneObstacle renderObject,
  ) {
    renderObject
      ..enabled = enabled
      ..extraPadding = extraPadding;
  }
}

/// Render object paired with [AppMatrixSafeZoneObstacle].
class RenderMatrixSafeZoneObstacle extends RenderProxyBox {
  RenderMatrixSafeZoneObstacle({
    this._enabled = true,
    this._extraPadding = 0.0,
  });

  bool _enabled;
  bool get enabled => _enabled;
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
  }

  double _extraPadding;
  double get extraPadding => _extraPadding;
  set extraPadding(double value) {
    if (_extraPadding == value) return;
    _extraPadding = value;
  }
}

/// Explicitly marks a purely decorative layer (such as a fade-to-transparent
/// hover sheen or accent wash) so safe-zone obstacle collection skips it.
class AppMatrixSafeZoneIgnore extends SingleChildRenderObjectWidget {
  const AppMatrixSafeZoneIgnore({super.key, super.child});

  @override
  RenderMatrixSafeZoneIgnore createRenderObject(BuildContext context) =>
      RenderMatrixSafeZoneIgnore();
}

/// Render object paired with [AppMatrixSafeZoneIgnore].
class RenderMatrixSafeZoneIgnore extends RenderProxyBox {}

/// Collects live post-layout obstacle rects in [host]'s local coordinate space.
///
/// Supports three topologies used across SMART-LM V2:
/// 1. Explicit foreground sibling subtree ([explicitSubtree], e.g.
///    `TraineeGridBackdrop.behind`).
/// 2. Direct child subtree (`host` wraps foreground widgets, e.g. `AppAlert`,
///    `AppEmptyState`, `_ToastCardContent`, `AppUploadTarget`, `AuthScaffold`).
/// 3. Overlay-only sibling inside a `Stack` (`host` has no child, e.g.
///    Emberlyn sidebar card, Work desktop module card, FAQ/guide hero). In this
///    mode, walks up to the enclosing [RenderStack] and scans every later
///    sibling branch painted above [host].
List<Rect> collectMatrixSafeZoneObstacles(
  RenderBox host, {
  required double safeZone,
  bool includeBoxes = false,
  RenderBox? explicitSubtree,
  RenderObject? skipNode,
}) {
  if (!host.attached || !host.hasSize || host.size.isEmpty) {
    return const <Rect>[];
  }

  final hostSize = host.size;
  final hostBounds = Offset.zero & hostSize;
  final cullBounds = hostBounds.inflate(safeZone + 16.0);

  RenderObject? commonAncestor;
  Matrix4? commonToHost;
  final scanRoots = <RenderObject>[];

  if (explicitSubtree != null) {
    if (!explicitSubtree.attached || !explicitSubtree.hasSize) {
      return const <Rect>[];
    }
    commonAncestor = _findCommonAncestor(host, explicitSubtree);
    if (commonAncestor == null) return const <Rect>[];
    commonToHost = Matrix4.tryInvert(host.getTransformTo(commonAncestor));
    if (commonToHost == null) return const <Rect>[];
    scanRoots.add(explicitSubtree);
  } else if (host is RenderObjectWithChildMixin<RenderBox> &&
      (host as RenderObjectWithChildMixin<RenderBox>).child != null) {
    commonAncestor = host;
    commonToHost = null;
    scanRoots.add((host as RenderObjectWithChildMixin<RenderBox>).child!);
  } else {
    final stackMatch = _findEnclosingStackBranch(host);
    if (stackMatch == null) return const <Rect>[];
    commonAncestor = stackMatch.stack;
    commonToHost = Matrix4.tryInvert(host.getTransformTo(stackMatch.stack));
    if (commonToHost == null) return const <Rect>[];

    var passedHostBranch = false;
    stackMatch.stack.visitChildren((child) {
      if (identical(child, stackMatch.branchRoot)) {
        passedHostBranch = true;
        return;
      }
      if (passedHostBranch) {
        scanRoots.add(child);
      }
    });
  }

  if (scanRoots.isEmpty) return const <Rect>[];

  final obstacles = <Rect>[];

  Rect? transformToHost(RenderBox node, Rect localRect) {
    if (localRect.isEmpty) return null;
    final nodeToCommon = node.getTransformTo(commonAncestor);
    final Matrix4 matrix;
    if (commonToHost != null) {
      matrix = Matrix4.copy(commonToHost)..multiply(nodeToCommon);
    } else {
      matrix = nodeToCommon;
    }
    final mapped = MatrixUtils.transformRect(matrix, localRect);
    if (!mapped.isFinite || mapped.isEmpty) return null;
    return mapped;
  }

  void addMapped(RenderBox node, Rect localRect, Rect? activeClip) {
    var mapped = transformToHost(node, localRect);
    if (mapped == null) return;
    if (activeClip != null) {
      mapped = mapped.intersect(activeClip);
      if (mapped.isEmpty) return;
    }
    if (!mapped.overlaps(cullBounds)) return;
    obstacles.add(mapped);
  }

  void visit(RenderObject node, Rect? activeClip) {
    if (identical(node, host) || identical(node, skipNode)) return;
    if (node is RenderMatrixSafeZoneIgnore) return;
    if (node is RenderOffstage && node.offstage) return;
    if (node is RenderOpacity && node.opacity <= 0.001) return;
    if (node is RenderAnimatedOpacity && node.opacity.value <= 0.001) return;
    if (node is RenderSliverAnimatedOpacity && node.opacity.value <= 0.001) {
      return;
    }

    var nextClip = activeClip;
    if (node is RenderBox && node.hasSize && !node.size.isEmpty) {
      if (_isClippingContainer(node)) {
        final clipBox = transformToHost(node, Offset.zero & node.size);
        if (clipBox != null) {
          nextClip = nextClip == null ? clipBox : nextClip.intersect(clipBox);
          if (nextClip.isEmpty || !nextClip.overlaps(cullBounds)) return;
        }
      }

      if (node is RenderMatrixSafeZoneObstacle && node.enabled) {
        addMapped(
          node,
          (Offset.zero & node.size).inflate(node.extraPadding),
          nextClip,
        );
      } else if (node is RenderParagraph) {
        _collectParagraphObstacles(
          node,
          (localRect) => addMapped(node, localRect, nextClip),
        );
      } else if (node is RenderEditable) {
        addMapped(node, Offset.zero & node.size, nextClip);
      } else if (node is RenderImage) {
        addMapped(node, Offset.zero & node.size, nextClip);
      } else if (includeBoxes) {
        if (node is RenderDecoratedBox &&
            _isProtectableForegroundDecoration(node.decoration)) {
          _addBoxIfNotFullHost(
            node,
            hostSize,
            nextClip,
            transformToHost,
            cullBounds,
            obstacles,
          );
        } else if (node is RenderPhysicalModel && node.color.a > 0.01) {
          _addBoxIfNotFullHost(
            node,
            hostSize,
            nextClip,
            transformToHost,
            cullBounds,
            obstacles,
          );
        } else if (node is RenderPhysicalShape && node.color.a > 0.01) {
          _addBoxIfNotFullHost(
            node,
            hostSize,
            nextClip,
            transformToHost,
            cullBounds,
            obstacles,
          );
        }
      } else if (node is RenderDecoratedBox &&
          node.size.width <= 18.0 &&
          node.size.height <= 18.0 &&
          _hasVisibleSolidFill(node.decoration)) {
        // Protect standalone inline status dots (e.g. connection / unread dots)
        // painted directly on the ambient dot-matrix canvas.
        addMapped(node, Offset.zero & node.size, nextClip);
      }
    }

    node.visitChildren((child) => visit(child, nextClip));
  }

  for (final root in scanRoots) {
    visit(root, null);
  }
  return obstacles;
}

void _addBoxIfNotFullHost(
  RenderBox node,
  Size hostSize,
  Rect? activeClip,
  Rect? Function(RenderBox node, Rect localRect) transformToHost,
  Rect cullBounds,
  List<Rect> obstacles,
) {
  var mapped = transformToHost(node, Offset.zero & node.size);
  if (mapped == null) return;
  if (activeClip != null) {
    mapped = mapped.intersect(activeClip);
    if (mapped.isEmpty) return;
  }
  if (!mapped.overlaps(cullBounds)) return;
  final coversWholeHost =
      mapped.width >= hostSize.width * 0.85 &&
      mapped.height >= hostSize.height * 0.85;
  if (!coversWholeHost) {
    obstacles.add(mapped);
  }
}

void _collectParagraphObstacles(
  RenderParagraph node,
  void Function(Rect localRect) emit,
) {
  final plainText = node.text.toPlainText(
    includeSemanticsLabels: false,
    includePlaceholders: true,
  );
  if (plainText.trim().isEmpty) return;

  // Material `Icon` and single/two-glyph symbols render via `RenderParagraph`.
  // Use the full layout box so icon glyph overhangs stay 100% protected.
  if (plainText.runes.length <= 2 &&
      node.size.width <= 64.0 &&
      node.size.height <= 64.0) {
    emit(Offset.zero & node.size);
    return;
  }

  final boxes = node.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: plainText.length),
  );
  if (boxes.isEmpty) {
    emit(Offset.zero & node.size);
    return;
  }

  var emittedAny = false;
  for (var i = 0; i < boxes.length; i++) {
    var rect = boxes[i].toRect();
    if (rect.width <= 0.1 || rect.height <= 0.1) continue;
    if (i == boxes.length - 1 &&
        node.overflow == TextOverflow.ellipsis &&
        node.didExceedMaxLines) {
      rect = node.textDirection == TextDirection.rtl
          ? Rect.fromLTRB(0.0, rect.top, rect.right, rect.bottom)
          : Rect.fromLTRB(
              rect.left,
              rect.top,
              math.max(rect.right, node.size.width),
              rect.bottom,
            );
    }
    emit(rect);
    emittedAny = true;
  }
  if (!emittedAny) {
    emit(Offset.zero & node.size);
  }
}

bool _isClippingContainer(RenderBox node) {
  if (node is RenderClipRect) return node.clipBehavior != Clip.none;
  if (node is RenderClipRRect) return node.clipBehavior != Clip.none;
  if (node is RenderClipPath) return node.clipBehavior != Clip.none;
  if (node is RenderViewport) return node.clipBehavior != Clip.none;
  return false;
}

bool _hasVisibleSolidFill(Decoration decoration) {
  if (decoration is BoxDecoration) {
    return decoration.color != null && decoration.color!.a > 0.01;
  }
  if (decoration is ShapeDecoration) {
    return decoration.color != null && decoration.color!.a > 0.01;
  }
  return false;
}

bool _isProtectableForegroundDecoration(Decoration decoration) {
  if (decoration is BoxDecoration) {
    final hasFill = decoration.color != null && decoration.color!.a > 0.01;
    final hasBorder = _boxBorderIsVisible(decoration.border);
    final hasOpaqueGradient =
        decoration.gradient != null &&
        decoration.gradient!.colors.isNotEmpty &&
        decoration.gradient!.colors.every((c) => c.a > 0.01);
    return hasFill || hasBorder || hasOpaqueGradient;
  }
  if (decoration is ShapeDecoration) {
    final hasFill = decoration.color != null && decoration.color!.a > 0.01;
    final hasOpaqueGradient =
        decoration.gradient != null &&
        decoration.gradient!.colors.isNotEmpty &&
        decoration.gradient!.colors.every((c) => c.a > 0.01);
    final shape = decoration.shape;
    final hasBorder =
        shape is OutlinedBorder &&
        shape.side.style == BorderStyle.solid &&
        shape.side.width > 0 &&
        shape.side.color.a > 0.01;
    return hasFill || hasBorder || hasOpaqueGradient;
  }
  return false;
}

bool _boxBorderIsVisible(BoxBorder? border) {
  if (border == null) return false;
  if (border is Border) {
    return _sideVisible(border.top) ||
        _sideVisible(border.right) ||
        _sideVisible(border.bottom) ||
        _sideVisible(border.left);
  }
  if (border is BorderDirectional) {
    return _sideVisible(border.top) ||
        _sideVisible(border.start) ||
        _sideVisible(border.end) ||
        _sideVisible(border.bottom);
  }
  return border.dimensions != EdgeInsets.zero;
}

bool _sideVisible(BorderSide side) =>
    side.style == BorderStyle.solid && side.width > 0 && side.color.a > 0.01;

RenderObject? _findCommonAncestor(RenderObject a, RenderObject b) {
  final ancestorsOfA = <RenderObject>{};
  RenderObject? cur = a;
  for (var i = 0; i < 24 && cur != null; i++) {
    ancestorsOfA.add(cur);
    cur = cur.parent;
  }
  cur = b;
  for (var i = 0; i < 24 && cur != null; i++) {
    if (ancestorsOfA.contains(cur)) return cur;
    cur = cur.parent;
  }
  return null;
}

({RenderStack stack, RenderObject branchRoot})? _findEnclosingStackBranch(
  RenderObject host,
) {
  RenderObject branchRoot = host;
  RenderObject? cur = host.parent;
  for (var hop = 0; hop < 12 && cur != null; hop++) {
    if (cur is RenderStack) {
      return (stack: cur, branchRoot: branchRoot);
    }
    branchRoot = cur;
    cur = cur.parent;
  }
  return null;
}
