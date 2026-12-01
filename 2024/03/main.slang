module main

from std import print, get_arg
from base.fs import new_path
from base.strlib import str_to_int
from base.functools import map, sum_integers
from base.regex import find_all_text

pub fn main() -> int:
	let filename = new_path(filename: get_arg(arg: 0))
	let text = filename.read_text()
	part1(text)
	part2(text)
	0

fn part1(text: str):
	let s = sum_integers(values: map(values: find_all_text(pattern: "mul([0-9]+,[0-9]+)", text), function: calculate))
	print("Part1: {s}")

fn part2(text: str):
	var s = 0
	var enabled = true
	for op in find_all_text(pattern: "don't()|do()|mul([0-9]+,[0-9]+)", text):
		if op == "don't()":
			enabled = false
		elif op == "do()":
			enabled = true
		else:
			if enabled:
				s += calculate(text: op)
	print("Part2: {s}")

fn calculate(text: str) -> int:
	let numbers = map(values: find_all_text(pattern: "[0-9]+", text), function: str_to_int)
	numbers[0] * numbers[1]
