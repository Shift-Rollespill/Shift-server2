import sys, os
from PIL import Image
src, z, x0, y0, n, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
im = Image.new('RGB', (256*n, 256*n))
for i in range(n):
    for j in range(n):
        p = os.path.join(src, str(z), str(x0+i), f'{y0+j}.jpg')
        if os.path.exists(p): im.paste(Image.open(p).convert('RGB'), (256*i, 256*j))
im.save(out)
