{
  description = "Sunshine: self-hosted game stream host for Moonlight (LizardByte/Sunshine). The nixpkgs package with the CUDA encoder path, two local patches, and the NVIDIA driver on its library path.";

  inputs = {
    flake-lib = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:jgus-org/flake-lib/v1";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      flake-lib,
      nixpkgs,
      ...
    }:
    {
      overlays.default = final: prev: {
        sunshine = (prev.sunshine.override { cudaSupport = true; }).overrideAttrs (previousAttrs: {
          patches = previousAttrs.patches or [ ] ++ [
            ./raise-sys-nice-effective.patch
            ./client-session-cmd.patch
          ];
          postFixup = ''
            wrapProgram $out/bin/sunshine "''${qtWrapperArgs[@]}" \
              --set LD_LIBRARY_PATH ${final.lib.makeLibraryPath [ final.vulkan-loader ]}:/run/opengl-driver/lib
          '';
        });
      };
    }
    // flake-lib.lib.eachDefaultLinuxSystem (
      system:
      let
        orgFormatting = flake-lib.lib.mkFormatting {
          inherit self system;
        };
      in
      {
        checks = {
          formatting = orgFormatting.check;
          sunshine =
            (import nixpkgs {
              inherit system;
              config.allowUnfree = true;
              overlays = [ self.overlays.default ];
            }).sunshine;
        };
        formatter = orgFormatting.formatter;
      }
    );
}
