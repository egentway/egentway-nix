# egentway-nix

*work machines' nix configuration*

Split from [nyza](https://git.egent.dev/egent/nyza), the home configuration.
Modules are copied between the two as needed and may drift apart.

| Machine | Kind | Build | Activate |
| --- | --- | --- | --- |
| weasel | NixOS-WSL | `nixos-rebuild build --flake .#weasel` | `sudo nixos-rebuild switch --flake .#weasel` |
| jetson | home-manager | `home-manager build --flake .#jetson` | `home-manager switch --flake .#jetson` |

`nix flake check` evaluates every machine of the system it runs on.
