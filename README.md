[![Skate Filmer by verrimm - Quick Drop filmers with cameras and phones](images/skate-filmer.jpeg)](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.34)

# VRM Skate Filmer

[![DOWNLOAD RESKATE.DLL HERE](images/download-reskate.png)](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.34/ReSkate.dll)

Place a filmer beside a ledge, on a stair set or at the end of a line. The filmer follows your skater with a fisheye camera or an iPhone and appears in gameplay and replays. You control the replay camera and recording.

![Four VRM filmers tracking a skater in daylight and at night](images/preview.gif)

**[Download ReSkate.dll 0.6.34](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.34/ReSkate.dll)** · [Release notes](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.34) · [SHA256SUMS](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.34/SHA256SUMS) · [Join Discord](https://discord.gg/758uTYQvfC)

**VRM Skate Filmers 1.6.4** requires the Quick Drop objects and Lua controller plus **VRM Filmer Native 0.6.34** for **ReSkate 20261215**. The DLL includes **Animator Studio 2.1.7** and **Replay Plus 1.3.3**.

## Changelog — 1.6.4

- **Multiplayer tracking** — All seven stationary poses can follow skaters in lobbies with shared objects. In **Fixed Filmers**, choose **Automatic** (10 m by default), **Me**, or a player’s name. Only the player who placed the filmer can select its target.
- **Saved Path Visualization** — A cyan line and direction arrows show where the filmer will ride. Route guides and shortcuts hide during replays.
- **Path Editing** — Use **Edit path points** to adjust a turn without recording again. Set **From** and **To** under **Preview section** to check just that stretch.
- **New shortcuts** — Press **P** for **Preview Path** and **C** for **Clear Path**. **R** starts or stops recording and **S** starts or resumes the run.
- **Foot Braking** — Near the end of the line, the filmer puts their back foot down to slow the board and come to a natural stop.
- **Automatic camera hand** — The moving filmer can pass the camera to the other hand when you cross to the opposite side of the board.
- **Skateboard audio** — In single-player, the game’s wheel sounds follow the moving board.
- **One-click deletion** — Select the body, legs or camera of your own filmer and choose **Delete** once. The linked parts are removed together, and nearby filmers stay in place.
- **Automatic language selection** — The plugin follows the game’s language and falls back to English.

**Compatibility:** Moving filmers and path editing are single-player only. Placed objects still use the original save system. Custom maps sharing a base world such as BAM may show the same filmers.

[Full changelog](CHANGELOG.md)

## Installation

1. Close the game and launcher. Back up your existing `ReSkate.dll` outside the game folder.
2. [Download the stable ReSkate.dll 0.6.34](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.34/ReSkate.dll) from the [GitHub release](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.34).
3. Replace the existing `ReSkate.dll` in your ReSkate folder with the downloaded file.
4. Open the launcher and disable automatic ReSkate updates to prevent it from restoring the standard file. Check compatibility before updating manually.
5. Install VRM Skate Filmer through the launcher or extract the mod ZIP to `Mods/verrimm-VRM_Skate_Filmers`. Remove the older standalone `verrimm-VRM_Filmer_Controller` if installed.
6. Enable the mod and start ReSkate.

**Upgrading from a test build?** Replace the experimental 0.6.34 DLL even if the version number matches. The stable file for ReSkate 20261215 has a SHA-256 starting with `6e6f1fde7d82`.

To check the download in PowerShell, run `Get-FileHash .\ReSkate.dll -Algorithm SHA256` and compare the result with [SHA256SUMS](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.34/SHA256SUMS).

## Place a filmer

Open **Object Dropper > Quick Drop > VRM Filmer**. Look for the filmer in a green sweatshirt. Highlight a pose and press **X on Xbox** or **Square on PlayStation** to open **Customize**.

Choose **LED OFF** for the standard camera, **LED ON** for a camera light or **iPhone** for a phone without a light. Aim the filmer toward the middle of your line before placing it.

**Eye Level** – Use beside a line for close passes.

**Low Angle** – Place near a ledge for a low shot.

**Sitting** – Align the hips with the edge of a bench.

**Kicking Back** – Choose a flat surface with room for the legs.

**Left Stairs** – Place on the left side of a stair set.

**Right Stairs** – Place on the opposite side.

**Board Low** – Use for a low shot from a skateboard.

**Board Low Moving** – Follow your lines. Open **Plugins > Skate Filmer** to adjust the route.

Seated filmers turn up to 60 degrees to either side while keeping their legs planted. Camera tilt adjusts up to 10 degrees above or below level.

## Follow NPC Filmer

Choose **Board Low Moving** or **Board Low Moving – Left Hand**. Both support LED ON and OFF. Select the filmer in the plugin panel if you placed several.

1. Leave Quick Drop and go to the starting point for the filmer. Press **R**, trace the camera route, then press **R** again. The route uses the coordinates you recorded.
2. Press **P** (**Preview Path**) to check the line at 3 m/s. **Follow terrain** adjusts height on slopes and pauses if ground detection fails.
3. Return to your own starting point and press **S**. The filmer matches your horizontal speed and waits while you walk. Enable **Independent speed** for a constant pace from 1 to 10 m/s.
4. Pause in the panel and press **S** to resume. Press **C** (**Clear Path**) to record another line. Leaving the map clears your routes.

Toggle **Show R/S/P/C controls** to hide the gameplay hints. They hide automatically in replays. Open Replay Plus with **F10** in the replay editor.

**Using VRM Quick Drop Scale?** Update it to **0.13.6** so it leaves filmer physics to the tracking controller.

## Inspect the source

The source files and build script in this repository correspond to Native 0.6.26. Use the [0.6.34 release assets](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.34) for the current DLL and checksum.

- [Lua controller](VRM-Filmer/main.lua) and [plugin permissions](VRM-Filmer/reskate-plugin.json)
- [Native movement code](Native/Extension/Objects) and [complete patch](VRM-Filmer/native.patch) against [Animator Studio 2.1.7](https://github.com/FourthStudio/ReSkate-Animator-Studio/tree/6f9a006aaa531ffbd03857deb4c97387df706106)
- [Build script](VRM-Filmer/build.ps1) and [license](LICENSE)

## Credits

- **vraxa** — [Replay Plus 1.3.3 and Replay Shake](https://github.com/vraxa/replay-plus/tree/v1.3.3), integrated from commit 0853145f3617750786b816185f24dc2bec03bcaa.

- **verrimm** — ReSkate integration, tracking and controller.
- **Bobeagle 2.0** — original poses and inspiration from [Insecure Filmer for Skater XL](https://mod.io/g/skaterxl/m/bobeagle-20-insecurefilmer-filmer-dlc-for-xl).
- **Fourth Studio and contributors** — [ReSkate Animator Studio](https://github.com/FourthStudio/ReSkate-Animator-Studio).
- Faces prepared with **ReScan**. Accessories and footwear derived from **Skate** assets.
