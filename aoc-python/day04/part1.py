from pathlib import Path

import pytest

import support


def min_seq(barcode: str) -> int:
    for len_seq in range(1, len(barcode)):
        test_seq = ["?"] * len_seq
        ok_seq_length = True
        for start in range(0, len(barcode), len_seq):
            barcode_chunk = barcode[start:(start + len_seq)]
            for i, bc in enumerate(barcode_chunk):
                tc = test_seq[i]
                if tc == '?':
                    if bc != '?':
                        test_seq[i] = bc
                    continue
                if bc == '?' or test_seq[i] == bc:
                    continue
                ok_seq_length = False
            if not ok_seq_length:
                break
        if ok_seq_length:
            return len_seq
    return len(barcode)


def compute(s: str) -> int:
    lines = s.splitlines()
    tot_instructions = 0
    for line in lines:
        tot_instructions += min_seq(line)
 
    return tot_instructions


INPUT_S = '''\
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
'''
EXPECTED = 16


@pytest.mark.parametrize(
    ('input_s', 'expected'),
    (
        (INPUT_S, EXPECTED),
    ),
)
def test(input_s: str, expected: int) -> None:
    assert compute(input_s) == expected


INPUT_TXT = Path(__file__).parent / 'input.txt'


def main() -> int:
    print(compute(INPUT_S))

    with open(INPUT_TXT) as f, support.timing():
        print(compute(f.read()))

    return 0


if __name__ == '__main__':
    raise SystemExit(main())
