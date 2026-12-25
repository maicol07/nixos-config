_: {
  system.autoUpgrade = {
    enable = true;
    flake = "github:maicol07/nixos-config";
    allowReboot = false;
    dates = "daily";
  };

  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "1G";
  };

  services.logrotate.enable = true;

  nix.settings = {
    min-free = 5 * 1024 * 1024 * 1024; # 5 GiB
    max-free = 20 * 1024 * 1024 * 1024; # 20 GiB
  };
}
