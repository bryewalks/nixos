{ den, ... }:

{
  den.aspects.workstation.includes = [ den.aspects.apps ];

  den.aspects.apps = {
    nixos = {
      unfree.packages = [
        "discord"
        "discord-unwrapped"
      ];

      # bitwarden-desktop pins an electron marked insecure upstream.
      permittedInsecurePackages.packages = [ "electron-39.8.10" ];
    };

    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          bitwarden-desktop
          # BUG: Discord 1.0.171 can't find discord_desktop_core without this. Fixed upstream, not yet in nixos-unstable.
          # https://github.com/NixOS/nixpkgs/pull/596428
          (discord.override {
            unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
              nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ jq ];
              postInstall = (old.postInstall or "") + ''
                for f in $out/opt/*/resources/build_info.json; do
                  dir=$(dirname "$(dirname "$f")")
                  ${jq}/bin/jq --arg root "$dir/modules" \
                    '. + {disableUpdater: true, localModulesRoot: $root}' "$f" > "$f.tmp"
                  mv "$f.tmp" "$f"
                done
              '';
            });
          })
        ];
      };
  };
}
