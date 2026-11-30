import 'package:flutter/material.dart';

/// One line of text; when it doesn't fit, it runs slowly to its end,
/// waits, runs back, waits, and again. When it fits it just stands.
class MarqueeText extends StatefulWidget {
  const MarqueeText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  /// Points a second; slow enough to read.
  static const _speed = 30.0;
  static const _pause = Duration(milliseconds: 1200);

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText> {
  final _scroll = ScrollController();
  bool _running = false;

  /// The text is longer than its room: its edge fades.
  bool _overflows = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void didUpdateWidget(MarqueeText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    try {
      while (mounted && _scroll.hasClients) {
        final end = _scroll.position.maxScrollExtent;
        if ((end > 0) != _overflows) setState(() => _overflows = end > 0);
        if (end <= 0) return;
        final time = Duration(
          milliseconds: (end / MarqueeText._speed * 1000).round(),
        );
        await Future<void>.delayed(MarqueeText._pause);
        if (!mounted || !_scroll.hasClients) return;
        await _scroll.animateTo(end, duration: time, curve: Curves.linear);
        await Future<void>.delayed(MarqueeText._pause);
        if (!mounted || !_scroll.hasClients) return;
        await _scroll.animateTo(0, duration: time, curve: Curves.linear);
      }
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(widget.text, maxLines: 1, style: widget.style);
    final row = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // Runs by itself only.
      physics: const NeverScrollableScrollPhysics(),
      child: text,
    );
    // Fades an edge where text is hidden behind it, instead of a hard
    // cut; a name that fits stays as it is. Always in the tree, so the
    // running row keeps its place.
    return AnimatedBuilder(
      animation: _scroll,
      child: row,
      builder: (context, row) {
        final pos = _scroll.hasClients ? _scroll.position : null;
        final hiddenLeft = _overflows && pos != null && pos.pixels > 1;
        final hiddenRight =
            _overflows && (pos == null || pos.pixels < pos.maxScrollExtent - 1);
        return ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: [
              hiddenLeft ? Colors.transparent : Colors.white,
              Colors.white,
              Colors.white,
              hiddenRight ? Colors.transparent : Colors.white,
            ],
            stops: const [0, 0.1, 0.9, 1],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: row,
        );
      },
    );
  }
}
