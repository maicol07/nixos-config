{
  username,
  hostname,
  pkgs,
  lib,
  self,
  ...
}: {
  imports = [ ./modules/wsl-windows-hello.nix ./modules/wsl-windows-dotfiles.nix ];

  # docker/kubectl CLIs of our own: Docker Desktop injects them only while it runs,
  # and Kiri's WSL integration provides just the socket and the `kiri` context.
  environment.systemPackages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.sys pkgs.docker-client pkgs.kubectl ];

  wsl = {
    enable = true;
    windowsHello = {
      enable = true;
      publicKey = let
        path = ./keys + "/${hostname}-wsl-hello.pem";
      in if builtins.pathExists path then path else null;
    };
    defaultUser = username;
    startMenuLaunchers = true;
    usbip.enable = true;
    wslConf.interop.appendWindowsPath = false;

    # Enable integration with Docker Desktop (needs to be installed)
    docker-desktop.enable = true;
    useWindowsDriver = true;
    wslConf.automount.ldconfig = true;
    extraBin = [
      { src = "${pkgs.coreutils}/bin/test"; }
    ];
  };
  
  hardware = lib.mkMerge [
    (lib.mkIf (hostname == "maicol07-pc") {
      nvidia.open = true;
      nvidia-container-toolkit = {
        enable = true;
        mount-nvidia-executables = false;
      };
    })
    (lib.mkIf (hostname == "maicol07-galaxy") {
      graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-compute-runtime
          vpl-gpu-rt
        ];
      };
    })
  ];
  services.xserver.videoDrivers = lib.mkMerge [
    (lib.mkIf (hostname == "maicol07-pc") [ "nvidia" ])
    (lib.mkIf (hostname == "maicol07-galaxy") [ "intel" ])
  ];
  
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = [ pkgs.icu ];
  environment.variables = {
    NIX_LD_LIBRARY_PATH = lib.mkForce "/run/current-system/sw/share/nix-ld/lib:/usr/lib/wsl/lib";
    # Needed by external prebuilt binaries (e.g. JetBrains ACP's agy_acp_server.par) whose
    # bundled OpenSSL looks for a hardcoded cert path absent on NixOS.
    SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
  };

  # Raise inotify limits for large trees (e.g. Syncthing on ~/Projects).
  boot.kernel.sysctl = {
    "fs.inotify.max_user_watches" = 1048576;
    "fs.inotify.max_user_instances" = 8192;
    "fs.inotify.max_queued_events" = 32768;
  };
}
