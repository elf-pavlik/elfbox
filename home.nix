{
  pkgs,
  lib,
  inputs,
  ...
}:

let
  # Build the qutebrowser extension with Harper fetched as a pinned dependency
  # (instead of storing vendored Harper code and generated bundles in git).
  harperExt = import "${inputs.quitebrowser-ext}/harper/default.nix" { inherit pkgs; };
in

{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    inputs.rex.homeManagerModules.default
    # official Delta package (flake input) + keychain D-Bus shim
    ./delta.nix
    ./activitywatch.nix
  ];
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "elf-pavlik";
  home.homeDirectory = "/home/elf-pavlik";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "26.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
  fonts.fontconfig.enable = true;
  xdg.enable = true;

  home.packages = with pkgs; with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    pavucontrol
    yazi
    discord
    devbox
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
    keymapp
    transmission_4-gtk
    cameractrls-gtk4
    p7zip
    grim
    slurp
    wl-clipboard
    lima
    fastfetch
    amdgpu_top
    glances
    taskwarrior-tui
    libnotify
    neovim
    nodejs
    # Lean toolchain manager: proxies lean/lake/leanc into the profile and
    # fetches toolchains into ~/.elan, which the VS Code Lean 4 + Infoview
    # extension expects.
    elan
    # TUI alternative to the VS Code Infoview; lean-tui is the front-end and
    # `lean-prism serve` the language server that streams proof graphs to it.
    inputs.lean-tui.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.lean-prism.packages.${pkgs.stdenv.hostPlatform.system}.default
    python3
    clang-tools
    gcc
    gnumake
    tree-sitter
    unzip
    wget
    cargo
    libreoffice
    pinta
    bruno
    kdePackages.kdenlive
    unison-ucm
    jaq
    playwright
    playwright-driver
    nixd
    bun
    signal-desktop
    sysstat
    nogon
    openshift
    ragenix
    openshell
    # llm-agents
    but
    # Node build of pi (useBun = false): extensions that spawn a JS runtime,
    # e.g. openwiki's MCP bridge via process.execPath, require process.execPath
    # to be Node, which the Bun standalone binary is not.
    (pi.override { useBun = false; })
    mindwalk
    codegraph
    openspec
    opencode2
    # ACP adapter so editors (e.g. the VS Code ACP Client extension) can drive
    # pi via the Agent Client Protocol; wraps its own pinned pi on PATH.
    pi-acp
  ];

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "macchiato";
    hyprland.enable = false;
    kvantum = {
      enable = true;
      apply = true;
      flavor = "macchiato";
      accent = "blue";
    };
  };

  xdg.configFile."nvim".source = ./nvim;

  programs.vscode = {
    enable = true;
    profiles.default = {
      # Settings stay editable in the GUI; declared keys are merged in on
      # activation (declared wins) instead of linking a read-only file.
      mutableUserSettings = true;
      extensions = [ pkgs.vscode-extensions.vscodevim.vim ];
      userSettings = {
        "vim.useSystemClipboard" = true;
        "vim.leader" = "<space>";
      };
    };
  };

  programs.git = {
    enable = true;
    ignores = [
      "devbox.json"
      "devbox.lock"
    ];
    settings = {
      user.email = "elf-pavlik@hackers4peace.net";
      user.name = "elf Pavlik";
      alias = {
        fixup = "!git log -n 50 --pretty=format:'%h %s' --no-merges | fzf | cut -c -7 | xargs -o git commit --fixup";
        l = "log --graph --decorate --pretty=oneline --abbrev-commit";
        s = "show --ext-diff";
      };
      init = {
        defaultBranch = "main";
      };
      gpg.format = "ssh";
      "gpg \"ssh\"".defaultKey = "/home/elf-pavlik/.ssh/id_ed25519.pub";
      user.signingkey = "/home/elf-pavlik/.ssh/id_ed25519.pub";
      commit.gpgsign = true;
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        email = "elf-pavlik@hackers4peace.net";
        name = "elf Pavlik";
      };
      ui = {
        default-command = "log";
      };
    };
  };

  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      font-size = 15;
      font-family = "FiraCode Nerd Font";
      window-padding-x = 10;
      window-padding-y = 10;
      background-opacity = 0.8;
    };
  };

  programs.wezterm = {
    enable = true;
    enableZshIntegration = true;
    extraConfig = ''
-- Pull in the wezterm API
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices.

-- or, changing the font size and color scheme.
config.font_size = 15
config.color_scheme = 'Catppuccin Macchiato'
config.window_background_opacity = 0.8
config.font = wezterm.font 'FiraCode Nerd Font'
config.enable_tab_bar = false
config.window_padding = {
  left = 10,
  right = 10,
  top = 10,
  bottom = 10,
}
-- timeout_milliseconds defaults to 1000 and can be omitted
config.leader = { key = 'Space', mods = 'ALT', timeout_milliseconds = 1000 }
config.keys = {
  { key = ',', mods = 'LEADER', action = wezterm.action.ShowTabNavigator },
  { key = 'c', mods = 'LEADER', action = wezterm.action.SpawnTab("CurrentPaneDomain") },
  { key = 'n', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(1) },
  { key = 'p', mods = 'LEADER', action = wezterm.action.ActivateTabRelative(-1) },
  { key = '0', mods = 'LEADER', action = wezterm.action.ActivateTab(0) },
  { key = '1', mods = 'LEADER', action = wezterm.action.ActivateTab(1) },
  { key = '2', mods = 'LEADER', action = wezterm.action.ActivateTab(2) },
  { key = '3', mods = 'LEADER', action = wezterm.action.ActivateTab(3) },
  { key = '4', mods = 'LEADER', action = wezterm.action.ActivateTab(4) },
}
local workspace_picker = wezterm.plugin.require("https://github.com/isseii10/workspace-picker.wezterm")
workspace_picker.setup({
  zoxide_path = "${pkgs.zoxide}/bin/zoxide",
	labels = {
		workspace = "",
		zoxide = "",
		current = "",
	},
	colors = {
		workspace_prefix = "#cdd6f4",
		zoxide_prefix = "#cdd6f4",
		current_indicator = "#cdd6f4",
		text = "#cdd6f4",
		path = "#6c7086",
	},
})
workspace_picker.apply_to_config(config)

-- Finally, return the configuration to wezterm:
return config
    '';
  };

  programs.zed-editor = {
    enable = true;
    # Official stable release (FHS-wrapped) from the `nixpkgs-zed` input, which
    # tracks nixpkgs master for faster Zed bumps. Master is not Hydra-built, so
    # a bump is only cheap once the same derivation is already on
    # cache.nixos.org (i.e. after nixos-unstable picks up that version);
    # otherwise expect a local Rust build.
    package = inputs.nixpkgs-zed.legacyPackages.${pkgs.stdenv.hostPlatform.system}.zed-editor;
    extensions = [
      "catppuccin"
      "catppuccin-icons"
    ];
  };

  programs.television = {
    enable = true;
    enableZshIntegration = true;
  };

  # television creates a stock config.toml on first run; home-manager now
  # manages this file (catppuccin sets the theme), so allow the overwrite.
  xdg.configFile."television/config.toml".force = true;

  services.ssh-agent = {
    enable = true;
  };

  # ActivityWatch time tracker: aw-server plus a single Wayland watcher that
  # reports both focused window and AFK status (Hyprland supports the required
  # wlr-foreign-toplevel-management and ext-idle-notify-v1 protocols).
  services.activitywatch = {
    enable = true;
    watchers.aw-watcher-window-wayland = {
      package = pkgs.aw-watcher-window-wayland;
    };
  };

  # Rex: install the CLI (plus terminfo and ssh guard, programs.ssh is already on)
  # and keep a personal server running as this account.
  programs.rex.enable = true;
  services.rex.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*".addKeysToAgent = "yes";
  };

  #xdg.autostart.enable = true;

  programs.keepassxc = {
    enable = true;
    #autostart = true;
    settings = {
      FdoSecrets.Enabled = true;
      General.ConfigVersion = 2;
      Browser.Enabled = true;
      GUI = {
        ApplicationTheme = "dark";
      };
    };
  };

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };

  programs.gpg = {
    enable = true;
  };

  services.swayosd = {
    enable = true;
  };

  services.systembus-notify.enable = true;

  services.swaync = {
    enable = true;
  };

  # Nogon (formerly Hister) web history search server and the qutebrowser
  # companion that captures rendered pages via Qt WebEngine DevTools.
  systemd.user.services.nogon-server = {
    Unit = {
      Description = "Nogon web history server";
      After = [ "network.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.nogon} listen";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };

  systemd.user.services.nogon-companion-qutebrowser = {
    Unit = {
      Description = "Nogon qutebrowser companion";
      After = [ "nogon-server.service" ];
      Wants = [ "nogon-server.service" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.nogon} companion qutebrowser";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "default.target" ];
  };

  programs.mpvpaper.enable = true;
  programs.hyprshot.enable = true;
  programs.satty.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    settings = {
      # local mod = "SUPER" (was: $mod = SUPER)
      mod = {
        _var = "SUPER";
      };

      # hl.config({ ... }) — plain variable categories
      config = {
        decoration = {
          rounding = 20;
        };
        cursor = {
          inactive_timeout = 2;
          hide_on_key_press = true;
        };
        misc = {
          disable_splash_rendering = true;
          disable_hyprland_logo = true;
        };
      };

      # hl.on("hyprland.start", function() ... end) — was: exec-once
      on = {
        _args = [
          "hyprland.start"
          (lib.generators.mkLuaInline ''
            function()
              hl.exec_cmd("qutebrowser", { workspace = "1", no_initial_focus = true })
              hl.exec_cmd("ghostty", { workspace = "2", no_initial_focus = true })
              hl.exec_cmd("mpvpaper -o 'no-audio --loop-file=inf --panscan=1.0 --hwdec=auto' DP-1 ~/backgrounds/dragon.mp4")
            end
          '')
        ];
      };

      # hl.bind(key, dispatcher, opts?) — one entry per keybind
      bind = [
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + Q"'')
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("ghostty")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + R"'')
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("walker")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + S"'')
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("hyprshot -m region --raw | satty --filename -")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + X"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.close()'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + F"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + V"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.float({ action = "toggle" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + H"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "left" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + L"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "right" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + J"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ direction = "left" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + K"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ direction = "right" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + U"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "1" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + I"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "2" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + O"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "3" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + P"'')
            (lib.generators.mkLuaInline ''hl.dsp.focus({ workspace = "4" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + SHIFT + U"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ workspace = "1" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + SHIFT + I"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ workspace = "2" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + SHIFT + O"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ workspace = "3" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + SHIFT + P"'')
            (lib.generators.mkLuaInline ''hl.dsp.window.move({ workspace = "4" })'')
          ];
        }
        {
          _args = [
            "XF86AudioRaiseVolume"
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("swayosd-client --output-volume 10")'')
          ];
        }
        {
          _args = [
            "XF86AudioLowerVolume"
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("swayosd-client --output-volume -10")'')
          ];
        }
        {
          _args = [
            "XF86AudioMute"
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + XF86AudioRaiseVolume"'')
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("ddcutil -d 1 setvcp 10 + 10")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + XF86AudioLowerVolume"'')
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("ddcutil -d 1 setvcp 10 - 10")'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + F10"'')
            (lib.generators.mkLuaInline ''hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" })'')
          ];
        }
        {
          _args = [
            (lib.generators.mkLuaInline ''mod .. " + F11"'')
            (lib.generators.mkLuaInline ''hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" })'')
          ];
        }
      ];
    };
  };

  programs.ripgrep.enable = true;
  programs.bat.enable = true;
  programs.fd.enable = true;
  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    icons = "auto";
  };

  programs.tealdeer = {
    enable = true;
    settings = {
      display = {
        compact = true;
        use_pager = true;
      };
      updates = {
        auto_update = false;
      };
    };
  };

  programs.difftastic = {
    enable = true;
    git = {
      enable = true;
      mode = "difftool";
    };
    options = {
      color = "always";
      display = "side-by-side-show-both";
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;
    shellAliases = {
      ll = "ls -l";
      cat = "bat --paging=never --style=plain";
      jq = "jaq";
    };
    initContent = ''
      EDITOR=nvim
      source <(COMPLETE=zsh jj)

      if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
        dbus-run-session start-hyprland
      fi
    '';
  };

  programs.atuin = {
    enable = false;
    enableZshIntegration = true;
    settings = {
      keymap_mode = "vim-normal";
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    tmux = {
      enableShellIntegration = true;
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      command_timeout = 1300;
      scan_timeout = 50;
      format = "$all$nix_shell$nodejs$lua$golang$rust$php$git_branch$git_commit$git_state$git_status\n$username$hostname$directory";
      git_branch = {
        symbol = " ";
      };
      character = {
        success_symbol = "[](bold green) ";
        error_symbol = "[✗](bold red) ";
      };
    };
  };

  services.elephant = {
    enable = true;
    package = pkgs.elephant.override {
      enabledProviders = [ "desktopapplications" "runner" "files" ];
    };
    settings.providers.default = [ "desktopapplications" "runner" "files" ];
  };

  services.walker = {
    enable = true;
    systemd.enable = true;
  };

  programs.tmux = {
    enable = true;
    aggressiveResize = true;
    baseIndex = 1;
    newSession = true;
    # Stop tmux+escape craziness.
    escapeTime = 0;

    plugins = with pkgs.tmuxPlugins; [
      better-mouse-mode
      vim-tmux-navigator
    ];

    extraConfig = ''

      # Unbind default prefix and set Alt+Space
      unbind C-b
      set -g prefix M-Space

      # https://old.reddit.com/r/tmux/comments/mesrci/tmux_2_doesnt_seem_to_use_256_colors/
      set -g default-terminal "tmux-256color"
      set -ga terminal-overrides ",*256col*:Tc"
      set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[ q'
      set-environment -g COLORTERM "truecolor"
      set-option -g status-position top

      # Mouse works as expected
      set-option -g mouse on
      # easy-to-remember split pane commands
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Theme
      set -g @catppuccin_window_status_style 'rounded'
      set -g status-right-length 100
      set -g status-left-length 100
      set -g status-left ""
      set -g status-right "#{E:@catppuccin_status_application}"
      set -ag status-right "#{E:@catppuccin_status_session}"
      #set -ag status-right "#{E:@catppuccin_status_uptime}"
    '';
  };

  programs.sesh = {
    enable = true;
    enableTmuxIntegration = true;
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
    ];
  };

  programs.chromium = {
    enable = true;
    package = pkgs.chromium.override {
      enableWideVine = true;
    };
    commandLineArgs = [
      "--ozone-platform=wayland"
    ];
  };

  programs.qutebrowser = {
    enable = true;
    extraConfig = ''
      c.qt.environ = {
        "QTWEBENGINE_FORCE_USE_GBM": "0",
        # Loopback-only DevTools endpoint used by `nogon companion qutebrowser`.
        # Restart every qutebrowser process after changing this.
        "QTWEBENGINE_REMOTE_DEBUGGING": "127.0.0.1:9222",
      };
      config.source("${harperExt}/harper/register.py");
      config.source("${inputs.quitebrowser-ext}/activitywatch/register.py");
    '';
    settings = {
      tabs.show = "never";
      statusbar.show = "always";
      colors.webpage.preferred_color_scheme = "dark";
      editor.command = [
        "zeditor"
        "--wait"
        "{file}"
      ];
    };
    keyBindings = {
      normal = {
        "pw" = "spawn --userscript qute-keepassxc --key 379559042C492245";
      };
      insert = {
        "<Alt-Shift-u>" = "spawn --userscript qute-keepassxc --key 379559042C492245";
      };
    };
  };

  programs.mpv = {
    enable = true;

    config = {
      profile = "high-quality";
    };
  };

  programs.taskwarrior = {
    enable = true;
  };
  gtk = {
    enable = true;

    gtk3.theme = {
      package = pkgs.catppuccin-gtk.override {
        variant = "macchiato";
        accents = [ "blue" ];
        size = "standard";
      };
      name = "catppuccin-macchiato-blue-standard";
    };
    gtk4.theme = {
      package = pkgs.catppuccin-gtk.override {
        variant = "macchiato";
        accents = [ "blue" ];
        size = "standard";
      };
      name = "catppuccin-macchiato-blue-standard";
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "kvantum";
    style = {
      name = "kvantum";
    };
  };

  programs.trippy = {
    enable = true;
    settings = {
      bindings = {
        toggle-help = "h";
        toggle-help-alt = "?";
        toggle-settings = "s";
        toggle-settings-dns = "3";
        toggle-settings-geoip = "4";
        toggle-settings-trace = "2";
        toggle-settings-tui = "1";
      };
      theme-colors = {
        bg-color = "black";
        border-color = "gray";
        tab-text-color = "green";
        text-color = "gray";
      };
    };
  };
}
