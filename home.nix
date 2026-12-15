# Home manager
{ pkgs, ... }:

{
  imports = [ 
    ./modules/home/secrets.nix
    ./modules/home/shell.nix
    ./modules/home/sway.nix 
    ./modules/home/waybar.nix
    ./modules/home/hyprlock.nix
    ./modules/home/rofi/rofi.nix
    ./modules/home/nvim.nix
    ./modules/home/librewolf.nix
    # ./modules/home/neomutt.nix
    ./modules/home/waypaper.nix
    ./modules/home/yazi.nix
    ./modules/home/zathura.nix
    ./modules/home/claude.nix
    ./modules/home/xdg-settings.nix
  ];

  home.username = "etcvi";
  home.homeDirectory = "/home/etcvi";

  home.packages = with pkgs; [
    grim
    slurp
    sway-contrib.grimshot
    git-credential-manager
    libnotify
    trash-cli
    playerctl
    wiremix
  ];

  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  home.sessionPath = [
    "$HOME/.npm-global/node_modules/.bin"
  ];

  home.sessionVariables = {
    XDG_CONFIG_HOME = "$HOME/.config";
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  programs.git = {
    enable = true;
    settings.init = {
        defaultBranch = "main";
    };
    settings.user = {
        name = "Viktoria K.";
        email = "122076719+toridotzip@users.noreply.github.com";
    };
  };

  programs.alacritty = {
    enable = true;
    settings = {
      general.import = [ ./modules/home/flexoki-dark.toml ];
      terminal = {
        shell = { program = "${pkgs.zsh}/bin/zsh"; };
      };
      window = {
        padding = { x = 10; y = 10; };
        dynamic_padding = false;
        decorations_theme_variant = "Dark";
      };
      cursor = {
        style = { shape = "Beam"; blinking = "On"; };
      };
      font = {
        normal = { family = "DM Mono"; style = "Regular"; };
        size = 11;
      };
    };
  };

  programs.chromium = {
    enable = true;
    commandLineArgs = [
      "--ozone-platform=wayland"
      "--enable-features=WebRTCPipeWireCapturer"
    ];
  };
  
  programs.vesktop = {
    enable = true;
    settings = {
      hardwareAcceleration = true;
    };
    vencord = {
      settings = {
        autoUpdate = true;
        autoUpdateNotification = true;
        notifyAboutUpdates = true;
        plugins = {
#          AlwaysTrust.enabled = true;
#          ClearURLs.enabled = true;
#          FixYoutubeEmbeds.enabled = true;
#          IrcColors.enabled = true;
#          LoadingQuotes.enabled = true;
#          NoTrack.enabled = true;
#          OnePingPerDM.enabled = true;
#          QuickReply.enabled = true;
#          ShowMeYourName.enabled = true;
#          TypingTweaks.enabled = true;
        };
      };
    };
  };

  programs.swayimg = {
    enable = true;
    initLua = ''
      -- General
      swayimg.fullscreen = true

      -- Viewer
      swayimg.viewer.set_window_background(0x00000099)
      swayimg.viewer.default_scale = "fit";
      swayimg.antialiasing = true
      swayimg.antialiasing_filter = "box"

      -- Gallery
      swayimg.gallery.selected_scale = 1.2

      -- Keybinds
      swayimg.viewer.on_key("Delete", function()
        local img = swayimg.viewer.get_image()
        if img then
          os.execute("trash-put \"" .. img.path .. "\"")
          swayimg.imagelist.remove(img.path)
          swayimg.viewer.open("next")
        end
      end)
    '';
  };

  services.gnome-keyring = {
    enable = true;
    components = [ "secrets" ];
  };

  services.swayosd = {
    enable = true;
    stylePath = toString ./resources/swayosd/style.css;
  };

  services.mako = {
    enable = true;
    settings = {
      font = "monospace 10";
      background-color = "#080f0d";
      border-size = 0;
      margin = 10;
      padding = 8;
      width = 250;
      height = 100;
      progress-color = "source #ffffff";
      default-timeout = 5000;
    };
  };

  systemd.user.services.screenbreak-reminder = {
    Unit = {
      Description = "Screenbreak reminder notification";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.libnotify}/bin/notify-send -u normal 'Screen Break' 'Time to take a 20-second break! Look away from your screen.' -t 10000";
    };
  };

  systemd.user.timers.screenbreak-reminder = {
    Unit = {
      Description = "Timer for screenbreak reminders";
    };
    Timer = {
      OnBootSec = "20min";
      OnUnitActiveSec = "20min";
    };
    Install = {
      WantedBy = [ "timers.target" ];
    };
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        type = "small";
      	source = "nixos";
      };
      display = {
        separator = ": ";
      };
      modules = [
        "title"
        "chassis"
        {
            type = "os";
            format = "{pretty-name} {version-id} {arch}";
        }
	      "uptime"
        {
            type = "cpu";
            showPeCoreCount = true;
            temp = true;
        }
        {
            type = "disk";
            key = "Disk";
            folders = "/";
        }
        {
            type = "localip";
            key = "LAN IP";
            showIpv6 = true;
            showPrefixLen = false;
        }
        {
            type = "publicip";
            key = "WAN IP";
            timeout = 1000;
        }	
      ];
    };
  };

  fonts = {
    fontconfig.enable = true;
    fontconfig.defaultFonts.monospace = [ "DM Mono" ];
    fontconfig.defaultFonts.emoji = [ "Noto Color Emoji" ];
  };
}
