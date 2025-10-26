import random

CHANCE = 0.01  # 1% chance to retain each row

with open('full.csv', 'r') as f:
    lines = [line for line in f.readlines() if random.random() < CHANCE]

with open('sample_2.csv', 'w') as f:
    f.writelines(lines)