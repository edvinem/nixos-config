{ inputs, ... }:
{
  perSystem = { pkgs, ... }: {
    formatter = pkgs.alejandra;
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [ nh alejandra treefmt ];
    };
  };
}
