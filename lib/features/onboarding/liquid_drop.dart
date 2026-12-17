import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/gen/assets.gen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The onboarding's first moment: the app icon lies at the bottom as a
/// drop of water, bending the [headline] under it. Pulled up (or tapped)
/// it flies to the top, pops with a ripple and a burst of chat bubbles,
/// emoji and noughts and crosses, and [content] fades in under it.
///
/// The drop is drawn by `shaders/drop.frag` over a snapshot of the
/// headline layer; without the shader it is the plain icon.
class LiquidDropIntro extends StatefulWidget {
  const LiquidDropIntro({
    super.key,
    required this.headline,
    required this.hint,
    required this.content,
  });

  /// Under the drop before it pops; gone after.
  final Widget headline;

  /// Under the resting drop: what to do with it.
  final String hint;

  /// Shown once the drop has popped, below its place at the top.
  final Widget content;

  @override
  State<LiquidDropIntro> createState() => _LiquidDropIntroState();
}

enum _Phase { idle, launching, revealed }

class _LiquidDropIntroState extends State<LiquidDropIntro>
    with TickerProviderStateMixin {
  static const _restRadius = 52.0;
  static const _finalRadius = 64.0;

  static Future<ui.FragmentProgram?>? _program;
  ui.FragmentShader? _shader;
  ui.Image? _icon;
  ui.Image? _scene;
  final _sceneKey = GlobalKey();
  Size? _sceneSize;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _frame = ValueNotifier<int>(0);
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  // The stage, known after layout.
  Size _size = Size.zero;
  EdgeInsets _pad = EdgeInsets.zero;
  Offset get _rest => Offset(
        _size.width / 2,
        _size.height - _pad.bottom - 190,
      );
  Offset get _final => Offset(
        _size.width / 2,
        _pad.top + math.max(96.0, _size.height * 0.2),
      );

  _Phase _phase = _Phase.idle;
  bool _dragging = false;
  Offset _grab = Offset.zero; // finger minus centre at the grab
  Offset _finger = Offset.zero;
  double _launchAge = 0;

  /// Resting, the drop hops up a little now and then: it wants to be
  /// touched. Seconds to the next hop, and the push (about 28 px up).
  static const _hopEvery = 2.4;
  static const _hopPush = 650.0;
  double _hopIn = 1.2;

  // The drop: position, its stretch (a jelly spring) and size.
  Offset? _pos;
  Offset _vel = Offset.zero;
  Offset _deform = Offset.zero, _deformVel = Offset.zero;
  double _scale = 1, _scaleVel = 0, _scaleTarget = 1;
  double _glow = 0.35, _iconMix = 1, _time = 0;

  final _bubbles = <_Bubble>[];
  final _ripples = <_Ripple>[];
  final _rand = math.Random();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _load();
  }

  Future<void> _load() async {
    _program ??= ui.FragmentProgram.fromAsset('shaders/drop.frag')
        .then<ui.FragmentProgram?>((p) => p)
        .catchError((Object _) => null);
    final data = await rootBundle.load(Assets.images.logo.path);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 300,
    );
    final icon = (await codec.getNextFrame()).image;
    final program = await _program;
    if (!mounted) {
      icon.dispose();
      return;
    }
    _icon = icon;
    _shader = program?.fragmentShader();
    _frame.value++;
  }

  // Language or colours changed: the headline looks different, snap again.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sceneSize = null;
  }

  @override
  void didUpdateWidget(LiquidDropIntro old) {
    super.didUpdateWidget(old);
    _sceneSize = null;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _reveal.dispose();
    _bob.dispose();
    _frame.dispose();
    _shader?.dispose();
    _icon?.dispose();
    _scene?.dispose();
    super.dispose();
  }

  /// A snapshot of the headline layer, for the drop to bend. Taken again
  /// when the stage changes size (rotation does not happen; the keyboard
  /// and font scale might).
  void _captureScene() {
    final size = _size;
    if (size.isEmpty || _sceneSize == size) return;
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      final boundary = _sceneKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (!mounted || boundary == null || !boundary.hasSize) return;
      _sceneSize = size;
      final ratio = MediaQuery.devicePixelRatioOf(context);
      final image = await boundary.toImage(pixelRatio: ratio);
      if (!mounted) {
        image.dispose();
        return;
      }
      _scene?.dispose();
      _scene = image;
    });
  }

  // ---- motion ----

  void _tick(Duration now) {
    var dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dt <= 0 || _size.isEmpty) return;
    dt = math.min(dt, 1 / 30);
    _time += dt;
    _pos ??= _rest;

    if (_phase == _Phase.idle && !_dragging) {
      _hopIn -= dt;
      if (_hopIn <= 0) {
        _hopIn = _hopEvery;
        if (!MediaQuery.disableAnimationsOf(context)) {
          _vel += const Offset(0, -_hopPush);
        }
      }
    } else {
      _hopIn = _hopEvery;
    }

    // Small steps keep the stiff springs steady.
    const steps = 4;
    final h = dt / steps;
    for (var i = 0; i < steps; i++) {
      final Offset target;
      final double k, zeta;
      if (_dragging) {
        target = _finger - _grab;
        k = 700;
        zeta = 0.7;
      } else if (_phase == _Phase.idle) {
        target = _rest;
        k = 180;
        zeta = 0.45;
      } else {
        target = _final;
        k = 150;
        zeta = 0.55;
      }
      final a = (target - _pos!) * k - _vel * (2 * zeta * math.sqrt(k));
      _vel += a * h;
      _pos = _pos! + _vel * h;

      // The stretch follows the speed and wobbles back like jelly.
      const dk = 260.0;
      final da = (_vel * 0.00011 - _deform) * dk -
          _deformVel * (2 * 0.22 * math.sqrt(dk));
      _deformVel += da * h;
      _deform += _deformVel * h;

      const sk = 320.0;
      final sa =
          (_scaleTarget - _scale) * sk - _scaleVel * (2 * 0.3 * math.sqrt(sk));
      _scaleVel += sa * h;
      _scale += _scaleVel * h;
    }

    final glowTo = _dragging || _phase == _Phase.launching
        ? 1.0
        : _phase == _Phase.revealed
            ? 0.45
            : 0.35;
    _glow += (glowTo - _glow) * math.min(1, dt * 6);
    final iconTo = _dragging ? 0.72 : 1.0;
    _iconMix += (iconTo - _iconMix) * math.min(1, dt * 6);

    if (_phase == _Phase.launching) {
      _launchAge += dt;
      if ((_pos! - _final).distance < 36 || _launchAge > 0.7) _pop();
    }

    for (final b in _bubbles) {
      b.age += dt;
      b.v = b.v * math.exp(-1.4 * dt) + const Offset(0, 620) * dt;
      b.p += b.v * dt;
      b.rot += b.spin * dt;
    }
    _bubbles.removeWhere((b) => b.age >= b.life);
    for (final r in _ripples) {
      r.age += dt;
    }
    _ripples.removeWhere((r) => r.age > 1.6);

    _frame.value++;
  }

  void _launch() {
    if (_phase != _Phase.idle) return;
    _launchAge = 0;
    setState(() => _phase = _Phase.launching);
  }

  void _pop() {
    setState(() => _phase = _Phase.revealed);
    _scaleTarget = _finalRadius / _restRadius;
    _scaleVel -= 5;
    _deformVel += const Offset(3, 0);
    _ripples.add(_Ripple(_pos!));
    _burst(_pos!, 34);
    _reveal.forward();
    HapticFeedback.lightImpact();
  }

  /// A poke at the drop that has popped: a wobble and a few bubbles.
  void _poke() {
    _scaleVel -= 3;
    _deformVel += Offset(_rand.nextBool() ? 2 : -2, 0);
    _ripples.add(_Ripple(_pos!));
    _burst(_pos!, 9);
    HapticFeedback.selectionClick();
  }

  void _burst(Offset at, int count) {
    for (var i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (_rand.nextDouble() - 0.5) * math.pi * 1.2;
      final speed = 380 + _rand.nextDouble() * 680;
      final roll = _rand.nextDouble();
      _bubbles.add(_Bubble(
        p: at + Offset.fromDirection(angle, _restRadius * 0.5),
        v: Offset.fromDirection(angle, speed),
        size: 12 + _rand.nextDouble() * 16,
        life: 1.5 + _rand.nextDouble() * 1.1,
        rot: (_rand.nextDouble() - 0.5) * 0.6,
        spin: (_rand.nextDouble() - 0.5) * 3,
        kind: roll < 0.4
            ? _Kind.chat
            : roll < 0.8
                ? _Kind.emoji
                : roll < 0.9
                    ? _Kind.cross
                    : _Kind.nought,
        color: _palette[_rand.nextInt(_palette.length)],
        emoji: _emoji[_rand.nextInt(_emoji.length)],
      ));
    }
  }

  double get _radius {
    final breath =
        _phase == _Phase.launching ? 1.0 : 1 + 0.014 * math.sin(_time * 2.2);
    return _restRadius * _scale * breath;
  }

  bool _hits(Offset p) =>
      _pos != null && (p - _pos!).distance <= _radius * 1.25;

  void _panStart(DragStartDetails d) {
    if (_phase == _Phase.launching || !_hits(d.localPosition)) return;
    _dragging = true;
    _finger = d.localPosition;
    _grab = d.localPosition - _pos!;
  }

  void _panUpdate(DragUpdateDetails d) {
    if (_dragging) _finger = d.localPosition;
  }

  void _panEnd(DragEndDetails d) {
    if (!_dragging) return;
    _dragging = false;
    if (_phase != _Phase.idle) return;
    final up = d.velocity.pixelsPerSecond.dy;
    if (_pos!.dy < _size.height * 0.6 || up < -900) _launch();
  }

  void _tap() => _phase == _Phase.idle ? _launch() : _poke();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return LayoutBuilder(builder: (context, box) {
      _size = box.biggest;
      _pad = MediaQuery.paddingOf(context);
      _captureScene();
      final rest = _rest;
      final top = _final.dy + _finalRadius + 28;
      return Stack(
        children: [
          // What the drop bends.
          Positioned.fill(
            child: FadeTransition(
              opacity: ReverseAnimation(_reveal),
              child: RepaintBoundary(
                key: _sceneKey,
                child: ColoredBox(
                  color: colors.backgroundPrimary,
                  child: Align(
                    alignment: const Alignment(0, -0.3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: widget.headline,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: top,
            bottom: 0,
            child: IgnorePointer(
              ignoring: _phase != _Phase.revealed,
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _reveal,
                  curve: const Interval(0.25, 1, curve: Curves.easeOut),
                ),
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _reveal,
                    curve: const Interval(0.25, 1, curve: Curves.easeOutCubic),
                  )),
                  child: widget.content,
                ),
              ),
            ),
          ),
          // The hint under the resting drop.
          Positioned(
            left: 24,
            right: 24,
            top: rest.dy + _restRadius + 22,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _phase == _Phase.idle ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: Column(
                  children: [
                    SlideTransition(
                      position: Tween(
                        begin: Offset.zero,
                        end: const Offset(0, -0.25),
                      ).animate(CurvedAnimation(
                        parent: _bob,
                        curve: Curves.easeInOut,
                      )),
                      child: Icon(
                        AppIcons.arrowUp,
                        color: colors.secondary,
                        size: 28,
                      ),
                    ),
                    Text(
                      widget.hint,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RipplePainter(this, colors.secondary),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.deferToChild,
              // The grab is judged where the finger came down, not where
              // it had moved to by the time the drag was recognised.
              dragStartBehavior: DragStartBehavior.down,
              onTap: _tap,
              onPanStart: _panStart,
              onPanUpdate: _panUpdate,
              onPanEnd: _panEnd,
              onPanCancel: () => _dragging = false,
              child: CustomPaint(
                painter: _DropPainter(
                  this,
                  colors.backgroundPrimary,
                  colors.secondary,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _BubblePainter(this)),
            ),
          ),
        ],
      );
    });
  }
}

class _DropPainter extends CustomPainter {
  _DropPainter(this.s, this.bg, this.accent) : super(repaint: s._frame);

  final _LiquidDropIntroState s;
  final Color bg, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final pos = s._pos, icon = s._icon;
    if (pos == null || icon == null) return;
    final radius = s._radius;
    final d = s._deform;
    final stretch = math.min(d.distance, 0.42);
    final dir = d.distance > 1e-4 ? d / d.distance : const Offset(1, 0);

    final shader = s._shader;
    if (shader == null) {
      // No shader: the icon, stretched the same way.
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(dir.direction);
      canvas.scale(1 + stretch, 1 / (1 + stretch));
      final r = Rect.fromCircle(center: Offset.zero, radius: radius);
      canvas.drawImageRect(
        icon,
        Offset.zero & Size(icon.width.toDouble(), icon.height.toDouble()),
        r,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
      return;
    }

    var i = 0;
    void f(double v) => shader.setFloat(i++, v);
    f(size.width);
    f(size.height);
    f(pos.dx);
    f(pos.dy);
    f(radius);
    f(dir.dx);
    f(dir.dy);
    f(stretch);
    f(s._time);
    f(s._iconMix);
    f(s._scene == null ? 0 : 1 - s._reveal.value);
    f(bg.r);
    f(bg.g);
    f(bg.b);
    f(1);
    f(accent.r);
    f(accent.g);
    f(accent.b);
    f(s._glow);
    shader.setImageSampler(0, s._scene ?? icon);
    shader.setImageSampler(1, icon);
    canvas.drawRect(
      Rect.fromCircle(center: pos, radius: radius * (1 + stretch) * 1.6),
      Paint()..shader = shader,
    );
  }

  @override
  bool? hitTest(Offset position) => s._hits(position);

  @override
  bool shouldRepaint(_DropPainter old) => old.bg != bg || old.accent != accent;
}

class _Ripple {
  _Ripple(this.center);
  final Offset center;
  double age = 0;
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.s, this.color) : super(repaint: s._frame);

  final _LiquidDropIntroState s;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final base = s._radius;
    for (final r in s._ripples) {
      for (var j = 0; j < 3; j++) {
        final t = (r.age - j * 0.16) / 1.15;
        if (t <= 0 || t >= 1) continue;
        final e = Curves.easeOutCubic.transform(t);
        canvas.drawCircle(
          r.center,
          base * (1 + e * 4.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6 + 2.6 * (1 - t)
            ..color = color.withValues(
              alpha: 0.42 * math.pow(1 - t, 1.5).toDouble(),
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.color != color;
}

enum _Kind { chat, emoji, cross, nought }

const _palette = [
  Color(0xFF0ABAB5),
  Color(0xFF7B61FF),
  Color(0xFFFF8A65),
  Color(0xFFFFC857),
  Color(0xFF4F9DFF),
  Color(0xFFFF6FA8),
];

const _emoji = ['❤️', '😂', '👍', '🔥', '🎉', '😍', '✨', '👋'];

class _Bubble {
  _Bubble({
    required this.p,
    required this.v,
    required this.size,
    required this.life,
    required this.rot,
    required this.spin,
    required this.kind,
    required this.color,
    required this.emoji,
  });

  Offset p, v;
  final double size, life, spin;
  double rot;
  double age = 0;
  final _Kind kind;
  final Color color;
  final String emoji;
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.s) : super(repaint: s._frame);

  final _LiquidDropIntroState s;

  /// Emoji laid out once at 32 pt, scaled when drawn.
  static final _laid = <String, TextPainter>{};

  TextPainter _emojiPainter(String e) => _laid[e] ??= TextPainter(
        text: TextSpan(
          text: e,
          style: TextStyle(fontFamily: emojiFontFamily, fontSize: 32),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in s._bubbles) {
      final t = b.age / b.life;
      // Pops in with a little overshoot, fades over the last third.
      final grow = Curves.easeOutBack.transform(math.min(1, b.age / 0.22));
      final alpha = t < 0.66 ? 1.0 : 1 - (t - 0.66) / 0.34;
      final sz = b.size * grow;
      if (sz <= 0) continue;
      canvas.save();
      canvas.translate(b.p.dx, b.p.dy);
      canvas.rotate(b.rot);
      final paint = Paint()..color = b.color.withValues(alpha: alpha);
      switch (b.kind) {
        case _Kind.chat:
          final w = sz * 1.5, h = sz * 1.1;
          final body = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w, height: h),
            Radius.circular(h * 0.45),
          );
          final tail = Path()
            ..moveTo(-w * 0.3, h * 0.3)
            ..lineTo(-w * 0.42, h * 0.72)
            ..lineTo(-w * 0.05, h * 0.42)
            ..close();
          canvas.drawRRect(body, paint);
          canvas.drawPath(tail, paint);
          final dot = Paint()
            ..color = Colors.white.withValues(alpha: alpha * 0.9);
          for (var k = -1; k <= 1; k++) {
            canvas.drawCircle(Offset(k * w * 0.22, 0), sz * 0.08, dot);
          }
        case _Kind.emoji:
          final tp = _emojiPainter(b.emoji);
          final k = sz * 1.3 / 32;
          canvas.scale(k);
          if (alpha < 1) {
            canvas.saveLayer(
              null,
              Paint()..color = Colors.white.withValues(alpha: alpha),
            );
          }
          tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
          if (alpha < 1) canvas.restore();
        case _Kind.cross:
          final line = paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = sz * 0.22
            ..strokeCap = StrokeCap.round;
          final a = sz * 0.4;
          canvas.drawLine(Offset(-a, -a), Offset(a, a), line);
          canvas.drawLine(Offset(a, -a), Offset(-a, a), line);
        case _Kind.nought:
          canvas.drawCircle(
            Offset.zero,
            sz * 0.42,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = sz * 0.2,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) => false;
}
