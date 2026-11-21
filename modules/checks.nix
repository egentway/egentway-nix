{
  inputs,
  lib,
  ...
}: let
  machine = toplevel: c: {
    system = c.pkgs.stdenv.hostPlatform.system;
    toplevel = toplevel c;
  };
  withPrefix = prefix: lib.mapAttrs' (name: lib.nameValuePair "${prefix}/${name}");
  machines =
    withPrefix "nixos" (lib.mapAttrs (_: machine (c: c.config.system.build.toplevel)) (inputs.self.nixosConfigurations or {}))
    // withPrefix "darwin" (lib.mapAttrs (_: machine (c: c.system)) (inputs.self.darwinConfigurations or {}))
    // withPrefix "home" (lib.mapAttrs (_: machine (c: c.activationPackage)) (inputs.self.homeConfigurations or {}));
in {
  # Evaluates, without building, every machine of the checking system.
  # Machines of other systems are skipped: import-from-derivation (e.g.
  # catppuccin's starship palette) can't be built for a foreign platform.
  perSystem = {
    pkgs,
    system,
    ...
  }: {
    checks.machines-evaluate = pkgs.writeText "machines-evaluate" (
      lib.concatLines (lib.mapAttrsToList (name: m: "${name} ${builtins.unsafeDiscardStringContext m.toplevel.drvPath}")
        (lib.filterAttrs (_: m: m.system == system) machines))
    );
  };
}
