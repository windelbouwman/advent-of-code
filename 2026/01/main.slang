module main

from std import print, get_arg
from base.strlib import str_to_int
from base.fs import Path, new_path
from base.hashmap import HashMap, new_hashmap_int
from base.sorting import sort_list
from base.listtype import List

pub fn main() -> int:
	let numbers = load_numbers(filename: new_path(filename: get_arg(arg: 0)))
	solve(numbers)
	0

fn load_numbers(filename: Path) -> List[int]:
	let numbers: List[int] = List()
	for line in filename.read_lines():
		numbers.append(str_to_int(line))
	numbers

fn solve(numbers: List[int]):
	var m: HashMap[int,int] = new_hashmap_int()
	for number in numbers:
		if m.contains(key: number):
			m.insert(key: number, value: m.get(key: number) + 1)
		else:
			m.insert(key: number, value: 1)
	let freqs: List[Item] = List()
	for number in m:
		freqs.append(Item(id: number, count: m.get(key: number)))
	let x: List[Item] = sort_list(freqs, cmp: compare_items)
	let result1 = x[0].id * x[1].id * x[2].id
	print("Part 1: {result1}")
	let result2 = x[x.len() - 1].id * x[x.len() - 2].id * x[x.len() - 3].id
	print("Part 2: {result2}")

struct Item:
	id: int
	count: int

fn compare_items(a?: Item, b?: Item) -> bool:
	return a.count > b.count
