# Ludo Dzayri — Flutter Android Game

## Project Location (user's Windows machine)
`C:\Users\jawha\OneDrive\Bureau\ludo_game_flutter`

## What's been built
- Home screen: dark Algerian green theme, animated tokens background, "Ludo Dzayri" title
- Mode select screen: choose 2/3/4 players
- Game screen: 4 corner dice (one per player), avatar chips, board center
- Board painter: vibrant colors, rounded home areas, 3D tokens, yellow glow for valid moves
- Dice widget: DotPainter shows 1–6 dots with bounce animation
- Game bloc: triple-6 forfeit, bonus roll on 6 or capture, capture bug FIXED (uses movedToken)

## Key architecture
- BLoC pattern (flutter_bloc + equatable)
- `GameBloc(gameRepository: GameRepositoryImpl())` — always needs gameRepository param
- `GameState` (single state class, NOT GamePlaying) — fields: players, currentPlayerIndex, diceValue, isGameOver, canRollDice, validTokens, consecutiveSixes
- Events: StartGame(playerCount), RollDice, SelectToken(token)
- Token: id, pathPosition (-1=home, 0-51=main track, 52-56=home column, 57=finished), position, isHome, isFinished

## What's still needed
1. Safe squares in handleCollision (game_repository_impl.dart) — need to paste that file
2. Better board visuals (safe square stars, colored home column strips)
3. Token movement animation (hop along path)
4. Algerian meme sound effects
5. AdMob banner + interstitial ads
6. AI bot player (Easy/Medium/Hard)
7. Win screen with trophy animation
8. Build release APK → Google Play

## Current bug (red screen)
`type 'Null' is not a subtype of type 'int'` — likely from token.isFinished or token.isHome
Need to see: lib/domain/models/board_position.dart

## Dependencies (pubspec.yaml)
- flutter_bloc
- equatable
