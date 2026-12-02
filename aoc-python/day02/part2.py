from collections import Counter
from pathlib import Path

import pytest

import support

COLOURS = {"r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5}
N_COLOURS = len(COLOURS)


def dist(c: str, n: str) -> int:
    # Distance between two colours as strings
    next_colour = COLOURS[n]
    curr_colour = COLOURS[c]
    if next_colour > curr_colour:
        return next_colour - curr_colour
    else:
        return (N_COLOURS - curr_colour) + (next_colour % N_COLOURS)


def compute(s: str) -> int:
    # Colours are now a selection to choose the next from
    colours = Counter(s)
    new_s = ""
    curr_colour = "r"
    total_dist = 0

    while colours:
        # Select the next colour - check all colours available, pick one
        # with max distance from current colour
        max_dist = 0
        next_colour = ""
        for n in colours:
            if (next_dist := dist(curr_colour, n)) > max_dist:
                max_dist = next_dist
                next_colour = n

        # Decrement our colour, removing the copy (and deleting the entry)
        # if 0 left
        curr_colour = next_colour
        colours.subtract(curr_colour)
        if colours[curr_colour] == 0:
            del colours[curr_colour]

        # Increment distance and new order
        new_s += curr_colour
        total_dist += max_dist

    print(new_s)
    return total_dist


INPUT_S1 = "rybryb"
EXPECTED1 = 32
INPUT_S2 = "vrvbvg"
EXPECTED2 = 33
INPUT_S3 = "groovyyoyo"
EXPECTED3 = 55
INPUT_S4 = "roygbvroygbvroygbv"
EXPECTED4 = 103


@pytest.mark.parametrize(
    ("input_s", "expected"),
    (
        (INPUT_S1, EXPECTED1),
        (INPUT_S2, EXPECTED2),
        (INPUT_S3, EXPECTED3),
        (INPUT_S4, EXPECTED4),
    ),
)
def test(input_s: str, expected: int) -> None:
    assert compute(input_s) == expected


INPUT_TXT = Path(__file__).parent / "input.txt"


def main() -> int:
    print(compute(INPUT_S1))

    with open(INPUT_TXT) as f, support.timing():
        print(compute(f.read()))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
