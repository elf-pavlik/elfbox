# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  lib,
  pkgs,
  hyprland,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # OpenShell from a newer upstream tag than the nixpkgs pin.
    ./openshell.nix
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "delta"
      "discord"
      "discord-unwrapped"
      "keymapp"
      "chromium"
      "chromium-unwrapped"
      "widevine-cdm"
      "singal-desktop"
      # Microsoft-branded VS Code build (unfree, MS marketplace)
      "vscode"
    ];

  # Catppuccin is themed per-user in home.nix; keep the system module
  # explicitly off to silence the autoEnable deprecation warning.
  catppuccin = {
    autoEnable = false;
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelModules = [ "iptable_nat" ];
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 443;

  # Enable the Flakes feature and the accompanying new nix command-line tool
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # wvhulle's cache: prebuilt lean-tui, lean-prism and the Lean toolchains
    # they depend on (see flake.nix). Signing key pins the origin; these are
    # appended to the defaults (cache.nixos.org).
    substituters = [ "https://wvhulle.cachix.org" ];
    trusted-public-keys = [ "wvhulle.cachix.org-1:heXx8DZMiRsKUx6l1TxNoF+Nmtmz66QEdsonQzc1ir0=" ];
  };
  hardware.keyboard.zsa.enable = true;

  # networking.hostName = "nixos"; # Define your hostname.

  networking.resolvconf.enable = false;

  environment.etc."resolv.conf".text = ''
    nameserver 127.0.0.1
    nameserver 1.1.1.1
    nameserver 8.8.8.8
    nameserver 8.8.4.4
  '';

  networking = {
    useDHCP = false;
    enableIPv6 = false;
    interfaces.wlp6s0.useDHCP = false;
    interfaces.enp7s0 = {
      ipv4.addresses = [
        {
          address = "10.0.106.1";
          prefixLength = 16;
        }
      ];
    };
    defaultGateway = {
      address = "10.0.0.1";
      interface = "enp7s0";
    };
    hosts = {
      "127.0.0.1" = [ "server" "auth" "app.auth" "registry" "data" "id" "alice.id" "bob.id" ];
    };
  };

  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  # networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  # Set your time zone.
  time.timeZone = "America/Mexico_City";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # hardware.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings = {
    data-root = "/home/docker";
  };

  programs.nix-ld.enable = true;

  services.udisks2.enable = true;

  services.sysstat = {
    enable = true;
    # run every minute, 59 samples at 1s spacing per run: ~59s of
    # continuous 1s sampling per minute (59 < 60 leaves no overlap)
    collect-frequency = "*:*";
    collect-args = "1 59";
  };

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.elf-pavlik = {
    isNormalUser = true;
    createHome = true;
    extraGroups = [
      "wheel"
      "docker"
    ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  programs.hyprland = {
    enable = true;
    # set the flake package
    package = hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    # make sure to also set the portal package, so that they are in sync
    portalPackage = hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
  };

  services.getty.autologinUser = "elf-pavlik";

  programs.appimage.enable = true;

  # programs.firefox.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    ddcutil
  ];

  hardware.i2c.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  security.pki.certificateFiles = [
    ./mkcert/rootCA.pem
  ];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.11"; # Did you read the comment?

}
