"""Self-check without Nautilus: python3 test.py"""
import runpy
from pathlib import Path

launcher = runpy.run_path(str(Path(__file__).with_name("nautilus")))
patch = launcher["patch"]

for replacements in launcher["PATCHES"].values():
    stock = "<a/>" + "<b/>".join(old for old, _ in replacements)
    result = patch(stock, replacements)
    assert all(new in result for _, new in replacements)
    for broken in ("<a/>", stock + stock):
        try:
            patch(broken, replacements)
        except ValueError:
            continue
        raise AssertionError("a layout that does not fit must be rejected")
print("ok")
