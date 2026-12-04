package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:strings"
import "core:strconv"

read_file_into_arr :: proc(filepath: string) -> [2024]u16 {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
	  fmt.println("failed to read file: ", err)
	  panic("")
	}
	defer delete(data, context.allocator)

	it := string(data)
	i := 0
	result: [2024]u16
	for line in strings.split_lines_iterator(&it) {
	  assert(i < 2024)
	  value64, ok := strconv.parse_u64(line)
	  if !ok {
	    fmt.println("Invalid parse to u64: ", line)
	    panic("")
	  }

	  assert(value64 <= u64(max(u16)))
	  result[i] = u16(value64)
	  i += 1
	}

	return result
}

part_one_and_two :: proc(input: []u16) -> (u32, u32) {
  input_derived_capacity := len(input)

  counts, err := mem.make_map_cap(
    map[u16]u16,
    input_derived_capacity
  )

  if err != nil {
    fmt.println("Error initialising counts:", err)
    return 0, 0
  }

  defer delete(counts)

  for val in input {
    counts[val] += 1
  }

  // most common
  three_most_common_keys: [3]u16
  three_most_common_vals: [3]u16
  smallest_max_index := 0

  for key, val in counts {
    if smallest_max_index == -1 {
      smallest_max_index = 0
      for i := 1; i < len(three_most_common_vals); i += 1 {
	if three_most_common_vals[i] < three_most_common_vals[smallest_max_index] {
	  smallest_max_index = i
	}
      }
    }

    if val > three_most_common_vals[smallest_max_index] {
      three_most_common_keys[smallest_max_index] = key 
      three_most_common_vals[smallest_max_index] = val
      smallest_max_index = -1
    }
  }

  // least common
  three_least_common_keys: [3]u16
  three_least_common_vals: [3]u16 = {max(u16), max(u16), max(u16)}
  largest_min_index := 0

  for key, val in counts {
    if largest_min_index == -1 {
      largest_min_index = 0
      for i := 1; i < len(three_least_common_vals); i += 1 {
	if three_least_common_vals[i] > three_least_common_vals[largest_min_index] {
	  largest_min_index = i
	}
      }
    }

    if val < three_least_common_vals[largest_min_index] {
      three_least_common_keys[largest_min_index] = key 
      three_least_common_vals[largest_min_index] = val
      largest_min_index = -1
    }
  }

  most_common_product := u32(three_most_common_keys[0]) * u32(three_most_common_keys[1]) * u32(three_most_common_keys[2])
  least_common_product := u32(three_least_common_keys[0]) * u32(three_least_common_keys[1]) * u32(three_least_common_keys[2])

  return most_common_product, least_common_product
}

main :: proc() {
  example : [21]u16 = {
    57,
    57,
    55,
    57,
    76,
    78,
    57,
    45,
    43,
    78,
    43,
    76,
    43,
    78,
    57,
    45,
    57,
    76,
    43,
    43,
    76,
  }

  input := read_file_into_arr("./input.txt")

  example_most_common, example_least_common := part_one_and_two(example[:])
  input_most_common, input_least_common := part_one_and_two(input[:])

  fmt.println("Part one");
  fmt.println("Example: ", example_most_common);
  fmt.println("Input: ", input_most_common);

  fmt.println("Part two");
  fmt.println("Example: ", example_least_common);
  fmt.println("Input: ", input_least_common);

}
