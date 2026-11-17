final: prev: {
  tzupdate = assert prev.tzupdate.version == "3.1.0";
    final.rustPlatform.buildRustPackage {
      inherit (prev.tzupdate) pname meta;
      version = "3.1.0-24-g91d65d8";
      src = final.fetchFromGitHub {
        owner = "cdown";
        repo = "tzupdate";
        rev = "91d65d861c4e10d2353357edfd33158197e8dc09";
        hash = "sha256-XWl0erykdn8mHFczr8jPkjk7jgNOXndmMNrV6QKb0jY=";
      };
      cargoHash = "sha256-96lD0Sc2hdhNKeIS4zkiG4J0dxEFt6/Np7HHMSoF8j4=";
    };

  gamemode = prev.gamemode.overrideAttrs (
    _finalAttrs: prevAttrs:
      assert prevAttrs.version == "1.8.2"; {
        version = "1.8.2-18-g4ce5f21";
        src = final.fetchFromGitHub {
          owner = "FeralInteractive";
          repo = "gamemode";
          rev = "4ce5f2193a12766046ba9261da02429e8af72cf3";
          hash = "sha256-qf3Co5ASR65jEcQqCY/mt3bzQ7z6vKXXh7hrBhJ5EvA=";
        };
      }
  );

  vimPlugins = prev.vimPlugins.extend (_self: super: {
    vim-fugitive = super.vim-fugitive.overrideAttrs (_finalAttrs: prevAttrs:
      assert prevAttrs.version == "3.7-unstable-2026-03-07"; {
        patches =
          (prevAttrs.patches or [])
          ++ [./fugitive-use-pager-config.diff];
      });
  });

  nix-index-unwrapped = prev.nix-index-unwrapped.overrideAttrs (
    _finalAttrs: prevAttrs:
      assert prevAttrs.version == "0.1.11"; {
        patches =
          (prevAttrs.patches or [])
          ++ [
            (final.fetchpatch2 {
              name = "nixenv-error-fix.patch";
              url = "https://github.com/NixOS/nix-index/compare/059454beac4b11efd4c613143933ea69427dc0c1...973c6f2ba5ee2347b18eb5de1bce4ae7f965c60f.patch?full_index=1";
              hash = "sha256-7+v4JvHRPwNHfcQ7fJ+ZhzVqDMeXG7gKr5W0jlktZUs=";
            })
          ];
      }
  );
}
