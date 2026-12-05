final: prev: {
  niri = prev.niri.overrideAttrs (
    finalAttrs: prevAttrs:
      assert prevAttrs.version == "26.04"; {
        version = "26.04-mithic-g${builtins.substring 0 7 finalAttrs.src.rev}";
        dontVersionCheck = true;
        src = final.fetchFromGitHub {
          owner = "MithicSpirit";
          repo = "niri";
          rev = "6b58e8a40e4024bd9052b6e8398147ef0d83d594";
          hash = "sha256-ubCFHONzPNT0z/hiEz6b55kW0+IV8mhuGRTN8Xme4hM=";
        };
        patches = [./niri-scripts.diff];
        cargoDeps = final.rustPlatform.fetchCargoVendor {
          inherit (finalAttrs) pname version src patches;
          hash = "sha256-amul6HWKiR8MGSZJm3IcCYGfhG/oBqQcKeSLyo0li70=";
        };
        buildFeatures =
          (prevAttrs.buildFeatures or [])
          ++ ["profile-with-tracy-allocations" "profile-with-tracy-ondemand"];
        doCheck = false;
      }
  );

  waybar = prev.waybar.overrideAttrs (
    _finalAttrs: prevAttrs:
      assert prevAttrs.version == "0.16.0"; {
        patches =
          (prevAttrs.patches or [])
          ++ [
            ./waybar-workspaces-format-named.diff
          ];
      }
  );
}
