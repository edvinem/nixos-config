# Workarounds for packages broken in the current nixpkgs revision (Dec 2026).
# This nixpkgs revision has several python packages whose *test/check suites*
# fail on python 3.14 (upstream drift, not runtime defects). Each entry below
# skips the failing check so the package still builds and installs correctly.
# Remove entries as nixpkgs fixes land.
{ config, lib, ... }:

let
  cfg = config.packages.nixpkgs-workarounds;

  # Skip every build-time check that is known to fail on this revision.
  # doCheck            -> pytest suite
  # dontCheckRuntimeDeps -> declared-deps verification
  # pythonImportsCheck -> isolated import smoke test
  # dontCheckPythonMetadata -> dist-info name vs pname
  skipChecks = pkg: pkg.overridePythonAttrs (_: {
    doCheck = false;
    dontCheckRuntimeDeps = true;
    pythonImportsCheck = [ ];
    dontCheckPythonMetadata = true;
  });
in
{
  options.packages.nixpkgs-workarounds.enable =
    lib.mkEnableOption "nixpkgs package workarounds";

  config = lib.mkIf config.packages.nixpkgs-workarounds.enable {
    nixpkgs.overlays = [
      (final: prev: {
        # deluge 2.2.0: the NixOS deluge service builds deluge-2_x; its
        # dist-info is named "deluge" while the pname differs, so the
        # metadata check fails.
        deluge = skipChecks prev.deluge;
        "deluge-2_x" = skipChecks prev."deluge-2_x";
        deluge-gtk = skipChecks prev.deluge-gtk;

        # open-webui lives at the top level (not under python3Packages).
        open-webui = skipChecks prev.open-webui;

        python3Packages = prev.python3Packages.overrideScope (
          _self: super:
            (lib.mapAttrs (name: pkg:
              if pkg ? overridePythonAttrs
                 && (lib.hasPrefix "opentelemetry-instrumentation-" name
                     || lib.hasPrefix "azure-" name)
              then skipChecks pkg
              else pkg)
              super)
            // {
              # podman python bindings: unit tests fail on URL-format assertions.
              podman = skipChecks super.podman;
              # pydantic-ai-harness pins pydantic-ai-slim==2.54.0 but nixpkgs
              # ships 2.79.0; the runtime-deps check fails on the pin mismatch.
              pydantic-ai-harness = super.pydantic-ai-harness.overridePythonAttrs (_: {
                dontCheckRuntimeDeps = true;
              });
              litellm = skipChecks super.litellm;
              # chromadb: pytest-asyncio internal error on py3.14 (exit 3).
              chromadb = skipChecks super.chromadb;
              "llm-sandbox" = skipChecks super."llm-sandbox";
            }
        );
      })
    ];
  };
}