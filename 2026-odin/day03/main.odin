package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:strings"
import "core:thread"
import "base:runtime"

LINE_WIDTH :: 141
THREADS :: 8

read_file :: proc(filepath: string) -> [][]u8 {
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
	  fmt.println("failed to read file: ", err)
	  panic("")
	}
	defer delete(data, context.allocator)

	line_count := 0
	it := string(data)

	for line in strings.split_lines_iterator(&it) {
	  line_count += 1
	}

	rows, rows_err := make([][]u8, line_count)
	if rows_err != nil {
	  panic("could not allocate rows")
	}

	it = string(data)
	
	row_index := 0
	for line in strings.split_lines_iterator(&it) {
	  row, row_err := make([]u8, len(line))

	  if row_err != nil {
	    panic("could not allocate row")
	  }

	  for i := 0; i < len(line); i += 1 {
	    row[i] = line[i] == '#' ? 1 : 0
	  }

	  rows[row_index] = row
	  row_index += 1
	}

	return rows
}

count_line :: proc(input: [][]u8, n: u8, row: u8) -> u16 {
  sum: u16

  for i: u8; i < u8(len(input[row])) - (n - 1); i += 1 {

    if input[row][i] == 1 && 
      input[row][i + (n - 1)] == 1 && 
      input[row + (n - 1)][i + (n - 1)] == 1 && 
      input[row + (n - 1)][i] == 1 {
      
      sum += 1
    }
  }

  return sum
}

Count_Line_Job :: struct {
  input: [][]u8,
  n: u8,
  row: u8,
  result: ^u16,
}

count_line_task :: proc(task: thread.Task) {
  job := cast(^Count_Line_Job)task.data

  job.result^ = count_line(
    job.input,
    job.n,
    job.row,
  )
}

part_one :: proc(input: [][]u8) -> u32 {
  pool: thread.Pool
  thread.pool_init(&pool, context.allocator, THREADS)
  thread.pool_start(&pool)
  defer thread.pool_destroy(&pool)

  n := len(input)

  job_count: u16
  for i := 1; i <= n - 1; i += 1 {
    job_count += u16(i)
  } 

  jobs, err := make([]Count_Line_Job, job_count)

  if err != nil {
    panic("Could not allocate jobs")
  }
  defer delete(jobs)

  results: []u16
  results, err = make([]u16, job_count)
  if err != nil {
    panic("Could not allocate results")
  }

  defer delete(results)

  job_index := 0
  for i := 2; i <= len(input); i += 1 {
    for j := 0; j <= n - i; j += 1 {
      job := &jobs[job_index]

      job^ = Count_Line_Job{
	input = input,
	n = u8(i),
	row = u8(j),
	result = &results[job_index],
      }

      thread.pool_add_task(
	&pool,
	runtime.nil_allocator(),
	count_line_task,
	job,
	job_index
      )
      job_index += 1
    }
  }

  thread.pool_finish(&pool)

  sum: u32
  for i in results {
    sum += u32(i)
  }

  return sum
}

main :: proc() {
  examples: [][][]u8 = {
    {
      { 1, 0, 0, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 0, 0, 0, 0, 0 },
      { 0, 0, 0, 0, 0 },
      { 1, 0, 0, 0, 1 },
    },
    {
      { 0, 1, 0, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 0, 0, 0, 0, 0 },
      { 0, 1, 0, 0, 1 },
      { 0, 0, 0, 0, 0 },
    },
    {
      { 0, 0, 0, 0, 0 },
      { 0, 0, 0, 0, 0 },
      { 0, 1, 1, 0, 0 },
      { 0, 1, 1, 0, 0 },
      { 0, 0, 0, 0, 0 },
    },
    {
      { 1, 0, 1, 1, 1 },
      { 0, 1, 1, 0, 1 },
      { 1, 1, 0, 1, 1 },
      { 0, 1, 0, 1, 0 },
      { 0, 1, 1, 0, 1 },
    },
    {
      { 1, 0, 0, 1 },
      { 0, 1, 1, 0 },
      { 0, 1, 1, 0 },
      { 1, 0, 0, 1 },
    },
    {
      { 1, 0, 0, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 0, 0, 1, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 1, 0, 1, 0, 1 },
    },
    {
      { 1, 0, 0, 0, 1, 0, 0 },
      { 0, 0, 0, 0, 0, 0, 0 },
      { 0, 0, 1, 0, 0, 0, 1 },
      { 0, 0, 0, 0, 0, 0, 0 },
      { 1, 0, 0, 0, 1, 0, 0 },
      { 0, 0, 0, 0, 0, 0, 0 },
      { 0, 0, 1, 0, 0, 0, 1 },
    },
    {
      { 0, 1, 1, 0, 0 },
      { 0, 1, 1, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 1, 0, 1, 1, 0 },
      { 0, 0, 1, 1, 0 },
    },
    {
      { 1, 0, 1, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 1, 0, 1, 0, 1 },
      { 0, 0, 0, 0, 0 },
      { 1, 0, 1, 0, 1 },
    },
    {
      { 1, 1, 1, 1, 1 },
      { 1, 1, 1, 1, 1 },
      { 1, 1, 1, 1, 1 },
      { 1, 1, 1, 1, 1 },
      { 1, 1, 1, 1, 1 },
    },
  }


  fmt.println("Part one");
  for i := 0; i < len(examples); i += 1 {
    fmt.println("") 
    for j := 0; j < len(examples[i]); j += 1 {
      fmt.println(examples[i][j]) 
    }
    fmt.println("result: ", part_one(examples[i]))
  } 

  input := read_file("./input.txt")
  defer delete(input)

  fmt.println("part one result:", part_one(input[:]))
}
