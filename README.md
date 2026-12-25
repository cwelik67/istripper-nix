# istripper-nix

![Tux w czapce Mikołaja](assets/tux.svg)

Tux jest w paczce jako ikona aplikacji (`istripper-tux`).

**Natywny iStripper na Linuxa w Nix flake.** Domyślny pakiet
`istripper-native` to natywna aplikacja GTK4: bezramkowe okno
na pulpicie, odtwarzanie shows z `~/Videos/istripper`, Tux w rogu.
Żadnego Wine, żadnej emulacji.

Uczciwie: oficjalny iStripper Totem Entertainment jest zamknięty
i nie ma wersji na Linuxa, więc natywny pakiet to reimplementacja
idei desktopowego odtwarzacza, a nie binarka Totema. Nie obchodzi
kont, kredytów ani DRM iStrippera. Tylko dla dorosłych (18+).

## Użycie (natywne)

```sh
nix run github:cwelik67/istripper-nix
# albo lokalnie:
nix run .
```

Shows wrzuć do `~/Videos/istripper/` albo otwórz przyciskiem
„Otwórz show”.

## NixOS

```nix
{
  inputs.istripper.url = "github:cwelik67/istripper-nix";
  imports = [ inputs.istripper.nixosModules.default ];
  programs.istripper.enable = true;
}
```

## Build

```sh
nix build .#istripper-native
```

## Wariant Wine (opcjonalny, legacy)

W flake'u jest też `packages.istripper` — wrapper Wine dla
oficjalnego instalatora Windows (`setup-istripper.exe`
z istripper.com, nie redistribuowany w repo). To tylko dodatek;
domyślny i polecany jest natywny pakiet powyżej.

## Licencja

Kod natywny i wrapper: MIT. iStripper: własnościowy,
© Totem Entertainment.
