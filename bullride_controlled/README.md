# bullride_controlled (RedM)

Standalone script: spawn a *controllable* bull by mounting an invisible horse and attaching a bull ped as the visible skin.

## Install
1) Put folder `bullride_controlled` into your server `resources/`
2) Add to `server.cfg`:
   ensure bullride_controlled

## Use
Go to the configured point.
- E: spawn & ride
- G: cycle bull skin
- Backspace: despawn

## Configure
Edit `config.lua`:
- `Config.RidePoint` to move the interaction point
- `Config.Bulls` to add more skins
- `Config.HorseModel` if you want a different horse base
- `Config.AttachOffset` / `Config.AttachRot` to align the bull

Tip: Adjust Z in AttachOffset to raise/lower the bull model.
