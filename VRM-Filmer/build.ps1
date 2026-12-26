param([int]$Jobs=4)
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
if(Test-Path upstream){throw 'Use a clean checkout or move the existing upstream directory first.'}
git clone --no-checkout https://github.com/FourthStudio/ReSkate-Animator-Studio.git upstream
if($LASTEXITCODE){throw 'Clone failed'}
Set-Location upstream
git -c core.autocrlf=false checkout --detach 6f9a006aaa531ffbd03857deb4c97387df706106
if($LASTEXITCODE){throw 'Checkout failed'}
git -c core.autocrlf=false apply --whitespace=nowarn "$PSScriptRoot/native.patch"
if($LASTEXITCODE){throw 'Patch failed'}
cmake -S . -B build/vrm061 -G Ninja -DCMAKE_BUILD_TYPE=Release -DDINGOSDK_VERSION=20261215 -DDINGOSDK_MOD_ID=VRMFilmer "-DDINGOSDK_MOD_NAME=VRM Skate Filmer" "-DDINGOSDK_MOD_VERSION=0.6.26" -DDINGOSDK_LAUNCHER_AUTO_UPDATE=OFF -DDINGOSDK_BUILD_REPLAY_SHAKE_TESTS=ON -DDINGOSDK_BUILD_REPLAY_SHAKE_TESTS=ON -DDINGOSDK_BUILD_PLUGIN_TESTS=ON -DDINGOSDK_BUILD_PARK_EDITOR_TESTS=ON
if($LASTEXITCODE){throw 'Configuration failed'}
cmake --build build/vrm061 --config Release --parallel $Jobs --target dingosdk_replay_plus_tests dingosdk_replay_shake_tests dingosdk_object_categories_tests dingosdk_placement_aim_tests dingosdk_plugin_tests dingosdk_runtime
if($LASTEXITCODE){throw 'Build failed'}
ctest --test-dir build/vrm061 -C Release -R '^(placement_aim|plugins|replay_plus|replay_shake|object_categories)$' --output-on-failure
if($LASTEXITCODE){throw 'Tests failed'}
