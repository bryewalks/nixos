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

      # Since Questie 12.0.0 the quest database ships as a separate mandatory
      # addon; nix-warcraft's wow-addons set doesn't package it yet.
      questiedb = pkgs.stdenvNoCC.mkDerivation {
        pname = "questiedb";
        version = "1.1.1";
        src = pkgs.fetchurl {
          url = "https://github.com/Questie/QuestieDB/releases/download/v1.1.1/QuestieDB-1.1.1-Forever.zip";
          sha256 = "0naypgpqlmszi3k9vq4nbyfn82dzhcc0cvfv1fj7yj8yhs6i29r5";
        };
        nativeBuildInputs = [ pkgs.unzip ];
        dontUnpack = true;
        installPhase = ''
          mkdir -p "$out"
          unzip -q "$src" -d "$out"
        '';
      };

      # Not in nix-warcraft's wow-addons set; packaged release zip from GitHub.
      daylightui = pkgs.stdenvNoCC.mkDerivation {
        pname = "daylightui";
        version = "1.8.2";
        src = pkgs.fetchurl {
          url = "https://github.com/dayightt/DaylightUI/releases/download/v1.8.2/DaylightUI-v1.8.2-forever.zip";
          sha256 = "065n4kfh5ja46w7filgizdbjklbhs280pp0sl9sy4ajd33nf4bx3";
        };
        nativeBuildInputs = [ pkgs.unzip ];
        dontUnpack = true;
        installPhase = ''
          mkdir -p "$out"
          unzip -q "$src" -d "$out"
        '';
      };

      # Not in nix-warcraft's wow-addons set; CurseForge has no source repo, so
      # this fetches the file CDN URL directly (found via the CurseForge file page).
      layerswap = pkgs.stdenvNoCC.mkDerivation {
        pname = "layerswap";
        version = "1.14.25";
        src = pkgs.fetchurl {
          url = "https://mediafilez.forgecdn.net/files/9629/732/LayerSwap-1.14.25.zip";
          sha256 = "0bbf8x1bhih3wmdph4f92fxn2zz9bqfqsv8c127r56fzwd6y8lrp";
        };
        nativeBuildInputs = [ pkgs.unzip ];
        dontUnpack = true;
        installPhase = ''
          mkdir -p "$out"
          unzip -q "$src" -d "$out"
        '';
      };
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
            questiedb # required by Questie 12.0.0+, not yet in nix-warcraft
            pkgs.wow-addons.auctionator # QoL: auction house UI
            pkgs.wow-addons.baganator # QoL: unified bag view
            pkgs.wow-addons.syndicator # QoL: cross-character bag/bank/currency tracking
            daylightui # full UI replacement, not in nix-warcraft
            layerswap # QoL: layer swapping, not in nix-warcraft
          ];
        };
      };
    };
}
