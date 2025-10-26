use context essentials2021
include math

type RebateScheme = {
  cut-per-level :: List<Number>,
  min-spent :: Number,
}

type Products = {
  whitening :: Number,
  supplement :: Number,
  lipstick :: Number,
}

data Member:
  | member-info(
      name :: String,
      direct-referrals :: List<Member>,
      bought :: Products,
      sold :: Products
      )
end

type Organization = {
  members :: Member,
  prices :: Products,
  rebate-scheme :: RebateScheme,
}

data Status:
  | rockstar(level :: Number)
  | loser
  | nondescript
end

data LabeledMember:
  | labeled-member-info(
      name :: String,
      direct-referrals :: List<LabeledMember>,
      bought :: Products,
      sold :: Products,
      status :: Status
      )
end

fun bought-total(org-1 :: Organization, mem-2 :: Member) -> Number:
  doc: "Gets the total cost of all products bought by the member from the organization"
  (mem-2.bought.whitening * org-1.prices.whitening) + 
  (mem-2.bought.supplement * org-1.prices.supplement) + 
  (mem-2.bought.lipstick * org-1.prices.lipstick)
end

# Item 1: Earning Through Downlines
fun get-individual-net-profit(org :: Organization, name-to-find :: String) -> Option<Number>:
  doc: "Returns the net profit earned by a member"
  
  fun is-member(mem-list :: List):
    doc: "Filters 'name-to-find' in the list of direct referrals. Returns 'none' if not found"
    cases (List) mem-list:
      | empty             => none
      | link(first, rest) =>
        cases (List) rest:
          | empty =>
            if first == none:
              none
            else:
              if first.name == name-to-find:
                first
              else:
                is-member(rest)
              end
            end
          | link(_, _) =>
            if first == none:
              is-member(rest)
            else:
              if first.name == name-to-find:
                first
              else:
                is-member(rest)
              end
            end
        end
    end
  end

  fun is-root-name(root :: Member):
    doc: "Searches for 'name-to-find' in each member and its direct referrals"
    if root.name == name-to-find:
      root
    else:
      is-member(root.direct-referrals.map(is-root-name))
    end
  end

  fun sales-total(mem-1 :: Member) -> Number:
    doc: "Gets the total sales of the member from selling products to consumers"
    2 * (
      (mem-1.sold.whitening * org.prices.whitening) + 
      (mem-1.sold.supplement * org.prices.supplement) + 
      (mem-1.sold.lipstick * org.prices.lipstick)
      )
  end

  fun get-dr(drs :: Member):
    doc: "Gets the member's list of direct referrals"
    drs.direct-referrals
  end

  fun check-if-empty(drs-list-1 :: List) -> List:
    doc: "Returns the direct referrals of the direct referrals"
    cases (List) drs-list-1:
      | empty      => [list: ]
      | link(_, _) => drs-list-1.map(get-dr)
    end
  end

  fun filter-empty(drs-list-2 :: List, list-so-far :: List) -> List:
    doc: "Appends the list of list of direct referrals in a single list"
    cases (List) drs-list-2:
      | empty             => list-so-far
      | link(first, rest) => filter-empty(rest, list-so-far.append(first))
    end
  end

  fun rebate-total(level-1-dr, level-2-dr, level-3-dr, level-4-dr):
    doc: "Gets the total rebate amount from all downline purchases of the member"
    total-bought-1 = sum(level-1-dr.map(bought-total(org, _)))
    total-bought-2 = sum(level-2-dr.map(bought-total(org, _)))
    total-bought-3 = sum(level-3-dr.map(bought-total(org, _)))
    total-bought-4 = sum(level-4-dr.map(bought-total(org, _)))

    if org.rebate-scheme.cut-per-level.length() == 4:
      (total-bought-1 * org.rebate-scheme.cut-per-level.get(0)) + 
      (total-bought-2 * org.rebate-scheme.cut-per-level.get(1)) + 
      (total-bought-3 * org.rebate-scheme.cut-per-level.get(2)) + 
      (total-bought-4 * org.rebate-scheme.cut-per-level.get(3))
    else if org.rebate-scheme.cut-per-level.length() == 3:
      (total-bought-1 * org.rebate-scheme.cut-per-level.get(0)) + 
      (total-bought-2 * org.rebate-scheme.cut-per-level.get(1)) + 
      (total-bought-3 * org.rebate-scheme.cut-per-level.get(2))
    else if org.rebate-scheme.cut-per-level.length() == 2:
      (total-bought-1 * org.rebate-scheme.cut-per-level.get(0)) + 
      (total-bought-2 * org.rebate-scheme.cut-per-level.get(1))
    else if org.rebate-scheme.cut-per-level.length() == 1:
      (total-bought-1 * org.rebate-scheme.cut-per-level.get(0))
    else:
      0
    end
  end

  fun compute-net-profit(sales :: Number, rebate :: Number, bought :: Number) -> Option<Number>:
    doc: "Returns the net profit earned by the member"
    if bought >= org.rebate-scheme.min-spent:
      some((sales + rebate) - bought)
    else:
      some(sales - bought)
    end
  end

  fun is-member-found(mem):
    doc: "Checks if the member is in the organization"
    if mem == none:
      none
    else:
      total-sales = sales-total(mem)
      total-bought = bought-total(org, mem)
      dr-level-1 = get-dr(mem)
      dr-level-2 = filter-empty(check-if-empty(dr-level-1), [list: ])
      dr-level-3 = filter-empty(check-if-empty(dr-level-2), [list: ])
      dr-level-4 = filter-empty(check-if-empty(dr-level-3), [list: ])
      total-rebate = rebate-total(dr-level-1, dr-level-2, dr-level-3, dr-level-4)
      compute-net-profit(total-sales, total-rebate, total-bought)
    end
  end

  found-mem = is-root-name(org.members)
  is-member-found(found-mem)
end

check:
  test-prices = {
    whitening: 2700,
    supplement: 2900,
    lipstick: 600,
  }

  test-rebate-scheme = {
    cut-per-level: [list: 0.03, 0.03, 0.02, 0.02],
    min-spent: 2000
  }

  two-level-aa = member-info('AA', [list: ], {
      whitening: 10,
      supplement: 10,
      lipstick: 10,
    }, {
      whitening: 10,
      supplement: 10,
      lipstick: 10,
    })

  two-level-ab = member-info('AB', [list: ], {
      whitening: 0,
      supplement: 0,
      lipstick: 0,
    }, {
      whitening: 0,
      supplement: 0,
      lipstick: 0,
    })

  two-level-ac = member-info('AC', [list: ], {
      whitening: 2,
      supplement: 2,
      lipstick: 2,
    }, {
      whitening: 1,
      supplement: 1,
      lipstick: 1,
    })

  two-level-a = member-info('A', [list: two-level-aa, two-level-ab, two-level-ac], {
      whitening: 10,
      supplement: 0,
      lipstick: 15,
    }, {
      whitening: 3,
      supplement: 0,
      lipstick: 15,
    })

  two-level-org = {
    members: two-level-a,
    prices: test-prices,
    rebate-scheme: test-rebate-scheme
  }

  get-individual-net-profit(two-level-org, 'Fake Person') is none

  #|
     Sold: Php34200
     • 3 whitening @ Php5400 = 16200
     • 15 lipstick @ Php1200 = 18000

     Rebate: Php2232
     • From AA (3%): Php1860 (Php62000 * 3%)

     • From AB (3%): Php0

     • From AC (3%): Php372 (Php12400 * 3%)

     Bought: Php36000
     • 10 whitening @ Php2700 = 27000
     • 15 lipstick @ Php600 = 9000

     Net: Php432
  |#
  get-individual-net-profit(two-level-org, 'A') is some(432)

  #|
     Sold: Php124000
     • 10 whitening @ Php5400 = 54000
     • 10 supplement @ Php5800 = 58000
     • 10 lipstick @ Php1200 = 12000

     Rebate: 0

     Bought: Php62000
     • 10 whitening @ Php2700 = 27000
     • 10 supplement @ Php2900 = 29000
     • 10 lipstick @ Php600 = 6000

     Net: Php62000
  |#
  get-individual-net-profit(two-level-org, 'AA') is some(62000)

  get-individual-net-profit(two-level-org, 'AB') is some(0)

  #|
     Sold: Php12400
     • 1 whitening @ Php5400 = 5400
     • 1 supplement @ Php5800 = 5800
     • 1 lipstick @ Php1200 = 1200

     Rebate: 0

     Bought: Php12400
     • 2 whitening @ Php2700 = 5400
     • 2 supplement @ Php2900 = 5800
     • 2 lipstick @ Php600 = 1200

     Net: Php0
  |#
  get-individual-net-profit(two-level-org, 'AC') is some(0)
end

# Item 2: Status Symbols
fun tag-with-status(org :: Organization) -> LabeledMember:
  doc: "Returns a LabeledMember with the status field"
  fun total-dr(mem-6 :: Member) -> Number:
    doc: "Gets the total number of direct referrals"
    cases (List<Member>) mem-6.direct-referrals:
      | empty             => 0
      | link(first, rest) => mem-6.direct-referrals.length() + sum(mem-6.direct-referrals.map(total-dr))
    end
  end

  fun level(mem-5 :: Member) -> Number: 
    doc: "Returns the associated rockstar level that corresponds to every 10 members in the member's downline"
    1 + num-floor(total-dr(mem-5) / 10)
  end

  fun member-status(mem-4 :: Member) -> Status:
    doc: "Returns the status of a member"
    mem-total-bought = bought-total(org, mem-4)
    mem-net-profit = get-individual-net-profit(org, mem-4.name)

    cases (Option<Number>) mem-net-profit:
      | none        => none
      | some(value) => 
        if value == 0:
          nondescript
        else if value >= (3 * mem-total-bought):
          rockstar(level(mem-4))
        else if value < 0:
          loser
        else:
          nondescript
        end
    end
  end

  fun to-labeled-member(mem-3 :: Member) -> LabeledMember:
    doc: "Creates LabeledMembers from Member"
    labeled-member-info(
      mem-3.name,
      mem-3.direct-referrals.map(to-labeled-member),
      mem-3.bought,
      mem-3.sold,
      member-status(mem-3)
      )
  end

  to-labeled-member(org.members)
end

check:
  given-prices = {
    whitening: 300,
    supplement: 200,
    lipstick: 100,
  }

  given-rebate-scheme = {
    cut-per-level: [list: 0, 0.25],
    min-spent: 100
  }

  zero = {
    whitening: 0,
    supplement: 0,
    lipstick: 0,
  }

  one-lipstick = zero.{lipstick: 1}

  large-stock = {
    whitening: 1000,
    supplement: 1000,
    lipstick: 1000,
  }

  aaha = member-info('AAHA', [list: ], zero, zero)
  labeled-aaha = labeled-member-info('AAHA', [list: ], zero, zero, nondescript)

  aah = member-info('AAH', [list: aaha], one-lipstick, zero)
  labeled-aah = labeled-member-info('AAH', [list: labeled-aaha], one-lipstick, zero, loser)

  aag = member-info('AAG', [list: ], one-lipstick, zero)
  labeled-aag = labeled-member-info('AAG', [list: ], one-lipstick, zero, loser)

  aaf = member-info('AAF', [list: ], one-lipstick, zero)
  labeled-aaf = labeled-member-info('AAF', [list: ], one-lipstick, zero, loser)

  aae = member-info('AAE', [list: ], one-lipstick, zero)
  labeled-aae = labeled-member-info('AAE', [list: ], one-lipstick, zero, loser)

  aad = member-info('AAD', [list: ], zero, zero)
  labeled-aad = labeled-member-info('AAD', [list: ], zero, zero, nondescript)

  aac = member-info('AAC', [list: ], zero, zero)
  labeled-aac = labeled-member-info('AAC', [list: ], zero, zero, nondescript)

  aab = member-info('AAB', [list: ], zero, zero)
  labeled-aab = labeled-member-info('AAB', [list: ], zero, zero, nondescript)

  aaa = member-info('AAA', [list: ], large-stock, large-stock)
  labeled-aaa = labeled-member-info('AAA', [list: ], large-stock, large-stock, nondescript)

  aa = member-info('AA', [list: aaa, aab, aac, aad, aae, aaf, aag, aah], one-lipstick, one-lipstick)
  labeled-aa = labeled-member-info('AA', [list:
      labeled-aaa, labeled-aab, labeled-aac, labeled-aad, labeled-aae, labeled-aaf, labeled-aag, labeled-aah
    ], one-lipstick, one-lipstick, nondescript)

  a = member-info('A', [list: aa], one-lipstick, one-lipstick)
  labeled-a = labeled-member-info('A', [list: labeled-aa], one-lipstick, one-lipstick, rockstar(2))

  org = {
    members: a,
    prices: given-prices,
    rebate-scheme: given-rebate-scheme
  }

  tag-with-status(org) is labeled-a
end

# Item 3 (Extra Credit): Bird's-Eye View
fun get-losing-status(org :: Organization) -> {Number; Number; Number}:
  doc: "Returns a three-element tuple containing [1] number of members in org with net profit less than zero, [2] total Number of members in org, and [3] the first element divided by the second element"
  fun losing-money(labeled-mem :: LabeledMember) -> Number:
    doc: "Returns the total number of LabeledMember with 'loser' status"
    if labeled-mem.status == loser:
      1 + sum(labeled-mem.direct-referrals.map(losing-money))
    else:
      sum(labeled-mem.direct-referrals.map(losing-money))
    end
  end
  
  fun members-total(mem-7 :: Member) -> Number:
    doc: "Returns the total number of members in the organization"
    1 + sum(mem-7.direct-referrals.map(members-total))
  end
  
  total-losers = losing-money(tag-with-status(org))
  total-members = members-total(org.members)
  
  {total-losers; total-members; total-losers / total-members}
end

check:
  given-prices = {
    whitening: 300,
    supplement: 200,
    lipstick: 100,
  }

  given-rebate-scheme = {
    cut-per-level: [list: 0, 0.25],
    min-spent: 100
  }

  zero = {
    whitening: 0,
    supplement: 0,
    lipstick: 0,
  }

  one-lipstick = zero.{lipstick: 1}

  large-stock = {
    whitening: 1000,
    supplement: 1000,
    lipstick: 1000,
  }

  aaha = member-info('AAHA', [list: ], zero, zero)
  aah = member-info('AAH', [list: aaha], one-lipstick, zero)
  aag = member-info('AAG', [list: ], one-lipstick, zero)
  aaf = member-info('AAF', [list: ], one-lipstick, zero)
  aae = member-info('AAE', [list: ], one-lipstick, zero)
  aad = member-info('AAD', [list: ], zero, zero)
  aac = member-info('AAC', [list: ], zero, zero)
  aab = member-info('AAB', [list: ], zero, zero)
  aaa = member-info('AAA', [list: ], large-stock, large-stock)
  aa = member-info('AA', [list: aaa, aab, aac, aad, aae, aaf, aag, aah], one-lipstick, one-lipstick)
  a = member-info('A', [list: aa], one-lipstick, one-lipstick)

  org = {
    members: a,
    prices: given-prices,
    rebate-scheme: given-rebate-scheme
  }

  get-losing-status(org) is {4; 11; 4/11}
end