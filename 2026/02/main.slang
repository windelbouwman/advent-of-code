module main

from std import print, get_arg
from base.utils import panic
from base.fs import new_path
from base.sorting import sort_list
from base.listtype import List

pub fn main() -> int:
	let filename = new_path(filename: get_arg(arg: 0))
	for line in filename.read_lines():
		part1(line)
		part2(line)
	0

fn part1(line: str):
	print("Part 1: {travel(waypoints: line_to_chars(line))}")

fn part2(line: str):
	let sorted_chars = sort_list(line_to_chars(line), cmp: compare_chars)
	print("Part 2: {travel(waypoints: sorted_chars)}")

fn line_to_chars(line: str) -> List[char]:
	let chars: List[char] = List()
	for c in line:
		chars.append(c)
	chars

fn travel(waypoints: List[char]) -> int:
	var pos: int = 0
	for c in waypoints:
		let d = get_char_offset(c)
		pos += 1
		while pos % 6 != d:
			pos += 1
	pos

fn get_char_offset(c: char) -> int:
	char_distance(c) % 6

fn char_distance(c?: char) -> int:
	"""Distance from waypoint r"""
	if c == 'r': 6
	elif c == 'o': 1
	elif c == 'y': 2
	elif c == 'g': 3
	elif c == 'b': 4
	elif c == 'v': 5
	else:
		panic("Bad char: {c}")

fn compare_chars(a?: char, b?: char) -> bool:
	char_distance(a) > char_distance(b)
