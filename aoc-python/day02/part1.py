from pathlib import Path

import pytest

import support

COLOURS = {
    "r": 0,
    "o": 1,
    "y": 2,
    "g": 3,
    "b": 4,
    "v": 5
}
N_COLOURS = len(COLOURS)

def compute(s: str) -> int:
    
    total_dist = 0
    curr_colour = 0
    for c in s:
        next_colour = COLOURS[c]
        if next_colour > curr_colour:
            total_dist += next_colour - curr_colour
        else:
            total_dist += (N_COLOURS - curr_colour) + (next_colour % N_COLOURS)
        curr_colour = next_colour
    return total_dist


INPUT_S1 = 'roygbv'
EXPECTED1 = 11
INPUT_S2 = 'vbgyor'
EXPECTED2 = 30
INPUT_S3 = 'vvvvvv'
EXPECTED3 = 35

@pytest.mark.parametrize(
    ('input_s', 'expected'),
    (
        (INPUT_S1, EXPECTED1),
        (INPUT_S2, EXPECTED2),
        (INPUT_S3, EXPECTED3),
    ),
)
def test(input_s: str, expected: int) -> None:
    assert compute(input_s) == expected


INPUT_TXT = Path(__file__).parent / 'input.txt'


def main() -> int:
    print(compute(INPUT_S1))

    with open(INPUT_TXT) as f, support.timing():
        print(compute(f.read()))

    return 0


if __name__ == '__main__':
    raise SystemExit(main())
