{ den, inputs, ... }:

{
  flake-file.inputs.battlenet-umu = {
    url = "github:jacobjdowning/battlenet-umu";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake-file.inputs.nix-warcraft = {
    url = "github:raccube/nix-warcraft";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.gaming.includes = [ den.aspects.wow ];

  den.aspects.wow.nixos = {
    nixpkgs.overlays = [ inputs.nix-warcraft.overlays.default ];
  };

  den.aspects.wow.provides.to-users.homeManager =
    { config, pkgs, ... }:
    let
      prefix = "${config.home.homeDirectory}/Games/battlenet-umu";
      wowDir = "Program Files (x86)/World of Warcraft/_forever_";
    in
    {
      imports = [
        inputs.battlenet-umu.homeModules.battlenet
        inputs.nix-warcraft.homeManagerModules.default
      ];

      programs.battlenet-umu = {
        enable = true;
        inherit prefix;
        games = [
          { name = "Battle.net"; }
          {
            name = "World of Warcraft Forever";
            path = "${wowDir}/Wow.exe";
          }
        ];
      };

      programs.wow = {
        enable = true;
        protonPackage = null;

        versions.forever = {
          addonDir = "${prefix}/drive_c/${wowDir}/Interface/AddOns";

          addonPackages = [
            pkgs.wow-addons.questie # leveling: quest markers + mob/item locations
            pkgs.wow-addons.auctionator # QoL: auction house UI
            pkgs.wow-addons.baganator # QoL: unified bag view
          ];
        };
      };
    };
}
