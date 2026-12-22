{ config, pkgs, user, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # cli i use constantly
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    lazygit
    neovim
    nodejs_22 # runtime for npm-installed CLIs (e.g. lavish-axi)
    # the font everything renders in
    nerd-fonts.hack
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";
  home.sessionPath = [
    "${config.home.homeDirectory}/.npm-global/bin"
    # .NET SDK, its global tools and the Aspire CLI - installed outside Nix by
    # their official installers, so their paths have to be declared here.
    "/usr/local/share/dotnet"
    "${config.home.homeDirectory}/.dotnet/tools"
    # The Aspire CLI's install script (aspire.dev/install.sh) puts it here.
    "${config.home.homeDirectory}/.aspire/bin"
    # Claude Code's native installer (claude.ai/install.sh) puts it here and
    # it updates itself, so it is deliberately not a Homebrew cask.
    # Ordering decision: this whole list sits ahead of ~/.nix-profile/bin, so
    # anything in ~/.local/bin wins over a home.packages tool of the same name
    # (ripgrep, fd, fzf, jq, lazygit, neovim, node). home.sessionPath composes
    # as one block, so ~/.local/bin cannot be moved behind the Nix paths
    # without also splitting this list. That is accepted because the directory
    # is written by third-party installers, not by this config. No name
    # collides today. Check `ls ~/.local/bin` after installing a CLI there.
    "${config.home.homeDirectory}/.local/bin"
  ];

  # nodejs in the Nix store is read-only, so `npm install -g` fails with
  # EACCES trying to write next to the node binary. Redirect npm's global
  # prefix into a writable spot in $HOME. Done via .npmrc rather than
  # NPM_CONFIG_PREFIX because npm reads this file regardless of whether
  # the shell sourced home-manager's session vars.
  home.file.".npmrc".text = ''
    prefix=${config.home.homeDirectory}/.npm-global
  '';

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    initContent = ''
      bindkey '^f' autosuggest-accept

      # dotnetup (the .NET installer) appends this to ~/.zshrc itself, which
      # replaces home-manager's symlink with a plain file and blocks every
      # later switch. Declaring it here keeps it without the collision.
      if [ -x "$HOME/.dotnetup/dotnetup" ]; then
        eval "$("$HOME/.dotnetup/dotnetup" env script --shell zsh --dotnet --dotnetup)"
      fi
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";

  # Keep Pi's credential and runtime state local by linking only authored files and directories.
  home.file.".pi/agent/themes".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/themes";
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/extensions";
  home.file.".pi/agent/models.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/models.json";
  home.file.".pi/agent/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/settings.json";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
}
