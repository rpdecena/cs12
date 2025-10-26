use context essentials2021
data CountTree:
  | count-node(count :: Number, children :: List<CountTree>)
end

data NonEmptyTree<T>:
  | node(value :: T, children :: List<NonEmptyTree<T>>)
end

data Tree<T>:
  | empty-tree
  | nonempty-tree(tree :: NonEmptyTree<T>)
end

fun child-count-tree(orig-tree :: Tree) -> Option<CountTree>:
  fun helper(tree):
    count-node(tree.children.length(), tree.children.map(helper))
  end

  cases (Tree) orig-tree:
    | empty-tree            => none
    | nonempty-tree(netree) => some(helper(netree))
  end
end

#|
   check:
  child-count-tree(empty-tree) is none

  root-only = nonempty-tree(node('A', [list: ]))
  child-count-tree(root-only) is some(count-node(0, [list: ]))

  immediate-only = nonempty-tree(node('A', [list: node('B', [list: ]), node('C', [list: ])]))
  child-count-tree(immediate-only) is some(count-node(2, [list: count-node(0, [list: ]), count-node(0, [list: ])]))
   end
|#

fun list-max(orig-list :: List) -> Number:
  fun helper(lst :: List, n :: Number) -> Number:
    cases (List) lst:
      | empty             => n
      | link(first, rest) => helper(rest, num-max(first, n))
    end
  end

  cases (List) orig-list:
    | empty             => -1
    | link(first, rest) => helper(rest, first)
  end
end

fun deepest(orig-tree :: Tree<String>, str :: String) -> Option<Number>:
  fun tuples(queue :: List<{NonEmptyTree; Number}>, acc :: List<NonEmptyTree>) -> List<{NonEmptyTree; Number}>:
    cases (List) queue:
      | empty => acc
      | link(cur, queue-without-cur) =>
        {cur-node; level} = cur
        new-acc = acc.append([list: cur])
        new-queue = queue-without-cur.append(cur-node.children.map(lam(child-node): {child-node; level + 1} end))

        tuples(new-queue, new-acc)
    end
  end

  fun nodes(nodes-list):
    nodes-list.{0}
  end

  fun levels(levels-list):
    levels-list.{1}
  end

  fun init-heights(tree :: NonEmptyTree):
    if tree.value == str:
      1 + list-max(tree.children.map(init-heights))
    else:
      -1
    end
  end

  fun fin-heights(list-heights :: List, add-levels :: List, index :: Number, list-so-far :: List) -> List:
    cases (List) list-heights:
      | empty             => list-so-far
      | link(first, rest) =>
        if first == -1:
          fin-heights(rest, add-levels, index + 1, list-so-far.append([list: -1]))
        else:
          fin-heights(rest, add-levels, index + 1, list-so-far.append([list: first + add-levels.get(index)]))
        end
    end
  end

  cases (Tree) orig-tree:
    | empty-tree            => none
    | nonempty-tree(netree) => 
      list-tuples = tuples([list: {netree; 0}], [list: ])
      list-nodes = list-tuples.map(nodes)
      list-levels = list-tuples.map(levels)
      list-init-heights = list-nodes.map(init-heights)
      list-fin-heights = fin-heights(list-init-heights, list-levels, 0, [list: ])
      fin-height = list-max(list-fin-heights)

      if fin-height == -1:
        none
      else:
        some(fin-height)
      end
  end
end

check:
  deepest(empty-tree, 'A') is none

  root-only = 
    nonempty-tree(
      node('A', [list: ]))
  deepest(root-only, 'A') is some(0)
  deepest(root-only, 'B') is none

  immediate-only = 
    nonempty-tree(
      node('B', [list: 
          node('B', [list: ]), 
          node('B', [list: ])]))
  deepest(immediate-only, 'B') is some(1)

  children-only = 
    nonempty-tree(
      node('A', [list: 
          node('B', [list: ]), 
          node('B', [list: ])]))
  deepest(children-only, 'B') is some(1)
  deepest(children-only, 'A') is some(0)
end