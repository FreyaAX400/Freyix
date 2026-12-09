# Home-manager module pattern (same as modules/nixos):
# one concern per file, `options.freyix.<name>.enable`, body under `lib.mkIf`.
# Hosts opt in from hosts/<name>/home.nix.
{ lib, ... }:
{
  imports = lib.pipe (builtins.readDir ./.) [
    (lib.filterAttrs (
      name: type:
      type == "regular" && lib.hasSuffix ".nix" name && name != "default.nix" && !(lib.hasPrefix "_" name)
    ))
    (lib.mapAttrsToList (name: _: ./. + "/${name}"))
  ];
}
