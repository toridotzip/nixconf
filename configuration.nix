{ pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./modules/vscode.nix
      ./modules/games.nix
      ./modules/chervil.nix
      ./modules/syncthing.nix
      ./modules/services.nix
    ];

  boot = {
    # Bootloader.
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;

    # Use latest kernel.
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "r8152" "cdc_ncm" ];
    extraModprobeConfig = "install algif_aead /bin/false";
  };

  networking = {
    hostName = "chervil";

    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      wifi.powersave = true;
      dns = "systemd-resolved";
      unmanaged = [ "tun0" "interface-name:tun*" ];
    };

    interfaces = { 
      wlan0.useDHCP = true; 
      tailscale0.useDHCP = false;
    };

    wireless.iwd = { 
      enable = true;
      settings = {
        General = {
          #  AddressRandomization = "network";
          EnableNetworkConfiguration = false;
        };
        Network = {
          EnableIPv6 = true;
        };
        Settings = {
          AutoConnect = true;
        };
      };
    };

    nameservers = [
      "9.9.9.9"
      "194.112.112.112"
      "2620:fe::fe"
      "2620:fe::9"
    ];

    firewall = {
      enable = true;
      allowedTCPPortRanges = [
        { from = 10100; to = 10110; }
      ];
      allowedUDPPorts = [ 5353 ];
      checkReversePath = "loose";
      trustedInterfaces = [ "tun0" ];
    };
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "allow-downgrade";
      DNSOverTLS = "opportunistic";
      FallbackDNS = [
        "9.9.9.9"
        "149.112.112.112"
        "2620:fe::fe"
        "2620:fe::9"
      ];
    };
  };

  security.pki.caCertificateBlacklist = [
    # CVE-2026-111943
    "Comodo AAA Services root"
    # https://hg-edge.mozilla.org/projects/nss/rev/26d38a0c3fb81e7fb2acedbaf4c42dd21dce0517
    "emSign ECC Root CA - G3"
    # https://hg-edge.mozilla.org/projects/nss/rev/8159223c48ceeb1273a1915bca95a517294ab0e0
    "emSign Root CA - C1"
    "emSign ECC Root CA - C3"
  ];
 
  programs.captive-browser = {
    enable = true;
    interface = "wlan0";
  };

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
    config = {
      common.default = [ "wlr" "gtk" ];   
      sway = {
        default = [ "wlr" "gtk" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      };
    };
  };

  programs.xwayland.enable = true;

  # Configure keymap in X11
  #services.xserver.xkb = {
  #  layout = "us";
  #  variant = "";
  #};

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.etcvi = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "video" "disk" "wireshark" "audio" ];
    packages = (with pkgs; [ 
      obsidian
      rawtherapee
      signal-desktop
      zotero
      poppler-utils
      steghide
      vlc
      imagemagick
      ffmpeg
      zathura
      rns
      sunsetr
      appimage-run
      calibre
      nix-output-monitor
      android-tools
      bitwarden-desktop
      (pkgs.texlive.combine {
        inherit (pkgs.texlive) 
          scheme-small titlesec; 
      })
    ]);
  };

  age = {
    identityPaths = [ "/home/etcvi/.ssh/etcvi" ];
  };

  # --- Packages ---

  # Allow unfree packages
  nixpkgs.config =  {
    allowUnfree = true;
 };

  environment.sessionVariables = { 
    XDG_CURRENT_DESKTOP = "sway";
    XDG_SESSION_TYPE = "wayland";
    GDK_BACKEND = "wayland";
    NIXOS_OZONE_WL = "1";
    NIXOS_XDG_OPEN_USE_PORTAL = "1";
    LIBVA_DRIVER_NAME = "iHD"; 
    LD_LIBRARY_PATH = [ "${pkgs.libsecret}/lib" ];
    MOZ_ENABLE_WAYLAND = "1";
    _JAVA_AWT_WM_NONREPARENTING = "1";
    _JAVA_OPTIONS = "-Dawt.useSystemAAFontSettings=on";
    # PATH = [ ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    nano
    wget
    curl
    tmux
    fzf
    ripgrep
    gnome-keyring
    tailscale
    libsecret
    usbutils
    lshw
    xdg-utils
    p7zip
    ungoogled-chromium
    wl-clipboard
    nodejs
    nix-search-cli
    sshfs
    pandoc
    polkit_gnome
    bat
  ];

  programs.ssh.startAgent = true;

  programs.firefox = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisablePocket = true;
      PasswordManagerEnabled = false;
    };
    languagePacks = [ "en-US" "de" ];
  };

  programs.zsh.enable = true;

  security.polkit.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk11;
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  programs.nh = {
    enable = true;
    flake = "/home/etcvi/nixconf";
  };

  # --- Services ---

  services.getty = {
    autologinUser = "etcvi";
    autologinOnce = true;
  };
  environment.loginShellInit = ''
    [[ "$(tty)" == /dev/tty1 ]] && sway
  '';

  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  services.dbus.packages = with pkgs; [ gnome-keyring ];

  services.xserver.videoDrivers = [ "modesetting" ];

  services.pulseaudio.enable = false;
  
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  security.rtkit.enable = true;

  services.openssh.enable = true;

  services.mullvad-vpn = {
    enable = true;
    package = pkgs.mullvad-vpn;
  };

  services.tailscale.enable = true;
  
  security.pam = {
    services = { 
      hyprlock = {};
      sway.enableGnomeKeyring = true;
    };
    loginLimits = [
      { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
      { domain = "@audio"; item = "rtprio"; type = "-"; value = "95"; }
      { domain = "@audio"; item = "nice"; type = "-"; value = "-19"; }
    ];
  };

  services.udisks2.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [ "nix-command" "flakes" ];
  };

  boot.tmp.cleanOnBoot = true;

  nix.optimise.automatic = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # --- Fonts ---

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      dm-mono
      ibm-plex
      dina-font
      nerd-fonts.noto
      noto-fonts-color-emoji
      fira-code-symbols
      dejavu_fonts
      liberation_ttf
      unscii
    ];
    fontconfig = {
      enable = true;
      subpixel.rgba = "rgb";
      cache32Bit = true;
      defaultFonts = {
        monospace = [ "DM Mono" ];
        serif = ["DejaVu Serif"];
        sansSerif = ["DejaVu Sans"];
        emoji = ["Noto Color Emoji"];
      };
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
