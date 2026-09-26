"""Regression check for the shipped radar texture, including its visible edge."""
import math
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
from build_circle_mask import SOURCE, DESTINATION, STAGE_ASPECT, texture_data

# Independently read the streamed SWF/GFx stage, rather than assuming that
# the projection correction still matches the assets loaded by this server.
def stage_aspect(path):
    bits = ''.join(f'{value:08b}' for value in path.read_bytes()[8:24])
    size = int(bits[:5], 2)
    coordinates = [int(bits[5 + i * size:5 + (i + 1) * size], 2) for i in range(4)]
    return (coordinates[1] - coordinates[0]) / (coordinates[3] - coordinates[2])


assert stage_aspect(SOURCE.with_name('minimap.gfx')) == STAGE_ASPECT
resources = SOURCE.parents[4]
assert stage_aspect(resources / '[sanders-ting]/shift_kart/stream/gfx/minimap.gfx') == STAGE_ASPECT

source = SOURCE.read_bytes()
result = DESTINATION.read_bytes()
assert source[:16] == result[:16]
original, _, _, _ = texture_data(source)
data, _, _, _ = texture_data(result)
ranges = []
textures = {}
for name in ('radarmasksm', 'radarmasklg'):
    _, old_start, old_width, old_height = texture_data(source, name)
    _, start, width, height = texture_data(result, name)
    assert (start, width, height) == (old_start, old_width, old_height)
    size = width * height // 2
    ranges.append((start, start + size))
    textures[name] = (start, width, height)

# Dictionary structure and all unrelated bytes remain untouched.
for start, end in sorted(ranges, reverse=True):
    del original[start:end]
    del data[start:end]
assert data == original


def sample(data, start, width, x, y):
    offset = start + ((y // 4) * (width // 4) + x // 4) * 8
    c0, c1, indices = struct.unpack_from('<HHI', data, offset)
    # Decode BC1's red channel (the mask uses grayscale RGB).
    r0, r1 = ((c0 >> 11) & 31) * 255 / 31, ((c1 >> 11) & 31) * 255 / 31
    palette = (r0, r1, (2 * r0 + r1) / 3, (r0 + 2 * r1) / 3)
    return palette[(indices >> (2 * ((y % 4) * 4 + x % 4))) & 3]


rendered, _, _, _ = texture_data(result)
payloads = []
for name, (start, width, height) in textures.items():
    size = width * height // 2
    payloads.append(rendered[start:start + size])
    # The crop is narrower inside the landscape stage, but circular on screen.
    assert sample(rendered, start, width, 0, height // 2) == 0
    assert sample(rendered, start, width, width - 1, height // 2) == 0
    assert sample(rendered, start, width, width // 2, 0) > 200
    assert sample(rendered, start, width, width // 2, height - 1) > 200
    left = math.ceil(width * (1 - 1 / STAGE_ASPECT) / 2)
    right = width - 1 - left
    assert sample(rendered, start, width, left, height // 2) > 127
    assert sample(rendered, start, width, right, height // 2) > 127
    for degrees in range(360):
        angle = math.radians(degrees)
        for radius, white in ((0.98, True), (1.02, False)):
            x = int((1 + radius * math.cos(angle) / STAGE_ASPECT) * width / 2)
            y = int((1 + radius * math.sin(angle)) * height / 2)
            if 0 <= x < width and 0 <= y < height:
                actual = sample(rendered, start, width, x, y) > 127
                assert actual == white, (name, degrees, radius, x, y)

assert payloads[0] == payloads[1], 'small and large radar masks must match'

print('PASS: both radar masks match the UI circle on a 191:136 native stage; circular boundary at 360 angles; unrelated texture data unchanged')
