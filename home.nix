{
  config,
  lib,
  pkgs,
  ...
}:

let
  dotfiles = ./common/ln/homedir/.config;
  nvimDir = "${config.xdg.configHome}/nvim";
in
{
  home.stateVersion = "26.11";

  programs.git.enable = true;
  xdg.configFile."git/config".text = builtins.readFile (dotfiles + "/git/config");
  home.packages = [
    pkgs.delta
    pkgs.gh
    pkgs.gnupg
  ];

  programs.neovim = {
    enable = true;
    initLua = builtins.readFile (dotfiles + "/nvim/init.lua");
  };

  # The legacy setup links the entire directory back into this checkout.
  home.activation.checkNvimDirectory = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    if [[ -L ${lib.escapeShellArg nvimDir} ]]; then
      errorEcho "Move the existing nvim directory symlink aside before activating Home Manager."
      exit 1
    fi
  '';

  # lazy.nvim rewrites its lockfile. Only seed a missing file.
  home.activation.seedLazyLock = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    lockfile=${lib.escapeShellArg "${nvimDir}/lazy-lock.json"}
    if [[ ! -e "$lockfile" && ! -L "$lockfile" ]]; then
      run install -m 644 ${dotfiles + "/nvim/lazy-lock.json"} "$lockfile"
    fi
  '';
}
