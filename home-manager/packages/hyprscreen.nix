{ lib, rustPlatform, fetchzip, pkg-config, gtk4, wrapGAppsHook4, grim, slurp,
  wl-clipboard, wf-recorder, ffmpeg, procps, xdg-utils }:

rustPlatform.buildRustPackage rec {
  pname = "hyprscreen";
  version = "0.1.6";
  src = fetchzip {
    url = "https://codeload.github.com/franlol/hyprscreen/tar.gz/3c73072bc470228558ad2b71dfdcc5dbb9bc434b";
    extension = "tar.gz";
    hash = "sha256-QJ9Q7b7Lv+zQ0WtyQf5JGh5hTusFLryIjtGjs1IK5ts=";
  };
  cargoHash = "sha256-pedKbPevMOnWOlfnItWfDcKMcts0RyKUP+nkuetWvsM=";
  buildNoDefaultFeatures = true; # No webcam overlay.
  checkNoDefaultFeatures = true;
  nativeBuildInputs = [ pkg-config wrapGAppsHook4 ];
  buildInputs = [ gtk4 ];
  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [
      grim slurp wl-clipboard wf-recorder ffmpeg procps xdg-utils
    ]})
  '';
  meta = {
    mainProgram = "hyprscreen";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
