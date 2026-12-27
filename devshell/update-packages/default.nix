{ pkgs }:

pkgs.writeShellApplication {
  name = "update-nix-packages";
  runtimeInputs = with pkgs; [
    coreutils
    git
    gnugrep
    gnused
    jq
    nix
    nix-update
    nixfmt
  ];
  text = ''
    exec ${./update-packages} "$@"
  '';
}
