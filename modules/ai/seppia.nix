# seppia (https://github.com/sfumato-ai/seppia), prebuilt CUDA 13 release.
# Beta software. BUSL-1.1: source-available, free for personal use.
#
# Update: bump the version, then take the new hash from the GitHub release page
#   nix hash convert --hash-algo sha256 --to sri <sha256 from the release>
{ lib, stdenv, fetchurl, autoPatchelfHook }:

stdenv.mkDerivation rec {
  pname = "seppia";
  version = "0.8.3";

  src = fetchurl {
    url = "https://github.com/sfumato-ai/seppia/releases/download/v${version}/seppia-linux-x86_64-cu134.tar.gz";
    hash = "sha256-d4iw3T/d14QL/5WOp+Cdcptb5ZGnH+IX4CkqsyGfMTk=";
  };

  sourceRoot = ".";
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ]; # libstdc++ for the CUDA libraries
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin lib $out/
    install -Dm644 LICENSE THIRD_PARTY_NOTICES.txt -t $out/share/doc/seppia
    runHook postInstall
  '';

  # libcuda and libnvidia-ml come from the running driver
  appendRunpaths = [ "/run/opengl-driver/lib" ];

  doInstallCheck = true;
  installCheckPhase = ''
    HOME=$TMPDIR $out/bin/seppia --version | grep -F "v${version}"
  '';

  meta = {
    description = "Inference engine for MoE models on a single consumer GPU";
    homepage = "https://github.com/sfumato-ai/seppia";
    license = lib.licenses.bsl11;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "seppia";
  };
}
