module main

from std import print, get_arg, str_len
from base.strlib import str_to_int, split_string
from base.fs import Path, new_path
from base.listtype import List
from base.vectype import Vector, new_vector

pub fn main() -> int:
	let s = Situation(seed: "abcd", start: 4, length: 3)
	print("Part 0/1: {method1(situation: s)}")
	print("Part 0/2: {method2(situation: s)}")
	let situation = load_situation(filename: new_path(filename: get_arg(arg: 0)))
	solve1(situation)
	solve2(situation)
	0

struct Situation:
	seed: str
	start: int
	length: int

fn load_situation(filename: Path) -> Situation:
	let lines = filename.read_lines()
	let seed = split_string(text: lines[0], sep: ' ').last()
	let start = str_to_int(text: split_string(text: lines[1], sep: ' ').last())
	let length = str_to_int(text: split_string(text: lines[2], sep: ' ').last())
	Situation(seed, start, length)

fn solve1(situation: Situation):
	print("Part 1/1: {method1(situation)}")
	print("Part 1/2: {method2(situation)}")

fn method1(situation: Situation) -> str:
	let end = situation.start + situation.length
	let x: Vector[char] = new_vector()
	for c in situation.seed:
		x.append(c)
	var N = 1
	while x.len() < end:
		var i = N
		while i > 0:
			i -= 1
			let c = x.get(index: N - 1 + i)
			x.append(c)
		N += 1

	var result1 = ""
	for c in x.slice(offset: situation.start - 1, amount: situation.length):
		result1 = result1 + str(c)
	result1

fn solve2(situation: Situation):
	situation.start += 100000000000000
	print("Part 2: {method2(situation)}")

fn method2(situation: Situation) -> str:
	var index = 0
	var result2 = ""
	while index < situation.length:
		result2 = result2 + str(lookup(seed: situation.seed, index: index + situation.start - 1))
		index += 1
	result2

fn lookup(seed: str, index: int) -> char:
	var n = str_len(text: seed)
	if index < n:
		seed[index]
	else:
		# First, find N
		var N = 0
		while index >= n:
			N += 1
			n += N

		let offset = n - index

		# Now lookup
		lookup(seed, index: N + offset - 2)
