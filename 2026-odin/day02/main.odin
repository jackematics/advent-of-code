package main

import "core:fmt"
import "core:mem"
import "core:os"

DISTANCE_TYPE_COUNT :: 6

part_one :: proc(input: string) -> u32 {
  dists, err := make([]u8, len(input)+1)
  if err != nil {
    fmt.println(err)
    panic("")
  }
  defer delete(dists)

  dists[0] = 0
  for char, i in input {
    switch char {
      case 'r': dists[i+1] = 6
      case 'o': dists[i+1] = 1
      case 'y': dists[i+1] = 2
      case 'g': dists[i+1] = 3
      case 'b': dists[i+1] = 4
      case 'v': dists[i+1] = 5
    }
  }

  total_dist: u32 
  for i := 1; i < len(dists); i += 1 {
    diff := (dists[i] - dists[i-1]) %% DISTANCE_TYPE_COUNT

    if diff == 0 do diff = DISTANCE_TYPE_COUNT

    total_dist += u32(diff)
  }

  return total_dist
}

part_two :: proc(input: string) -> u32 {
  counts: [DISTANCE_TYPE_COUNT+1]u16

  for char in input {
    switch char {
      case 'o': counts[1] += 1
      case 'y': counts[2] += 1
      case 'g': counts[3] += 1
      case 'b': counts[4] += 1
      case 'v': counts[5] += 1
      case 'r': counts[6] += 1
    }
  }

  current := DISTANCE_TYPE_COUNT
  dist_to_next := 0
  total_distance: u32

  for current > 0 {
      total_distance += DISTANCE_TYPE_COUNT - u32(dist_to_next)
      dist_to_next = 0

      total_distance += u32(counts[current] - 1) * (DISTANCE_TYPE_COUNT - u32(dist_to_next))
      current -= 1
      dist_to_next = 1

      // cycle back until you find the next non-zero largest distance
      for counts[current] == 0 && current > 0 {
        current -= 1
	dist_to_next += 1
      }
  }

  return total_distance
}


main :: proc() {
  challenge_input := "ryoogvrrgrygvryorrvvyvrogrovvvvvooooggyoorvyrygvyyooggrroororyrorrryooyyvvrovgvyogyvvrvoyorvvrygoryorogoyoyvoogrrrrgyrrorogrovorvoorvoooyggoyrrorovgorgvyyrooyrovyvgggyyooggorrrooorryvyyororrryovrooyrorvooogvyvorygvryyyrrygyrvorogrogorooogvyvyoryvvvryyrvoovvoyrrgrryyyoorrooyoryovoogryvoyrrorgyvoyvoogovoyvroooyyrooyyrrooooryyyvoyryorrgrrrryrrroorgrorryyrovorvgroogogovvovoyogyoyvyvrovgyyovyoogorovovorrogyorrogrvryrvogvyyrgvgrrvgvggoyryrovyroovrroyorgooovroyvgggrrvvvrggorvygogovygrrgogroyygooooyvvggyovorgyovrryrgrrroooyrggovroroorrooyrororrvgogoogyrgoovyrorogroovovoogorgyyyrvooyrgrogooyrvgrvyvrvorogoroogyrroyvrovyoyvyoryorvooorgorvgroryoorvgogyvogrovvovoyovooyoovroyyorrorrrrororvrorrrvoooooyyrrrrvrvrrgrvroovgvrovgooyvoororoovgrvyrgrgryyyvvvrovyoooogroooyvoorrygryrvrrvgvvvryrgorgrooogoyoyoovvyrogygyrvrvrygorogroovovorvyoovgrvgogovryvoogoyogovvrogorroorvyrrvggggogyvvyvvoorrorrvooovyvogggggyyroorgoovrvrvorrryvoooyrrgorovyrvgyyooyrooyrvgvyyyrorvvoryroryrgooooororyyroooyoryryrroyoryyg"

  part_one_inputs := [5]string{
    "obbvb",
    "roygbv",
    "vbgyor",
    "vvvvvv",
    challenge_input
  }

  fmt.println("Part One")
  for input in part_one_inputs {
    fmt.println(part_one(input))
  }

  fmt.println("")

  fmt.println("Part Two")
  part_two_inputs := [5]string{
    "rybryb",
    "vrvbvg",
    "groovyyoyo",
    "roygbvroygbvroygbv",
    challenge_input
  }

  for input in part_two_inputs {
    fmt.println(part_two(input))
  }
}
