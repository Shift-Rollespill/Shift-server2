// Spillbildet live i søkeren, gjort på samme måte som lb-phone: FiveM sin nettleser kobler spillets
// bilde til en WebGL-tekstur når teksturen får en bestemt rekke innstillinger (alle med texParameterf,
// og WRAP_T: CLAMP → MIRRORED_REPEAT → REPEAT → CLAMP). Bildet ligger med (0,0) nede til venstre, så det
// skal ikke snus. Teksturen gir av og til et helt svart bilde; da vises forrige gode bilde i stedet.
// Filtrene ligger i shaderen, så bildet som lagres ser ut som det du så.

// Søkeren tegnes i lav oppløsning (den er liten på skjermen); bare selve bildet tas i full oppløsning.
// pause: ingenting tegnes (fullskjerm uten filter, der spillet vises rett bak knappene), men capture virker.
export type GameView = { setFilter: (mode: number) => void; setPaused: (p: boolean) => void; setHiRes: (on: boolean) => void; capture: () => Promise<Blob | null>; stop: () => void };

const VS = `attribute vec2 a_position;
uniform vec4 crop;
varying highp vec2 uv;
void main() {
  vec2 t = (a_position + 1.0) * 0.5;
  uv = vec2(crop.x + t.x * crop.z, crop.y + t.y * crop.w);
  gl_Position = vec4(a_position, 0.0, 1.0);
}`;

// Pass 1: spillbildet (eller forrige bilde der spillbildet er svart) med filter, inn i en tekstur.
const FS_MAIN = `precision mediump float;
varying highp vec2 uv;
uniform sampler2D external_texture;
uniform sampler2D prev_frame;
uniform vec2 size;
uniform int mode;
void main() {
  vec3 c = texture2D(external_texture, uv).rgb;
  if (c == vec3(0.0)) { gl_FragColor = texture2D(prev_frame, gl_FragCoord.xy / size); return; }
  if (mode == 1) { float g = dot(c, vec3(0.299, 0.587, 0.114)); c = vec3(g); }
  else if (mode == 2) { c = vec3(c.r * 1.08 + 0.04, c.g * 1.02 + 0.01, c.b * 0.86); }
  else if (mode == 3) { c = vec3(c.r * 0.9, c.g * 0.98 + 0.01, c.b * 1.1 + 0.04); }
  gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}`;

// Pass 2: kopier resultatet til lerretet.
const VS_COPY = `attribute vec2 a_position;
varying highp vec2 uv;
void main() { uv = (a_position + 1.0) * 0.5; gl_Position = vec4(a_position, 0.0, 1.0); }`;
const FS_COPY = `precision mediump float;
varying highp vec2 uv;
uniform sampler2D src;
void main() { gl_FragColor = texture2D(src, uv); }`;

const MAX_SIDE = 1600;   // bildet som lagres
const PREVIEW_SIDE = 720; // søkeren

export function startGameView(canvas: HTMLCanvasElement, aspect: () => number): GameView | null {
  const gl = canvas.getContext('webgl', {
    antialias: false, depth: false, alpha: false, stencil: false,
    desynchronized: true, preserveDrawingBuffer: true, powerPreference: 'high-performance',
  });
  if (!gl) return null;

  const program = (vs: string, fs: string) => {
    const p = gl.createProgram()!;
    for (const [type, src] of [[gl.VERTEX_SHADER, vs], [gl.FRAGMENT_SHADER, fs]] as const) {
      const s = gl.createShader(type)!;
      gl.shaderSource(s, src);
      gl.compileShader(s);
      gl.attachShader(p, s);
    }
    gl.linkProgram(p);
    return gl.getProgramParameter(p, gl.LINK_STATUS) ? p : null;
  };
  const main = program(VS, FS_MAIN);
  const copy = program(VS_COPY, FS_COPY);
  if (!main || !copy) return null;

  const buf = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buf);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);

  // Teksturen spillbildet kobles til - nøyaktig samme rekkefølge som lb-phone.
  gl.activeTexture(gl.TEXTURE0);
  const game = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, game);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array([0, 0, 0, 255]));
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.MIRRORED_REPEAT);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);

  // To bilder vi bytter på: det nye tegnes inn i det ene mens det andre er «forrige bilde».
  const frames = [0, 1].map(() => {
    const tex = gl.createTexture()!;
    gl.bindTexture(gl.TEXTURE_2D, tex);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    const fb = gl.createFramebuffer()!;
    return { tex, fb, w: 0, h: 0 };
  });
  const sizeFrame = (f: (typeof frames)[number], w: number, h: number) => {
    if (f.w === w && f.h === h) return;
    gl.bindTexture(gl.TEXTURE_2D, f.tex);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
    gl.bindFramebuffer(gl.FRAMEBUFFER, f.fb);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, f.tex, 0);
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    f.w = w; f.h = h;
  };

  const attrib = (p: WebGLProgram) => {
    const loc = gl.getAttribLocation(p, 'a_position');
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
  };
  const u = {
    crop: gl.getUniformLocation(main, 'crop'), mode: gl.getUniformLocation(main, 'mode'), size: gl.getUniformLocation(main, 'size'),
    ext: gl.getUniformLocation(main, 'external_texture'), prev: gl.getUniformLocation(main, 'prev_frame'), src: gl.getUniformLocation(copy, 'src'),
  };

  let mode = 0;
  let alive = true;
  let raf = 0;
  let cur = 0;
  let preview = PREVIEW_SIDE;   // fullskjerm med filter vises i full oppløsning
  let limit = preview;
  let paused = false;

  const render = () => {
    const sw = window.innerWidth * (window.devicePixelRatio || 1);
    const sh = window.innerHeight * (window.devicePixelRatio || 1);
    const a = aspect();
    const g = sw / sh;
    // Klipp ut midten av skjermen i søkerens format.
    const [w, h] = a < g ? [a / g, 1] : [1, g / a];
    const scale = Math.min(1, limit / Math.max(w * sw, h * sh));
    const cw = Math.max(2, Math.round(w * sw * scale));
    const ch = Math.max(2, Math.round(h * sh * scale));
    if (canvas.width !== cw || canvas.height !== ch) { canvas.width = cw; canvas.height = ch; }
    frames.forEach((f) => sizeFrame(f, cw, ch));
    const next = frames[cur];
    const prev = frames[1 - cur];

    // Pass 1: inn i «next», med «prev» som reserve for svarte punkter.
    gl.useProgram(main);
    attrib(main);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, game);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, prev.tex);
    gl.uniform1i(u.ext, 0);
    gl.uniform1i(u.prev, 1);
    gl.uniform4f(u.crop, (1 - w) / 2, (1 - h) / 2, w, h);
    gl.uniform2f(u.size, cw, ch);
    gl.uniform1i(u.mode, mode);
    gl.bindFramebuffer(gl.FRAMEBUFFER, next.fb);
    gl.viewport(0, 0, cw, ch);
    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);

    // Pass 2: til lerretet.
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.useProgram(copy);
    attrib(copy);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, next.tex);
    gl.uniform1i(u.src, 0);
    gl.viewport(0, 0, cw, ch);
    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);

    cur = 1 - cur;
  };
  const loop = () => {
    if (!alive || paused) return;
    render();
    raf = requestAnimationFrame(loop);
  };
  raf = requestAnimationFrame(loop);
  // Venter n bilder fra spillet; mens søkeren står på pause tegnes de her.
  const waitFrames = (n: number) => new Promise<void>((res) => {
    let i = 0;
    const step = () => {
      if (!alive) return res();
      if (paused) render();
      if (++i >= n) res(); else requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  });

  return {
    setFilter: (m) => { mode = m; },
    setHiRes: (on) => { preview = on ? MAX_SIDE : PREVIEW_SIDE; limit = preview; },
    setPaused: (p) => {
      if (p === paused) return;
      paused = p;
      cancelAnimationFrame(raf);
      if (!p) raf = requestAnimationFrame(loop);
    },
    // Full oppløsning et øyeblikk, så tilbake til søkerens. Fra pause tegnes noen bilder først (det første
    // fra spillet kan være svart).
    capture: async () => {
      if (!alive) return null;
      limit = MAX_SIDE;
      await waitFrames(paused ? 3 : 2);
      const blob = await new Promise<Blob | null>((res) => (alive ? canvas.toBlob((b) => res(b), 'image/jpeg', 0.9) : res(null)));
      limit = preview;
      return blob;
    },
    stop: () => {
      alive = false;
      cancelAnimationFrame(raf);
      gl.getExtension('WEBGL_lose_context')?.loseContext();
    },
  };
}
