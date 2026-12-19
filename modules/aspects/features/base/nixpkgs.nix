{ den, lib, ... }:

let
  overlay = lib.mkOptionType {
    name = "nixpkgs-overlay";
    description = "nixpkgs overlay";
    check = lib.isFunction;
    merge = lib.mergeOneOption;
  };
in
{
  den.attributes.nixpkgs-overlays = {
    description = "Package overlays contributed by enabled aspects";
    type = lib.types.attrsOf overlay;
  };

  den.default.includes = [ den.aspects.nixpkgs ];

  den.aspects.nixpkgs =
    {
      host ? null,
      user ? null,
      home ? null,
      ...
    }:
    {
      # Configure overlays only at host scope
      nixos =
        { nixpkgs-overlays, lib, ... }:
        lib.mkIf (user == null && home == null) {
          nixpkgs = {
            config.allowUnfree = true;
            overlays = builtins.attrValues (lib.mergeAttrsList nixpkgs-overlays);
          };
        };

      # Configure overlays for standalone and non-shared homes
      homeManager =
        { nixpkgs-overlays, lib, ... }:
        lib.mkIf (home != null || host == null || !(host.sharedHomePkgs or false)) {
          nixpkgs = {
            config.allowUnfree = true;
            overlays = builtins.attrValues (lib.mergeAttrsList nixpkgs-overlays);
          };
        };
    };

  # Expose user overlays to hosts sharing their package set
  den.schema.host.includes = [
    (
      { host, ... }:
      {
        includes = lib.optional host.sharedHomePkgs (
          den.batteries.user-attributes { attributes = [ "nixpkgs-overlays" ]; }
        );
      }
    )
  ];
}
