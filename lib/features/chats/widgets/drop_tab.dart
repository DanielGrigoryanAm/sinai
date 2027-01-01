import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sinai/features/chat/chat_sounds.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';

/// A tab on the left or right screen edge, like an [EdgeTab] but round
/// and flowing into the edge with a curve both above and below, that can be moved: held for half a second, or pulled at once, it tears off the
/// edge as a drop of water (vibration, and a drop's sound) and follows the
/// finger; let go, it flies to the nearer side edge and melts into it with
/// a sound of its own.
///
/// Fills its parent; only the tab itself takes touches.
class DropTab extends StatefulWidget {
  const DropTab({
    super.key,
    required this.side,
    required this.centreY,
    required this.minY,
    required this.maxY,
    required this.color,
    required this.label,
    required this.onTap,
    required this.onLift,
    required this.onPlaced,
    required this.child,
  });

  /// Where the tab rests: the edge, and the height of its centre.
  final EdgeSide side;
  final double centreY;

  /// How far up and down its centre may go.
  final double minY;
  final double maxY;

  final Color color;
  final String label;
  final VoidCallback onTap;

  /// Held long enough or pulled: it is about to tear off.
  final VoidCallback onLift;

  /// Let go: its new place. The parent gives it back as [side] and
  /// [centreY].
  final void Function(EdgeSide side, double centreY) onPlaced;

  final Widget child;

  /// The tab's height without the curves, and how far from the edge its
  /// centre (the middle of its icon) is.
  static const height = 57.0;
  static const centreFromEdge = 29.5;

  @override
  State<DropTab> createState() => _DropTabState();
}

enum _Phase {
  /// Still, a part of the edge.
  rest,

  /// A finger is on it: it swells.
  press,

  /// Held long enough or pulled: coming away, a neck still joins it to the edge.
  pull,

  /// Torn off, under the finger.
  drag,

  /// Let go: flying to the edge, then melting into it.
  home,
}

class _DropTabState extends State<DropTab> with SingleTickerProviderStateMixin {
  static const _rest = DropTab.centreFromEdge;
  static const _r = DropShapes.radius;

  /// A flying drop this far from the edge touches it.
  static const _touch = _r + 4;

  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  _Phase _phase = _Phase.rest;
  double _width = 0;

  /// The drop's centre and its speed, px and px/s.
  Offset _c = Offset.zero;
  Offset _v = Offset.zero;

  /// Where the finger wants the centre, and where it was when touched.
  Offset _finger = Offset.zero;
  Offset _grabbed = Offset.zero;

  /// Where on the screen the finger came down.
  Offset _down = Offset.zero;

  /// Thrown: let go far from the edge before the neck broke. It still
  /// tears off, then flies to its new place.
  bool _thrown = false;

  /// The edge it is joined to, or flies to.
  late EdgeSide _side = widget.side;
  bool _attached = true;

  /// 1 is the tab's own shape, 0 a round drop on a neck.
  double _melt = 1;

  /// How much of the neck has grown after touching the edge.
  double _neck = 1;

  /// How long it has been pressed, 0 to 1.
  double _hold = 0;

  /// The drop's stretch, as a vector at twice its angle (so that left and
  /// right are one direction), and the speed of its change.
  Offset _stretch = Offset.zero;
  Offset _stretchV = Offset.zero;

  /// The pointed tail right after tearing off, and the bulge that stays
  /// on the edge for a moment.
  double _tail = 0;
  double _bulge = 0;
  EdgeSide _tornFrom = EdgeSide.right;
  double _tornY = 0;

  /// The centre's distance from [side]'s edge, and back.
  double _fromEdge(EdgeSide side, double x) =>
      side == EdgeSide.left ? x : _width - x;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _start(_Phase phase) {
    _phase = phase;
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tapDown(TapDownDetails _) {
    if (_phase != _Phase.rest) return;
    _hold = 0;
    _start(_Phase.press);
  }

  /// The finger left (or slid off) before the tab came loose.
  void _pressOver() {
    if (_phase == _Phase.press) _phase = _Phase.home;
  }

  void _lift() {
    HapticFeedback.heavyImpact();
    widget.onLift();
    _thrown = false;
    _grabbed = _finger = _c;
    _start(_attached ? _Phase.pull : _Phase.drag);
  }

  void _move(Offset global) {
    final to = _grabbed + (global - _down);
    const room = _r + 12;
    _finger = Offset(
      to.dx.clamp(room, math.max(room, _width - room)),
      to.dy.clamp(widget.minY, math.max(widget.minY, widget.maxY)),
    );
  }

  /// The edge nearer to the finger.
  EdgeSide get _nearer =>
      _finger.dx < _width / 2 ? EdgeSide.left : EdgeSide.right;

  void _drop() {
    if (_phase == _Phase.pull) {
      if (_fromEdge(_side, _finger.dx) > DropShapes.tearAt) {
        _thrown = true;
        widget.onPlaced(_nearer, _finger.dy);
        return;
      }
      // Still on its neck and hardly moved: back into the same edge.
    } else if (_phase == _Phase.drag) {
      _side = _nearer;
    } else {
      return;
    }
    _phase = _Phase.home;
    widget.onPlaced(_side, _finger.dy);
  }

  void _tick(Duration elapsed) {
    final dt = math.min((elapsed - _last).inMicroseconds / 1e6, 0.034);
    _last = elapsed;
    if (dt <= 0) return;
    final steps = (dt / 0.004).ceil();
    setState(() {
      for (var i = 0; i < steps && _phase != _Phase.rest; i++) {
        _step(dt / steps);
      }
    });
    if (_phase == _Phase.rest) _ticker.stop();
  }

  void _step(double h) {
    double atEdge(double d) => _side == EdgeSide.left ? d : _width - d;
    final home = Offset(atEdge(_rest), widget.centreY);

    // Each phase is a spring to its own place.
    final (Offset to, double k, double damping) = switch (_phase) {
      _Phase.press => (Offset(atEdge(_rest + 12 * _hold), home.dy), 300, 26),
      _Phase.pull => (
          // A quick pull takes it along faster.
          Offset(
            atEdge(_fromEdge(_side, _finger.dx)
                .clamp(DropShapes.tearAt + 10, 200.0)),
            _finger.dy,
          ),
          200,
          20
        ),
      _Phase.drag => (_finger, 500, 38),
      _ => (home, _attached ? 420 : 230, _attached ? 20 : 24),
    };
    _v += ((to - _c) * k - _v * damping) * h;
    _c += _v * h;

    double ease(double from, double to, double rate) =>
        to + (from - to) * math.exp(-rate * h);

    if (_phase == _Phase.press) _hold = math.min(1, _hold + h / 0.4);
    if (_attached) {
      _melt = switch (_phase) {
        _Phase.press => ease(_melt, 1 - 0.5 * _hold, 12),
        _Phase.pull => ease(_melt, 0, 20),
        _ => ease(_melt, 1, 13),
      };
      _neck = math.min(1, _neck + h * 8);
    }

    // The faster it flies, the longer it gets; then it wobbles.
    final speed = _v.distance;
    final angle = _v.direction * 2;
    final long = _attached ? 0.0 : math.min(speed / 5000, 0.24);
    final stretchTo = Offset(math.cos(angle), math.sin(angle)) * long;
    _stretchV += ((stretchTo - _stretch) * 420 - _stretchV * 13) * h;
    _stretch += _stretchV * h;
    _tail = ease(_tail, 0, 13);
    _bulge = ease(_bulge, 0, 11);

    final d = _fromEdge(_side, _c.dx);
    if (_phase == _Phase.pull && d >= DropShapes.tearAt) {
      // The neck breaks.
      _phase = _thrown ? _Phase.home : _Phase.drag;
      _attached = false;
      _melt = 0;
      _tail = 1;
      _bulge = 26;
      _tornFrom = _side;
      _tornY = _c.dy;
      if (_thrown) _side = _nearer;
      _stretch = Offset.zero;
      _stretchV = const Offset(5, 0);
      ChatSounds.instance.drop();
    } else if (_phase == _Phase.home) {
      if (!_attached && d <= _touch) {
        _attached = true;
        _neck = 0;
        _tail = 0;
        _stretch = _stretchV = Offset.zero;
        HapticFeedback.lightImpact();
        ChatSounds.instance.dropLanded();
      } else if (_attached &&
          _melt > 0.995 &&
          _neck == 1 &&
          _bulge < 0.5 &&
          (_c - home).distance < 0.2 &&
          _v.distance < 4) {
        _phase = _Phase.rest;
      }
    }
  }

  /// [outline] (distance from the edge, height from the centre) on the
  /// screen.
  Path _onScreen(List<Offset> outline, EdgeSide side, double y) => Path()
    ..addPolygon([
      for (final p in outline)
        Offset(side == EdgeSide.left ? p.dx : _width - p.dx, y + p.dy),
    ], true);

  Path _dropPath() {
    if (_attached) {
      return _onScreen(
        DropShapes.onEdge(_fromEdge(_side, _c.dx), melt: _melt, neck: _neck),
        _side,
        _c.dy,
      );
    }
    // Close to an edge it gets round again, to meet it as it will join it.
    final near =
        ((math.min(_c.dx, _width - _c.dx) - _touch) / 40).clamp(0.0, 1.0);
    return DropShapes.free(
      _c,
      stretch: _stretch.distance.clamp(0.0, 0.35) * near,
      along: _stretch.direction / 2,
      tail: _tail,
      tailTo: _tornFrom == EdgeSide.left ? -1 : 1,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          _width = constraints.maxWidth;
          if (_phase == _Phase.rest) {
            _side = widget.side;
            _c = Offset(
              _side == EdgeSide.left ? _rest : _width - _rest,
              widget.centreY,
            );
            _v = Offset.zero;
            _attached = true;
            _melt = _neck = 1;
            _tail = _bulge = 0;
            _stretch = _stretchV = Offset.zero;
          }
          final path = _dropPath();
          final box = path.getBounds();
          final fill = ColoredBox(color: Glass.tint(widget.color));
          Widget glass(Path path, Rect box, EdgeSide? edge, Widget child) {
            final own = path.shift(-box.topLeft);
            return GlassShape(
              shape: edge == null ? _DropShape(own) : _EdgeShape(own, edge),
              child: child,
            );
          }

          Widget? bulge;
          if (_bulge >= 0.5) {
            final path = _onScreen(DropShapes.bulge(_bulge), _tornFrom, _tornY);
            final box = path.getBounds();
            bulge = Positioned.fromRect(
              rect: box,
              child: IgnorePointer(child: glass(path, box, _tornFrom, fill)),
            );
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (bulge != null) bulge,
              Positioned.fromRect(
                // Kept through every shape: it holds the finger's gesture.
                key: const ValueKey('drop'),
                rect: box,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  child: Listener(
                    onPointerDown: (e) => _down = e.position,
                    // The system took the touch away (a call, a gesture).
                    onPointerCancel: (_) => _drop(),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: _tapDown,
                      onTapCancel: _pressOver,
                      onTap: () {
                        _pressOver();
                        widget.onTap();
                      },
                      onLongPressStart: (_) => _lift(),
                      onLongPressMoveUpdate: (d) => _move(d.globalPosition),
                      onLongPressEnd: (_) => _drop(),
                      // Pulled at once, without waiting.
                      onPanStart: (d) {
                        _lift();
                        _move(d.globalPosition);
                      },
                      onPanUpdate: (d) => _move(d.globalPosition),
                      onPanEnd: (_) => _drop(),
                      child: glass(
                        path,
                        box,
                        _attached ? _side : null,
                        Stack(
                          fit: StackFit.expand,
                          children: [
                            fill,
                            Positioned.fromRect(
                              rect: Rect.fromCenter(
                                center: _c - box.topLeft,
                                width: 48,
                                height: 48,
                              ),
                              child: Center(child: widget.child),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

/// The outlines of [DropTab]. Those on an edge are lists of points
/// (distance from the edge, height from the centre), from the edge above
/// round to the edge below, all equally long so one turns into another.
abstract final class DropShapes {
  static const radius = 29.5;

  /// The neck breaks with the centre this far from the edge.
  static const tearAt = 84.0;

  static const _points = 96;

  /// The drop joined to the edge with its centre [d] away: the tab at
  /// [melt] 1, a round drop on a neck at 0. [neck] grows from 0 to 1
  /// after the drop has touched the edge.
  static List<Offset> onEdge(double d, {double melt = 1, double neck = 1}) {
    if (melt >= 1) return _tab(d);
    final drop = _onNeck(d, neck);
    if (melt <= 0) return drop;
    final tab = _tab(d);
    return [
      for (var i = 0; i < _points; i++) Offset.lerp(drop[i], tab[i], melt)!,
    ];
  }

  /// The resting tab: round about its centre, [d] from the edge, with a
  /// curve into the edge above and below.
  static List<Offset> _tab(double d) {
    const h = DropTab.height / 2;
    const f = EdgeTab.fillet;
    final centre = Offset(math.max(f, d), 0);
    return _sample(Path()
      ..moveTo(0, -h - f)
      ..quadraticBezierTo(0, -h, f, -h)
      ..lineTo(centre.dx, -h)
      ..arcTo(
        Rect.fromCircle(center: centre, radius: h),
        -math.pi / 2,
        math.pi,
        false,
      )
      ..lineTo(f, h)
      ..quadraticBezierTo(0, h, 0, h + f));
  }

  static List<Offset> _onNeck(double d, double neck) {
    final far = ((d - radius) / (tearAt - radius)).clamp(0.0, 1.0);
    double mix(double a, double b, double t) => a + (b - a) * t;
    // Where the neck leaves the drop, as an angle from the edge's side,
    // and half its width on the edge: both shrink as it stretches.
    final angle = math.max(
      mix(0.3, mix(math.pi / 2, 0.66, far), neck),
      math.acos((d / radius).clamp(0.0, 1.0)),
    );
    final base = mix(radius * 0.4, mix(44, 20, far), neck);
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final from = Offset(d - radius * cos, radius * sin);
    // The curve meets the drop along its outline, never past the middle.
    var reach = 0.45 * from.dx;
    if (cos > 0.01) {
      reach = math.min(reach, math.max(0, (from.dy - 3) / cos));
    }
    final near = Offset(from.dx - sin * reach, from.dy - cos * reach);
    final foot = mix(base, near.dy, 0.75);
    return _sample(Path()
      ..moveTo(0, -base)
      ..cubicTo(0, -foot, near.dx, -near.dy, from.dx, -from.dy)
      ..arcTo(
        Rect.fromCircle(center: Offset(d, 0), radius: radius),
        math.pi + angle,
        2 * (math.pi - angle),
        false,
      )
      ..cubicTo(near.dx, near.dy, 0, foot, 0, base));
  }

  /// What is left on the edge after the drop: a small hill [high].
  static List<Offset> bulge(double high) => _sample(Path()
    ..moveTo(0, -24)
    ..cubicTo(0, -8, high, -9, high, 0)
    ..cubicTo(high, 9, 0, 8, 0, 24));

  /// The drop in the air: round, longer by [stretch] in the direction
  /// [along], with a pointed [tail] (1 to 0) to the left ([tailTo] -1) or
  /// right (1).
  static Path free(
    Offset centre, {
    double stretch = 0,
    double along = 0,
    double tail = 0,
    int tailTo = 1,
  }) {
    final long = radius * (1 + stretch);
    final wide = radius / (1 + stretch);
    final cos = math.cos(along);
    final sin = math.sin(along);
    return Path()
      ..addPolygon([
        for (var i = 0; i < _points; i++)
          () {
            final a = 2 * math.pi * i / _points;
            final x = math.cos(a) * long;
            final y = math.sin(a) * wide;
            final p = Offset(x * cos - y * sin, x * sin + y * cos);
            final facing = math.max(0.0, p.dx * tailTo / p.distance);
            return centre +
                p.translate(
                    tailTo * radius * 0.9 * tail * math.pow(facing, 10), 0);
          }(),
      ], true);
  }

  static List<Offset> _sample(Path path) {
    final PathMetric line = path.computeMetrics().first;
    return [
      for (var i = 0; i < _points; i++)
        line.getTangentForOffset(line.length * i / (_points - 1))!.position,
    ];
  }
}

class _DropShape extends CustomClipper<Path> {
  const _DropShape(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(_DropShape oldClipper) => oldClipper.path != path;
}

/// A [_DropShape] on a screen edge: no rim of light along that edge.
class _EdgeShape extends _DropShape with GlassEdge {
  const _EdgeShape(super.path, this.side);

  final EdgeSide side;

  @override
  AxisDirection get attachedTo =>
      side == EdgeSide.left ? AxisDirection.left : AxisDirection.right;
}
