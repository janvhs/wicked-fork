{
  pkgs ? import <nixpkgs> { },
  wicked ? import ./. { inherit pkgs; },
}:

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
}
