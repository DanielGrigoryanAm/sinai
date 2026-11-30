import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The rubber of every pull-down notch (a chat's, the chats list's, the
/// profile's and the media screen's): pulled further than it opens, the
/// notch stretches after the finger, harder and harder up to about half
/// the screen, and let go it springs back with a wobble.
///
/// The state keeps [pull], the stretch in points; the notch draws that much
/// empty room under its content. A screen's notch only decides what it
/// shows and when it opens.
mixin NotchStretch<T extends StatefulWidget> on State<T>, TickerProvider {
  /// How far the notch is stretched now, in points.
  double pull = 0;

  double _from = 0;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..addListener(() => setState(
        // The elastic curve overshoots past the end; the notch never
        // shrinks below its own size, so the stretch stops at zero.
        () => pull =
            math.max(0, _from * (1 - Curves.elasticOut.transform(_back.value))),
      ));

  double get _limit => MediaQuery.sizeOf(context).height / 2;

  /// The stretch for [travel] points of finger past the open notch: follows
  /// the finger at first, then gets harder, reaching about half the screen.
  double stretchFor(double travel) =>
      travel <= 0 ? 0 : _limit * (1 - math.exp(-1.5 * travel / _limit));

  /// The finger travel that gives [stretch]; where a new drag picks up.
  double travelFor(double stretch) => stretch <= 0
      ? 0
      : -_limit / 1.5 * math.log(1 - (stretch / _limit).clamp(0, 0.99));

  /// A new drag caught the notch while it was springing back.
  void holdStretch() => _back.stop();

  /// Let go: springs back to its own size.
  void springBack() {
    if (pull <= 0) return;
    _from = pull;
    _back.forward(from: 0);
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }
}

/// The pulls of a simple notch (open or folded, no steps in between) in
/// one place: a pull down opens it and, once open, stretches it; a pull up
/// takes the stretch back first, then folds it. Used by the chats list's,
/// the profile's and the media screen's notches.
mixin SimpleNotchPull<T extends StatefulWidget> on NotchStretch<T> {
  /// Whether the notch shows its content.
  bool get notchOpen;

  /// Whether it may open now (it has something to show).
  bool get notchCanOpen => true;

  /// Opens or folds the notch.
  void setNotchOpen(bool open);

  /// Finger travel since this drag began, past the start.
  double _dy = 0;

  /// Finger travel that goes into the stretch.
  double _travel = 0;

  /// How far a pull goes before it opens or folds.
  static const step = 24.0;

  void notchDragStart(DragStartDetails _) {
    _dy = 0;
    holdStretch();
    _travel = travelFor(pull);
  }

  void notchDragUpdate(DragUpdateDetails d) {
    _dy += d.delta.dy;
    if (!notchOpen) {
      if (_dy > step && notchCanOpen) {
        setNotchOpen(true);
        _travel = 0;
      }
      return;
    }
    // Open: down stretches; up first takes the stretch back, then folds.
    if (d.delta.dy > 0 || _travel > 0) {
      _travel = math.max(0, _travel + d.delta.dy);
      setState(() => pull = stretchFor(_travel));
      if (d.delta.dy < 0) _dy = 0;
      return;
    }
    if (_dy < -step) setNotchOpen(false);
  }

  void notchDragEnd([DragEndDetails? _]) {
    _travel = 0;
    springBack();
  }
}
