# Example Usage in Real Projects

## Scenario 1: NixOS Configuration with JD Organization

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    jd-typed.url = "github:you/jd-typed";
  };

  outputs = { self, nixpkgs, jd-typed }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ pkgs, ... }: {
          # Use JD-organized module names
          imports = let
            jd = jd-typed.lib.jd;
          in [
            # Get modules by JD address
            ./modules/${jd.getName "11.01"}.nix  # → ./modules/ssh.nix
            ./modules/${jd.getName "11.02"}.nix  # → ./modules/vim.nix
            ./modules/${jd.getName "12.01"}.nix  # → ./modules/database.nix
          ];

          # Document configuration with JD IDs
          system.nixos.tags = jd-typed.lib.jd.allIds;
        })
      ];
    };
  };
}
```

## Scenario 2: Organizing Flake-Parts Modules

```nix
# flake.nix with dendrix-style aspect organization
{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    jd-typed.url = "github:you/jd-typed";
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      flake = let
        jd = inputs.jd-typed.lib.jd;

        # Organize aspects by JD addresses
        aspects = {
          ${jd.getId "ssh"} = {  # "11.01"
            nixos = { services.openssh.enable = true; };
            home = { programs.ssh.enable = true; };
          };

          ${jd.getId "vim"} = {  # "11.02"
            home = { programs.vim.enable = true; };
          };
        };
      in {
        # Transpose: aspects -> modules (using flake-aspects)
        modules = transpose aspects;
      };
    };
}
```

## Scenario 3: Package Organization

```nix
# packages/default.nix
{
  pkgs,
  jd-typed,
}:
let
  jd = jd-typed.lib.jd;

  # Get all package-type JD items
  packageItems = jd.byType "package";

  # Build derivations indexed by JD address
  buildPackage = id: item:
    pkgs.stdenv.mkDerivation {
      name = item.name;
      # ... package definition ...
    };
in
  # Result: { "31.01" = <formatter>; "31.02" = <linter>; }
  builtins.mapAttrs buildPackage packageItems
```

## Scenario 4: Dynamic Module Loading

```nix
# Auto-import modules based on JD registry
{
  pkgs,
  lib,
  jd-typed,
  ...
}:
let
  jd = jd-typed.lib.jd;

  # Dynamically import all nixos-type modules
  nixosModules =
    builtins.map
      (id: ./modules/${jd.getName id}.nix)
      (builtins.attrNames (jd.byType "nixos"));
in
{
  imports = nixosModules;

  # Now you have ssh, database, cache modules loaded
}
```

## Scenario 5: Documentation Generation

```nix
# Generate markdown docs from JD hierarchy
{
  jd-typed,
  pkgs,
}:
let
  jd = jd-typed.lib.jd;

  # Generate docs for each area
  areaDoc = areaRange: area: ''
    ## ${area.name} (${areaRange})

    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (catId: cat: ''
        ### ${cat.name}
        ${cat.description}
      '')
      area.categories
    )}
  '';

  docs = ''
    # Johnny Decimal Organization

    ${lib.concatStringsSep "\n\n" (
      lib.mapAttrsToList areaDoc jd.hierarchy.areas
    )}
  '';
in
  pkgs.writeText "jd-docs.md" docs
```

## Scenario 6: Validation in CI

```yaml
# .github/workflows/validate-jd.yml
name: Validate JD Organization

on: [push, pull_request]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: DeterminateSystems/nix-installer-action@main

      - name: Check all modules have JD addresses
        run: |
          nix develop -c bash <<'EOF'
            # Get all JD names
            names=$(nix eval .#lib.jd.allNames --json | jq -r '.[]')

            # Check each module file exists
            for name in $names; do
              if [ ! -f "modules/$name.nix" ]; then
                echo "Missing module: $name.nix"
                exit 1
              fi
            done

            echo "✓ All modules accounted for"
          EOF
```

## Scenario 7: Home-Manager Integration

```nix
# home.nix
{
  pkgs,
  jd-typed,
  ...
}:
let
  jd = jd-typed.lib.jd;

  # Get all home-type configurations
  homeConfigs = jd.byType "home";

  # Enable programs based on JD
  enabledPrograms =
    builtins.listToAttrs
      (builtins.map
        (id: {
          name = jd.getName id;
          value = { enable = true; };
        })
        (builtins.attrNames homeConfigs));
in
{
  # Dynamically enable: vim, git, etc.
  programs = enabledPrograms;
}
```

## Scenario 8: Flake Outputs Organization

```nix
# Organize all flake outputs by JD
{
  inputs.jd-typed.url = "github:you/jd-typed";

  outputs = { self, nixpkgs, jd-typed }: let
    jd = jd-typed.lib.jd;
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    # Packages indexed by JD
    packages.${system} = {
      ${jd.getId "formatter"} = pkgs.alejandra;
      ${jd.getId "linter"} = pkgs.statix;
    };

    # Apps indexed by JD
    apps.${system} = {
      ${jd.getId "formatter"} = {
        type = "app";
        program = "${pkgs.alejandra}/bin/alejandra";
      };
    };

    # Checks indexed by JD
    checks.${system} = {
      ${jd.getId "formatter"} = pkgs.runCommand "check-fmt" {} ''
        ${pkgs.alejandra}/bin/alejandra --check ${self}
        touch $out
      '';
    };
  };
}
```

## Key Takeaways

1. **JD addresses are stable** - use them as keys
2. **Names are human-readable** - use them for filenames
3. **Types enable filtering** - organize by type discriminator
4. **Hierarchy provides structure** - document organization
5. **Contracts ensure validity** - trust the data

## Best Practices

✅ **DO:**
- Use JD addresses as stable identifiers
- Use names for human-facing paths
- Filter by type for organizing
- Commit generated Nix files
- Run `just generate` after Nickel changes

❌ **DON'T:**
- Edit generated `.nix` files directly
- Hardcode JD addresses (use registry)
- Skip validation (`just validate`)
- Forget to regenerate after changes
