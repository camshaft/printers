# Printers

My printer configuration as a nixos flake.

## Builds

### Voron Blue

A 350 Voron 2.4 build with the following:

- LDO Leviathan 1.3
- LDO Leviathan Extension board
- LDO AWD kit
- 8x LDO 42STH48-2504AH
- BTT EBB36 Gen2
- Cartographer probe v3
- BTT HBB
- Mean Well UHP 24V and 48V PSU
- BTT HDMI 5 touch screen
- A4T Toolhead with a WWG2 extruder
- BTT SFS V2.0
- Rapido UHF Plus
- Nevermore V6
- Raspberry PI 5

### Snapmaker U1

Offline build targets for the pinned official U1 Klipper source:

- `u1-klipper-source`: published vendor sources
- `u1-klipper-configuration`: vendor configuration and MCU build settings
- `u1-klipper-mainboard`: AT32F403A binary, ELF, and command dictionary
- `u1-klipper-toolhead`: AT32F415 binary, ELF, and command dictionary
- `u1-klipper-chelper`: AArch64 Linux host C helper

Use `nix build .#packages.x86_64-linux.<package>` on an x86-64 Linux builder.
These are offline build artifacts, not installable firmware updates. The toolchains
are selected by the existing pinned Nixpkgs input, not the exact vendor compiler
releases. The build uses its own source-revision version metadata instead of
the vendor script’s archive-build timestamp. Binary equivalence, hardware behavior,
and target OS ABI compatibility
are not established. No device configuration or credentials are needed; these
builds do not install services or depend on the Snapmaker cloud. The Voron build
continues to use the existing camshaft/klipper input.
