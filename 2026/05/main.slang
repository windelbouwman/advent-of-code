module main

from std import print, get_arg, str_len, str_slice
from base.strlib import str_to_int, digit_to_int, split_string
from base.fs import Path, new_path
from base.settype import Set, new_int_set
from base.listtype import List

pub fn main() -> int:
	let buttons = load_buttons(filename: new_path(filename: get_arg(arg: 0)))
	solve1(buttons)
	solve2(buttons)
	0

fn load_buttons(filename: Path) -> List[Button]:
	let buttons: List[Button] = List()
	let lines = filename.read_lines()
	for part in split_string(text: lines[0], sep: ' '):
		let button = parse_button(text: str_slice(text: part, begin: 1, end: str_len(text: part) - 1))
		buttons.append(button)
	buttons

fn parse_button(text: str) -> Button:
	"""Parse a single button"""
	if text == "oct": Button.Octal()
	elif text == "bksp": Button.Backspace()
	elif text[0] == '/':
		let value = str_to_int(str_slice(text, begin: 1, end: str_len(text)))
		Button.Divide(value)
	elif text[0] == '*':
		let value = str_to_int(str_slice(text, begin: 1, end: str_len(text)))
		Button.Multiply(value)
	else:
		let parts = split_string(text, sep: '-')
		if parts.len() == 2:
			let old = str_to_int(parts[0])
			let new = str_to_int(str_slice(text: parts[1], begin: 1, end: str_len(text: parts[1])))
			Button.Replace(old, new)
		else:
			Button.Literal(str_to_int(text))

fn solve1(buttons: List[Button]):
	let visited: Set[int] = new_int_set()
	var work_set: Set[int] = new_int_set()
	visited.add(0)
	work_set.add(0)
	var n = 1
	while n <= 3:
		var next_work_set: Set[int] = new_int_set()
		for value in work_set:
			for button in buttons:
				let new_value = compute(displayed: value, button)
				visited.add(new_value)
				next_work_set.add(new_value)
		work_set = next_work_set
		n += 1

	var result1 = 0
	for value in visited:
		result1 += value
	print("Part 1: {result1}")

fn solve2(buttons: List[Button]):
	let visited: Set[int] = new_int_set()
	var worklist: List[int] = List()
	visited.add(0)
	worklist.append(0)
	while not worklist.is_empty():
		let value = worklist.pop_front()
		for button in buttons:
			let new_value = compute(displayed: value, button)
			if new_value < 10000:
				if not visited.contains(new_value):
					visited.add(new_value)
					worklist.append(new_value)

	var result2 = 0
	for value in visited:
		result2 += value
	print("Part 2: {result2}")

fn compute(displayed: int, button: Button) -> int:
	"""Apply a single button press"""
	case button:
		Literal(value): displayed * 10 + value
		Multiply(value): displayed * value
		Divide(value): displayed / value
		Replace(old, new): replace_digit(value: displayed, old, new)
		Octal: int_to_octal(displayed)
		Backspace: displayed / 10

fn replace_digit(value: int, old: int, new: int) -> int:
	var result = 0
	for c in str(value):
		let digit = digit_to_int(c)
		result = result * 10 + (new if digit == old else digit)
	result

fn int_to_octal(value?: int) -> int:
	"""Turn integer into octal format"""
	if value > 0:
		var result = ""
		while value > 0:
			let digit = value % 8
			result = str(digit) + result
			value = value / 8
		str_to_int(result)
	else:
		0

enum Button:
	Literal(value: int)
	Multiply(value: int)
	Divide(value: int)
	Replace(old: int, new: int)
	Octal
	Backspace
