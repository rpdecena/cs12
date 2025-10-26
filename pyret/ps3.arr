use context essentials2021
include shared-gdrive('dcic-2021', '1wyQZj_L0qqV9Ekgr9au6RX2iqt2Ga8Ep')
include gdrive-sheets

#1
   fun burger(n :: Number) -> Image:
  width = 60 + (10 * (n - 1))
  bun = rectangle(width, 15, "solid", "navajo-white")
  cheese = rectangle(width, 10, "solid", "yellow")
  lettuce = rectangle(width, 10, "solid", "green")
  patty = rectangle(width, 10, "solid", "brown")

  if n == 1:
    above(bun, 
      above(cheese, 
        above(patty, 
          above(lettuce, 
            bun))))
  else:
    above(bun, 
      above(cheese, 
        above(patty, 
          above(burger(n - 1),
            above(lettuce, 
              bun)))))
  end
   end

   check:
  bun = lam(width): rectangle(width, 15, "solid", "navajo-white") end
  cheese = lam(width): rectangle(width, 10, "solid", "yellow") end
  lettuce = lam(width): rectangle(width, 10, "solid", "green") end
  patty = lam(width): rectangle(width, 10, "solid", "brown") end

  burger-1 = above(bun(60), above(cheese(60), above(patty(60), above(lettuce(60), bun(60)))))
  burger-2 = above(bun(70), above(cheese(70), above(patty(70), above(above(burger-1, lettuce(70)), bun(70)))))
  burger-3 = above(bun(80), above(cheese(80), above(patty(80), above(above(burger-2, lettuce(80)), bun(80)))))

  burger(1) is burger-1
  burger(2) is burger-2
  burger(3) is burger-3
   end

#2
   fun is-prime(n :: Number) -> Boolean:
  fun helper(dividend :: Number, divisor :: Number) -> Boolean:
    if dividend == 2:
      true
    else:
      if divisor == 2:
        if num-modulo(dividend, divisor) == 0:
          false
        else:
          true
        end
      else:
        if num-modulo(dividend, divisor) == 0:
          false
        else:
          helper(dividend, divisor - 1)
        end
      end
    end
  end

  helper(n, n - 1)
   end

   check:
  is-prime(2) is true
  is-prime(3) is true
  is-prime(4) is false
   end

#3
fun group-by(lst :: List<String>, get-group-name :: (String -> String)) -> List<List<String>>:
  group-names = lst.map(get-group-name)
  unique-group-names = distinct(group-names).sort()

  fun is-equal(compared-to :: String, is-compared :: List<String>, list-index :: Number, list-so-far :: List<String>) -> List<String>:
    cases (List) is-compared:
      | empty             => list-so-far.sort()
      | link(first, rest) =>
        if first == compared-to:
          is-equal(compared-to, rest, list-index + 1, list-so-far.append([list: lst.get(list-index)]))
        else:
          is-equal(compared-to, rest, list-index + 1, list-so-far)
        end
    end
  end

  fun output(cumulative-list :: List<String>, unique-index :: Number) -> List<String>:
    if unique-index == unique-group-names.length():
      cumulative-list
    else:
      output(cumulative-list.append([list: is-equal(unique-group-names.get(unique-index), group-names, 0, [list: ])]), unique-index + 1)
    end
  end

  output([list: ], 0)
end

check:
  fun get-first-word(name :: String) -> String:
    string-split(name, ' ').get(0)
  end

  fun get-penultimate-letter(name :: String) -> String:
    string-char-at(name, string-length(name) - 2)
  end

  input-1 = [list: 'Uchida Maaya', 'Enoki Junya', 'Amamiya Sora', 'Uchida Yuuma']
  output-1a = [list: [list: 'Amamiya Sora'], [list: 'Enoki Junya'], [list: 'Uchida Maaya', 'Uchida Yuuma']]
  output-1b = [list: [list: "Uchida Yuuma"], [list: "Amamiya Sora"], [list: "Enoki Junya", "Uchida Maaya"]]

  input-2 = [list: 'Tsuda Minami', 'Tsuda Kenjirou']
  output-2a = [list: [list: 'Tsuda Kenjirou', 'Tsuda Minami']]
  output-2b = [list: [list: "Tsuda Minami"], [list: "Tsuda Kenjirou"]]

  input-3 = [list: 'Umehara Yuuichirou']
  output-3a = [list: [list: 'Umehara Yuuichirou']]
  output-3b = [list: [list: 'Umehara Yuuichirou']]

  group-by(input-1, get-first-word) is output-1a
  group-by(input-2, get-first-word) is output-2a
  group-by(input-3, get-first-word) is output-3a

  group-by(input-1, get-penultimate-letter) is output-1b
  group-by(input-2, get-penultimate-letter) is output-2b
  group-by(input-3, get-penultimate-letter) is output-3b
end

#4
   data JsonObject:
  | json-null
  | json-bool(bool :: Boolean)
  | json-num(n :: Number)
  | json-str(str :: String)
  | json-list(lst :: List<JsonObject>)
  | json-pairs(pairs :: List<{String; JsonObject}>)
   end

   fun print-json(json :: JsonObject) -> String:
  fun list-output(l :: List, list-so-far :: List) -> List:
    cases (List) l:
      | empty             => list-so-far
      | link(first, rest) =>
        cases (JsonObject) first:
          | json-null                                            => list-output(rest, list-so-far.append([list: 'null']))
          | json-bool(list-bool :: Boolean)                      => list-output(rest, list-so-far.append([list: tostring(list-bool)]))
          | json-num(list-n :: Number)                           => list-output(rest, list-so-far.append([list: num-to-string(list-n)]))
          | json-str(list-str :: String)                         => list-output(rest, list-so-far.append([list: '"' + list-str + '"']))
          | json-list(list-lst :: List<JsonObject>)              => list-output(rest, list-so-far.append([list: '[' + list-output(list-lst, [list: ]).join-str(", ") + ']']))
          | json-pairs(list-pairs :: List<{String; JsonObject}>) => list-output(rest, list-so-far.append([list: print-json(json-pairs(list-pairs))]))
        end
    end
  end

  fun pair-output(p :: List<{String; JsonObject}>, pair-so-far :: List) -> List:
    cases (List) p:
      | empty             => pair-so-far
      | link(first, rest) => 
        pair-type = '"' + first.{0} + '"' + ': '
        pair-value = print-json(first.{1})
        pair-output(rest, pair-so-far.append([list: pair-type + pair-value]))
    end
  end

  cases (JsonObject) json:
    | json-null                                       => 'null'
    | json-bool(bool :: Boolean)                      => tostring(bool)
    | json-num(n :: Number)                           => num-to-string(n)
    | json-str(str :: String)                         => '"' + str + '"'
    | json-list(lst :: List<JsonObject>)              => '[' + list-output(lst, [list: ]).join-str(', ') + ']'
    | json-pairs(pairs :: List<{String; JsonObject}>) => '{' + pair-output(pairs, [list: ]).join-str(', ') + '}'
  end
   end

   check:
  print-json(json-null) is 'null'
  print-json(json-bool(true)) is 'true'
  print-json(json-bool(false)) is 'false'
  print-json(json-num(12)) is '12'
  print-json(json-str('hello')) is '"hello"'

  print-json(json-list([list: ])) is '[]'
  print-json(json-list([list: json-str('hello'), json-null, json-num(123)])) is '["hello", null, 123]'
  print-json(json-list([list: json-list([list: json-bool(false)])])) is '[[false]]'
  print-json(json-list([list: json-str('hello'), json-null, json-num(123), json-pairs([list: {'course'; json-str('CS 12')}])])) is '["hello", null, 123, {"course": "CS 12"}]'
  print-json(json-list([list: json-list([list: json-bool(false)]), json-list([list: json-str('hello'), json-null, json-num(123)])])) is '[[false], ["hello", null, 123]]'

  print-json(json-pairs([list: ])) is '{}'
  print-json(json-pairs([list: {'course'; json-str('CS 12')}, {'year'; json-num(2022)}])) is '{"course": "CS 12", "year": 2022}'
  print-json(json-pairs([list: {'course'; json-pairs([list: {'course'; json-str('CS 12')}])}, {'year'; json-num(2022)}])) is '{"course": {"course": "CS 12"}, "year": 2022}'
  print-json(json-pairs([list: {'course'; json-list([list: json-str('hello'), json-null, json-num(123)])}, {'year'; json-num(2022)}])) is '{"course": ["hello", null, 123], "year": 2022}'
  print-json(json-pairs([list: {'course'; json-list([list: json-str('hello'), json-null, json-num(123), json-pairs([list: {'course'; json-str('CS 12')}])])}, {'year'; json-num(2022)}])) is '{"course": ["hello", null, 123, {"course": "CS 12"}], "year": 2022}'
   end

