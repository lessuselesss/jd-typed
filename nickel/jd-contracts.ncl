# JD Contracts - Validation rules for Johnny Decimal system
# These contracts enforce the JD organizational rules

{
  # Contract: Valid JD address format (XX.YY)
  JDAddressFormat = std.contract.from_predicate (fun id =>
    std.string.is_match "^[0-9]{2}\\.[0-9]{2}$" id
  ),

  # Contract: Valid area range (XX-YY format)
  AreaRangeFormat = std.contract.from_predicate (fun range =>
    std.string.is_match "^[0-9]{2}-[0-9]{2}$" range
  ),

  # Contract: Category number is within area range
  CategoryInRange = fun areaStart areaEnd =>
    std.contract.from_predicate (fun category =>
      category >= areaStart && category <= areaEnd
    ),

  # Contract: Item number is valid (00-99)
  ValidItem = std.contract.from_predicate (fun item =>
    item >= 0 && item < 100
  ),

  # Contract: JD Address structure
  JDAddress = {
    category | Number,
    item | Number,

    # Ensure category is 2 digits
    _ | std.contract.from_predicate (fun addr =>
      addr.category >= 10 && addr.category < 100
    ),

    # Ensure item is valid
    _ | std.contract.from_predicate (fun addr =>
      addr.item >= 0 && addr.item < 100
    ),
  },

  # Contract: Named JD Item (ID + Name)
  JDItem = {
    id | String,
    name | String,

    # ID must match JD format
    _ | std.contract.from_predicate (fun item =>
      std.string.is_match "^[0-9]{2}\\.[0-9]{2}$" item.id
    ),

    # Name must be non-empty
    _ | std.contract.from_predicate (fun item =>
      std.string.length item.name > 0
    ),
  },

  # Contract: Typed JD Item (with __type discriminator)
  TypedJDItem = {
    id | String,
    name | String,
    __type | [| 'nixos, 'home, 'darwin, 'typst, 'package |],

    # ID must match JD format
    _ | std.contract.from_predicate (fun item =>
      std.string.is_match "^[0-9]{2}\\.[0-9]{2}$" item.id
    ),
  },

  # Contract: Area definition
  Area = {
    range | String,
    name | String,
    start | Number,
    end | Number,

    # Range format must be valid
    _ | std.contract.from_predicate (fun area =>
      std.string.is_match "^[0-9]{2}-[0-9]{2}$" area.range
    ),

    # Start must be less than end
    _ | std.contract.from_predicate (fun area =>
      area.start < area.end
    ),

    # Start and end must match range string
    _ | std.contract.from_predicate (fun area =>
      let parts = std.string.split "-" area.range in
      let rangeStart = std.number.from_string (std.array.at 0 parts) in
      let rangeEnd = std.number.from_string (std.array.at 1 parts) in
      rangeStart == area.start && rangeEnd == area.end
    ),
  },
}
