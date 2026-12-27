{ pkgs }:

pkgs.writeShellApplication {
  name = "check-watchlist";
  runtimeInputs = with pkgs; [
    bash
    coreutils
    gawk
    gnugrep
    jq
    nix
  ];
  text = ''
    exec ${./check-watchlist} "$@"
  '';
}
