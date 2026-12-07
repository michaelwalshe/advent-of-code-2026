here::i_am("days/day05/part1.R")
library(here)

source(here("R", "utils.R"))

library(stringr)
library(purrr)

# All button primitives ---- 

appd <- function(x, a) {
  if (x == 0) {
    a
  } else {
    as.numeric(str_c(x, a))
  }
}

mult <- function(x, a) {
  x * a
}

div <- function(x, a) {
  x %/% a
}

replace <- function(x, a, b) {
  as.numeric(str_replace_all(x, as.character(a), as.character(b)))
}

oct <- function(x) {
  as.numeric(sprintf("%o", x))
}

bksp <- function(x) {
  c <- as.character(x)
  if (str_length(c) == 1) {
    0
  } else {
    as.numeric(str_sub(c, start = 1, end = str_length(c) - 1))
  }
}

# Parse a button string to the relevant partial function
parse_button <- function(button_str) {
  button_str <- str_remove_all(button_str, "\\[|\\]")
  if (str_length(button_str) == 1) {
    return(\(x) appd(x, as.numeric(button_str)))
  }
  if (button_str == "oct") {
    return(oct)
  }
  if (button_str == "bksp") {
    return(bksp)
  }
  first_char <- str_sub(button_str, 1, 1)
  if (first_char == "*") {
    return(
      \(x) mult(x, as.numeric(str_sub(button_str, 2, 2)))
    )
  }
  if (first_char == "/") {
    return(
      \(x) div(x, as.numeric(str_sub(button_str, 2, 2)))
    )
  }

  ab <- str_split_1(button_str, fixed("->"))
  return(\(x) replace(x, ab[1], ab[2]))
}

# Main compute
compute <- function(s = "") {
  # Parse input into a list of button functions
  buttons_str <- str_split_1(s, "\\s")
  n_buttons <- length(buttons_str)
  buttons <- vector("list", n_buttons)
  for (i in seq_along(buttons_str)) {
    buttons[[i]] <- parse_button(buttons_str[[i]])
  }

  # Initialise to 0 value with 0 buttons pressed
  all_numbers <- matrix(c(0, 0), nrow = 1)
  to_check <- all_numbers
  while (length(to_check) > 0) {
    # Get a next potential value to check, removing from next button matrix
    curr_num <- to_check[1, 1]
    curr_presses <- to_check[1, 2]
    to_check <- to_check[to_check[,1] != curr_num, , drop = FALSE]

    # For each button, try inputing at this value
    for (b in buttons) {
      next_num <- b(curr_num)
      next_presses <- curr_presses + 1

      # Check if this gives a number we already have
      existing_num <- all_numbers[all_numbers[, 1] == next_num, ]
      if (length(existing_num) > 0) {
        # if so check if we reached it in less nbutton presses, if so replace
        # as can reach more buttons from here
        if (existing_num[2] > curr_presses + 1) {
          all_numbers[
            all_numbers[1, ] == next_num,
          ] <- c(next_num, curr_presses + 1)
          if (next_presses < 3) {
            # If not yet over 3 presses, add this to values to check
            to_check <- rbind(to_check, c(next_num, next_presses))
          }
        }
      } else {
        # Add new number, add to values to check if lt 3 presses to get here
        all_numbers <- rbind(all_numbers, c(next_num, next_presses))
        if (next_presses < 3) {
          to_check <- rbind(to_check, c(next_num, next_presses))
        }
      }
    }
  }

  sum(all_numbers[,1])
}


input_small <- "[9] [*9] [/2] [1->9] [oct] [bksp]"
expected_small <- 4268

print(compute(input_small))

testthat::expect_equal(compute(input_small), expected_small)

input_large <- read_input(here("days/day05"))
print(compute(input_large))
