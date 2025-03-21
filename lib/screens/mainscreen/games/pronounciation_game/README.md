# Pronunciation Game

A Flutter-based pronunciation game where players help a bird fly through gates by pronouncing words correctly.

## File Structure

### Main Files

- **flappy_pronounciation_game.dart**: The main game screen that integrates the game world with the pronunciation UI.
- **game_launcher.dart**: A simple launcher screen that explains the game rules and provides a start button.
- **game_world.dart**: The core game engine that manages the game loop, collision detection, and game state.

### Components

- **bird.dart**: Defines the bird character, its animations, and collision logic.
- **hole.dart**: Defines the pipe obstacles with gaps that the bird must pass through.
- **background.dart**: Provides a simple scrolling background for the game.

## Game Flow

1. The player starts at the onboarding screen (`pronunciation_onboard.dart`)
2. Upon clicking "Start Game", they are taken to the main game screen
3. The player must pronounce words correctly to help the bird pass through gates
4. The game tracks progress through 8 gates
5. Upon completion, the player is shown a success screen

## Technical Implementation

- The game uses the Flame engine for rendering and game loop management
- Collision detection is handled in the game world by checking the bird's position against pipe positions
- Pronunciation is checked using the PronunciationGameService
- Animations are implemented using Flame's animation components and Flutter's animation controllers

## Customization

To add new words to the game, modify the `_words` list in `flappy_pronounciation_game.dart`.

## Dependencies

- Flutter
- Flame (for game engine)
- Record (for audio recording)
- Path Provider (for file management)

## Game Rules

1. A bird flies at a constant height and tries to pass through holes
2. The bird attempts to pass through a hole every 1.5 seconds
3. When it fails, it bounces back and retries
4. There are 8 holes in total
5. When the bird passes all holes, the game is completed
6. To pass a hole, the player must tap the microphone button and correctly pronounce a word

## Integration with Pronunciation Service

The game connects to the `PronunciationGameService` which communicates with the backend to verify pronunciation accuracy. Currently, the button in the bottom right simulates a successful pronunciation when tapped.

## Future Improvements

- Add actual word cards that the user must pronounce
- Integrate with the pronunciation service to check pronunciation accuracy
- Add animations and sound effects
- Add a scoring system based on pronunciation accuracy
- Create difficulty levels with more challenging words

## How to Use

To use this game in your app, navigate to the `PronunciationGameLauncher` widget:

```dart
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const PronunciationGameLauncher(),
  ),
);
```
