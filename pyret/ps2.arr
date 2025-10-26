use context essentials2021

fun poly(n :: Number, k :: Number) -> Number:
  fun helper(x :: Number, y :: Number, sum-so-far :: Number) -> Number:
    if ((y - 1) == 0):
      sum-so-far + 1
    else:
      z = y * num-expt(x, y - 1)
      helper(x, y - 1, z + sum-so-far)
    end
  end

  helper(n, k, 0)
end

check:
  poly(10, 5) is 54321
  poly(10, 4) is 4321
  poly(10, 3) is 321
  poly(10, 2) is 21
  poly(10, 1) is 1
end


fun intersperse(lst :: List, sep :: Any) -> List:
  cases (List) lst:
    | empty             => [list: ]
    | link(first, rest) => 
      cases (List) rest:
        | empty      => link(first, rest)
        | link(_, _) => link(first, link(sep, intersperse(rest, sep)))
      end
  end
end

check:
  intersperse([list: ], 'hello') is [list: ]
  intersperse([list: 'a', 'b'], 0) is [list: 'a', 0, 'b']
  intersperse([list: 'a', 'b', 'c'], 'z') is [list: 'a', 'z', 'b', 'z', 'c']
end


fun zip-three(a :: List, b :: List, c :: List) -> List:
  cases (List) a:
    | empty                 => [list: ]
    | link(a-first, a-rest) =>
      cases (List) b:
        | empty                 => [list: ]
        | link(b-first, b-rest) =>
          cases (List) c:
            | empty                 => [list: ]
            | link(c-first, c-rest) => link({a-first; b-first; c-first}, zip-three(a-rest, b-rest, c-rest))
          end
      end
  end
end

check:
  zip-three([list: 1, 2], [list: 10, 20], [list: 100, 200]) is [list: {1; 10; 100}, {2; 20; 200}]
  zip-three([list: 1, 2, 3], [list: 10, 20, 30], [list: 100]) is [list: {1; 10; 100}]
end


fun choose(lst :: List<Option>) -> Any:
  fun list-recursive-part(l1 :: List<Option>) -> Any:
    cases (List) l1:
      | empty             => [list: ]
      | link(first, rest) =>
        cases (Option) first:
          | none      => 0
          | some(num) => 
            cases (List) rest:
              | empty                        => link(num, rest)
              | link(first-first, rest-rest) => 
                link(num, list-recursive-part(rest))
            end
        end
    end
  end

  fun none-count(l2 :: List<Option>) -> Number:
    fun helper(l3 :: List<Option>, none-so-far :: Number) -> Number:
      cases (List) l3:
        | empty             => none-so-far
        | link(first, rest) =>
          cases (Option) first:
            | none      => helper(rest, none-so-far + 1)
            | some(num) => helper(rest, none-so-far)
          end
      end
    end

    helper(l2, 0)
  end

  {list-recursive-part(lst.remove(none)); none-count(lst)}
end

check:
  choose([list: some(1), none, some(2)]) is {[list: 1, 2]; 1}
  choose([list: some(1), some(1), some(1)]) is {[list: 1, 1, 1]; 0}
end