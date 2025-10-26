use context essentials2021
include shared-gdrive('dcic-2021', '1wyQZj_L0qqV9Ekgr9au6RX2iqt2Ga8Ep')
include gdrive-sheets
import math as MA

fun are-overseas-precints(row :: Row):
  doc: "filter-with predicate for keeping overseas-precints"
  row["region"] == "OAV"
end

fun remove-with(t :: Table, pred :: (Row -> Boolean)):
  doc: "removes predicate"
  fun negated-pred(row :: Row):
    doc: "negates predicate"
    not(pred(row))
  end

  filter-with(t, negated-pred)
end

fun isolate-area(tbl :: Table, area :: String) -> List<String>:
  doc: 'Returns all unique area column values'
  distinct(tbl.get-column(area))
end

fun overseas-vote-tally(table :: Table) -> Table:
  doc: "returns the total number of overseas votes garnered by each candidate"
  overseas = filter-with(table, are-overseas-precints)

  overseas-votes =
    table: candidate, votes
      row: "cayetano", sum(overseas, "cayetano")
      row: "escudero", sum(overseas, "escudero")
      row: "honasan", sum(overseas, "honasan")
      row: "marcos", sum(overseas, "marcos")
      row: "robredo", sum(overseas, "robredo")
      row: "trillanes", sum(overseas, "trillanes")
    end
  overseas-votes
end

fun domestic-voter-turnout-per-region(table :: Table) -> List<Table>:
  doc: "returns the percentage of actual votes with respect to the number of registered voters of each domestic region"
  domestic-precints = remove-with(table, are-overseas-precints)
  regions = isolate-area(domestic-precints, "region").sort()

  fun distinct-region(region :: String) -> Table:
    doc: "Retains rows matching given region"
    fun matching-regions(row :: Row) -> Boolean:
      doc: "filter-with predicate for keeping matching regions"
      row["region"] == region
    end

    filter-with(domestic-precints, matching-regions)
  end

  fun voter-turnout(region-tables :: Table) -> Table:
    doc: "Gets the percentage of actual votes with respect to the number of registered voters"
    percentage = sum(region-tables, "ballots-cast") / sum(region-tables, "registered-voters")
    region = region-tables.row-n(0)["region"]

    table: area, turnout
      row: region, percentage
    end
  end

  regions.map(distinct-region).map(voter-turnout)
end

fun overseas-voter-turnout-per-continent(table :: Table) -> List<Table>:
  doc: "returns the percentage of actual votes with respect to the number of registered voters of each continent"
  overseas = filter-with(table, are-overseas-precints)
  continents = isolate-area(overseas, "province").sort()

  fun distinct-continent(continent :: String) -> Table:
    doc: "Retains rows matching given province"
    fun matching-continents(row :: Row) -> Boolean:
      doc: "filter-with predicate for keeping matching province"
      row["province"] == continent
    end

    filter-with(overseas, matching-continents)
  end

  fun voter-turnout(continent-tables :: Table) -> Table:
    doc: "Gets the percentage of actual votes with respect to the number of registered voters"
    percentage = sum(continent-tables, "ballots-cast") / sum(continent-tables, "registered-voters")
    continent = continent-tables.row-n(0)["province"]

    table: area, turnout
      row: continent, percentage
    end
  end

  continents.map(distinct-continent).map(voter-turnout)
end

fun overseas-voter-turnout-per-country(table :: Table) -> List<Table>:
  doc: "returns the percentage of actual votes with respect to the number of registered voters of each foreign country"
  overseas = filter-with(table, are-overseas-precints)
  countries = isolate-area(overseas, "municipality").sort()

  fun distinct-countries(country :: String) -> Table:
    doc: "Retains rows matching given municipality"

    fun matching-countries(row :: Row) -> Boolean:
      doc: "filter-with predicate for keeping matching municipality"
      row["municipality"] == country
    end

    filter-with(overseas, matching-countries)
  end

  fun voter-turnout(country-tables :: Table) -> Table:
    doc: "Gets the percentage of actual votes with respect to the number of registered voters"
    percentage = sum(country-tables, "ballots-cast") / sum(country-tables, "registered-voters")
    country = country-tables.row-n(0)["municipality"]

    table: area, turnout
      row: country, percentage
    end
  end

  countries.map(distinct-countries).map(voter-turnout)
end

fun dominated-domestic-provinces(table :: Table, candidate :: String):
  doc: "returns all domestic provinces wherein a given candidate was able to get more than 50% of the total votes in that province"
  domestic-precints = remove-with(table, are-overseas-precints)
  provinces = isolate-area(domestic-precints, "province").sort()

  fun distinct-provinces(province :: String) -> Table:
    doc: "Retains rows matching given region"

    fun matching-provinces(row :: Row) -> Boolean:
      doc: "filter-with predicate for keeping matching regions"
      row["province"] == province
    end

    filter-with(domestic-precints, matching-provinces)
  end

  fun where-dominant(province-table :: Table):
    doc: "checks if the votes of a given candidate is more than 50% of the total votes in that province"
    candidate-votes = sum(province-table, candidate)
    total-votes = sum(province-table, "ballots-cast")

    if candidate-votes > (total-votes * 0.5):
      province-table.row-n(0)["province"]
    else:
      0
    end
  end

  dominated-provinces = provinces.map(distinct-provinces).map(where-dominant)
  remove(dominated-provinces, 0)
end

fun domestic-regions-won-by(table :: Table, candidate :: String):
  doc: "returns all domestic regions won by a given candidate"
  domestic-precints = remove-with(table, are-overseas-precints)
  regions = isolate-area(domestic-precints, "region").sort()

  fun distinct-provinces(region :: String) -> Table:
    doc: "Retains rows matching given region"

    fun matching-regions(row :: Row) -> Boolean:
      doc: "filter-with predicate for keeping matching regions"
      row["region"] == region
    end

    filter-with(domestic-precints, matching-regions)
  end

  fun where-dominant(region-table :: Table):
    doc: "checks all domestic region won by a given candidate"
    candidate-votes = sum(region-table, candidate)
    all-candidates-votes = [list: sum(region-table, "cayetano"), sum(region-table, "escudero"), sum(region-table, "honasan"), sum(region-table, "marcos"), sum(region-table, "robredo"), sum(region-table, "trillanes")]

    if MA.max(all-candidates-votes) == candidate-votes:
      region-table.row-n(0)["region"]
    else:
      0
    end
  end

  regions-won-by = regions.map(distinct-provinces).map(where-dominant)
  remove(regions-won-by, 0)
end

check:
  dataset-one = 
    load-table: region, province, municipality, barangay, clustered-precinct, cayetano, escudero, honasan, marcos, robredo, trillanes, registered-voters, ballots-cast, precincts, polling-center, timestamp
      source: load-spreadsheet("12ehu9d2nzvgUN2Uy6Bu0h1-x4MaowCZXDXh5pQY7Uac").sheet-by-name("sample_1", true)
    end

  dataset-two = 
    load-table: region, province, municipality, barangay, clustered-precinct, cayetano, escudero, honasan, marcos, robredo, trillanes, registered-voters, ballots-cast, precincts, polling-center, timestamp
      source: load-spreadsheet("1o0DQ4F0uJqxb97novC3yVDIDnZetgFwxc9tcBXEA3bw").sheet-by-name("sample_2", true)
    end

  #1a
  overseas-vote-tally(dataset-one) is
  table: candidate,    votes
    row: "cayetano",   1673
    row: "escudero",   160
    row: "honasan",    36    
    row: "marcos",     2476
    row: "robredo",    764
    row: "trillanes",  34
  end
  overseas-vote-tally(dataset-two) is
  table: candidate,    votes
    row: "cayetano",   1180
    row: "escudero",   121
    row: "honasan",    16   
    row: "marcos",     1895
    row: "robredo",    728
    row: "trillanes",  21
  end

  #1b
  #pie-chart(overseas-vote-tally(dataset-one), "candidate", "votes")

  #2a
  domestic-voter-turnout-per-region(dataset-one) is [list:
    table: area,             turnout
      row: "ARMM",           9896/12273
    end,
    table: area,             turnout
      row: "CAR",            10542/12145
    end,
    table: area,             turnout
      row: "NCR",            49858/63631
    end,
    table: area,             turnout
      row: "NIR",            23244/27574
    end,
    table: area,             turnout
      row: "REGION I",       24223/28049
    end,
    table: area,             turnout
      row: "REGION II",      17287/21077
    end, 
    table: area,             turnout
      row: "REGION III",     55863/67675
    end,
    table: area,             turnout
      row: "REGION IV-A",    62201/79617
    end,
    table: area,             turnout
      row: "REGION IV-B",    12617/15296
    end,
    table: area,             turnout
      row: "REGION IX",      15725/20556
    end,
    table: area,             turnout
      row: "REGION V",       25248/29733
    end,
    table: area,             turnout
      row: "REGION VI",      22888/27079
    end,   
    table: area,             turnout
      row: "REGION VII",     23815/27994
    end,
    table: area,             turnout
      row: "REGION VIII",    23124/26993
    end,   
    table: area,             turnout
      row: "REGION X",       16427/20532
    end,      
    table: area,             turnout
      row: "REGION XI",      26211/32205
    end,     
    table: area,             turnout
      row: "REGION XII",     13357/16582
    end,     
    table: area,             turnout
      row: "REGION XIII",    12282/14578
    end]
  domestic-voter-turnout-per-region(dataset-two) is [list: 
    table: area,             turnout
      row: "ARMM",           12004/15154
    end,
    table: area,             turnout
      row: "CAR",            6431/7737
    end,
    table: area,             turnout
      row: "NCR",            48970/62487
    end,
    table: area,             turnout
      row: "NIR",            19810/23501
    end,
    table: area,             turnout
      row: "REGION I",       10473/12226
    end,
    table: area,             turnout
      row: "REGION II",      14668/17747
    end,
    table: area,             turnout
      row: "REGION III",     53209/64578
    end,
    table: area,             turnout
      row: "REGION IV-A",    54131/68904
    end,
    table: area,             turnout
      row: "REGION IV-B",    9806/12189
    end,
    table: area,             turnout
      row: "REGION IX",      12988/16686
    end,
    table: area,             turnout
      row: "REGION V",       12140/14283
    end,
    table: area,             turnout
      row: "REGION VI",      19701/23118
    end,
    table: area,             turnout
      row: "REGION VII",     37319/43407
    end,
    table: area,             turnout
      row: "REGION VIII",    22969/26653
    end,
    table: area,             turnout
      row: "REGION X",       22655/27267
    end,
    table: area,             turnout
      row: "REGION XI",      10507/12828
    end,
    table: area,             turnout
      row: "REGION XII",     9660/11923
    end,
    table: area,             turnout
      row: "REGION XIII",    14710/17293
    end]

  #2b
  overseas-voter-turnout-per-continent(dataset-one) is [list:
    table: area,                         turnout
      row: "ASIA",                       4000/6000
    end,
    table: area,                         turnout
      row: "EUROPE",                     0.208
    end,
    table: area,                         turnout
      row: "MIDDLE EAST AND AFRICAS",    1000/1002
    end,
    table: area,                         turnout
      row: "NORTH AND LATIN AMERICA",    0
    end]
  overseas-voter-turnout-per-continent(dataset-two) is [list:
    table: area,                         turnout
      row: "ASIA",                       1997/3000
    end,
    table: area,                         turnout
      row: "EUROPE",                     0/1000
    end,
    table: area,                         turnout
      row: "MIDDLE EAST AND AFRICAS",    1999/4000
    end]

  #2c
  overseas-voter-turnout-per-country(dataset-one) is [list:
    table: area,                          turnout
      row: "ITALY",                       0.208
    end,
    table: area,                          turnout
      row: "PEOPLES REPUBLIC OF CHINA",   2000/3000
    end,
    table: area,                          turnout
      row: "REPUBLIC OF LEBANON",         1
    end,
    table: area,                          turnout
      row: "REPUBLIC OF SINGAPORE",       2000/3000
    end,
    table: area,                          turnout
      row: "STATE OF QATAR",              0
    end,
    table: area,                          turnout
      row: "WASHINGTON D.C. PE",          0
    end]
  overseas-voter-turnout-per-country(dataset-two) is [list:
    table: area,                          turnout
      row: "ITALY",                       0
    end,    
    table: area,                          turnout
      row: "KINGDOM OF BAHRAIN",          1000/2000
    end,
    table: area,                          turnout
      row: "PEOPLES REPUBLIC OF CHINA",   1000/2000
    end,
    table: area,                          turnout
      row: "REPUBLIC OF SINGAPORE",       997/1000
    end,
    table: area,                          turnout
      row: "STATE OF QATAR",              999/2000
    end]

  #3a
  dominated-domestic-provinces(dataset-one, "cayetano") is [list: "DAVAO DEL SUR", "TAGUIG - PATEROS"]
  dominated-domestic-provinces(dataset-one, "honasan") is [list: ]

  #3b
  domestic-regions-won-by(dataset-one, "marcos") is [list: "CAR", "NCR", "REGION I", "REGION II", "REGION III", "REGION VIII"]
  domestic-regions-won-by(dataset-one, "robredo") is [list: "ARMM", "NIR", "REGION IV-A", "REGION IV-B", "REGION IX", "REGION V", "REGION VI", "REGION VII", "REGION X", "REGION XII", "REGION XIII"]
end