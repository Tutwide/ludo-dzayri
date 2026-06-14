import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:ludo_game/domain/game_repository.dart';
import 'package:ludo_game/domain/models/player.dart';
import 'package:ludo_game/domain/models/board_position.dart';

abstract class GameEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class StartGame extends GameEvent {
  final int playerCount;
  StartGame(this.playerCount);
  @override
  List<Object?> get props => [playerCount];
}

class RollDice extends GameEvent {}

class SelectToken extends GameEvent {
  final Token token;
  SelectToken(this.token);
  @override
  List<Object?> get props => [token];
}

class GameState extends Equatable {
  final List<Player> players;
  final int currentPlayerIndex;
  final int? diceValue;
  final bool isGameOver;
  final DateTime? startTime;
  final bool canRollDice;
  final List<Token> validTokens;
  final int consecutiveSixes;

  const GameState({
    this.players = const [],
    this.currentPlayerIndex = 0,
    this.diceValue,
    this.isGameOver = false,
    this.startTime,
    this.canRollDice = true,
    this.validTokens = const [],
    this.consecutiveSixes = 0,
  });

  GameState copyWith({
    List<Player>? players,
    int? currentPlayerIndex,
    int? diceValue,
    bool? isGameOver,
    DateTime? startTime,
    bool? canRollDice,
    List<Token>? validTokens,
    int? consecutiveSixes,
  }) {
    return GameState(
      players: players ?? this.players,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      diceValue: diceValue,
      isGameOver: isGameOver ?? this.isGameOver,
      startTime: startTime ?? this.startTime,
      canRollDice: canRollDice ?? this.canRollDice,
      validTokens: validTokens ?? this.validTokens,
      consecutiveSixes: consecutiveSixes ?? this.consecutiveSixes,
    );
  }

  @override
  List<Object?> get props => [
        players, currentPlayerIndex, diceValue, isGameOver,
        startTime, canRollDice, validTokens, consecutiveSixes,
      ];
}

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameRepository gameRepository;

  GameBloc({required this.gameRepository}) : super(const GameState()) {
    on<StartGame>(_onStartGame);
    on<RollDice>(_onRollDice);
    on<SelectToken>(_onSelectToken);
  }

  void _onStartGame(StartGame event, Emitter<GameState> emit) {
    final players = gameRepository.initializePlayers(event.playerCount);
    emit(GameState(
      players: players,
      currentPlayerIndex: 0,
      startTime: DateTime.now(),
      canRollDice: true,
    ));
  }

  void _onRollDice(RollDice event, Emitter<GameState> emit) async {
    if (!state.canRollDice) return;

    final diceValue = gameRepository.rollDice();
    final currentPlayer = state.players[state.currentPlayerIndex];
    final validTokens = gameRepository.getValidTokens(currentPlayer, diceValue);

    final newSixes = (diceValue == 6 && validTokens.isNotEmpty)
        ? state.consecutiveSixes + 1
        : 0;

    if (newSixes >= 3) {
      emit(state.copyWith(
        diceValue: diceValue,
        canRollDice: false,
        consecutiveSixes: 3,
        validTokens: const [],
      ));
      await Future.delayed(const Duration(milliseconds: 900));
      _moveToNextPlayer(emit);
      return;
    }

    emit(state.copyWith(
      diceValue: diceValue,
      canRollDice: false,
      validTokens: validTokens,
      consecutiveSixes: newSixes,
    ));

    if (validTokens.isEmpty) {
      _moveToNextPlayer(emit);
    } else if (validTokens.length == 1) {
      add(SelectToken(validTokens.first));
    }
  }

  void _onSelectToken(SelectToken event, Emitter<GameState> emit) {
    if (state.diceValue == null) return;

    final currentPlayer = state.players[state.currentPlayerIndex];
    final updatedPlayer =
        gameRepository.moveToken(currentPlayer, event.token, state.diceValue!);

    final updatedPlayers = List<Player>.from(state.players);
    updatedPlayers[state.currentPlayerIndex] = updatedPlayer;

    final movedToken = updatedPlayer.tokens[event.token.id];
    _checkForCollisionsAndWin(updatedPlayers, emit, movedToken);
  }

  void _checkForCollisionsAndWin(
      List<Player> updatedPlayers, Emitter<GameState> emit, Token movedToken) {
    bool captured = false;

    if (movedToken.position != null) {
      for (var i = 0; i < updatedPlayers.length; i++) {
        if (i == state.currentPlayerIndex) continue;
        final before = updatedPlayers[i];
        final after = gameRepository.handleCollision(
          updatedPlayers[i],
          movedToken.position!,
          updatedPlayers,
        );
        if (after != before) {
          updatedPlayers[i] = after;
          captured = true;
        }
      }
    }

    final isWinner =
        gameRepository.checkWinner(updatedPlayers[state.currentPlayerIndex]);

    if (isWinner) {
      emit(GameState(
        players: updatedPlayers,
        currentPlayerIndex: state.currentPlayerIndex,
        isGameOver: true,
        startTime: state.startTime,
      ));
      return;
    }

    if (state.diceValue == 6 || captured) {
      emit(GameState(
        players: updatedPlayers,
        currentPlayerIndex: state.currentPlayerIndex,
        canRollDice: true,
        startTime: state.startTime,
        consecutiveSixes: captured ? 0 : state.consecutiveSixes,
      ));
    } else {
      emit(state.copyWith(players: updatedPlayers, validTokens: const []));
      _moveToNextPlayer(emit);
    }
  }

  void _moveToNextPlayer(Emitter<GameState> emit) {
    final next = (state.currentPlayerIndex + 1) % state.players.length;
    emit(GameState(
      players: state.players,
      currentPlayerIndex: next,
      canRollDice: true,
      startTime: state.startTime,
    ));
  }
}
