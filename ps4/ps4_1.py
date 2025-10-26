from __future__ import annotations
from dataclasses import dataclass
from typing import Any, Optional, TypeVar, Generic

T = TypeVar('T')

@dataclass
class BinaryTree(Generic[T]):
    value: T
    left: Optional[BinaryTree[T]]
    right: Optional[BinaryTree[T]]

A = TypeVar('A')
B = TypeVar('B')
T = TypeVar('T')

def fold_tree(node: Optional[BinaryTree[A]], f: Callable[[A, B, B], B], initial: B) -> B:
    if node is None:
        return initial
    else:
        left_ans = fold_tree(node.left, f, initial)
        right_ans = fold_tree(node.right, f, initial)
        
        return f(node.value, left_ans, right_ans)

def flatten(node: Optional[BinaryTree[T]]) -> list[T]:
  def helper(value, left_list, right_list):
    return left_list + [value] + right_list

  return fold_tree(node, helper, [])

tree = BinaryTree(1, 
BinaryTree(2, None, None), 
BinaryTree(3, 
    BinaryTree(4, None, None), 
    None))

print(flatten(tree))
