# ListPip, our to-do app. release.json is written by the app's release (version + hash of the Linux archive).
{ stdenv, lib, fetchurl, autoPatchelfHook, wrapGAppsHook3, makeDesktopItem, copyDesktopItems, gtk3, libsecret, jsoncpp, xz, libepoxy, zenity, imagemagick }:
let release = lib.importJSON ./release.json;
in stdenv.mkDerivation rec {
  pname = "listpip";
  version = release.version;
  src = fetchurl {
    url = "https://repo.sentrixa.co.uk/listpip/releases/listpip-linux-${version}.tar.gz";
    hash = release.hash;
  };
  sourceRoot = ".";
  nativeBuildInputs = [ autoPatchelfHook wrapGAppsHook3 copyDesktopItems imagemagick ];
  buildInputs = [ gtk3 libsecret jsoncpp xz libepoxy stdenv.cc.cc.lib ];
  desktopItems = [ (makeDesktopItem { name = "uk.co.sentrixa.listpip"; desktopName = "ListPip"; comment = "To-do lists that are quick, shared and yours"; exec = pname; icon = pname; categories = [ "Office" ]; startupWMClass = "uk.co.sentrixa.listpip"; }) ];
  dontBuild = true;
  dontWrapGApps = true;
  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/listpip $out/bin
    cp -r listpip data lib $out/libexec/listpip/
    rm -f $out/libexec/listpip/lib/libjsoncpp.so.* $out/libexec/listpip/lib/libsecret-1.so.*   # the system's own are used here
    for s in 48 128 256 512; do mkdir -p $out/share/icons/hicolor/''${s}x$s/apps; magick icon.png -resize ''${s}x$s $out/share/icons/hicolor/''${s}x$s/apps/listpip.png; done
    runHook postInstall
  '';
  # zenity: the window for choosing and saving files
  postFixup = ''
    makeWrapper $out/libexec/listpip/listpip $out/bin/listpip "''${gappsWrapperArgs[@]}" --prefix PATH : ${lib.makeBinPath [ zenity ]}
  '';
  meta = { description = "To-do lists that are quick, shared and yours"; homepage = "https://listpip.sentrixa.co.uk"; platforms = [ "x86_64-linux" ]; mainProgram = pname; };
}
