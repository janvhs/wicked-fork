{
  description = "OpenSUSE's framework for network configuration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }@inputs:
    {
      packages = builtins.mapAttrs (system: pkgs: {
        wicked = pkgs.callPackage ./package.nix { };

        wicked-with-pandoc = self.packages.${system}.wicked.override { enablePandoc = true; };

        default = self.packages.${system}.wicked;
      }) nixpkgs.legacyPackages;

      devShells = builtins.mapAttrs (system: pkgs: {
        default = import ./shell.nix {
          inherit pkgs;
          wicked = self.packages.${system}.default;
        };

        with-pandoc = import ./shell.nix {
          inherit pkgs;
          wicked = self.packages.${system}.wicked-with-pandoc;
        };
      }) nixpkgs.legacyPackages;

      formatter = builtins.mapAttrs (system: pkgs: pkgs.nixfmt-tree) nixpkgs.legacyPackages;
    };
}
