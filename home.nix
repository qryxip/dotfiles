{
  config,
  lib,
  pkgs,
  ...
}:

let
  dotfiles = ./common/ln/homedir/.config;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  niriDir = ./linux/ln/homedir/.config/niri;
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

  xdg.configFile."niri/config.kdl" = lib.mkIf isLinux {
    source = niriDir + "/config.kdl";
  };

  # Select the host at activation so the same flake works on every machine.
  home.activation.selectNiriHost = lib.mkIf isLinux (
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      niriLink=${lib.escapeShellArg "${config.xdg.configHome}/niri/host.kdl"}
      case "$(uname -n)" in
        marronglace) niriSource=${niriDir + "/marronglace.kdl"} ;;
        millefeuille) niriSource=${niriDir + "/millefeuille.kdl"} ;;
        *) niriSource=${pkgs.writeText "niri-empty.kdl" ""} ;;
      esac

      if [[ -e "$niriLink" && ! -L "$niriLink" ]]; then
        errorEcho "Refusing to overwrite $niriLink."
        exit 1
      fi
      run ln -sfnT "$niriSource" "$niriLink"
    ''
  );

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
