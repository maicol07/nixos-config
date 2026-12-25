{ pkgs, lib, isWsl ? false, ... }: let
  opScript = pkgs.writeShellScriptBin "op" (builtins.readFile ./op.sh);
in {
  home.packages = lib.optionals isWsl [ opScript ];
}
