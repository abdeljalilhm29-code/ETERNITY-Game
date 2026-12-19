# ETERNITY — First Android Prototype

This is the first source prototype for the ETERNITY project.

## Included
- Procedurally built 3D island environment
- Third-person player capsule and follow camera
- Keyboard controls for desktop testing
- Touch joystick and jump button for Android testing
- Glowing portal landmark and crystal props
- Godot 4 project configured for the mobile-friendly GL Compatibility renderer

## Current status
This is source code, not an APK. It has not yet been run in Godot or tested on a physical Android device.
The first milestone is to open it in Godot 4.3 or later, run the main scene, and fix any engine-version issues before creating an Android export.

## Controls
- Desktop: WASD / arrow keys to move, Space to jump
- Android: virtual joystick and JUMP button

## Project entry
`project.godot`

## Main scene
`scenes/main.tscn`

## Scripts
- `scripts/world.gd`
- `scripts/player.gd`
- `scripts/virtual_joystick.gd`

## Next milestone
Add an actual character model and animation, touch camera-look controls, a first mission, collision boundaries, and then multiplayer networking.

## Android debug build
The GitHub Actions workflow `.github/workflows/android-export.yml` builds a debug APK and uploads it as the `ETERNITY-debug-APK` artifact when changes are pushed to `main`.
