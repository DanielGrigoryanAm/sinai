import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';

/// Where the user has put the chats list's + button: the screen edge, and
/// the height from 0 (top) to 1 (bottom) of the room it has, so it fits
/// any screen. Only on this device.
class PlusPlace extends ValueNotifier<({EdgeSide side, double height})> {
  PlusPlace._() : super(_initial);

  static final instance = PlusPlace._();

  static const _initial = (side: EdgeSide.right, height: 1.0);
  static const _leftKey = 'plus_on_left';
  static const _heightKey = 'plus_height';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = (
        side: prefs.getBool(_leftKey) ?? false ? EdgeSide.left : EdgeSide.right,
        height: (prefs.getDouble(_heightKey) ?? 1.0).clamp(0.0, 1.0),
      );
    } catch (e) {
      debugPrint('Plus button: could not load its place: $e');
    }
  }

  Future<void> set(EdgeSide side, double height) async {
    value = (side: side, height: height.clamp(0.0, 1.0));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_leftKey, side == EdgeSide.left);
    await prefs.setDouble(_heightKey, value.height);
  }
}
