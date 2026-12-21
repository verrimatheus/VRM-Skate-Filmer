# VRM Skate Filmer + Animator Studio 2.1.7

**Native runtime 0.6.21 · Lua controller 0.6.21 · Quick Drop pack 1.3.4 · ReSkate 20261215**

This repository lets players inspect the custom ReSkate.dll and the Lua code that turns the filmer NPCs toward the skater. The [release](https://github.com/verrimatheus/VRM-Skate-Filmer/releases/tag/v0.6.21) contains the Windows DLL and SHA-256 checksum. The Quick Drop models, face scans and game installation are separate.

## Review the changes

The [native patch](VRM-Filmer/native.patch) contains the complete source changes against [FourthStudio/ReSkate-Animator-Studio at 6f9a006](https://github.com/FourthStudio/ReSkate-Animator-Studio/tree/6f9a006aaa531ffbd03857deb4c97387df706106). The build script retrieves that exact base and applies the patch. The [Native folder](Native/Extension) also presents the new files separately for review. They are included in the patch already.

| File | What to inspect |
| --- | --- |
| [Controller](VRM-Filmer/main.lua) and [permissions](VRM-Filmer/reskate-plugin.json) | Player sampling, aiming, prediction and local diagnostics |
| [Plugin API](VRM-Filmer/native.patch) | Lua object controls and tilt limits |
| [Placement physics](VRM-Filmer/native.patch) | Rotation and waist compensation for up to 10 degrees of vertical tilt |
| [Footwork](Native/Extension/Objects/footwork.h) and [stance](Native/Extension/Objects/stance.h) | Alternating steps and close-range pivots |
| [Object runtime](VRM-Filmer/native.patch) | Local lower-body objects and transform updates |
| [Preview mapping](Native/Extension/Objects/seat_preview.h) | Complete models in Quick Drop previews |

Eye Level pivots without stepping inside 4 m and resumes stepping beyond 5 m. The separate pack supplies the characters. The controller is already bundled with pack 1.3.4. Avoid installing a second copy.

## Verify the download

In PowerShell, run this in the folder containing the downloaded DLL.

```powershell
Get-FileHash .\ReSkate.dll -Algorithm SHA256
```

Compare the result with [SHA256SUMS](VRM-Filmer/SHA256SUMS). The checksum identifies the published file. Compiler versions, paths and build metadata can change the hash of a local build.

## Build and test

Install Git and use an x64 Visual Studio 2022 Developer PowerShell with the C++ tools, Windows SDK, CMake and Ninja on PATH. From the repository root run:

```powershell
.\VRM-Filmer\build.ps1
```

The script builds the runtime and runs the placement aim, object categories and plugin tests. Output is in `upstream/build/vrm061/ReSkate.dll`.

## Installation and rollback

This custom runtime replaces a shared DLL and affects every mod. Check the ReSkate build first. Close the game and launcher, back up your current DLL and mod folder, then install the matching runtime and Quick Drop pack. Restore the previous DLL and pack together to roll back.

Native integration and controller by verrimm. Based on ReSkate and FourthStudio's Animator Studio. See the [upstream notices](https://github.com/FourthStudio/ReSkate-Animator-Studio) for third-party components and the [GPLv3 license](LICENSE).
