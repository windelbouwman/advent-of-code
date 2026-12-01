module main

from std import print, get_arg
from base.math import abs
from base.fs import Path, new_path
from base.strlib import str_to_int, split_string, split_lines
from base.listtype import List
from base.hashmap import HashMap, new_hashmap_int
from base.sorting import sort_list

pub fn main() -> int:
	let puzzle = load_file(filename: new_path(filename: get_arg(arg: 0)))
	part1(puzzle)
	part2(puzzle)
	0

struct Puzzle:
	left: List[int]
	right: List[int]

fn load_file(filename: Path) -> Puzzle:
	let left: List[int] = List()
	let right: List[int] = List()
	for line in split_lines(text: filename.read_text()):
		let parts = split_string(text: line, sep: ' ')
		#print("[{parts[0]}] [{parts[3]}]")
		let a = str_to_int(parts[0])
		let b = str_to_int(parts[3])
		# print("[{a}] [{b}]")
		left.append(a)
		right.append(b)
	Puzzle(left, right)

fn part1(puzzle: Puzzle):
	let left = sort_list(puzzle.left, cmp: int_cmp)
	let right = sort_list(puzzle.right, cmp: int_cmp)
	var s = 0
	var index = 0
	while index < left.len():
		let diff = abs(left[index]-right[index])
		s += diff
		index += 1
	print("Part1: {s}")

fn int_cmp(a: int, b: int) -> bool:
	a < b

fn part2(puzzle: Puzzle):
	let counts: HashMap[int,int] = new_hashmap_int()
	for x in puzzle.right:
		let value = if counts.contains(key: x):
			counts.get(key: x) + 1
		else:
			1
		counts.insert(key: x, value)

	var s = 0
	for x in puzzle.left:
		if counts.contains(key: x):
			s += x * counts.get(key: x)
	print("Part 2: {s}")
