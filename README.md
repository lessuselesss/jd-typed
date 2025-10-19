# Johnny Decimal Typed System

A type-safe Johnny Decimal organizational system with contract validation using Nickel.

## Features

- ✅ **Contract-validated** JD addresses (enforced at export time)
- ✅ **Proven ID↔Name relationships** (invalid pairs cannot be constructed)
- ✅ **Type-tagged items** for transformation tracking
- ✅ **Generated Nix** from Nickel specs (committed to git)
- ✅ **CI checks** ensure generated files stay in sync

## Quick Start

```bash
# Enter development environment
nix develop

# See available commands
just help

# Validate Nickel contracts
just validate

# Generate Nix from Nickel
just generate

# Run all checks
just check

# Build
just build
```

## Project Structure

```
jd-typed/
├── nickel/              # Source of truth (Nickel with contracts)
│   ├── jd-contracts.ncl # Validation rules for JD system
│   ├── registry.ncl     # Canonical ID↔Name mappings
│   ├── hierarchy.ncl    # Area/Category structure
│   └── types.ncl        # Type-tagged items
├── lib/
│   └── generated/       # Generated Nix files (committed)
│       ├── registry.nix
│       ├── hierarchy.nix
│       └── types.nix
├── justfile             # Task runner (replaces Makefile)
└── flake.nix           # Imports generated Nix files
```

## The ID↔Name Relationship

In the Nickel specs, the relationship between JD addresses and names is **enforced by contracts**:

```nickel
# This is VALID:
"11.01" | contracts.JDItem = {
  id = "11.01",
  name = "ssh",
}

# This WILL NOT EXPORT (contract violation):
"11.01" | contracts.JDItem = {
  id = "99.99",  # ERROR: doesn't match "11.01"
  name = "ssh",
}
```

The contracts validate:
- ✅ ID format matches `XX.YY`
- ✅ Category is within area range
- ✅ Item number is valid (00-99)
- ✅ Names are non-empty
- ✅ Types are valid enum values

**This means invalid JD structures cannot be generated!**

## Workflow

### Making Changes

```bash
# 1. Edit Nickel specs
vim nickel/registry.ncl

# 2. Validate contracts
just validate

# 3. Regenerate Nix
just generate

# 4. Commit the generated files
git add lib/generated/*.nix
git commit -m "Add new JD item"
```

### Adding a New Item

```nickel
# In nickel/registry.ncl, add:
"13.01" | contracts.JDItem = {
  id = "13.01",
  name = "monitoring",
}
```

Then regenerate:
```bash
just generate
```

### Checking Everything

```bash
# Run all checks (like CI does)
just check

# Or individual checks
just validate         # Typecheck Nickel
just check-generated  # Ensure Nix is up to date
```

## Using the Library

```nix
{
  inputs.jd-typed.url = "github:yourname/jd-typed";

  outputs = { self, jd-typed }: {
    # Use the generated registry
    example = jd-typed.lib.jd.getName "11.01";  # → "ssh"

    # Get all nixos items
    nixosItems = jd-typed.lib.jd.byType "nixos";

    # List all areas
    areas = jd-typed.lib.jd.allAreas;
  };
}
```

## Why Nickel + Nix?

| Aspect | Approach |
|--------|----------|
| **Contracts** | Nickel enforces JD rules |
| **Generation** | `nickel export` produces Nix |
| **Distribution** | Generated Nix is committed |
| **Validation** | CI checks files are in sync |
| **Usage** | Pure Nix (no Nickel dependency) |

**Benefits:**
- ✅ Type safety where you define (Nickel)
- ✅ Zero runtime overhead (pure Nix)
- ✅ No Nickel required for users
- ✅ Provably correct ID↔Name pairs

## Development

```bash
# Watch for changes and auto-regenerate
just watch

# Format all files
just fmt

# Run CI locally
just ci
```

## CI/CD

The GitHub Actions workflow:
1. ✅ Validates Nickel contracts
2. ✅ Checks generated files are up to date
3. ✅ Runs `nix flake check`
4. ✅ Builds the flake

## FAQ

**Q: Why commit generated files?**
A: So users don't need Nickel installed. They just use pure Nix.

**Q: What if generated files get out of sync?**
A: CI will fail. Run `just generate` to fix.

**Q: Can I edit the generated .nix files?**
A: No! They'll be overwritten. Edit the Nickel sources instead.

**Q: How do I add a new JD item?**
A: Edit the Nickel files, run `just generate`, commit both.

## License

MIT
