#!/usr/bin/env python3

import re
import sys
from pathlib import Path

raw_path = Path(sys.argv[1])
actual_path = Path(sys.argv[2])
text = raw_path.read_text()

pattern = re.compile(
    r"The resulting binary tree is:(?: ?-?\d+)*"
    r"|The number of nodes that have exactly one child node is: -?\d+\."
)

matches = [" ".join(match.group(0).split()) for match in pattern.finditer(text)]
actual_path.write_text("\n".join(matches) + ("\n" if matches else ""))
