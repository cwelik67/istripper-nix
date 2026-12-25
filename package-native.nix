{ lib, stdenv, makeWrapper, python3, gtk4, gobject-introspection
, gst_all_1, graphene, pango, gdk-pixbuf, harfbuzz, cairo }:

let
  python = python3.withPackages (ps: [ ps.pygobject3 ]);
in
stdenv.mkDerivation {
  pname = "istripper-native";
  version = "0.1.0";
  src = ./.;
  dontBuild = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/share/istripper-native $out/share/applications \
      $out/share/icons/hicolor/scalable/apps
    install -m 644 src/istripper_native.py $out/share/istripper-native/
    install -m 644 assets/tux.svg $out/share/icons/hicolor/scalable/apps/istripper-tux.svg
    makeWrapper ${python}/bin/python3 $out/bin/istripper-native \
      --add-flags $out/share/istripper-native/istripper_native.py \
      --set ISTRIPPER_TUX $out/share/icons/hicolor/scalable/apps/istripper-tux.svg \
      --prefix GI_TYPELIB_PATH : ${lib.makeSearchPath "lib/girepository-1.0" [ gtk4 gobject-introspection gst_all_1.gstreamer graphene pango gdk-pixbuf harfbuzz cairo ]} \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${lib.makeSearchPath "lib/gstreamer-1.0" (with gst_all_1; [ gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-libav ])}
    cat > $out/share/applications/istripper-native.desktop <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=iStripper native
    Comment=Natywny odtwarzacz desktopowy z Tuxem
    Exec=istripper-native
    Icon=istripper-tux
    Categories=Entertainment;
    Terminal=false
    EOF
    runHook postInstall
  '';

  meta = with lib; {
    description = "Native Linux desktop striptease player (GTK4, with Tux)";
    license = licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "istripper-native";
  };
}
