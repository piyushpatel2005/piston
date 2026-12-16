package main

import (
	"fmt"
	"runtime"
	"slices"
)

func first[T any](items []T) T { return items[0] }

func main() {
	if runtime.Version() != "go1.27.5" {
		panic("unexpected Go runtime: " + runtime.Version())
	}
	var got []int
	for batch := range slices.Chunk([]int{3, 2, 1}, 2) {
		got = append(got, first(batch))
	}
	if !slices.Equal(got, []int{3, 1}) {
		panic("incorrect iterator result")
	}
	fmt.Println("OK")
}
