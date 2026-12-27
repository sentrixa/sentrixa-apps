# Blackout Bastion, our strategy game. release.json is written by the game's own publish.sh
{ stdenv, lib, fetchurl, autoPatchelfHook, makeWrapper, makeDesktopItem, copyDesktopItems, libGL, vulkan-loader, libx11, libxcursor, libxext, libxfixes, libxi
, libxinerama, libxkbcommon, libxrandr, libxrender, wayland, libdecor, alsa-lib, libpulseaudio, dbus, fontconfig, udev, speechd-minimal }:
let release = lib.importJSON ./release.json; libs = [ libGL vulkan-loader libx11 libxcursor libxext libxfixes libxi libxinerama libxkbcommon libxrandr libxrender wayland libdecor alsa-lib libpulseaudio dbus fontconfig udev speechd-minimal ];
in stdenv.mkDerivation rec {
  pname = "blackout-bastion";
  version = release.version;
  src = fetchurl {
    url = "https://repo.sentrixa.co.uk/blackoutbastion/releases/blackout-bastion-linux-${version}.tar.gz";
    hash = release.hash;
  };
  nativeBuildInputs = [ autoPatchelfHook makeWrapper copyDesktopItems ];
  buildInputs = libs ++ [ stdenv.cc.cc.lib ];
  dontStrip = true;              # the game's files are inside the program
  desktopItems = [ (makeDesktopItem { name = pname; desktopName = "Blackout Bastion"; comment = "Build a bunker and retake the city"; exec = pname; icon = pname; categories = [ "Game" "StrategyGame" ]; }) ];
  installPhase = ''
    runHook preInstall
    install -Dm755 blackout-bastion.x86_64 $out/libexec/blackout-bastion
    install -Dm644 ${./icon.png} $out/share/icons/hicolor/192x192/apps/blackout-bastion.png
    makeWrapper $out/libexec/blackout-bastion $out/bin/blackout-bastion --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libs}
    runHook postInstall
  '';
  meta = { description = "Strategy game: run the last clean data centre"; homepage = "https://blackoutbastion.sentrixa.co.uk"; platforms = [ "x86_64-linux" ]; mainProgram = pname; };
}
