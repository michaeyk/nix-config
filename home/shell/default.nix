{
  pkgs,
  lib,
  config,
  ...
}: let
  ezaParams = "--git --icons --classify --group-directories-first --time-style=long-iso --group --color-scale=all";
  cargoAliases = {
    cb = "cargo build";
    cbr = "cargo build --release";
    cr = "cargo run";
    crr = "cargo run --release";
    ct = "cargo test";
    cch = "cargo check";
    ccl = "cargo clippy";
    cf = "cargo fmt";
    cu = "cargo update";
    ca = "cargo add";
    cn = "cargo new";
    cdoc = "cargo doc --open";
    cclean = "cargo clean";
  };
in {
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    enableCompletion = true;
    syntaxHighlighting.enable = true;
    autocd = true;
    history = {
      ignoreAllDups = true;
      extended = true;
      expireDuplicatesFirst = true;
      size = 10000;
    };
    shellAliases = cargoAliases // {
      #some aliases here
      zj = "zellij";
      cat = "bat";
      rm = ''f() { args=(); for a in "$@"; do case "$a" in (-r|-R|-f|-rf|-Rf|-fr|-fR) ;; (*) args+=("$a") ;; esac; done; trash-put "''${args[@]}"; }; f'';
      sxiv = "nsxiv";
      lg = "lazygit";
      gcob = "git branch | fzf | xargs git checkout";
      ssh = "TERM=tmux ssh";

      # AI agent protection aliases
      claude = "_ai_protected claude";
      codex = "_ai_protected codex";
      aider = "_ai_protected aider";
      cursor = "_ai_protected cursor";
      copilot = "_ai_protected copilot";

      # Add eza aliases
      ls = "eza ${ezaParams}";
      l = "eza --git-ignore ${ezaParams}";
      ll = "eza --all --header --long ${ezaParams}";
      llm = "eza --all --header --long --sort=modified ${ezaParams}";
      la = "eza -lbhHigUmuSa";
      lx = "eza -lbhHigUmuSa@";
      lt = "eza --tree ${ezaParams}";
      tree = "eza --tree ${ezaParams}";

      # docker alias
      dp = "docker ps";
      dl = "docker logs --tail 10 --follow";
      dc = "docker-compose up -d";
      ds = "docker stop";
    };

    initContent = ''
      # AI agent protection function
      function _ai_protected() {
        local current_dir=$(pwd)
        local no_ai_dir="$HOME/no-ai"

        # Check if current directory is within ~/no-ai
        if [[ "$current_dir" == "$no_ai_dir"* ]]; then
          echo "Error: AI coding agents are not allowed in the ~/no-ai directory tree"
          echo "Current directory: $current_dir"
          return 1
        fi

        # Run the actual command if not in restricted area
        command "$@"
      }

      # Keep `pass -c` secrets out of clipboard history. pass copies via wl-copy,
      # which doesn't tag the clipboard sensitive, so the cliphist watcher can't
      # filter it — scrub the entry from history right after it lands instead
      # (delete-query matches by content). Retries a few times because the
      # watcher records the copy asynchronously.
      function pass() {
        command pass "$@"
        local rc=$?
        if [ $rc -eq 0 ]; then
          case " $* " in
            *" -c"*|*" --clip"*)
              ( for _ in 1 2 3; do
                  sleep 0.3
                  q=$(wl-paste -n 2>/dev/null)
                  [ -n "$q" ] && cliphist delete-query "$q"
                done ) >/dev/null 2>&1 &!
              ;;
          esac
        fi
        return $rc
      }

      # Add nix-profile bin to PATH
      export PATH="$HOME/.nix-profile/bin:$PATH"

      # Add npm global packages to PATH
      export PATH="$HOME/.npm-global/bin:$PATH"

      # Source home-manager session variables
      if [ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      elif [ -f "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh"
      elif [ -f "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh" ]; then
        . "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh"
      fi

      # Source fzf key bindings
      if [ -f "$HOME/.nix-profile/share/fzf/key-bindings.zsh" ]; then
        source "$HOME/.nix-profile/share/fzf/key-bindings.zsh"
      fi
      if [ -f "$HOME/.nix-profile/share/fzf/completion.zsh" ]; then
        source "$HOME/.nix-profile/share/fzf/completion.zsh"
      fi

      export HISTFILE="$HOME/.zsh_history"
      export COPILOT_API_KEY=$(cat /run/secrets/COPILOT_API_KEY)
      export ANTHROPIC_API_KEY=$(cat /run/secrets/ANTHROPIC_API_KEY)
      export BRAVE_API_KEY=$(cat /run/secrets/BRAVE_API_KEY)
      export LESS="-XR"
      export UV_PYTHON_DOWNLOADS=never
    '';
  };

  programs.bash = {
    enable = true;
    shellAliases = cargoAliases // {
      # AI agent protection aliases
      claude = "_ai_protected claude";
      codex = "_ai_protected codex";
      aider = "_ai_protected aider";
      cursor = "_ai_protected cursor";
      copilot = "_ai_protected copilot";
    };
    initExtra = ''
      # AI agent protection function
      function _ai_protected() {
        local current_dir=$(pwd)
        local no_ai_dir="$HOME/no-ai"

        # Check if current directory is within ~/no-ai
        if [[ "$current_dir" == "$no_ai_dir"* ]]; then
          echo "Error: AI coding agents are not allowed in the ~/no-ai directory tree"
          echo "Current directory: $current_dir"
          return 1
        fi

        # Run the actual command if not in restricted area
        command "$@"
      }

      # Add nix-profile bin to PATH
      export PATH="$HOME/.nix-profile/bin:$PATH"

      # Add npm global packages to PATH
      export PATH="$HOME/.npm-global/bin:$PATH"

      # Source home-manager session variables
      if [ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      elif [ -f "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh" ]; then
        . "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh"
      elif [ -f "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh" ]; then
        . "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh"
      fi

      # Source fzf key bindings for bash
      if [ -f "$HOME/.nix-profile/share/fzf/key-bindings.bash" ]; then
        source "$HOME/.nix-profile/share/fzf/key-bindings.bash"
      fi
      if [ -f "$HOME/.nix-profile/share/fzf/completion.bash" ]; then
        source "$HOME/.nix-profile/share/fzf/completion.bash"
      fi
    '';
  };

  programs = {
    nushell = {
      enable = true;
      # Pin pre-26.11 behavior explicitly rather than relying on stateVersion
      # to pick it implicitly (which now emits a warning).
      loadSessionVariables = false;
      # The config.nu can be anywhere you want if you like to edit your Nushell with Nu
      # configFile.source = ./.../config.nu;
      # for editing directly to config.nu
      extraConfig = ''
        let carapace_completer = {|spans|
        carapace $spans.0 nushell ...$spans | from json
        }
        $env.config = {
         show_banner: false,
         completions: {
         case_sensitive: false # case-sensitive completions
         quick: true    # set to false to prevent auto-selecting completions
         partial: true    # set to false to prevent partial filling of the prompt
         algorithm: "fuzzy"    # prefix or fuzzy
         external: {
         # set to false to prevent nushell looking into $env.PATH to find more suggestions
             enable: true
         # set to lower can improve completion performance at the cost of omitting some options
             max_results: 100
             completer: $carapace_completer # check 'carapace_completer'
           }
         }
        }
        $env.PATH = ($env.PATH |
        split row (char esep) |
        prepend /home/myuser/.apps |
        append /usr/bin/env
        )
      '';
      shellAliases = {
        # vi = "hx";
        # vim = "hx";
        # nano = "hx";
      };
    };
    carapace.enable = true;
    carapace.enableNushellIntegration = true;

    starship = {
      enable = true;
      settings = {
        add_newline = true;
        character = {
          success_symbol = "[➜](bold green)";
          error_symbol = "[➜](bold red)";
        };
      };
    };
  };

  home.sessionPath = ["$HOME/bin"];

  programs.fzf.enableZshIntegration = true;

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    keyMode = "vi";
    extraConfig = ''
      # vim-like pane navigation: prefix + h/j/k/l
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # vim-like pane resizing: prefix + H/J/K/L (repeatable)
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      # mnemonic splits, opened in the current pane's directory
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind '"' split-window -v -c "#{pane_current_path}"
    '';
  };

  programs.gpg = {
    enable = true;
    scdaemonSettings = {
      disable-ccid = true;
    };
  };
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-gnome3;
    enableSshSupport = true;
    enableScDaemon = true;
    sshKeys = [
      "4B8632E0A2698E0CCB84DA4B1C7F0D56870ECCA9"
    ];
    defaultCacheTtl = 1800;
    # Default "grab" makes pinentry-gnome3 seize the keyboard/mouse via an
    # XWayland grab, which Hyprland doesn't always honor reliably -- when it
    # silently fails, gpg-agent gets no pinentry response and gpg reports
    # "decryption failed: End of file". That broke background secret-service
    # decrypts for Gajim (pass-secret-service), making it re-prompt for a
    # password every launch even though the secret was stored correctly.
    grabKeyboardAndMouse = false;
  };


  # Refresh GPG YubiKey connection at login
  systemd.user.services.gpg-yubikey-login = {
    Unit = {
      Description = "Refresh GPG YubiKey connection at login";
      After = [ "gpg-agent.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.writeShellScript "gpg-yubikey-login" ''
        # Wait for YubiKey USB device (vendor 1050 = Yubico) to appear
        for i in $(${pkgs.coreutils}/bin/seq 1 30); do
          if ${pkgs.coreutils}/bin/ls /sys/bus/usb/devices/*/idVendor 2>/dev/null | \
             ${pkgs.findutils}/bin/xargs -I{} ${pkgs.coreutils}/bin/cat {} 2>/dev/null | \
             ${pkgs.gnugrep}/bin/grep -q "1050"; then
            break
          fi
          ${pkgs.coreutils}/bin/sleep 0.5
        done

        # Kill scdaemon to clear any stale state
        ${pkgs.gnupg}/bin/gpgconf --kill scdaemon

        # Give pcscd time to detect the reader
        ${pkgs.coreutils}/bin/sleep 1

        # Wait for card to be accessible (up to 10 seconds).
        # gpg --card-status primes scdaemon with the OpenPGP applet, but this
        # unattended login service must never open pinentry during rebuilds.
        for i in $(${pkgs.coreutils}/bin/seq 1 20); do
          if ${pkgs.gnupg}/bin/gpg --batch --no-tty --pinentry-mode error --card-status > /dev/null 2>&1; then
            exit 0
          fi
          ${pkgs.coreutils}/bin/sleep 0.5
        done
      ''}";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };


  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.kitty = {
    enable = true;
    font = {
      name = lib.mkDefault "Jetbrains Mono";
      package = lib.mkDefault pkgs.jetbrains-mono;
      size = lib.mkDefault 10;
    };
    settings = {
      window_border_width = "2pt";
      # kitty 0.49 also persists the maximize state under this option: close
      # one kitty while it's Mod+F-maximized and every new kitty opens
      # maximized. Hyprland handles sizing, so remembering buys nothing.
      remember_window_size = false;
      enable_audio_bell = false;
      detect_urls = true;
      enabled_layouts = "splits,stack";
      scrollback_lines = 10000;
      copy_on_select = "clipboard";
      strip_trailing_spaces = "smart";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
      allow_remote_control = "socket-only";
      listen_on = "unix:/tmp/kitty-{kitty_pid}";
    };
    keybindings = {
      # Splits
      "alt+enter" = "launch --location=vsplit";
      "alt+v" = "launch --location=vsplit";
      "alt+s" = "launch --location=hsplit";
      "alt+w" = "close_window";

      # Split navigation
      "alt+h" = "neighboring_window left";
      "alt+j" = "neighboring_window bottom";
      "alt+k" = "neighboring_window top";
      "alt+l" = "neighboring_window right";

      # Split resizing
      "alt+shift+h" = "resize_window narrower";
      "alt+shift+j" = "resize_window shorter";
      "alt+shift+k" = "resize_window taller";
      "alt+shift+l" = "resize_window wider";

      # Move/swap panes
      "alt+ctrl+h" = "move_window left";
      "alt+ctrl+j" = "move_window down";
      "alt+ctrl+k" = "move_window up";
      "alt+ctrl+l" = "move_window right";

      # Tabs
      "alt+t" = "new_tab";
      "alt+q" = "close_tab";
      "alt+[" = "previous_tab";
      "alt+]" = "next_tab";
      "alt+1" = "goto_tab 1";
      "alt+2" = "goto_tab 2";
      "alt+3" = "goto_tab 3";
      "alt+4" = "goto_tab 4";
      "alt+5" = "goto_tab 5";
      "alt+6" = "goto_tab 6";
      "alt+7" = "goto_tab 7";
      "alt+8" = "goto_tab 8";
      "alt+9" = "goto_tab 9";

      # Hints
      "alt+e" = "kitten hints";
      "alt+u" = "kitten hints --type url";
      "alt+p" = "kitten hints --type path";
      "alt+g" = "kitten hints --type hash";
      "alt+i" = "kitten hints --type ip";
      "alt+o" = "kitten hints --type word --program @";
      "alt+shift+o" = "kitten hints --type line --program @";

      # Scrollback
      "alt+b" = "launch --stdin-source=@screen_scrollback --type=overlay hx -";
      "alt+up" = "scroll_line_up";
      "alt+down" = "scroll_line_down";
      "alt+/" = "launch --type=overlay sh -c \"grep '^map' ~/.config/kitty/kitty.conf | sed 's/^map //' | sort | less\"";

      # Layout zoom (toggle between splits and stack)
      "alt+z" = "toggle_layout stack";
      "alt+r" = "layout_action rotate";

      # Marks
      "alt+m" = "toggle_marker text 1 ERROR";

      # Broadcast
      "alt+shift+b" = "launch --allow-remote-control kitten broadcast";
    };
  };

  programs.cava = {
    enable = true;
    settings = {
      general.framerate = 60;
      # input.method = "alsa";
      smoothing.noise_reduction = 88;
    };
  };

  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
    keymap = {
      mgr.prepend_keymap = [
        {
          run = "plugin diff";
          on = ["<C-d>"];
        }
        {
          run = "shell -- for path in \"$@\"; do echo \"file://\$path\"; done | wl-copy -t text/uri-list";
          on = ["Y"];
          mode = ["normal"];
        }
        {
          run = "cd ~/documents/obsidian";
          on = ["g" "o"];
          mode = ["normal"];
        }
      ];
    };
    settings = {
      plugin = {
        prepend_previewers = [
          {
            url = "*.md";
            run = "code";
          }
        ];
      };
      preview = {
        image_bound = [10000 10000];
      };
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        SendEnv = ["LANG" "LC_*"];
        HashKnownHosts = true;
      };
      bastion = {
        Port = 22;
        HostName = "34.197.186.111";
        User = "mike";
        ForwardAgent = true;
      };
      jbastion = {
        Port = 22;
        HostName = "3.208.183.51";
        User = "mike";
        ForwardAgent = true;
      };
      ikaprod = {
        Port = 22;
        HostName = "159.89.135.47";
        User = "mike";
        ForwardAgent = true;
      };
      "minipc.local" = {
        ForwardAgent = true;
      };
      "dellbro00.local" = {
        User = "root";
        ForwardAgent = true;
      };
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = ["--cmd cd"];
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      update_check = false;
      search_mode = "fuzzy";
      filter_mode_shell_up_key_binding = "session";
      style = "compact";
      show_preview = true;
      max_preview_height = 4;
      sync_address = "http://michaelkim.net:8888";
      sync_frequency = "5m";
      history_filter = [
        "^secret-tool"
      ];
      history_file = "~/.zsh_history";
    };
  };

  home.file = {
    "bin" = {
      source = ./bin;
      recursive = true;
    };

    ".config/restic" = {
      source = ../programs/restic;
      recursive = true;
    };

    ".config/smartcat" = {
      source = ../programs/smartcat;
      recursive = true;
    };

    ".config/tealdeer/config.toml".text = ''
      [updates]
      auto_update = true
    '';
  };
}
