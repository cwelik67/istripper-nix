# istripper-nix

![Tux w czapce Mikołaja](assets/tux.svg)

Tux jest w paczce jako ikona aplikacji (`istripper-tux`).

Port iStrippera na Nix / NixOS. iStripper to własnościowy program
Totem Entertainment na Windowsa — ten flake **nie redistribuuje**
instalatora ani binarek. Buduje wrapper, który przy pierwszym
uruchomieniu instaluje oficjalny `setup-istripper.exe` w prefiksie
Wine (z nixpkgs) i potem odpala `vghd.exe`.

Tylko dla dorosłych (18+). Konto i kredyty iStrippera zakładasz sam
na istripper.com.

## Użycie

1. Pobierz `setup-istripper.exe` z https://www.istripper.com
   do `~/Downloads/`.
2. Odpal:

```sh
nix run github:cwel/istripper-nix
# albo lokalnie:
nix run .
# inny instalator:
ISTRIPPER_INSTALLER=/sciezka/setup-istripper.exe nix run .
```

Prefiks Wine: `~/.local/share/istripper-nix/prefix`
(zmienisz przez `ISTRIPPER_PREFIX`).

## NixOS

```nix
{
  inputs.istripper.url = "github:cwel/istripper-nix";
  # w konfiguracji:
  imports = [ inputs.istripper.nixosModules.default ];
  programs.istripper.enable = true;
}
```

## Build

```sh
nix build .#istripper
```

## Licencja

Wrapper: MIT. iStripper: własnościowy, © Totem Entertainment.
