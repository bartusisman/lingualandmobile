# Robot Images Setup Guide

To properly display the robot images in the Voice Pronunciation Game, please follow these steps:

1. **Save the images to the correct location:**

   - Locate your Flutter project directory
   - Navigate to the `assets/robots/` folder
   - Save each robot image with the appropriate filename:
     - `angry_robot.png`
     - `happy_robot.png`
     - `idle_robot.png`
     - `jumping_robot.png`

2. **Verify image format:**

   - Make sure all images are in PNG format
   - Recommended size: At least 200x200 pixels for good display quality

3. **Run flutter pub get:**

   - After saving the images, run `flutter pub get` to update the asset bundle

4. **Test the images:**
   - Launch the Voice Pronunciation Game
   - You should see all robot images displayed in the test view
   - If images don't appear, check the console for any error messages

## Troubleshooting

If images don't appear:

- Verify file paths are correct
- Make sure image filenames match exactly (case-sensitive)
- Check the pubspec.yaml file has the assets/robots/ entry
- Make sure you've run flutter pub get after adding the images

## Next Steps

After verifying that the images display correctly, you can start implementing the game logic to show different robot images based on the pronunciation game state.

To hide the test view, change the debug flag in the `voice_game.dart` file:

```dart
// Change to false to hide the robot test view
if (false) {
  return _buildRobotTestView();
}
```
 