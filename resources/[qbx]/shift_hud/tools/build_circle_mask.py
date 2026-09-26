"""Build the radar's normalized clipping mask without changing its RSC layout.

The source texture is 512x396 with a pixel-space circle and horizontal padding.
GTA samples the entire texture into the square minimap, making that circle oval.
The native viewport preserves the 191:136 stage to avoid squashed blips.
Crop that rectangle to a circle matching the square NUI border.
Both radar masks receive the same corrected crop so GTA cannot switch back to
a wider mask while initializing or changing radar mode. Dictionary metadata
stays intact.
"""
from pathlib import Path
import struct
import zlib

STAGE_ASPECT = 191 / 136

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'tools' / 'archived-stream' / 'circlemap-original.ytd'
DESTINATION = ROOT / 'stream' / 'circlemap.ytd'


def texture_location(data, texture_name):
    array = struct.unpack_from('<Q', data, 0x30)[0] - 0x50000000
    count = struct.unpack_from('<H', data, 0x38)[0]
    for index in range(count):
        entry = struct.unpack_from('<Q', data, array + index * 8)[0] - 0x50000000
        name = struct.unpack_from('<Q', data, entry + 0x28)[0] - 0x50000000
        if data[name:data.index(0, name)] != texture_name.encode():
            continue
        width, height, depth, stride = struct.unpack_from('<4H', data, entry + 0x50)
        assert data[entry + 0x58:entry + 0x5c] == b'DXT1'
        assert depth == 1 and data[entry + 0x5d] == 1
        assert width % 4 == height % 4 == 0 and stride == width // 2
        pointer = struct.unpack_from('<Q', data, entry + 0x70)[0]
        start = 8192 + pointer - 0x60000000
        size = width * height // 2
        assert 0 <= start < start + size <= len(data)
        return start, width, height
    raise AssertionError(f'{texture_name} not found')


def texture_data(file_bytes, texture_name='radarmasksm'):
    assert file_bytes[:4] == b'RSC7', 'Expected the legacy RSC7 dictionary'
    # This source has an 8 KiB system page, followed by graphics pages.
    assert struct.unpack_from('<I', file_bytes, 8)[0] == 0x20000
    data = bytearray(zlib.decompress(file_bytes[16:], -15))
    start, width, height = texture_location(data, texture_name)
    return data, start, width, height


def build_mask(width, height):
    blocks = bytearray()
    palette = (255, 0, 170, 85)
    for by in range(0, height, 4):
        for bx in range(0, width, 4):
            indices = 0
            for py in range(4):
                for px in range(4):
                    # Four subpixel samples soften the clipping edge.
                    inside = sum(
                        (((bx + px + sx) / width * 2 - 1) * STAGE_ASPECT) ** 2
                        + ((by + py + sy) / height * 2 - 1) ** 2 <= 1
                        for sx in (0.25, 0.75) for sy in (0.25, 0.75)
                    )
                    value = inside * 255 / 4
                    index = min(range(4), key=lambda i: abs(palette[i] - value))
                    indices |= index << (2 * (py * 4 + px))
            blocks.extend(struct.pack('<HHI', 0xffff, 0, indices))
    return blocks


def build():
    source = SOURCE.read_bytes()
    assert source[:4] == b'RSC7'
    data = bytearray(zlib.decompress(source[16:], -15))
    dimensions = None
    for texture_name in ('radarmasksm', 'radarmasklg'):
        start, width, height = texture_location(data, texture_name)
        mask = build_mask(width, height)
        data[start:start + len(mask)] = mask
        dimensions = (width, height)
    compressor = zlib.compressobj(level=9, wbits=-15)
    DESTINATION.write_bytes(source[:16] + compressor.compress(data) + compressor.flush())
    width, height = dimensions
    print(f'Built {DESTINATION.name}: both masks {width}x{height}, circle cropped from an undistorted 191:136 stage')


if __name__ == '__main__':
    build()
