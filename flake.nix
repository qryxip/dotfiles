{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
    }:
    {
      homeModules.default = import ./home.nix;

      homeConfigurations.ryo = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [
          self.homeModules.default
          {
            home.username = "ryo";
            home.homeDirectory = "/home/ryo";
            programs.home-manager.enable = true;
            targets.genericLinux.enable = true;
            targets.genericLinux.gpu.enable = false;
            systemd.user.enable = false;
          }
        ];
      };

      checks.x86_64-linux.home = self.homeConfigurations.ryo.activationPackage;
    };
}
