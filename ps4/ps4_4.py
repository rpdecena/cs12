from __future__ import annotations
from dataclasses import dataclass
from typing import Optional

@dataclass
class EmployeeTree:
    name: str
    count: int
    left: Optional[EmployeeTree]
    right: Optional[EmployeeTree]

def invite(tree):
    with_root = invite_with_root(tree)
    without_root = invite_without_root(tree)

    if with_root >= without_root:
        return with_root
    else:
        return without_root

def invite_with_root(tree):
    if tree is None:
        return 0
    else:
        return tree.count + invite_without_root(tree.left) + invite_without_root(tree.right)

def invite_without_root(tree):
    if tree is None:
        return 0
    else:
        return invite(tree.left) + invite(tree.right)

def memoize(f):
    cache = {}

    def wrapper(n):
        if n.count not in cache:
            cache[n.count] = f(n)
        return cache[n.count]

    return wrapper

invite = memoize(invite)

