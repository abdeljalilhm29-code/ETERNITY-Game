# ETERNITY — First Android Prototype

ETERNITY is a third-person 3D exploration prototype built with Godot 4 and the GL Compatibility renderer, targeting Android.

## Included in the current prototype
- Procedurally built 3D island environment
- Temporary third-person player capsule and follow camera
- Keyboard controls for desktop testing
- Touch joystick and jump button for Android testing
- Glowing portal landmark and crystal props
- Mobile-oriented Godot renderer configuration

## Verified build status
On 2026-12-19, GitHub Actions completed the Godot validation and Android debug export workflow successfully.

- Workflow run: https://github.com/abdeljalilhm29-code/ETERNITY-Game/actions/runs/50527772053
- APK artifact: `ETERNITY-debug-APK`
- Artifact is a debug build, not a final Google Play release.
- Physical-device testing is still required to verify movement, camera, jumping, touch controls, stability, and performance.

## Visual direction
The approved cinematic-realism art direction is documented in [docs/ART_DIRECTION_v1_AR.md](docs/ART_DIRECTION_v1_AR.md). It is a production reference; the final character model, detailed environments, and cinematic assets have not yet been implemented.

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
Improve the existing island environment and portal incrementally, then prepare the main character model and animations. Preserve Android compatibility and test each change before merging it into the main branch.

## Android debug build
The GitHub Actions workflow `.github/workflows/android-export.yml` builds a debug APK and uploads it as the `ETERNITY-debug-APK` artifact when changes are pushed to `main`.
