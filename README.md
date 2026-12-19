# sunshine

A Nix flake that publishes [Sunshine](https://github.com/LizardByte/Sunshine), the self-hosted game-stream host that Moonlight clients connect to. The overlay enables Sunshine's CUDA encoder path, applies two local patches and adds the NVIDIA driver library path to the launcher.

## Outputs

| Attribute          | What you get                                                                      |
| ------------------ | --------------------------------------------------------------------------------- |
| `overlays.default` | `pkgs.sunshine`: `bin/sunshine` with its web UI, udev rule and systemd user unit. |

```nix
nixpkgs.overlays = [ sunshine.overlays.default ];
```

Sunshine's version comes from the nixpkgs package set that applies the overlay. Advancing nixpkgs advances Sunshine. The local patches target one upstream revision, so a nixpkgs bump can make them fail at patch application.

## Requirements and notes

- Linux on `x86_64` or `aarch64`. The overlay forces the CUDA encoder path.
- State lives in `~/.config/sunshine`: `sunshine.conf`, `apps.json`, the self-signed TLS certificate and the web UI credentials. Pass a configuration file path as the first argument to move the configuration, including the application list.
- The web UI is HTTPS on port 47990 with the self-signed certificate.
- Mouse and gamepad injection needs the `uinput` kernel module and write access to `/dev/uinput`. Installing the package activates none of its D-Bus, udev or systemd files.
- KMS capture requires `CAP_SYS_ADMIN`. Raising audio and streaming thread priority requires `CAP_SYS_NICE`.
- GPU work needs an NVIDIA driver at `/run/opengl-driver/lib`. Without it, Sunshine encodes on the CPU.
- The build uses NVIDIA's CUDA toolchain, whose redistributable components are unfree. Permit them by license:

  ```nix
  nixpkgs.config.allowUnfreePredicate = pkg:
    nixpkgs.lib.any (l: builtins.elem l [ nixpkgs.lib.licenses.nvidiaCuda nixpkgs.lib.licenses.nvidiaCudaRedist ])
      (nixpkgs.lib.toList (pkg.meta.license or [ ]));
  ```

  `allowUnfree = true` permits this and every other unfree package in the set. The toolchain is a build input only; the package closure contains no CUDA and reaches the driver through `/run/opengl-driver`.

- `prep-cmd` entries accept `connect` and `disconnect` alongside `do` and `undo`. They run when a client attaches to an already-running application and when the last client detaches.

See [LICENSE.md](LICENSE.md) for licensing and copyright, and [NOTICE.md](NOTICE.md) for the terms of upstream and distributed artifacts.
