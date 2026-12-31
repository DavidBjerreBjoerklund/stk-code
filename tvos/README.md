# SuperTuxKart 1.5 on Apple TV

Use Xcode with the tvOS SDK, CMake and an empty working directory outside the checkout.
Extract [SuperTuxKart-1.5-src.tar.gz](https://github.com/supertuxkart/stk-code/releases/tag/1.5)
and [dependencies-appletvos.tar.xz](https://github.com/supertuxkart/dependencies/releases/tag/preview)
there. The tested dependency archive has SHA-256
`8761451d63809049f35e8b8a189a952ca67b998ed84f476dbb002d9c6d20fe2b`.
The preview archive can change.

Run `/path/to/stk-code/tvos/build.sh` from that directory for an unsigned device build.
The script generates the layered icon from the repository logo. For installation,
pair Apple TV in Xcode, enable Developer Mode and use your own signing team and device ID.

```sh
TEAM_ID=YOUR_TEAM DEVICE_ID=YOUR_DEVICE /path/to/stk-code/tvos/build.sh --install
```

Connect a gamepad before launch. The game follows the tvOS media audio route,
including AirPlay. Settings and saved games use the tvOS caches directory and
can be evicted by the system.
