here::i_am("days/day01/part1.R")
library(here)

source(here("R", "utils.R"))

library(dplyr)
library(stringr)
library(purrr)

compute <- function(s = "") {
  s |> 
    str_split_1("\\n") |> 
    as.numeric() |> 
    as_tibble() |> 
    count(value) |> 
    arrange(desc(n)) |> 
    head(3) |> 
    pull(value) |> 
    prod()
}


input_small <- "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"
expected_small <- 186276

testthat::expect_equal(compute(input_small), expected_small)

input_large <- read_input(here("days/day01"))
print(compute(input_large))

