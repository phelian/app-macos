{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
  cpio,
}: let
  release = lib.importJSON ./release.json;
in
  stdenvNoCC.mkDerivation {
    pname = "immurok";
    inherit (release) version;
    src = fetchurl {
      url = "https://github.com/immurok/app-macos/releases/download/v${release.version}/immurok-${release.version}.pkg";
      inherit (release) hash;
    };
    nativeBuildInputs = [_7zz cpio];
    unpackPhase = ''
      7zz x -txar "$src" Payload
      gzip --decompress --stdout < Payload | cpio --extract --make-directories
    '';
    installPhase = ''
      mkdir -p "$out/Applications" "$out/bin" "$out/lib/pam"
      cp -R Applications/immurok.app "$out/Applications/"
      cp usr/local/bin/imk "$out/bin/"
      cp usr/local/lib/pam/pam_immurok.so "$out/lib/pam/"
    '';
    dontFixup = true;
    meta = {
      description = "Menu bar companion app for the immurok fingerprint authenticator";
      homepage = "https://github.com/immurok/app-macos";
      license = lib.licenses.asl20;
      platforms = lib.platforms.darwin;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "imk";
    };
  }
