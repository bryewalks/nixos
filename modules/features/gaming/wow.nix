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
        version = "1.1.4";
        url = "https://github.com/Questie/QuestieDB/releases/download/v1.1.4/QuestieDB-1.1.4-Forever.zip";
        sha256 = "0v28hlln5d7q7rf4sg7l4pgp68gbs0zxpbdv8ndripi5lkahwmkp";
      };

      daylightui = fetchZipAddon {
        pname = "daylightui";
        version = "2.2.3";
        url = "https://github.com/dayightt/DaylightUI/releases/download/v2.2.3/DaylightUI-v2.2.3-forever.zip";
        sha256 = "0hxrrv1d2nb79m9dkk5kw45fcncdlgh3vq5ysdf50v64rdkpwg6b";
      };

      layerswap = fetchZipAddon {
        pname = "layerswap";
        version = "1.14.45";
        url = "https://mediafilez.forgecdn.net/files/9739/878/LayerSwap-1.14.45.zip";
        sha256 = "1w65if8ncw8l62prjbw0njffm9my1abg1zvb8gs3ikchmfial5gz";
      };

      foreverlevelingbis = fetchZipAddon {
        pname = "foreverlevelingbis";
        version = "1.4.6";
        url = "https://mediafilez.forgecdn.net/files/9761/462/ForeverLevelingBiS-v1.4.6-forever.zip";
        sha256 = "0hy22pgigcms5s7fx8cp28wms3ck2nq57rf0396m7c7927hkx4ic";
      };

      disenchantbuddy = fetchZipAddon {
        pname = "disenchantbuddy";
        version = "2.9.0";
        url = "https://mediafilez.forgecdn.net/files/9639/565/DisenchantBuddy-v2.9.0.zip";
        sha256 = "+7FtvgzoEWSkwYyQJGHyOSFugFac6m3cUsGahwHNQS8=";
      };

      lfgforever = fetchZipAddon {
        pname = "lfgforever";
        version = "2.5.0";
        url = "https://mediafilez.forgecdn.net/files/9747/838/LFGForever.zip";
        sha256 = "1rvg0sikww2aqr3jxd4zp6vv4pav43mivn3hifkl68xd9mn3lwjq";
      };

      foreverrecipes = fetchZipAddon {
        pname = "foreverrecipes";
        version = "2.1.1";
        url = "https://mediafilez.forgecdn.net/files/9756/810/forever-recipes-2.1.1.zip";
        sha256 = "05wlqkyhibqj5xxmzy94kj74nrbq3l3vgav8pzsaw3r5pdacz5hs";
      };

      cheapupgrades = fetchZipAddon {
        pname = "cheapupgrades";
        version = "0.18.7";
        url = "https://mediafilez.forgecdn.net/files/9762/989/CheapUpgrades-0.18.7.zip";
        sha256 = "16wphaqq38zy1aapjqkrw91inp7q67cs96hvhxbisij11y6kfzzb";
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
