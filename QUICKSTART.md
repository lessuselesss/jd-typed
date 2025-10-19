# Quick Start Guide

## Installation

```bash
# Clone or copy this example
cp -r /tmp/jd-typed ./jd-typed
cd jd-typed

# Enter dev environment
nix develop
```

## First Steps

```bash
# 1. See all available commands
just

# 2. Validate the Nickel contracts
just validate

# 3. Check that generated files are up to date
just check-generated

# 4. Build the flake
just build

# 5. Explore the library
nix eval .#lib.jd --apply builtins.attrNames
```

## How It Works

### 1. Define in Nickel (with contracts)

Edit `nickel/registry.ncl`:

```nickel
{
  "11.01" | contracts.JDItem = {
    id = "11.01",
    name = "ssh",
  },
}
```

The contract **enforces**:
- ID must match format `XX.YY`
- Name must be non-empty
- ID in the key must match ID in the value

### 2. Generate Nix

```bash
just generate
```

This creates `lib/generated/registry.nix`:

```nix
{
  "11.01" = {
    id = "11.01";
    name = "ssh";
  };
}
```

### 3. Use in Your Flake

```nix
{
  inputs.jd.url = "path:./johnny-mnemonix";

  outputs = { jd, ... }: {
    # Get name from ID
    name = jd.lib.jd.getName "11.01";  # → "ssh"

    # Get ID from name
    id = jd.lib.jd.getId "ssh";  # → "11.01"

    # Filter by type
    nixosItems = jd.lib.jd.byType "nixos";
  };
}
```

## Example Workflow: Adding a New Item

```bash
# 1. Edit the Nickel source
vim nickel/registry.ncl

# Add:
# "13.01" | contracts.JDItem = {
#   id = "13.01",
#   name = "monitoring",
# }

# 2. Regenerate
just generate

# 3. Verify
git diff lib/generated/registry.nix

# 4. Commit both files
git add nickel/registry.ncl lib/generated/registry.nix
git commit -m "Add monitoring item at 13.01"
```

## Testing Contract Validation

Try adding an **invalid** item to see contract enforcement:

```nickel
# In nickel/registry.ncl, add:
"11.01" | contracts.JDItem = {
  id = "99.99",  # WRONG! Doesn't match "11.01"
  name = "test",
}
```

Then run:
```bash
just generate
```

You'll get an error because the contract is violated!

## Available Commands

```bash
just                  # List all commands
just validate         # Check Nickel contracts
just generate         # Export Nickel → Nix
just check           # Run all checks (CI-ready)
just build           # Build the flake
just watch           # Auto-regenerate on changes
just fmt             # Format all files
just clean           # Remove generated files
just ci              # Run full CI pipeline locally
```

## Understanding the Files

| File | Purpose | Edit? |
|------|---------|-------|
| `nickel/*.ncl` | Source of truth with contracts | ✅ YES |
| `lib/generated/*.nix` | Generated from Nickel | ❌ NO (regenerate) |
| `justfile` | Task runner | ✅ YES (customize) |
| `flake.nix` | Nix flake (imports generated) | ✅ YES (customize) |

## The Key Insight

**Nickel contracts prevent invalid JD structures from being generated.**

You cannot create:
- Invalid ID formats
- Mismatched ID/name pairs
- Invalid category ranges
- Empty names
- Wrong types

The contracts **prove** the relationship between ID and name is correct!

## Next Steps

1. Read the full [README.md](README.md)
2. Explore `nickel/jd-contracts.ncl` to see all validation rules
3. Customize the areas in `nickel/hierarchy.ncl`
4. Add your own items to `nickel/registry.ncl`
5. Run `just watch` while developing

## Troubleshooting

**Q: `just: command not found`**
```bash
# Make sure you're in the dev shell
nix develop
```

**Q: Nickel errors**
```bash
# Check contract violations
just validate
```

**Q: Generated files out of sync**
```bash
just generate
git add lib/generated/*.nix
```

**Q: CI failing**
```bash
# Run CI checks locally
just ci
```
