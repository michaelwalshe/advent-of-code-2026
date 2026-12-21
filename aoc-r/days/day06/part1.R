here::i_am("days/day06/part1.R")
library(here)

source(here("R", "utils.R"))

library(stringr)
library(purrr)

# Distance of every node from its nearest edge node, via one BFS
# started from all edge nodes at once
edge_distances <- function(grid) {
  edges <- names(grid)[lengths(grid) <= 3]
  dist <- c()
  dist[edges] <- 0
  queue <- edges

  while (length(queue) > 0) {
    node <- queue[1]
    queue <- queue[-1]

    for (n in grid[[node]]) {
      if (!n %in% names(dist)) {
        dist[n] <- dist[[node]] + 1
        queue <- c(queue, n)
      }
    }
  }

  dist
}

compute <- function(s = "") {
  grid <- list()
  for (l in str_split_1(s, fixed("\n"))) {
    id_others <- str_split_1(l, fixed("-"))
    id <- id_others[1]
    for (other in str_split_1(id_others[2], fixed(","))) {
      grid[[id]]    <- union(grid[[id]], other)
      grid[[other]] <- union(grid[[other]], id)
    }
}

  dist <- edge_distances(grid)
  names(which.max(dist))
}


input_small <- "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"
expected_small <- "6"

testthat::expect_equal(compute(input_small), expected_small)

input_large <- read_input(here("days/day06"))
print(compute(input_large))
