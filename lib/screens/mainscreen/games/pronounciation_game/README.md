# Pronunciation Game

A Flutter-based pronunciation game where players help a bird fly through gates by pronouncing words correctly.

## File Structure

### Main Files

- **flappy_pronounciation_game.dart**: The main game screen that integrates the game world with the pronunciation UI.
- **flappy_game_onboard_screen.dart**: The onboarding screen that explains the game rules, loads words, and handles permissions.
- **launcher.dart**: The game launcher that integrates with the game world and handles speech recognition.
- **game_world.dart**: The core game engine that manages the game loop, collision detection, and game state.
- **grid_background_painter.dart**: The background grid animation for the onboarding screen.

### Components

- **bird.dart**: Defines the bird character, its animations, and collision logic.
- **hole.dart**: Defines the pipe obstacles with gaps that the bird must pass through.
- **background.dart**: Provides a simple scrolling background for the game.

## Game Flow

1. The player starts at the onboarding screen (`flappy_game_onboard_screen.dart`)
2. Words are fetched from the user's vocabulary or a fallback list
3. Microphone and speech recognition permissions are requested
4. Upon clicking "Start Game", they are taken to the main game screen
5. The player must pronounce words correctly to help the bird pass through gates
6. The game tracks progress through the gates
7. Upon completion, the player is shown a success screen

## Technical Implementation

- The game uses the Flame engine for rendering and game loop management
- Collision detection is handled in the game world by checking the bird's position against pipe positions
- Pronunciation is checked using the Flutter speech_to_text package
- Animations are implemented using Flame's animation components and Flutter's animation controllers

## Dependencies

- Flutter
- Flame (for game engine)
- speech_to_text (for speech recognition)
- permission_handler (for microphone and speech permissions)

## Game Rules

1. A bird flies at a constant height and tries to pass through holes
2. The bird attempts to pass through a hole
3. When it fails, it bounces back and retries
4. To pass a hole, the player must tap the microphone button and correctly pronounce the word
5. When the bird passes all holes, the game is completed

## How to Use

To use this game in your app, navigate to the `FlappyGameOnboardScreen` widget:

```dart
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const FlappyGameOnboardScreen(),
  ),
);
```
