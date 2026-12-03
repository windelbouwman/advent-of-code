module main

from std import print, get_arg
from base.fs import Path, new_path
from base.vectype import Vector, new_vector

pub fn main() -> int:
	let forest = load_forest(filename: new_path(filename: get_arg(arg: 0)))
	solve1(forest)
	solve2(forest)
	0

fn load_forest(filename: Path) -> Forest:
	let rows: Vector[Vector[char]] = new_vector()
	for line in filename.read_lines():
		rows.append(line_to_chars(line))
	let width = rows[0].len()
	let height = rows.len()
	Forest(rows, width, height)

fn line_to_chars(line: str) -> Vector[char]:
	let chars: Vector[char] = new_vector()
	for c in line:
		chars.append(c)
	chars

fn solve1(forest: Forest):
	var n_squares = 0
	var x = 0
	while x < forest.width:
		var y = 0
		while y < forest.height:
			if forest.get(x, y) == '#':
				var x2 = x + 1
				while x2 < forest.width:
					if forest.get(x: x2, y) == '#':
						let y2 = y + x2 - x
						if forest.get(x, y: y2) == '#' and forest.get(x: x2, y: y2) == '#':
							n_squares += 1
					x2 += 1
			y += 1
		x += 1
	print("Part 1: {n_squares}")

fn solve2(forest: Forest):
	"""Find potentially rotated squares"""
	var n_squares = 0
	var x1 = 0
	while x1 < forest.width:
		var y1 = 0
		while y1 < forest.height:
			if forest.get(x: x1, y: y1) == '#':
				# Found corner 1
				var x2 = x1 + 1
				while x2 < forest.width:
					var y2 = y1
					while y2 < forest.height:
						if forest.get(x: x2, y: y2) == '#':
							# Found 2nd potential corner
							let dx = x2 - x1
							let dy = y2 - y1

							let y3 = y2 + dx
							let x3 = x2 - dy

							let y4 = y3 - dy
							let x4 = x3 - dx

							if forest.get(x: x3, y: y3) == '#' and forest.get(x: x4, y: y4) == '#':
								n_squares += 1
						y2 += 1
					x2 += 1
			y1 += 1
		x1 += 1
	print("Part 2: {n_squares}")

class Forest:
	pub var rows: Vector[Vector[char]]
	pub var width: int
	pub var height: int

	pub fn get(x: int, y: int) -> char:
		if x >= 0 and x < width and y >= 0 and y < height:
			rows[y][x]
		else:
			'.'
