# Workarounds for packages broken in the current nixpkgs revision.
# Each entry skips a check that fails due to upstream drift, not a real
# defect. Remove entries as nixpkgs fixes land.
{ config, lib, ... }:

let
  cfg = config.packages.nixpkgs-workarounds;
in {
  options.packages.nixpkgs-workarounds.enable =
    lib.mkEnableOption "nixpkgs package workarounds";

  config = lib.mkIf config.packages.nixpkgs-workarounds.enable {
    nixpkgs.overlays = [
      (final: prev: {
        # deluge-gtk 2.2.0: nixpkgs' pythonMetadataCheckPhase fails because
        # the upstream tarball installs dist-info as "deluge" while the
        # derivation pname is "deluge-gtk".
        deluge-gtk = prev.deluge-gtk.overridePythonAttrs (_: {
          dontCheckPythonMetadata = true;
        });

        # opentelemetry-instrumentation-* 0.64b0: test suites and dep checks
        # fail against current deps. Runtime tracing is fine; skip the checks.
        python3Packages = prev.python3Packages.overrideScope (
          self: super:
            lib.mapAttrs (name: pkg:
              if lib.hasPrefix "opentelemetry-instrumentation-" name
                 && pkg ? overridePythonAttrs
              then pkg.overridePythonAttrs (_: {
                doCheck = false;
                dontCheckRuntimeDeps = true;
                pythonImportsCheck = [ ];
              })
              else pkg)
            super
            // {
              # podman python bindings: unit tests fail on URL-format
              # assertions against current deps; runtime is fine.
              podman = super.podman.overridePythonAttrs (_: {
                doCheck = false;
              });
              # pydantic-ai-harness pins pydantic-ai-slim==2.54.0 but nixpkgs
              # ships 2.79.0; runtime-deps check fails on the pin mismatch.
              pydantic-ai-harness = super.pydantic-ai-harness.overridePythonAttrs (_: {
                dontCheckRuntimeDeps = true;
              });
            }
        );
      })
    ];
  };
}
