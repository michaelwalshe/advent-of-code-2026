from __future__ import annotations

import contextlib
import enum
import os
import sys
import time
import urllib.error
import urllib.request
from collections.abc import Generator, Iterable
from pathlib import Path
from shutil import copytree
from typing import NamedTuple

type Coord = tuple[int, int]


@contextlib.contextmanager
def timing(name: str = "") -> Generator[None]:
    before = time.perf_counter()
    try:
        yield
    finally:
        t = (time.perf_counter() - before) * 1000
        unit = "ms"
        if t < 100:
            t *= 1000
            unit = "μs"
        suffix = f" ({name})" if name else ""
        print(f"> {int(t)} {unit}{suffix}", file=sys.stderr, flush=True)


def get_cookie(root: Path) -> str:
    """Session cookie from AOC_SESSION, falling back to root/.env."""
    cookie = os.environ.get("AOC_SESSION")
    if cookie is None:
        env_file = root / ".env"
        if not env_file.exists():
            raise FileNotFoundError(f"Set AOC_SESSION or create {env_file}")
        cookie = env_file.read_text(encoding="utf-8")
    cookie = cookie.strip()
    if not cookie.startswith("session="):
        cookie = f"session={cookie}"
    return cookie


def get_input(year: int, day: int, *, cookie: str) -> str:
    url = f"https://adventofcode.com/{year}/day/{day}/input"
    req = urllib.request.Request(url, headers={"Cookie": cookie})
    with urllib.request.urlopen(req) as resp:
        return resp.read().decode()


def download_input(
    day: int, daypath: Path, *, year: int, cookie: str, attempts: int = 5
) -> str:
    for _ in range(attempts):
        try:
            s = get_input(year, day, cookie=cookie)
        except urllib.error.URLError as e:
            print(f"zzz: not ready yet: {e}")
            time.sleep(1)
        else:
            break
    else:
        raise SystemExit(f"timed out after {attempts} attempts")

    (daypath / "input.txt").write_text(s, encoding="utf-8")

    lines = s.splitlines()
    for line in lines[:10]:
        print(line[:80])
    if len(lines) > 10:
        print("...")

    return s


def create_day(day: int, *, year: int, root: Path) -> Path:
    """Copy root/day00 to root/dayNN and download that day's input into it."""
    daypath = root / f"day{day:02}"

    if daypath.exists():
        raise ValueError(f"Directory {daypath.name} already exists")

    cookie = get_cookie(root)
    copytree(root / "day00", daypath)
    download_input(day, daypath, year=year, cookie=cookie)
    return daypath


def adjacent_4(x: int, y: int) -> Generator[Coord]:
    yield x, y - 1
    yield x + 1, y
    yield x, y + 1
    yield x - 1, y


def adjacent_8(x: int, y: int) -> Generator[Coord]:
    for y_d in (-1, 0, 1):
        for x_d in (-1, 0, 1):
            if y_d == x_d == 0:
                continue
            yield x + x_d, y + y_d


class Bound(NamedTuple):
    min: int
    max: int

    @property
    def range(self) -> range:
        return range(self.min, self.max + 1)


def bounds(points: Iterable[tuple[int, ...]]) -> tuple[Bound, ...]:
    return tuple(Bound(min(dim), max(dim)) for dim in zip(*points, strict=True))


def parse_coords_int(s: str) -> dict[Coord, int]:
    return {
        (x, y): int(c)
        for y, line in enumerate(s.splitlines())
        for x, c in enumerate(line)
    }


def parse_coords_hash(s: str) -> set[Coord]:
    return {
        (x, y)
        for y, line in enumerate(s.splitlines())
        for x, c in enumerate(line)
        if c == "#"
    }


def parse_numbers_split(s: str) -> list[int]:
    return [int(x) for x in s.split()]


def parse_numbers_comma(s: str) -> list[int]:
    return [int(x) for x in s.strip().split(",")]


def format_coords_hash(coords: set[Coord]) -> str:
    (min_x, max_x), (min_y, max_y) = bounds(coords)
    return "\n".join(
        "".join("#" if (x, y) in coords else "." for x in range(min_x, max_x + 1))
        for y in range(min_y, max_y + 1)
    )


def print_coords_hash(coords: set[Coord]) -> None:
    print(format_coords_hash(coords))


class Direction4(enum.Enum):
    UP = (0, -1)
    RIGHT = (1, 0)
    DOWN = (0, 1)
    LEFT = (-1, 0)

    def __init__(self, x: int, y: int) -> None:
        self.x, self.y = x, y

    def _rotate(self, steps: int) -> Direction4:
        members = list(type(self))
        return members[(members.index(self) + steps) % len(members)]

    @property
    def cw(self) -> Direction4:
        return self._rotate(1)

    @property
    def ccw(self) -> Direction4:
        return self._rotate(-1)

    @property
    def opposite(self) -> Direction4:
        return self._rotate(2)

    def apply(self, x: int, y: int, *, n: int = 1) -> Coord:
        return self.x * n + x, self.y * n + y
