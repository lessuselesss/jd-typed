# JD Types - Type-tagged items with validated structures

let contracts = import "jd-contracts.ncl" in

# Items with type discriminators for transformation
{
  "11.01" | contracts.TypedJDItem = {
    id = "11.01",
    name = "ssh",
    __type = 'nixos,
  },

  "11.02" | contracts.TypedJDItem = {
    id = "11.02",
    name = "vim",
    __type = 'home,
  },

  "11.03" | contracts.TypedJDItem = {
    id = "11.03",
    name = "git",
    __type = 'home,
  },

  "12.01" | contracts.TypedJDItem = {
    id = "12.01",
    name = "database",
    __type = 'nixos,
  },

  "12.02" | contracts.TypedJDItem = {
    id = "12.02",
    name = "cache",
    __type = 'nixos,
  },

  "21.01" | contracts.TypedJDItem = {
    id = "21.01",
    name = "user-guide",
    __type = 'typst,
  },

  "21.02" | contracts.TypedJDItem = {
    id = "21.02",
    name = "api-docs",
    __type = 'typst,
  },

  "31.01" | contracts.TypedJDItem = {
    id = "31.01",
    name = "formatter",
    __type = 'package,
  },

  "31.02" | contracts.TypedJDItem = {
    id = "31.02",
    name = "linter",
    __type = 'package,
  },
}
