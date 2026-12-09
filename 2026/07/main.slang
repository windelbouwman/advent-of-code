module main

from std import print, get_arg
from base.strlib import split_string, str_join, str_pad_left, str_to_int
from base.fs import Path, new_path
from base.hashmap import HashMap, new_hashmap_str
from base import fractions
from base.listtype import List
from base.vectype import Vector, new_vector, new_vector_of_size
from base.utils import panic

pub fn main() -> int:
	let instructions = load_instructions(filename: new_path(filename: get_arg(arg: 0)))
	solve1(instructions)
	solve3(instructions)
	0

fn load_instructions(filename: Path) -> List[Instruction]:
	let instructions: List[Instruction] = List()
	for line in filename.read_lines():
		instructions.append(parse_instruction(line))
	instructions

fn parse_instruction(line: str) -> Instruction:
	let parts = split_string(text: line, sep: ' ')
	let name = parts[0]
	let op = if parts.len() == 4 and parts[2] == "at":
		Operation.At(pint: parse_point(text: parts[3]))
	elif parts.len() == 5 and parts[3] == "from":
		Operation.From(distance: parse_point(text: parts[2]), other: parts[4])
	elif parts.len() == 6 and parts[2] == "between":
		Operation.Between(a: parts[3], b: parts[5])
	else:
		panic("Invalid: {line}")
	Instruction(name, op)

fn parse_point(text: str) -> Point:
	let parts = split_string(text, sep: ',')
	Point(x: str_to_int(parts[0]), y: str_to_int(parts[1]))

struct Instruction:
	name: str
	op: Operation

enum Operation:
	At(point: Point)
	From(distance: Point, other: str)
	Between(a: str, b: str)

struct Point:
	x: int
	y: int

fn solve1(instructions: List[Instruction]):
	let rules: HashMap[str,Operation] = new_hashmap_str()
	for instruction in instructions:
		rules.insert(key: instruction.name, value: instruction.op)
	let points: HashMap[str,Point] = new_hashmap_str()
	let pos = lookup(rules, points, name: "SHOVEL")
	print("Part 1: {pos.x},{pos.y}")

fn lookup(rules: HashMap[str,Operation], points: HashMap[str,Point], name: str) -> Point:
	if points.contains(key: name):
		points.get(key: name)
	else:
		let point = case rules.get(key: name):
			At(point): point
			From(distance, other):
				let p = lookup(rules, points, name: other)
				Point(x: p.x + distance.x, y: p.y + distance.y)
			Between(a, b):
				let p_a = lookup(rules, points, name: a)
				let p_b = lookup(rules, points, name: b)
				Point(x: (p_a.x + p_b.x) / 2, y: (p_a.y + p_b.y) / 2)
		# print("{name} at {point.x=},{point.y=}")
		points.insert(key: name, value: point)
		point

fn solve3(instructions: List[Instruction]):
	let names: HashMap[str,int] = new_hashmap_str()
	# Gather names:
	for instruction in instructions:
		add_name(names, name: instruction.name)
		case instruction.op:
			At(point):
				pass
			From(distance, other):
				add_name(names, name: other)
			Between(a, b):
				add_name(names, name: a)
				add_name(names, name: b)

	# Build system of equations
	let variable_columns = names.len()
	let rows: Vector[Row] = new_vector()
	let size = variable_columns + 2
	for instruction in instructions:
		let row = new_row(size)
		case instruction.op:
			At(point):
				row.values.set(index: names.get(key: instruction.name), value: fractions.from_int(1))
				row.values.set(index: variable_columns, value: fractions.from_int(point.x))
				row.values.set(index: variable_columns + 1, value: fractions.from_int(point.y))
			From(distance, other):
				# name = other + distance -> name - other = distance
				row.values.set(index: names.get(key: instruction.name), value: fractions.from_int(1))
				row.values.set(index: names.get(key: other), value: fractions.from_int(-1))
				row.values.set(index: variable_columns, value: fractions.from_int(distance.x))
				row.values.set(index: variable_columns + 1, value: fractions.from_int(distance.y))
			Between(a, b):
				# 2 * name = a + b -> a + b - 2 * name = 0
				row.values.set(index: names.get(key: instruction.name), value: fractions.from_int(-2))
				row.values.set(index: names.get(key: a), value: fractions.from_int(1))
				row.values.set(index: names.get(key: b), value: fractions.from_int(1))
		rows.append(row)

	let system = System(variable_columns: names.len(), rows)
	sweep(system)

	if names.contains(key: "X"):
		let s_index = names.get(key: "X")
		# Find row with non-zero item:
		let row_index = find_row(system, column_index: s_index)
		let x_row = system.rows.get(index: row_index)
		let x = fractions.to_string(x_row.values.get(index: variable_columns))
		let y = fractions.to_string(x_row.values.get(index: variable_columns + 1))
		print("{x=},{y=}")

fn find_row(system: System, column_index: int) -> int:
	var row_index = 0
	while row_index < system.rows.len():
		let row = system.rows.get(index: row_index)
		if non_zero(row.values.get(index: column_index)):
			return row_index
		row_index += 1
	return -1

fn add_name(names: HashMap[str,int], name: str):
	if not names.contains(key: name):
		let index = names.len()
		names.insert(key: name, value: index)

fn print_system(system: System):
	print(" --== System ==--")
	for row in system.rows:
		let parts: List[str] = List()
		for value in row.values:
			parts.append(str_pad_left(text: fractions.to_string(value), length: 10, fill: " "))
		print(str_join(parts, sep: ", "))

struct System:
	"""System of equations"""
	variable_columns: int
	rows: Vector[Row]

fn new_row(size: int) -> Row:
	let values: Vector[fractions.Fraction] = new_vector_of_size(size, default: fractions.zero())
	Row(values)

struct Row:
	values: Vector[fractions.Fraction]

fn sweep(system: System):
	"""Solve system of equations"""
	var row_index = 0
	var column_index = 0
	while column_index < system.variable_columns and row_index < system.rows.len():
		row_index = swipe_column(system, start_row: row_index, column_index)
		column_index += 1

fn non_zero(value?: fractions.Fraction) -> bool:
	not is_zero(value)

fn is_zero(value?: fractions.Fraction) -> bool:
	value.numerator == 0

fn swipe_column(system: System, start_row: int, column_index: int) -> int:
	"""Sweep 1 column, ensure 1.0 on single row"""
	# Find first row which has non-zero element
	var row_index = start_row
	while is_zero(system.rows[row_index].values[column_index]):
		row_index += 1
		if row_index >= system.rows.len():
			return start_row

	let magic_row_index = row_index
	let magic_row = system.rows.get(index: magic_row_index)

	# Normalize row:
	let factor = fractions.divide(fractions.from_int(1), magic_row.values.get(index: column_index))
	inplace_scale_row(row: magic_row, factor)

	# Zero the column in subsequent rows
	row_index = 0
	while row_index < system.rows.len():
		if row_index != magic_row_index:
			let row = system.rows.get(index: row_index)
			let factor = fractions.divide(row.values.get(index: column_index), magic_row.values.get(index: column_index))
			factor.numerator = -factor.numerator
			inplace_add_row(row, other: magic_row, factor)
		row_index += 1

	# Swap rows if required:
	if magic_row_index != start_row:
		swap_rows(system, start_row, magic_row_index)
	start_row + 1

fn inplace_scale_row(row: Row, factor: fractions.Fraction):
	"""Scale row by given factor (in-place)"""
	var index = 0
	while index < row.values.len():
		let value = fractions.multiply(row.values.get(index), factor)
		row.values.set(index, value)
		index += 1

fn inplace_add_row(row: Row, other: Row, factor: fractions.Fraction):
	"""Add other row to this row (in-place)"""
	if factor.numerator == 0:
		return
	var index = 0
	while index < row.values.len():
		let value = fractions.add(row.values.get(index), fractions.multiply(other.values.get(index), factor))
		row.values.set(index, value)
		index += 1

fn swap_rows(system: System, a?: int, b?: int):
	let row_a = system.rows.get(index: a)
	let row_b = system.rows.get(index: b)
	system.rows.set(index: a, value: row_b)
	system.rows.set(index: b, value: row_a)
