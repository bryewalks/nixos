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
        version = "1.1.7";
        url = "https://github.com/Questie/QuestieDB/releases/download/v1.1.7/QuestieDB-1.1.7-Forever.zip";
        sha256 = "0wg10jnxvjps78fp2jwqkq1sf4dxp8rm4xxqfsc7rb6m35jf6sji";
      };

      daylightui = fetchZipAddon {
        pname = "daylightui";
        version = "2.3.0";
        url = "https://github.com/dayightt/DaylightUI/releases/download/v2.3.0/DaylightUI-v2.3.0-forever.zip";
        sha256 = "0b5cw45ma4yz5zni1b5b95b1xngm3rsczw0fhsqvv48cw02x7y03";
      };

      layeranarchy = fetchZipAddon {
        pname = "layeranarchy";
        version = "0.2.0";
        url = "https://mediafilez.forgecdn.net/files/9823/475/LayerAnarchy-v0.2.0-forever.zip";
        sha256 = "1yifl2fq6gqaz9fb9r2s424a30b30wzrnsi5jj181cy0290a3rgb";
      };

      foreverlevelingbis = fetchZipAddon {
        pname = "foreverlevelingbis";
        version = "1.6.1";
        url = "https://mediafilez.forgecdn.net/files/9819/422/ForeverLevelingBiS-v1.6.1-forever.zip";
        sha256 = "1mzn5b72scjk3bsi5vrm9kvlrlgjf3r1rr0jc5i3zdk5zykys9ak";
      };

      disenchantbuddy = fetchZipAddon {
        pname = "disenchantbuddy";
        version = "2.9.0";
        url = "https://mediafilez.forgecdn.net/files/9639/565/DisenchantBuddy-v2.9.0.zip";
        sha256 = "+7FtvgzoEWSkwYyQJGHyOSFugFac6m3cUsGahwHNQS8=";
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
