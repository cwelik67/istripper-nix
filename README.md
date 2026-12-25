# istripper-nix

![Tux in a Santa hat](assets/tux.svg)

**Native iStripper-style desktop player for Linux, packaged as a Nix
flake.** The default package, `istripper-native`, is a native GTK4
application: a frameless desktop window, show playback from
`~/Videos/istripper`, and Tux in the corner (also installed as the
`istripper-tux` application icon). No Wine, no emulation.

> **Honest note:** the official iStripper by Totem Entertainment is
> closed-source and has no Linux version, so the native package is a
> reimplementation of the desktop-player idea, not Totem's binary. It
> does not bypass iStripper accounts, credits, or DRM. Adults only
> (18+).

## Installation

Run it directly without installing:

```sh
nix run github:cwelik67/istripper-nix
```

Or add it to your Nix profile:

```sh
nix profile install github:cwelik67/istripper-nix
```

### NixOS

```nix
{
  inputs.istripper.url = "github:cwelik67/istripper-nix";
  imports = [ inputs.istripper.nixosModules.default ];
  programs.istripper.enable = true;
}
```

### Build from source

```sh
nix build .#istripper-native
./result/bin/istripper-native --help
```

## Usage

```sh
istripper-native
```

- Put your shows in `~/Videos/istripper/`; they play in a loop as a
  playlist.
- Use the **Open show** button to pick a video file manually.
- Use the **Next** button to skip to the next show, and the close
  button to quit.

## Optional Wine variant (legacy)

The flake also provides `packages.istripper`, a Wine wrapper for the
official Windows installer (`setup-istripper.exe` from
istripper.com, not redistributed in this repository). It is an
optional extra; the native package above is the default and the
recommended one.

```sh
nix run github:cwelik67/istripper-nix#istripper
```

## License

Native player and wrapper code: MIT.
iStripper is proprietary software, © Totem Entertainment.
This project is not affiliated with Totem Entertainment.
