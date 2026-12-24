import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_server_table.dart';
import 'package:sinai/features/chat/widgets/checkers_game.dart';
import 'package:sinai/features/chat/widgets/chess_game.dart';
import 'package:sinai/features/chat/widgets/sea_battle.dart';
import 'package:sinai/features/chat/widgets/tic_tac_toe.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/features/chat/widgets/game_store.dart';

/// Asks the chat with this code to open its notch on the game board when
/// it shows, e.g. after "Your turn" in the chats list.
final boardOpenRequests = ValueNotifier<String?>(null);

enum ChatGameType {
  ticTacToe('ttt', 'Tic-tac-toe'),
  chess('chess', 'Chess'),
  checkers('checkers', 'Checkers'),
  sea('sea', 'Battleship'),
  blot('blot', 'Blot'),

  /// Blot with the places drawn at random; the same game once started.
  blotRandom('blotr', 'Blot');

  /// A blot room: a message of its own, not the chat's game.
  bool get isBlot => this == blot || this == blotRandom;

  /// Played on a full 8×8 (10×10) board, which needs the notch's whole width.
  bool get isWide => this != ticTacToe;

  const ChatGameType(this.id, this.label);

  final String id;
  final String label;

  /// The game a pull on the notch starts in [chat], the same for every
  /// member. Tic-tac-toe unless someone picked otherwise.
  static ChatGameType pickedIn(Map<String, dynamic>? chat) {
    final game = chat?['game'];
    final id = game is Map ? game['pick'] : null;
    return values.firstWhere(
      (t) => t.id == id && !t.isBlot,
      orElse: () => ticTacToe,
    );
  }

  /// Sets the game the notch starts for everyone in the chat. Kept inside
  /// the game field, which every member may change. A game of another kind
  /// still on the board is put away, so the notch shows the new pick.
  static Future<void> pick(
    String chatCode,
    Map<String, dynamic>? chat,
    ChatGameType type,
  ) {
    final game = chat?['game'];
    final current = game is Map
        ? (game['type'] ?? (game['board'] == null ? null : 'ttt'))
        : null;
    // A sea game is the server's to write; it is already the pick.
    if (current == 'sea' && type == sea) return Future.value();
    // Not stamped: picking doesn't notify anyone.
    return current == null || current == type.id
        ? GameStore.change(
            chatCode,
            game is Map ? Map<String, dynamic>.from(game) : {},
            {'pick': type.id},
            stamp: false,
          )
        : GameStore.replace(chatCode, {'pick': type.id}, stamp: false);
  }
}

/// The game shown in the pulled-down notch: the one being played, or a
/// picker for the next one with a pull-to-start hint.
class ChatGames extends StatelessWidget {
  const ChatGames({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.chessSize,
    required this.seaSize,
    this.maxSize = 0,
    this.scale = 0,
    this.actions = const [],
  });

  final String chatCode;

  /// The chat document's data.
  final Map<String, dynamic>? chat;

  /// Chess and checkers at their smallest.
  final double chessSize;

  /// The biggest a board gets when pulled larger: the notch's full width.
  final double maxSize;

  /// Where the board's size sits between its smallest (0) and [maxSize]
  /// (1); chess, checkers and tic-tac-toe follow it, battleship doesn't.
  final double scale;

  /// [max] defaults to [maxSize].
  double _sized(double min, [double? max]) =>
      min + (math.max(min, max ?? maxSize) - min) * scale.clamp(0.0, 1.0);

  /// Battleship's field: its cells are tapped, so it is bigger.
  final double seaSize;

  /// The restart and cancel icons, for a board that puts them in its own
  /// row (see [showsActions]).
  final List<Widget> actions;

  /// Whether the board shows [actions] itself: battleship while the user
  /// places ships, in one row with Shuffle and Ready.
  static bool showsActions(Map<String, dynamic>? chat) => (shown(chat) ==
          ChatGameType.sea &&
      (SeaGame.fromChat(chat)?.placesFleet(currentUserId() ?? '') ?? false));

  /// The game being played, if one is and isn't finished.
  static ChatGameType? playing(Map<String, dynamic>? chat) {
    if (TicTacToe.fromChat(chat)?.isOver == false) {
      return ChatGameType.ticTacToe;
    }
    if (ChessGame.fromChat(chat)?.isOver == false) return ChatGameType.chess;
    if (CheckersGame.fromChat(chat)?.isOver == false) {
      return ChatGameType.checkers;
    }
    if (SeaGame.fromChat(chat)?.isOver == false) return ChatGameType.sea;
    return null;
  }

  /// A two-player game is on and both seats are taken by others: the
  /// user only watches the chat, so the notch neither shows it nor lets
  /// them start another over it. Blot rooms are apart from this.
  static bool takenByOthers(Map<String, dynamic>? chat) {
    final (first, second) = switch (playing(chat)) {
      ChatGameType.ticTacToe => (
          TicTacToe.fromChat(chat)?.x,
          TicTacToe.fromChat(chat)?.o,
        ),
      ChatGameType.chess => (
          ChessGame.fromChat(chat)?.white,
          ChessGame.fromChat(chat)?.black,
        ),
      ChatGameType.checkers => (
          CheckersGame.fromChat(chat)?.white,
          CheckersGame.fromChat(chat)?.black,
        ),
      ChatGameType.sea => (
          SeaGame.fromChat(chat)?.a,
          SeaGame.fromChat(chat)?.b,
        ),
      _ => (null, null),
    };
    final me = currentUserId();
    return first != null && second != null && me != first && me != second;
  }

  /// The game on screen: the one being played, else the last finished one
  /// if it's what's picked, else the pick.
  static ChatGameType shown(Map<String, dynamic>? chat) =>
      playing(chat) ?? ChatGameType.pickedIn(chat);

  /// Whether there is a game to show: one being played, or the last one
  /// finished if it is still the pick. None once someone put it away.
  static bool hasBoard(Map<String, dynamic>? chat) => switch (shown(chat)) {
        ChatGameType.ticTacToe => TicTacToe.fromChat(chat) != null,
        ChatGameType.chess => ChessGame.fromChat(chat) != null,
        ChatGameType.checkers => CheckersGame.fromChat(chat) != null,
        ChatGameType.sea => SeaGame.fromChat(chat) != null,
        _ => false,
      };

  /// Whether the game waits on the current user.
  static bool waitsOnMe(Map<String, dynamic>? chat) {
    final uid = currentUserId() ?? '';
    return (TicTacToe.fromChat(chat)?.isTurnOf(uid) ?? false) ||
        (ChessGame.fromChat(chat)?.isTurnOf(uid) ?? false) ||
        (CheckersGame.fromChat(chat)?.isTurnOf(uid) ?? false) ||
        (SeaGame.fromChat(chat)?.isTurnOf(uid) ?? false);
  }

  /// Starts the game being played over again.
  static Future<void> restart(String chatCode, Map<String, dynamic>? chat) =>
      startType(
        chatCode,
        playing(chat) ?? ChatGameType.pickedIn(chat),
        chat: chat,
      );

  /// Starts a new game of [type]; it becomes the chat's pick. Blot opens
  /// one more room in the chat instead.
  static Future<void> startType(
    String chatCode,
    ChatGameType type, {
    Map<String, dynamic>? chat,
  }) =>
      switch (type) {
        ChatGameType.ticTacToe => TicTacToe.start(chatCode),
        ChatGameType.chess => ChessGame.start(chatCode),
        ChatGameType.checkers => CheckersGame.start(chatCode),
        ChatGameType.sea => SeaGame.start(chatCode),
        ChatGameType.blot => BlotApi.create(chatCode),
        ChatGameType.blotRandom => BlotApi.create(chatCode, random: true),
      };

  /// Ends the game without a result, keeping the pick.
  static Future<void> cancel(String chatCode, Map<String, dynamic>? chat) =>
      GameStore.replace(
        chatCode,
        {'pick': ChatGameType.pickedIn(chat).id},
        stamp: false,
      );

  /// Starts the picked game, keeping the pick.
  static Future<void> start(String chatCode, Map<String, dynamic>? chat) =>
      startType(chatCode, ChatGameType.pickedIn(chat), chat: chat);

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final playing = ChatGames.playing(chat);
    final ttt = TicTacToe.fromChat(chat);
    final chess = ChessGame.fromChat(chat);
    final checkers = CheckersGame.fromChat(chat);
    final sea = SeaGame.fromChat(chat);
    final type = playing ?? ChatGameType.pickedIn(chat);

    // The finished game stays on screen above the picker, so the result
    // can still be seen.
    Widget? board;
    if (type == ChatGameType.chess && chess != null) {
      board = ChessBoardView(
        chatCode: chatCode,
        game: chess,
        size: _sized(chessSize),
      );
    } else if (type == ChatGameType.checkers && checkers != null) {
      board = CheckersBoardView(
        chatCode: chatCode,
        game: checkers,
        size: _sized(chessSize),
      );
    } else if (type == ChatGameType.sea && sea != null) {
      final members = chat?['members'];
      board = SeaBoardView(
        chatCode: chatCode,
        game: sea,
        size: seaSize,
        actions: actions,
        names: {
          if (members is Map)
            for (final e in members.entries)
              '${e.key}': '${(e.value as Map?)?['name'] ?? ''}',
        },
      );
    } else if (type == ChatGameType.ticTacToe && ttt != null) {
      board = TicTacToeBoard(
        chatCode: chatCode,
        game: ttt,
        // Three cells look odd at full width: it grows only halfway.
        size: _sized(
          TicTacToeBoard.minSize,
          (TicTacToeBoard.minSize + maxSize) / 2,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A game just picked shows once the server has it.
          board ??
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.secondary,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
