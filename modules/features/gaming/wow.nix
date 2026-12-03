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

      # Addons not in nix-warcraft's wow-addons set: just a zip of the addon
      # folder(s), fetched directly from GitHub releases or (for CurseForge,
      # which has no source repo) the file CDN URL found via the file page.
      fetchZipAddon =
        {
          pname,
          version,
          url,
          sha256,
        }:
        pkgs.stdenvNoCC.mkDerivation {
          inherit pname version;
          src = pkgs.fetchurl { inherit url sha256; };
          nativeBuildInputs = [ pkgs.unzip ];
          dontUnpack = true;
          installPhase = ''
            mkdir -p "$out"
            unzip -q "$src" -d "$out"
          '';
        };

      # Since Questie 12.0.0 the quest database ships as a separate mandatory
      # addon; nix-warcraft's wow-addons set doesn't package it yet.
      questiedb = fetchZipAddon {
        pname = "questiedb";
        version = "1.1.10";
        url = "https://github.com/Questie/QuestieDB/releases/download/v1.1.10/QuestieDB-1.1.10-Forever.zip";
        sha256 = "1x0zgr8bj8c45p5h4ar3r4gj1w8nrp1b2k61zyx4miwkbz6302xi";
      };

      daylightui = fetchZipAddon {
        pname = "daylightui";
        version = "2.6";
        url = "https://github.com/dayightt/DaylightUI/releases/download/v2.6/DaylightUI-v2.6-forever.zip";
        sha256 = "1yc5nchs0v0nzc5jlzgi81icj9zrbw6g6isqcvqk1xwr8g9g1nsl";
      };

      layeranarchy = fetchZipAddon {
        pname = "layeranarchy";
        version = "0.2.5";
        url = "https://mediafilez.forgecdn.net/files/9919/683/LayerAnarchy-v0.2.5-forever.zip";
        sha256 = "1spd0k9x2haz5k5m54f731ygx4c2z89v9hws0caj0s6kbcj6imvc";
      };

      foreverlevelingbis = fetchZipAddon {
        pname = "foreverlevelingbis";
        version = "1.10.1";
        url = "https://mediafilez.forgecdn.net/files/9971/675/ForeverLevelingBiS-v1.10.1-forever.zip";
        sha256 = "12606dmf5s90nwylxxvbf1slmxyhg476hbmm1763kykl9cjfivks";
      };

      disenchantbuddy = fetchZipAddon {
        pname = "disenchantbuddy";
        version = "2.10.0";
        url = "https://mediafilez.forgecdn.net/files/9938/473/DisenchantBuddy-v2.10.0.zip";
        sha256 = "042wb4xp64lrdy6h8fr7j75lyl9bkcqfg6ixlh5hw2732cf3f0x8";
      };

      lfgforever = fetchZipAddon {
        pname = "lfgforever";
        version = "0.2.0";
        url = "https://mediafilez.forgecdn.net/files/9796/7/LFGForever-0.2.0-forever.zip";
        sha256 = "1ni7rqsql5vpavd6d6fpabcwnrks7iqyfhqq0jhzvxz3nw6m102f";
      };

      foreverrecipes = fetchZipAddon {
        pname = "foreverrecipes";
        version = "2.4.0";
        url = "https://mediafilez.forgecdn.net/files/9820/753/forever-recipes-2.4.0.zip";
        sha256 = "1xalc4rqvkflyia6wpy2ql80hjrmdx0m22bnwllmyf40p6n4rjhi";
      };

      cheapupgrades = fetchZipAddon {
        pname = "cheapupgrades";
        version = "0.18.18";
        url = "https://mediafilez.forgecdn.net/files/9968/792/CheapUpgrades-0.18.18.zip";
        sha256 = "0mzw74vp7nh9vddpx0k9m2cq2p3lc5d7s9agim2z8q8wkwj0h63p";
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
            layeranarchy # QoL: layer swapping across all layer networks, not in nix-warcraft
            foreverlevelingbis # leveling: best-in-slot gear advisor, not in nix-warcraft
            disenchantbuddy # QoL: disenchant value overlay, not in nix-warcraft
            lfgforever # QoL: group finder/LFG tool, not in nix-warcraft
            foreverrecipes # QoL: recipe/profession helper, not in nix-warcraft
            cheapupgrades # QoL: gear upgrade/loot value scoring, not in nix-warcraft
          ];
        };
      };
    };
}
