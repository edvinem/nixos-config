# Strata (https://github.com/Niko1221/Strata), prebuilt CUDA 13 release, unpacked as is.
# The binaries are deliberately NOT patched: Strata checks its engine files against a signed
# manifest. They run through nix-ld instead (programs.nix-ld, on via desktop.qol).
#
# Update: bump both versions, then take the new hashes from the GitHub release page
#   nix hash convert --hash-algo sha256 --to sri <sha256 from the release>
{ lib, stdenvNoCC, fetchurl }:

let
  controlVersion = "0.1.92";
  engineVersion = "0.1.91";
  release = "https://github.com/Niko1221/Strata/releases/download";
in
stdenvNoCC.mkDerivation {
  pname = "strata";
  version = "0.2.40";

  control = fetchurl {
    url = "${release}/v0.2.40/strata-control-${controlVersion}-linux-x86_64.tar.gz";
    hash = "sha256-v01wfdRHJ9oHidKbEUahxsu5bSy4rpablA2RbG4Cd8U=";
  };
  # 0.2.40 kept the engine from 0.2.39
  engine = fetchurl {
    url = "${release}/v0.2.39/strata-engine-${engineVersion}-linux-x86_64-cuda-cuda13.tar.gz";
    hash = "sha256-xXTQ+EDiQaidpTRnUnE9J04onXXio1K2Rmmyk2mkw/Q=";
  };

  dontUnpack = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/control $out/engine
    tar xzf $control -C $out/control
    tar xzf $engine -C $out/engine
    runHook postInstall
  '';

  meta = {
    description = "Inference engine for large MoE models on consumer GPUs";
    homepage = "https://github.com/Niko1221/Strata";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
