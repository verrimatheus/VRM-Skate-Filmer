[![Skate Filmer by verrimm - Quick Drop filmers with cameras and phones](images/skate-filmer.jpeg)](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.26)

# VRM Skate Filmer

[![DOWNLOAD RESKATE.DLL HERE](images/download-reskate.png)](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.26/ReSkate.dll)

Place a filmer beside a ledge, on a stair set or at the end of a line. The filmer follows your skater with a fisheye camera or an iPhone and appears in gameplay and replays. You control the replay camera and recording.

![Four VRM filmers tracking a skater in daylight and at night](images/preview.gif)

**[Direct download · ReSkate.dll](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/download/v0.6.26/ReSkate.dll)** · [Release v0.6.26 and checksum](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.26)

> **You need both downloads.** This GitHub release provides VRM Filmer Native **0.6.26** for **ReSkate 20261215** and includes **Animator Studio 2.1.7** and **Replay Plus 1.3.3**. Install **VRM Skate Filmer 1.5.1** separately through the launcher or from Thunderstore for the Quick Drop models and Lua controller.

## Installation

1. Close the game and launcher. Back up the original `ReSkate.dll` in your ReSkate folder.
2. Open **[VRM Filmer Native v0.6.26](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.26)** and select **ReSkate.dll** under **Assets**.
3. Replace the existing `ReSkate.dll` in your ReSkate folder with the downloaded file.
4. Open the launcher and disable automatic ReSkate updates to prevent it from restoring the standard DLL. Check compatibility before updating manually.
5. Install VRM Skate Filmer through the launcher or extract this ZIP to `Mods/verrimm-VRM_Skate_Filmer`. Remove the older standalone `verrimm-VRM_Filmer_Controller` if installed.
6. Enable the mod and start ReSkate.

If a filmer appears incomplete or stops tracking, check that the launcher kept the custom DLL and that the mod is enabled. To roll back, close the game and launcher, restore your backup and re-enable updates.

## Place a filmer

Open **Object Dropper > Quick Drop > VRM Filmer**. Look for the filmer in a green sweatshirt. Highlight a pose and press **X on Xbox** or **Square on PlayStation** to open **Customize**.

Choose **LED OFF** for the standard fisheye camera, **LED ON** for a camera light or **iPhone** for a phone without a light. Aim the filmer toward the middle of your line before placing it.

| Pose | Placement tip |
| --- | --- |
| Eye Level | Place beside your line for close passes. |
| Low Angle | Set up near a ledge for a low shot. |
| Sitting | Align the hips with the edge of a bench. |
| Kicking Back | Choose a flat surface with room for the legs. |
| Left Stairs | Place on the left side of a stair set. |
| Right Stairs | Place on the opposite side. |
| Board Low | Use for a low shot from a skateboard. |

Seated filmers turn up to 60° to either side while keeping their legs planted. The camera tilts up to 10° above or below level to follow tricks and changes in elevation.

## Six new poses

Handheld Low and Phone Casual pivot on the spot. Deep Squat, One Knee and Ledge Sitting turn at the waist. Board Standing Moving follows a recorded line. These six poses use a supplied Avaturn avatar with custom clothing textures and a fixed equipment choice.

## Moving Filmers

Choose **Board Low Moving** or **Board Low Moving – Left Hand**. Both support LED ON and OFF. Board Standing Moving uses the same route controls. Select the filmer in the plugin panel if you placed several.

1. Leave Quick Drop and go to the starting point for the filmer. Press **R**, trace the camera route, then press **R** again. The route uses the coordinates you recorded.
2. Use **Preview** to check the line at 3 m/s. **Follow terrain** adjusts height on slopes and pauses if ground detection fails.
3. Return to your own starting point and press **S**. The filmer matches your horizontal speed and waits while you walk. Enable **Independent speed** for a constant pace from 1 to 10 m/s.
4. Pause in the panel and press **S** to resume. Use **Clear Path** to record another line. Leaving the map clears your routes.

Toggle **Show R/S controls** to hide the gameplay hints. They hide automatically in replays. Open Replay Plus with **F10** in the replay editor.

**Using VRM Quick Drop Scale?** Update it to **0.13.6** so it leaves filmer physics to the tracking controller.

## Inspect the source

- [Lua controller](VRM-Filmer/main.lua) and [plugin permissions](VRM-Filmer/reskate-plugin.json)
- [Native movement code](Native/Extension/Objects) and [complete patch](VRM-Filmer/native.patch) against [Animator Studio 2.1.7](https://github.com/FourthStudio/ReSkate-Animator-Studio/tree/6f9a006aaa531ffbd03857deb4c97387df706106)
- [Build script](VRM-Filmer/build.ps1) and [license](LICENSE)

To verify the downloaded DLL, run the following command in PowerShell from the download folder and compare the result with [SHA256SUMS](VRM-Filmer/SHA256SUMS).

```powershell
Get-FileHash .\ReSkate.dll -Algorithm SHA256
```

To build from source, clone this repository and open an x64 Visual Studio 2022 Developer PowerShell with Git, the C++ tools, Windows SDK, CMake and Ninja available. From the repository root, run:

```powershell
.\VRM-Filmer\build.ps1
```

The script downloads the pinned upstream source, applies the patch, builds the runtime and runs the tests. The DLL is written to `upstream/build/vrm061/ReSkate.dll`.

## Credits

- **vraxa** — [Replay Plus 1.3.3 and Replay Shake](https://github.com/vraxa/replay-plus/tree/v1.3.3), integrated from commit 0853145f3617750786b816185f24dc2bec03bcaa.

- **verrimm** — ReSkate integration, tracking and controller.
- **Bobeagle 2.0** — original poses and inspiration from [Insecure Filmer for Skater XL](https://mod.io/g/skaterxl/m/bobeagle-20-insecurefilmer-filmer-dlc-for-xl).
- **Fourth Studio and contributors** — [ReSkate Animator Studio](https://github.com/FourthStudio/ReSkate-Animator-Studio).
- Faces prepared with **ReScan**. Accessories and footwear derived from **Skate** assets.
