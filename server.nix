{ hostname, lib, ... }: {
  imports =
    (if builtins.pathExists ./hardware/${hostname}/hardware-configuration.nix then
      [ ./hardware/${hostname}/hardware-configuration.nix ]
     else
      []
    )
    ++ [
      ./server/boot.nix
      ./server/networking.nix
      ./server/hardware.nix
      ./server/desktop.nix
      ./server/docker.nix
      ./server/cockpit.nix
      ./server/auto-upgrade.nix
    ];

  # Override the passwordless default in nixos.nix.
  security.sudo.wheelNeedsPassword = lib.mkForce true;

  systemd.tmpfiles.settings."10-srv"."/srv".d = {
    user = "root";
    group = "wheel";
    mode = "0775";
  };
}
