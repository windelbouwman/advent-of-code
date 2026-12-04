module main

from std import print, get_arg, str_len
from base.fs import Path, new_path
from base.listtype import List
from base.vectype import Vector, new_vector_with_capacity, new_vector
from base.utils import panic

pub fn main() -> int:
	let barcodes = load_barcodes(filename: new_path(filename: get_arg(arg: 0)))
	solve1(barcodes)
	solve2(barcodes)
	0

fn load_barcodes(filename: Path) -> List[Vector[char]]:
	let barcodes: List[Vector[char]] = List()
	for line in filename.read_lines():
		let barcode: Vector[char] = new_vector_with_capacity(capacity: str_len(text: line))
		for c in line:
			barcode.append(c)
		barcodes.append(barcode)
	barcodes

fn solve1(barcodes: List[Vector[char]]):
	var result1 = 0
	for barcode in barcodes:
		result1 += find_shortest_print(barcode)
	print("Part 1: {result1}")

fn solve2(barcodes: List[Vector[char]]):
	let long_barcode: Vector[char] = new_vector()
	for barcode in barcodes:
		long_barcode.extend(barcode)
	let result2 = find_shortest_print(barcode: long_barcode)
	print("Part 2: {result2}")

fn find_shortest_print(barcode: Vector[char]) -> int:
	var size = 1
	while size <= barcode.len():
		if can_print(barcode, size):
			return size
		size += 1
	panic("Cannot print")

fn can_print(barcode: Vector[char], size: int) -> bool:
	var i = 0
	while i < size:
		var c = '?'
		var j = i
		while j < barcode.len():
			let c2 = barcode.get(index: j)
			if c == '?':
				c = c2
			elif c2 == '?':
				pass
			elif c2 != c:
				return false
			j += size
		i += 1
	return true
