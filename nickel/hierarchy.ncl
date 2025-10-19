# JD Hierarchy - Full Johnny Decimal tree structure
# This defines the complete organizational hierarchy

let contracts = import "jd-contracts.ncl" in

{
  areas = {
    "10-19" | contracts.Area = {
      range = "10-19",
      name = "Infrastructure",
      start = 10,
      end = 19,

      categories = {
        "11" = {
          name = "Servers",
          description = "Server configurations and services",
        },

        "12" = {
          name = "Storage",
          description = "Databases and caching systems",
        },
      },
    },

    "20-29" | contracts.Area = {
      range = "20-29",
      name = "Documentation",
      start = 20,
      end = 29,

      categories = {
        "21" = {
          name = "Manuals",
          description = "User and API documentation",
        },
      },
    },

    "30-39" | contracts.Area = {
      range = "30-39",
      name = "Development",
      start = 30,
      end = 39,

      categories = {
        "31" = {
          name = "Tools",
          description = "Development tools and utilities",
        },
      },
    },
  },
}
