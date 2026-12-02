from pathlib import Path

import support

ROOT = Path(__file__).parent
YEAR = 2026

support.create_day(2, year=YEAR, root=ROOT)
