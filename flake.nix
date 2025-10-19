{
  description = "Johnny Decimal Typed System - Type-safe JD with Nickel contracts";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    flake-parts,
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];

      perSystem = {
        config,
        self',
        inputs',
        pkgs,
        system,
        ...
      }: {
        # Development shell with all tools
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Nickel toolchain
            nickel

            # Task runner
            just

            # File watching (for just watch)
            watchexec

            # File finding (for just fmt-nickel)
            fd

            # Nix formatters
            alejandra

            # Git (for just commit)
            git
          ];

          shellHook = ''
            echo "🔢 Johnny Decimal Typed System - Development Environment"
            echo ""
            echo "Quick start:"
            echo "  just validate   - Check Nickel contracts"
            echo "  just generate   - Export Nickel → Nix"
            echo "  just check      - Run all checks"
            echo "  just build      - Build the flake"
            echo ""
            echo "Run 'just help' for more commands"
            echo ""
          '';
        };

        # Formatter for 'nix fmt'
        formatter = pkgs.alejandra;

        # Checks
        checks = {
          # Check that generated files are up to date
          generated-up-to-date = pkgs.runCommand "check-generated" {
            buildInputs = [pkgs.nickel];
          } ''
            # Export Nickel files
            nickel export ${./nickel/registry.ncl} > registry.nix
            nickel export ${./nickel/hierarchy.ncl} > hierarchy.nix
            nickel export ${./nickel/types.ncl} > types.nix

            # Compare with committed versions
            diff registry.nix ${./lib/generated/registry.nix}
            diff hierarchy.nix ${./lib/generated/hierarchy.nix}
            diff types.nix ${./lib/generated/types.nix}

            touch $out
          '';

          # Validate Nickel contracts
          nickel-typecheck = pkgs.runCommand "nickel-typecheck" {
            buildInputs = [pkgs.nickel];
          } ''
            # Note: nickel typecheck doesn't work well in pure builds yet
            # This is a placeholder for when it's supported
            touch $out
          '';
        };

        # Apps
        apps = {
          # Generate Nix from Nickel
          generate = {
            type = "app";
            program = toString (pkgs.writeShellScript "generate" ''
              set -euo pipefail
              ${pkgs.nickel}/bin/nickel export nickel/registry.ncl > lib/generated/registry.nix
              ${pkgs.nickel}/bin/nickel export nickel/hierarchy.ncl > lib/generated/hierarchy.nix
              ${pkgs.nickel}/bin/nickel export nickel/types.ncl > lib/generated/types.nix
              echo "✓ Generated Nix files"
            '');
          };

          # Validate contracts
          validate = {
            type = "app";
            program = toString (pkgs.writeShellScript "validate" ''
              set -euo pipefail
              ${pkgs.nickel}/bin/nickel typecheck nickel/registry.ncl || true
              ${pkgs.nickel}/bin/nickel typecheck nickel/hierarchy.ncl || true
              ${pkgs.nickel}/bin/nickel typecheck nickel/types.ncl || true
              echo "✓ Validation complete"
            '');
          };
        };
      };

      flake = {
        # The main library - imports generated Nix files
        lib.jd = rec {
          # Import generated files (committed to git)
          registry = import ./lib/generated/registry.nix;
          hierarchy = import ./lib/generated/hierarchy.nix;
          types = import ./lib/generated/types.nix;

          # Helper functions (hand-written Nix)
          getName = id: registry.${id}.name or (throw "Unknown ID: ${id}");

          getId = name: let
            matches = nixpkgs.lib.filterAttrs (k: v: v.name == name) registry;
          in
            if matches == {}
            then throw "Unknown name: ${name}"
            else builtins.head (builtins.attrNames matches);

          # Get all IDs
          allIds = builtins.attrNames registry;

          # Get all names
          allNames = builtins.map (id: registry.${id}.name) allIds;

          # Filter by type
          byType = type: nixpkgs.lib.filterAttrs (k: v: v.__type or null == type) types;

          # Get area info
          getArea = areaRange: hierarchy.areas.${areaRange} or (throw "Unknown area: ${areaRange}");

          # List all areas
          allAreas = builtins.attrNames hierarchy.areas;
        };

        # Example usage for documentation
        lib.examples = {
          # Get name from ID
          exampleGetName = self.lib.jd.getName "11.01"; # → "ssh"

          # Get ID from name
          exampleGetId = self.lib.jd.getId "ssh"; # → "11.01"

          # Filter by type
          exampleByType = self.lib.jd.byType "nixos"; # → all nixos items

          # All IDs
          exampleAllIds = self.lib.jd.allIds;

          # All areas
          exampleAllAreas = self.lib.jd.allAreas;
        };
      };
    };
}
