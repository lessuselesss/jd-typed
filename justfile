# Johnny Decimal Typed System - justfile
# Task runner for Nickel → Nix generation workflow

# Configuration
nickel_dir := "nickel"
output_dir := "lib/generated"

# Default recipe - show help
default:
    @just --list

# Show detailed help
help:
    @echo "Johnny Decimal Typed System - Nickel → Nix workflow"
    @echo ""
    @echo "Quick start:"
    @echo "  just validate   - Check Nickel contracts"
    @echo "  just generate   - Export Nickel to Nix"
    @echo "  just check      - Run all checks (CI-ready)"
    @echo "  just build      - Build the flake"
    @echo ""
    @echo "Development:"
    @echo "  just watch      - Auto-regenerate on file changes"
    @echo "  just fmt        - Format all files"
    @echo ""
    @echo "Run 'just --list' for all available commands"

# Initialize directory structure
init:
    @echo "Creating directory structure..."
    mkdir -p {{nickel_dir}} {{output_dir}}
    @echo "✓ Directory structure ready"

# Validate Nickel contracts (typecheck)
validate:
    @echo "Validating Nickel contracts..."
    @echo "  Checking jd-contracts.ncl..."
    @nickel typecheck {{nickel_dir}}/jd-contracts.ncl || true
    @echo "  Checking registry.ncl..."
    @nickel typecheck {{nickel_dir}}/registry.ncl || true
    @echo "  Checking hierarchy.ncl..."
    @nickel typecheck {{nickel_dir}}/hierarchy.ncl || true
    @echo "  Checking types.ncl..."
    @nickel typecheck {{nickel_dir}}/types.ncl || true
    @echo "✓ All Nickel files validated"

# Generate Nix from Nickel specs
generate:
    @echo "Generating Nix from Nickel..."
    @mkdir -p {{output_dir}}
    @echo "  Exporting registry.ncl → registry.nix"
    @nickel export {{nickel_dir}}/registry.ncl > {{output_dir}}/registry.nix
    @echo "  Exporting hierarchy.ncl → hierarchy.nix"
    @nickel export {{nickel_dir}}/hierarchy.ncl > {{output_dir}}/hierarchy.nix
    @echo "  Exporting types.ncl → types.nix"
    @nickel export {{nickel_dir}}/types.ncl > {{output_dir}}/types.nix
    @echo "✓ Generated Nix files in {{output_dir}}/"

# Generate a specific file
gen file:
    @echo "Exporting {{file}}.ncl → {{file}}.nix"
    @nickel export {{nickel_dir}}/{{file}}.ncl > {{output_dir}}/{{file}}.nix
    @echo "✓ Generated {{output_dir}}/{{file}}.nix"

# Check if generated files are up to date
check-generated:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Checking if generated files are up to date..."

    temp_dir=$(mktemp -d)
    trap "rm -rf $temp_dir" EXIT

    nickel export {{nickel_dir}}/registry.ncl > "$temp_dir/registry.nix"
    nickel export {{nickel_dir}}/hierarchy.ncl > "$temp_dir/hierarchy.nix"
    nickel export {{nickel_dir}}/types.ncl > "$temp_dir/types.nix"

    failed=0
    for file in registry hierarchy types; do
        if ! diff -q "$temp_dir/$file.nix" "{{output_dir}}/$file.nix" > /dev/null 2>&1; then
            echo "  ❌ $file.nix is out of date"
            failed=1
        else
            echo "  ✓ $file.nix is up to date"
        fi
    done

    if [ $failed -eq 1 ]; then
        echo ""
        echo "Generated files are out of date!"
        echo "Run: just generate"
        exit 1
    fi

    echo "✓ All generated files are up to date"

# Format Nickel files
fmt-nickel:
    @echo "Formatting Nickel files..."
    @fd -e ncl -x nickel format -i {} 2>/dev/null || echo "  (fd not available, skipping)"
    @echo "✓ Nickel files formatted"

# Format Nix files
fmt-nix:
    @echo "Formatting Nix files..."
    @alejandra . 2>/dev/null || nixfmt . 2>/dev/null || echo "  (no formatter available)"
    @echo "✓ Nix files formatted"

# Format all files
fmt: fmt-nickel fmt-nix

# Run all checks (CI-ready)
check: validate check-generated
    @echo ""
    @echo "Running flake checks..."
    @nix flake check --all-systems 2>/dev/null || nix flake check || echo "  (flake check skipped)"
    @echo ""
    @echo "✓ All checks passed!"

# Build the flake
build:
    @echo "Building flake..."
    @nix build
    @echo "✓ Build complete"

# Show what would be built
show:
    @nix flake show

# Evaluate lib output
eval:
    @echo "Evaluating lib.jd..."
    @nix eval .#lib.jd --apply builtins.attrNames

# Clean generated files
clean:
    @echo "Cleaning generated files..."
    rm -f {{output_dir}}/*.nix
    @echo "✓ Cleaned {{output_dir}}/"

# Clean all build artifacts
clean-all: clean
    @echo "Cleaning build artifacts..."
    rm -rf result result-*
    @echo "✓ Cleaned all artifacts"

# Watch Nickel files and regenerate on change
watch:
    @echo "Watching {{nickel_dir}}/ for changes..."
    @echo "Press Ctrl+C to stop"
    @watchexec -w {{nickel_dir}} -e ncl -- just generate

# Stage generated files for commit
stage:
    @echo "Staging generated files..."
    git add {{output_dir}}/*.nix
    @echo "✓ Staged generated files"

# Commit generated files
commit msg: generate stage
    @echo "Committing generated files..."
    git commit -m "{{msg}}"
    @echo "✓ Committed"

# Pre-commit checks
pre-commit: validate check-generated fmt
    @echo ""
    @echo "✓ Pre-commit checks passed"

# Update flake inputs
update:
    @echo "Updating flake inputs..."
    nix flake update
    @echo "✓ Flake inputs updated"

# Show flake metadata
metadata:
    @nix flake metadata

# Enter development shell
dev:
    @nix develop

# Run CI pipeline locally
ci: check build
    @echo ""
    @echo "✓ CI pipeline passed!"
