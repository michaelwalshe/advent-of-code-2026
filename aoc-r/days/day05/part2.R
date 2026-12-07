here::i_am("days/day05/part1.R")
library(here)

source(here("R", "utils.R"))

library(stringr)
library(purrr)

# All button primitives ---- 

appd <- function(x, a) {
  x * 10 + a
}

mult <- function(x, a) {
  x * a
}

div <- function(x, a) {
  x %/% a
}

replace <- function(x, a, b) {
  # With fixed asii and small inputs, base R faster
  as.numeric(gsub(a, b, x, fixed = TRUE))
}

oct <- function(x) {
  as.numeric(sprintf("%o", x))
}

bksp <- function(x) {
  x %/% 10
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

# Makes a fancy microwave button 'safe'
make_safe <- function(button) {
  force(button)
  \(x) {
    res <- button(x)
    if (res < 10000) {
      res
    } else {
      x
    }
  }
}

# Main compute
compute <- function(s = "") {
  # Parse input into a list of button functions
  buttons_str <- str_split_1(s, "\\s")
  n_buttons <- length(buttons_str)
  buttons <- vector("list", n_buttons)
  for (i in seq_along(buttons_str)) {
    buttons[[i]] <- make_safe(parse_button(buttons_str[[i]]))
  }

  # Number scan - safety check means cant go above 9999
  # seen[v + 1] is TRUE once v is reached, so start with seen[1] = TRUE
  seen <- logical(10000)
  seen[1] <- TRUE
  # queue of numbers to check, head is next item to check, tail is last item
  # put into queue
  queue <- numeric(10000)
  head <- 1
  tail <- 1
  while (head <= tail) {
    # Get a next potential value to check, increment checker
    curr_num <- queue[head]
    head <- head + 1

    # For each button, try inputing at this value
    for (b in buttons) {
      next_num <- b(curr_num)

      # If this moved the numbers, and we haven't seen it, then
      # add to seen and add to end of queue
      if (next_num != curr_num && !seen[next_num + 1]) {
        seen[next_num + 1] <- TRUE
        tail <- tail + 1
        queue[tail] <- next_num
      }
    }
  }

  sum(which(seen) - 1)
}


input_small <- "[9] [*9] [/2] [1->9] [oct] [bksp]"
expected_small <- 35332647

print(compute(input_small))

testthat::expect_equal(compute(input_small), expected_small)

input_large <- read_input(here("days/day05"))
print(compute(input_large))
