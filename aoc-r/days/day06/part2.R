here::i_am("days/day06/part1.R")
library(here)

source(here("R", "utils.R"))

library(stringr)
library(purrr)

# Steps from start to every node (BFS)
bfs_dist <- function(start, grid) {
  dist <- c()
  dist[start] <- 0
  queue <- start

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

# Work out a (row, col) for every node from the grid's shape alone.
# Corners are the only nodes with 2 connections. From one corner c1,
# a node at (row, col) is row + col steps away. From a corner c2 on the
# same side, W steps from c1, it is row + (W - col) steps away.
# Which axis is "row" and which is "col" is arbitrary.
grid_coords <- function(grid) {
  corners <- names(grid)[lengths(grid) == 2]
  c1 <- corners[1]
  d1 <- bfs_dist(c1, grid)

  # The corner furthest from c1 is diagonally opposite; either of the
  # nearer two shares a side with c1
  others <- corners[-1]
  c2 <- others[order(d1[others])][1]
  w <- d1[[c2]]
  d2 <- bfs_dist(c2, grid)[names(d1)]

  data.frame(
    id = names(d1),
    row = unname((d1 + d2 - w) / 2),
    col = unname((d1 - d2 + w) / 2)
  )
}

compute <- function(
  s = "",
  target_1 = 11i + 20,
  target_2 = 10i + 22,
  target_3 = 12i + 20,
  out_id = 7
) {
  grid <- list()
  for (l in str_split_1(s, fixed("\n"))) {
    id_others <- str_split_1(l, fixed("-"))
    id <- id_others[1]
    for (other in str_split_1(id_others[2], fixed(","))) {
      grid[[id]] <- union(grid[[id]], other)
      grid[[other]] <- union(grid[[other]], id)
    }
  }

  coords <- grid_coords(grid)
  rownames(coords) <- coords$id
  coords$complex <- coords$row + coords$col * 1i

  # Try all 8 orientations (mirrored or not, 4 rotations each), anchoring
  # ID 1 at target_1 and checking where IDs 2 and 3 land
  base <- coords$complex
  i1 <- which(coords$id == "1")
  i2 <- which(coords$id == "2")
  i3 <- which(coords$id == "3")
  i_out <- which(coords$id == as.character(out_id))

  for (mirror in c(FALSE, TRUE)) {
    pts <- if (mirror) Conj(base) else base
    for (k in 0:3) {
      cand <- pts * 1i^k
      cand <- cand + (target_1 - cand[i1])
      if (cand[i2] == target_2 && cand[i3] == target_3) {
        return(cand[i_out])
      }
    }
  }

  stop("No orientation matches the targets")
}


input_small <- "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"
expected_small <- 12i + 22

testthat::expect_equal(
  compute(
    input_small,
    target_1 = 11i + 20,
    target_2 = 10i + 22,
    target_3 = 12i + 20,
    out_id = 7
  ),
  expected_small
)

input_large <- read_input(here("days/day06"))
print(compute(
  input_large,
  target_1 = 47i + 30,
  target_2 = 29i + 59,
  target_3 = 56i + 35,
  out_id = 2026
))
