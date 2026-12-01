{
  description = "OpenSUSE's framework for network configuration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst";

    flake-compat.url = "https://git.lix.systems/lix-project/flake-compat/archive/main.tar.gz";
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      mkDevShell =
        pkgs: wicked:
        pkgs.mkShell {
          inputsFrom = [ wicked ];

          packages = builtins.filter (pkgs.lib.meta.availableOn pkgs.stdenv.hostPlatform) (
            with pkgs;
            [
              # Debugger
              gdb
              lldb
              rr

              # Misc
              bear
              clang-tools
              rpm
            ]
          );

          shellHook = ''
            # HACK: this is just for checking whether the RPM builds
            export CUSTOM_RPMBUILD_OPTS='--define "_topdir '"$PWD"'/.rpmbuild" --define "_tmppath /tmp" --define "_dbpath '"$PWD"'/.rpmbuild/rpmdb" --define "_unitdir /usr/lib/systemd/system" --nodeps'
            mkdir -p .rpmbuild/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
            printf '%s\n' '*' > .rpmbuild/.gitignore
          '';
        };
    in
    {
      packages = builtins.mapAttrs (system: pkgs: {
        wicked = pkgs.callPackage ./package.nix { };

        wicked-with-pandoc = self.packages.${system}.wicked.override { enablePandoc = true; };

        default = self.packages.${system}.wicked;
      }) nixpkgs.legacyPackages;

      devShells = builtins.mapAttrs (system: pkgs: {
        default = mkDevShell pkgs self.packages.${system}.default;

        with-pandoc = mkDevShell pkgs self.packages.${system}.wicked-with-pandoc;
      }) nixpkgs.legacyPackages;

      formatter = builtins.mapAttrs (system: pkgs: pkgs.nixfmt-tree) nixpkgs.legacyPackages;
    };
}
