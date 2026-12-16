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

  # den.aspects.gaming.includes = [ den.aspects.wow ];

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
        version = "1.1.13";
        url = "https://github.com/Questie/QuestieDB/releases/download/v1.1.13/QuestieDB-1.1.13-Forever.zip";
        sha256 = "01ac782c3gjs2qjrmx80zwfpcvcm591rmhnj07gmxs32rihcz98w";
      };

      daylightui = fetchZipAddon {
        pname = "daylightui";
        version = "2.8.2";
        url = "https://github.com/dayightt/DaylightUI/releases/download/v2.8.2/DaylightUI-v2.8.2-forever.zip";
        sha256 = "16iq2f3ka4i799myvr2cc5bz5d6iqmj8nf2bhlvkvgy53jm55gl9";
      };

      layeranarchy = fetchZipAddon {
        pname = "layeranarchy";
        version = "0.2.7";
        url = "https://mediafilez.forgecdn.net/files/10179/991/LayerAnarchy-v0.2.7-forever.zip";
        sha256 = "16vfmcs0dr10vq6m97s3jms1hrg7pm6fbn9afijzjm5hyr5np5ph";
      };

      foreverlevelingbis = fetchZipAddon {
        pname = "foreverlevelingbis";
        version = "1.15.0";
        url = "https://mediafilez.forgecdn.net/files/10172/169/ForeverLevelingBiS-v1.15.0-forever.zip";
        sha256 = "0q1x8plkbpp54lhbqgy9r4kwjvw380wcbpg1g3i8x5rhip435cbr";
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
        version = "2.12.0";
        url = "https://mediafilez.forgecdn.net/files/10188/870/forever-recipes-2.12.0.zip";
        sha256 = "1jk8rwwmxkhvflbspaxfniamr42s9i9sk9bzz3ycsaq89b5niada";
      };

      cheapupgrades = fetchZipAddon {
        pname = "cheapupgrades";
        version = "0.18.22";
        url = "https://mediafilez.forgecdn.net/files/10145/777/CheapUpgrades-0.18.22.zip";
        sha256 = "1kdkm6wx6nzhamiq4584vhwwh66vw99i69h9dw26pims26sis281";
      };

      gearwarden = fetchZipAddon {
        pname = "gearwarden";
        version = "0.2.4";
        url = "https://mediafilez.forgecdn.net/files/10169/563/GearWarden-0.2.4.zip";
        sha256 = "1p2ircq6538yjgfpgz08s88bccfp413vzr2as9vs878zd6i11w18";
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
            gearwarden # QoL: equipment set swapping, not in nix-warcraft
          ];
        };
      };
    };
}
