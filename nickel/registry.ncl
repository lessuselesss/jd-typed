# JD Registry - Canonical ID↔Name mappings
# This is the source of truth for all JD addresses and their names
# Contract violations will be caught at export time!

let contracts = import "jd-contracts.ncl" in

# Canonical registry of all JD addresses
# The relationship between ID and name is ENFORCED by contracts
{
  # Area 10-19: Infrastructure
  "11.01" | contracts.JDItem = {
    id = "11.01",
    name = "ssh",
  },

  "11.02" | contracts.JDItem = {
    id = "11.02",
    name = "vim",
  },

  "11.03" | contracts.JDItem = {
    id = "11.03",
    name = "git",
  },

  "12.01" | contracts.JDItem = {
    id = "12.01",
    name = "database",
  },

  "12.02" | contracts.JDItem = {
    id = "12.02",
    name = "cache",
  },

  # Area 20-29: Documentation
  "21.01" | contracts.JDItem = {
    id = "21.01",
    name = "user-guide",
  },

  "21.02" | contracts.JDItem = {
    id = "21.02",
    name = "api-docs",
  },

  # Area 30-39: Development
  "31.01" | contracts.JDItem = {
    id = "31.01",
    name = "formatter",
  },

  "31.02" | contracts.JDItem = {
    id = "31.02",
    name = "linter",
  },

  # Examples of invalid entries that would FAIL at export time:
  #
  # "99.01" | contracts.JDItem = {
  #   id = "invalid",  # ERROR: doesn't match "99.01"
  #   name = "bad",
  # },
  #
  # "11.01" | contracts.JDItem = {
  #   id = "11.01",
  #   name = "",  # ERROR: name must be non-empty
  # },
}
