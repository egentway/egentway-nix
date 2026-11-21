# Exposes every generic module (class-agnostic, usable in any context)
# under each class namespace, so presets can reference them unqualified.
{inputs, ...}: let
  generic = inputs.self.modules.generic;
in {
  flake.modules.nixos = generic;
  flake.modules.homeManager = generic;
}
