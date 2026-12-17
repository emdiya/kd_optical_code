"""Independent PNG round-trip verifier. Requires pillow and zxing-cpp."""
from pathlib import Path
import sys
from PIL import Image
import zxingcpp

root = Path(sys.argv[1])
images = sorted(root.glob("*.png"))
assert len(images) == 6, f"Expected 6 fixtures, got {len(images)}"
for image in images:
    expected = image.with_suffix(".txt").read_text(encoding="utf-8")
    with Image.open(image) as source:
        result = zxingcpp.read_barcode(source.convert("RGB"))
    assert result is not None, f"Could not decode {image.name}"
    assert result.text == expected, f"Payload mismatch: {image.name}"
    print(f"PASS {image.name}")
