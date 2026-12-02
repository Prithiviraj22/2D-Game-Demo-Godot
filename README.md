# Mystic Woods RPG — Godot 4.7.2

A playable top-down RPG starter assembled around the Mystic Woods free asset pack you uploaded.

## Uses the real uploaded assets
- `player.png`: player idle, walking, attack, and death sprite-sheet frames
- `slime.png`: slime idle, movement, attack, damaged, and death frames
- `grass.png`: repeated grass ground tile
- `plains.png`: ground texture for the trail (using a clean region that avoids the premium watermark)
- `objects.png`: tree, sign, and rock sprites from clean free regions
- `decor_16x16.png`: small grass decoration tiles

The water is drawn as a simple pond because the supplied water-sheet images have premium-version markings. The project intentionally avoids those marked regions.

## Run the game
1. Extract `Mystic_Woods_RPG_Godot.zip`.
2. Open Godot Project Manager.
3. Choose **Import** and select the extracted `project.godot` file.
4. Open the project and press **F6** or **F5**.

## Controls
- Move: WASD or arrow keys
- Attack: Space or left mouse click
- Interact: E near the signpost
- Restart: R after defeat or when you want to restart

## Current playable features
- Animated player using the actual 48x48 sprite-sheet cells
- Animated slime using the actual 32x32 sprite-sheet cells
- Y-sorted trees and characters
- Player/slime collision and simple chase behavior
- Three-hit slime combat and player health
- HUD, sign interaction, world camera, grass terrain and dirt trail

## Notes
This is an initial playable project based on the supplied asset pack and the top-down RPG style of the playlist, not a verified recreation of every tutorial episode. I couldn't run Godot inside this environment, so please run it once in your Godot editor; if the editor reports an error, send a screenshot and I can correct it.

### Asset terms
The included `assets/mystic_woods/ASSET_README.txt` is copied from the asset pack. Its free-version terms state that these assets may be used only in non-commercial projects and must not be redistributed or resold. Keep this project non-commercial and do not share the bundled asset files publicly.
