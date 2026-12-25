{ lib, stdenv, makeWrapper, wineWow64Packages, coreutils }:

let
  wine = wineWow64Packages.stable;
in
stdenv.mkDerivation {
  pname = "istripper";
  version = "2.4.2-wrapper1";

  # No source: iStripper is proprietary software by Totem Entertainment.
  # The official installer (setup-istripper.exe from istripper.com) is NOT
  # redistributed here. The wrapper installs it into a Wine prefix on
  # first run, from $ISTRIPPER_INSTALLER or ~/Downloads/setup-istripper.exe.
  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/share/applications $out/share/icons/hicolor/scalable/apps
    install -m 644 ${./assets/tux.svg} $out/share/icons/hicolor/scalable/apps/istripper-tux.svg

    cat > $out/bin/istripper <<'EOS'
    #!/bin/sh
    set -eu
    export WINEPREFIX="''${ISTRIPPER_PREFIX:-$HOME/.local/share/istripper-nix/prefix}"
    export WINEARCH=win64
    export WINEDLLOVERRIDES="mscoree,mshtml="
    mkdir -p "$WINEPREFIX"
    APP="$WINEPREFIX/drive_c/users/$USER/AppData/Local/vghd/vghd.exe"
    if [ ! -f "$APP" ]; then
      INSTALLER="''${ISTRIPPER_INSTALLER:-$HOME/Downloads/setup-istripper.exe}"
      if [ ! -f "$INSTALLER" ]; then
        echo "iStripper installer not found: $INSTALLER" >&2
        echo "Download setup-istripper.exe from https://www.istripper.com" >&2
        echo "then run: ISTRIPPER_INSTALLER=/path/to/setup-istripper.exe istripper" >&2
        exit 1
      fi
      echo "Installing iStripper into Wine prefix $WINEPREFIX ..."
      wine "$INSTALLER" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART || true
    fi
    if [ ! -f "$APP" ]; then
      APP=$(find "$WINEPREFIX/drive_c" -iname vghd.exe 2>/dev/null | head -n1)
    fi
    exec wine "$APP" "$@"
    EOS
    chmod +x $out/bin/istripper
    wrapProgram $out/bin/istripper \
      --prefix PATH : ${lib.makeBinPath [ wine coreutils ]}

    cat > $out/share/applications/istripper.desktop <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=iStripper
    Comment=iStripper via Wine (Nix port)
    Exec=istripper
    Icon=istripper-tux
    Categories=Entertainment;
    Terminal=false
    EOF
    runHook postInstall
  '';

  meta = with lib; {
    description = "iStripper desktop app via Wine (installer not included)";
    homepage = "https://www.istripper.com";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "istripper";
  };
}
