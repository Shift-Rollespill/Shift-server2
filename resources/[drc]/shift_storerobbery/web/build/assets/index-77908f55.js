var Rn = Object.defineProperty;
var Vn = (n, e, t) =>
  e in n
    ? Rn(n, e, { enumerable: !0, configurable: !0, writable: !0, value: t })
    : (n[e] = t);
var _t = (n, e, t) => (Vn(n, typeof e != "symbol" ? e + "" : e, t), t);
(function () {
  const e = document.createElement("link").relList;
  if (e && e.supports && e.supports("modulepreload")) return;
  for (const l of document.querySelectorAll('link[rel="modulepreload"]')) s(l);
  new MutationObserver((l) => {
    for (const i of l)
      if (i.type === "childList")
        for (const o of i.addedNodes)
          o.tagName === "LINK" && o.rel === "modulepreload" && s(o);
  }).observe(document, { childList: !0, subtree: !0 });
  function t(l) {
    const i = {};
    return (
      l.integrity && (i.integrity = l.integrity),
      l.referrerPolicy && (i.referrerPolicy = l.referrerPolicy),
      l.crossOrigin === "use-credentials"
        ? (i.credentials = "include")
        : l.crossOrigin === "anonymous"
        ? (i.credentials = "omit")
        : (i.credentials = "same-origin"),
      i
    );
  }
  function s(l) {
    if (l.ep) return;
    l.ep = !0;
    const i = t(l);
    fetch(l.href, i);
  }
})();
function oe() {}
const Fn = (n) => n;
function Bn(n, e) {
  for (const t in e) n[t] = e[t];
  return n;
}
function In(n) {
  return n();
}
function Ot() {
  return Object.create(null);
}
function fe(n) {
  n.forEach(In);
}
function Et(n) {
  return typeof n == "function";
}
function we(n, e) {
  return n != n
    ? e == e
    : n !== e || (n && typeof n == "object") || typeof n == "function";
}
let lt;
function at(n, e) {
  return n === e
    ? !0
    : (lt || (lt = document.createElement("a")), (lt.href = e), n === lt.href);
}
function Kn(n) {
  return Object.keys(n).length === 0;
}
function Hn(n, e, t, s) {
  if (n) {
    const l = Tn(n, e, t, s);
    return n[0](l);
  }
}
function Tn(n, e, t, s) {
  return n[1] && s ? Bn(t.ctx.slice(), n[1](s(e))) : t.ctx;
}
function jn(n, e, t, s) {
  if (n[2] && s) {
    const l = n[2](s(t));
    if (e.dirty === void 0) return l;
    if (typeof l == "object") {
      const i = [],
        o = Math.max(e.dirty.length, l.length);
      for (let a = 0; a < o; a += 1) i[a] = e.dirty[a] | l[a];
      return i;
    }
    return e.dirty | l;
  }
  return e.dirty;
}
function Un(n, e, t, s, l, i) {
  if (l) {
    const o = Tn(e, t, s, i);
    n.p(o, l);
  }
}
function Wn(n) {
  if (n.ctx.length > 32) {
    const e = [],
      t = n.ctx.length / 32;
    for (let s = 0; s < t; s++) e[s] = -1;
    return e;
  }
  return -1;
}
function it(n) {
  return n ?? "";
}
function Rt(n) {
  const e = typeof n == "string" && n.match(/^\s*(-?[\d.]+)([^\s]*)\s*$/);
  return e ? [parseFloat(e[1]), e[2] || "px"] : [n, "px"];
}
const Sn = typeof window < "u";
let zn = Sn ? () => window.performance.now() : () => Date.now(),
  It = Sn ? (n) => requestAnimationFrame(n) : oe;
const Ne = new Set();
function An(n) {
  Ne.forEach((e) => {
    e.c(n) || (Ne.delete(e), e.f());
  }),
    Ne.size !== 0 && It(An);
}
function Xn(n) {
  let e;
  return (
    Ne.size === 0 && It(An),
    {
      promise: new Promise((t) => {
        Ne.add((e = { c: n, f: t }));
      }),
      abort() {
        Ne.delete(e);
      },
    }
  );
}
function r(n, e) {
  n.appendChild(e);
}
function Nn(n) {
  if (!n) return document;
  const e = n.getRootNode ? n.getRootNode() : n.ownerDocument;
  return e && e.host ? e : n.ownerDocument;
}
function Yn(n) {
  const e = p("style");
  return (e.textContent = "/* empty */"), Gn(Nn(n), e), e.sheet;
}
function Gn(n, e) {
  return r(n.head || n, e), e.sheet;
}
function M(n, e, t) {
  n.insertBefore(e, t || null);
}
function q(n) {
  n.parentNode && n.parentNode.removeChild(n);
}
function ze(n, e) {
  for (let t = 0; t < n.length; t += 1) n[t] && n[t].d(e);
}
function p(n) {
  return document.createElement(n);
}
function F(n) {
  return document.createTextNode(n);
}
function b() {
  return F(" ");
}
function de() {
  return F("");
}
function N(n, e, t, s) {
  return n.addEventListener(e, t, s), () => n.removeEventListener(e, t, s);
}
function Jn(n) {
  return function (e) {
    return e.preventDefault(), n.call(this, e);
  };
}
function Qn(n) {
  return function (e) {
    return e.stopPropagation(), n.call(this, e);
  };
}
function c(n, e, t) {
  t == null
    ? n.removeAttribute(e)
    : n.getAttribute(e) !== t && n.setAttribute(e, t);
}
function Zn(n) {
  return n === "" ? null : +n;
}
function $n(n) {
  return Array.from(n.childNodes);
}
function ie(n, e) {
  (e = "" + e), n.data !== e && (n.data = e);
}
function Vt(n, e) {
  n.value = e ?? "";
}
function z(n, e, t, s) {
  t == null
    ? n.style.removeProperty(e)
    : n.style.setProperty(e, t, s ? "important" : "");
}
function ot(n, e, t) {
  n.classList.toggle(e, !!t);
}
function xn(n, e, { bubbles: t = !1, cancelable: s = !1 } = {}) {
  return new CustomEvent(n, { detail: e, bubbles: t, cancelable: s });
}
const ct = new Map();
let ut = 0;
function es(n) {
  let e = 5381,
    t = n.length;
  for (; t--; ) e = ((e << 5) - e) ^ n.charCodeAt(t);
  return e >>> 0;
}
function ts(n, e) {
  const t = { stylesheet: Yn(e), rules: {} };
  return ct.set(n, t), t;
}
function Ft(n, e, t, s, l, i, o, a = 0) {
  const u = 16.666 / s;
  let f = `{
`;
  for (let E = 0; E <= 1; E += u) {
    const T = e + (t - e) * i(E);
    f +=
      E * 100 +
      `%{${o(T, 1 - T)}}
`;
  }
  const d =
      f +
      `100% {${o(t, 1 - t)}}
}`,
    m = `__svelte_${es(d)}_${a}`,
    g = Nn(n),
    { stylesheet: w, rules: h } = ct.get(g) || ts(g, n);
  h[m] ||
    ((h[m] = !0), w.insertRule(`@keyframes ${m} ${d}`, w.cssRules.length));
  const _ = n.style.animation || "";
  return (
    (n.style.animation = `${
      _ ? `${_}, ` : ""
    }${m} ${s}ms linear ${l}ms 1 both`),
    (ut += 1),
    m
  );
}
function ns(n, e) {
  const t = (n.style.animation || "").split(", "),
    s = t.filter(
      e ? (i) => i.indexOf(e) < 0 : (i) => i.indexOf("__svelte") === -1
    ),
    l = t.length - s.length;
  l && ((n.style.animation = s.join(", ")), (ut -= l), ut || ss());
}
function ss() {
  It(() => {
    ut ||
      (ct.forEach((n) => {
        const { ownerNode: e } = n.stylesheet;
        e && q(e);
      }),
      ct.clear());
  });
}
let Xe;
function We(n) {
  Xe = n;
}
function Dn() {
  if (!Xe) throw new Error("Function called outside component initialization");
  return Xe;
}
function Ln(n) {
  Dn().$$.on_mount.push(n);
}
function ls(n) {
  Dn().$$.on_destroy.push(n);
}
function is(n, e) {
  const t = n.$$.callbacks[e.type];
  t && t.slice().forEach((s) => s.call(this, e));
}
const Ae = [],
  Bt = [];
let De = [];
const Kt = [],
  os = Promise.resolve();
let yt = !1;
function rs() {
  yt || ((yt = !0), os.then(Pn));
}
function Le(n) {
  De.push(n);
}
const vt = new Set();
let Ie = 0;
function Pn() {
  if (Ie !== 0) return;
  const n = Xe;
  do {
    try {
      for (; Ie < Ae.length; ) {
        const e = Ae[Ie];
        Ie++, We(e), as(e.$$);
      }
    } catch (e) {
      throw ((Ae.length = 0), (Ie = 0), e);
    }
    for (We(null), Ae.length = 0, Ie = 0; Bt.length; ) Bt.pop()();
    for (let e = 0; e < De.length; e += 1) {
      const t = De[e];
      vt.has(t) || (vt.add(t), t());
    }
    De.length = 0;
  } while (Ae.length);
  for (; Kt.length; ) Kt.pop()();
  (yt = !1), vt.clear(), We(n);
}
function as(n) {
  if (n.fragment !== null) {
    n.update(), fe(n.before_update);
    const e = n.dirty;
    (n.dirty = [-1]),
      n.fragment && n.fragment.p(n.ctx, e),
      n.after_update.forEach(Le);
  }
}
function cs(n) {
  const e = [],
    t = [];
  De.forEach((s) => (n.indexOf(s) === -1 ? e.push(s) : t.push(s))),
    t.forEach((s) => s()),
    (De = e);
}
let je;
function us() {
  return (
    je ||
      ((je = Promise.resolve()),
      je.then(() => {
        je = null;
      })),
    je
  );
}
function bt(n, e, t) {
  n.dispatchEvent(xn(`${e ? "intro" : "outro"}${t}`));
}
const rt = new Set();
let be;
function Tt() {
  be = { r: 0, c: [], p: be };
}
function St() {
  be.r || fe(be.c), (be = be.p);
}
function le(n, e) {
  n && n.i && (rt.delete(n), n.i(e));
}
function ce(n, e, t, s) {
  if (n && n.o) {
    if (rt.has(n)) return;
    rt.add(n),
      be.c.push(() => {
        rt.delete(n), s && (t && n.d(1), s());
      }),
      n.o(e);
  } else s && s();
}
const fs = { duration: 0 };
function ft(n, e, t, s) {
  let i = e(n, t, { direction: "both" }),
    o = s ? 0 : 1,
    a = null,
    u = null,
    f = null,
    d;
  function m() {
    f && ns(n, f);
  }
  function g(h, _) {
    const E = h.b - o;
    return (
      (_ *= Math.abs(E)),
      {
        a: o,
        b: h.b,
        d: E,
        duration: _,
        start: h.start,
        end: h.start + _,
        group: h.group,
      }
    );
  }
  function w(h) {
    const {
        delay: _ = 0,
        duration: E = 300,
        easing: T = Fn,
        tick: y = oe,
        css: D,
      } = i || fs,
      L = { start: zn() + _, b: h };
    h || ((L.group = be), (be.r += 1)),
      "inert" in n &&
        (h ? d !== void 0 && (n.inert = d) : ((d = n.inert), (n.inert = !0))),
      a || u
        ? (u = L)
        : (D && (m(), (f = Ft(n, o, h, E, _, T, D))),
          h && y(0, 1),
          (a = g(L, E)),
          Le(() => bt(n, h, "start")),
          Xn((j) => {
            if (
              (u &&
                j > u.start &&
                ((a = g(u, E)),
                (u = null),
                bt(n, a.b, "start"),
                D && (m(), (f = Ft(n, o, a.b, a.duration, 0, T, i.css)))),
              a)
            ) {
              if (j >= a.end)
                y((o = a.b), 1 - o),
                  bt(n, a.b, "end"),
                  u || (a.b ? m() : --a.group.r || fe(a.group.c)),
                  (a = null);
              else if (j >= a.start) {
                const P = j - a.start;
                (o = a.a + a.d * T(P / a.duration)), y(o, 1 - o);
              }
            }
            return !!(a || u);
          }));
  }
  return {
    run(h) {
      Et(i)
        ? us().then(() => {
            (i = i({ direction: h ? "in" : "out" })), w(h);
          })
        : w(h);
    },
    end() {
      m(), (a = u = null);
    },
  };
}
function ge(n) {
  return (n == null ? void 0 : n.length) !== void 0 ? n : Array.from(n);
}
function Te(n) {
  n && n.c();
}
function ke(n, e, t) {
  const { fragment: s, after_update: l } = n.$$;
  s && s.m(e, t),
    Le(() => {
      const i = n.$$.on_mount.map(In).filter(Et);
      n.$$.on_destroy ? n.$$.on_destroy.push(...i) : fe(i),
        (n.$$.on_mount = []);
    }),
    l.forEach(Le);
}
function Ce(n, e) {
  const t = n.$$;
  t.fragment !== null &&
    (cs(t.after_update),
    fe(t.on_destroy),
    t.fragment && t.fragment.d(e),
    (t.on_destroy = t.fragment = null),
    (t.ctx = []));
}
function ds(n, e) {
  n.$$.dirty[0] === -1 && (Ae.push(n), rs(), n.$$.dirty.fill(0)),
    (n.$$.dirty[(e / 31) | 0] |= 1 << e % 31);
}
function qe(n, e, t, s, l, i, o = null, a = [-1]) {
  const u = Xe;
  We(n);
  const f = (n.$$ = {
    fragment: null,
    ctx: [],
    props: i,
    update: oe,
    not_equal: l,
    bound: Ot(),
    on_mount: [],
    on_destroy: [],
    on_disconnect: [],
    before_update: [],
    after_update: [],
    context: new Map(e.context || (u ? u.$$.context : [])),
    callbacks: Ot(),
    dirty: a,
    skip_bound: !1,
    root: e.target || u.$$.root,
  });
  o && o(f.root);
  let d = !1;
  if (
    ((f.ctx = t
      ? t(n, e.props || {}, (m, g, ...w) => {
          const h = w.length ? w[0] : g;
          return (
            f.ctx &&
              l(f.ctx[m], (f.ctx[m] = h)) &&
              (!f.skip_bound && f.bound[m] && f.bound[m](h), d && ds(n, m)),
            g
          );
        })
      : []),
    f.update(),
    (d = !0),
    fe(f.before_update),
    (f.fragment = s ? s(f.ctx) : !1),
    e.target)
  ) {
    if (e.hydrate) {
      const m = $n(e.target);
      f.fragment && f.fragment.l(m), m.forEach(q);
    } else f.fragment && f.fragment.c();
    e.intro && le(n.$$.fragment), ke(n, e.target, e.anchor), Pn();
  }
  We(u);
}
class Me {
  constructor() {
    _t(this, "$$");
    _t(this, "$$set");
  }
  $destroy() {
    Ce(this, 1), (this.$destroy = oe);
  }
  $on(e, t) {
    if (!Et(t)) return oe;
    const s = this.$$.callbacks[e] || (this.$$.callbacks[e] = []);
    return (
      s.push(t),
      () => {
        const l = s.indexOf(t);
        l !== -1 && s.splice(l, 1);
      }
    );
  }
  $set(e) {
    this.$$set &&
      !Kn(e) &&
      ((this.$$.skip_bound = !0), this.$$set(e), (this.$$.skip_bound = !1));
  }
}
const ms = "4";
typeof window < "u" &&
  (window.__svelte || (window.__svelte = { v: new Set() })).v.add(ms);
const Ue = new Map(),
  ps = (n) => {
    const { action: e, data: t } = n.data,
      s = Ue.get(e);
    s && s.forEach((l) => l(t));
  };
window.addEventListener("message", ps);
function K(n, e) {
  const t = Ue.get(n) || [];
  t.push(e),
    Ue.set(n, t),
    ls(() => {
      const s = Ue.get(n) || [];
      Ue.set(
        n,
        s.filter((l) => l !== e)
      );
    });
}
async function ee(n, e = {}) {
  const t = {
      method: "post",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(e),
    },
    s = window.GetParentResourceName
      ? window.GetParentResourceName()
      : "drc_storerobbery";
  return await (await fetch(`https://${s}/${n}`, t)).json();
}
const Se = [];
function gs(n, e = oe) {
  let t;
  const s = new Set();
  function l(a) {
    if (we(n, a) && ((n = a), t)) {
      const u = !Se.length;
      for (const f of s) f[1](), Se.push(f, n);
      if (u) {
        for (let f = 0; f < Se.length; f += 2) Se[f][0](Se[f + 1]);
        Se.length = 0;
      }
    }
  }
  function i(a) {
    l(a(n));
  }
  function o(a, u = oe) {
    const f = [a, u];
    return (
      s.add(f),
      s.size === 1 && (t = e(l, i) || oe),
      a(n),
      () => {
        s.delete(f), s.size === 0 && t && (t(), (t = null));
      }
    );
  }
  return { set: l, update: i, subscribe: o };
}
const wt = gs(!1);
function Ht(n) {
  let e;
  const t = n[2].default,
    s = Hn(t, n, n[1], null);
  return {
    c() {
      s && s.c();
    },
    m(l, i) {
      s && s.m(l, i), (e = !0);
    },
    p(l, i) {
      s &&
        s.p &&
        (!e || i & 2) &&
        Un(s, t, l, l[1], e ? jn(t, l[1], i, null) : Wn(l[1]), null);
    },
    i(l) {
      e || (le(s, l), (e = !0));
    },
    o(l) {
      ce(s, l), (e = !1);
    },
    d(l) {
      s && s.d(l);
    },
  };
}
function hs(n) {
  let e,
    t,
    s = n[0] && Ht(n);
  return {
    c() {
      (e = p("main")), s && s.c();
    },
    m(l, i) {
      M(l, e, i), s && s.m(e, null), (t = !0);
    },
    p(l, [i]) {
      l[0]
        ? s
          ? (s.p(l, i), i & 1 && le(s, 1))
          : ((s = Ht(l)), s.c(), le(s, 1), s.m(e, null))
        : s &&
          (Tt(),
          ce(s, 1, 1, () => {
            s = null;
          }),
          St());
    },
    i(l) {
      t || (le(s), (t = !0));
    },
    o(l) {
      ce(s), (t = !1);
    },
    d(l) {
      l && q(e), s && s.d();
    },
  };
}
function _s(n, e, t) {
  let { $$slots: s = {}, $$scope: l } = e,
    i;
  return (
    wt.subscribe((o) => {
      t(0, (i = o));
    }),
    K("setVisible", (o) => {
      wt.set(o);
    }),
    Ln(() => {
      const o = (a) => {
        i && ["Escape"].includes(a.code) && (ee("hideUI"), wt.set(!1));
      };
      return (
        window.addEventListener("keydown", o),
        () => window.removeEventListener("keydown", o)
      );
    }),
    (n.$$set = (o) => {
      "$$scope" in o && t(1, (l = o.$$scope));
    }),
    [i, l, s]
  );
}
class vs extends Me {
  constructor(e) {
    super(), qe(this, e, _s, hs, we, {});
  }
}
let kt = {},
  On = !1;
async function bs() {
  try {
    const t = (await (await fetch("/shared/sh_config.lua")).text()).match(
      /Config\.Locale\s*=\s*["']([^"']+)["']/
    );
    if (t && t[1]) return t[1];
  } catch {}
  return "en";
}
(async function () {
  const e = await bs();
  try {
    (kt = await (await fetch(`/locales/${e}.json`)).json()), (On = !0);
  } catch (t) {
    console.error(`Failed to fetch /locales/${e}.json`, t), (kt = {});
  }
})();
function V(n) {
  if (!On) return n;
  const e = kt[n];
  return typeof e == "string" ? e : n;
}
function jt(n) {
  let e,
    t,
    s = n[1] && Ut(n),
    l = (n[6] || n[5]) && Wt(n);
  return {
    c() {
      s && s.c(), (e = b()), l && l.c(), (t = de());
    },
    m(i, o) {
      s && s.m(i, o), M(i, e, o), l && l.m(i, o), M(i, t, o);
    },
    p(i, o) {
      i[1]
        ? s
          ? s.p(i, o)
          : ((s = Ut(i)), s.c(), s.m(e.parentNode, e))
        : s && (s.d(1), (s = null)),
        i[6] || i[5]
          ? l
            ? l.p(i, o)
            : ((l = Wt(i)), l.c(), l.m(t.parentNode, t))
          : l && (l.d(1), (l = null));
    },
    d(i) {
      i && (q(e), q(t)), s && s.d(i), l && l.d(i);
    },
  };
}
function Ut(n) {
  let e, t, s, l, i, o, a, u, f, d;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (t.innerHTML =
          '<img class="fingerprint-img svelte-s5re9g" id="fingerprintImg" src="https://pngimg.com/uploads/fingerprint/fingerprint_PNG39.png"/>'),
        (s = b()),
        (l = p("div")),
        (l.innerHTML =
          '<span class="digit random svelte-s5re9g">-</span> <span class="digit random svelte-s5re9g">-</span> <span class="digit random svelte-s5re9g">-</span> <span class="digit random svelte-s5re9g">-</span> <span class="digit random svelte-s5re9g">-</span> <span class="digit random svelte-s5re9g">-</span>'),
        (i = b()),
        (o = p("div")),
        (o.textContent = `${V("fingerprint_collecting")}`),
        (a = b()),
        (u = p("div")),
        (f = b()),
        (d = p("div")),
        (d.textContent = `${V("fingerprint_instruction")}`),
        c(t, "class", "image-container svelte-s5re9g"),
        c(l, "class", "code-display svelte-s5re9g"),
        c(l, "id", "code"),
        c(o, "class", "loading svelte-s5re9g"),
        c(o, "id", "status"),
        c(u, "class", "progress-bar svelte-s5re9g"),
        c(u, "id", "progress"),
        c(d, "class", "instruction svelte-s5re9g"),
        c(d, "id", "instruction"),
        ot(d, "fade-ininstruct", n[2]),
        c(e, "class", "container svelte-s5re9g"),
        c(e, "id", "container"),
        ot(e, "fade-out-container", n[3]);
    },
    m(m, g) {
      M(m, e, g),
        r(e, t),
        r(e, s),
        r(e, l),
        r(e, i),
        r(e, o),
        r(e, a),
        r(e, u),
        r(e, f),
        r(e, d);
    },
    p(m, g) {
      g & 4 && ot(d, "fade-ininstruct", m[2]),
        g & 8 && ot(e, "fade-out-container", m[3]);
    },
    d(m) {
      m && q(e);
    },
  };
}
function Wt(n) {
  let e,
    t,
    s = n[6] && zt(n),
    l = n[5] && Xt(n);
  return {
    c() {
      (e = p("div")),
        s && s.c(),
        (t = b()),
        l && l.c(),
        c(e, "class", "maincontainer svelte-s5re9g");
    },
    m(i, o) {
      M(i, e, o), s && s.m(e, null), r(e, t), l && l.m(e, null);
    },
    p(i, o) {
      i[6]
        ? s
          ? s.p(i, o)
          : ((s = zt(i)), s.c(), s.m(e, t))
        : s && (s.d(1), (s = null)),
        i[5]
          ? l
            ? l.p(i, o)
            : ((l = Xt(i)), l.c(), l.m(e, null))
          : l && (l.d(1), (l = null));
    },
    d(i) {
      i && q(e), s && s.d(), l && l.d();
    },
  };
}
function zt(n) {
  let e, t, s;
  return {
    c() {
      (e = p("div")),
        (t = p("span")),
        (s = F(n[4])),
        c(t, "id", "enteredNumber"),
        c(t, "class", "svelte-s5re9g"),
        c(e, "id", "displayNumber"),
        c(e, "class", "svelte-s5re9g");
    },
    m(l, i) {
      M(l, e, i), r(e, t), r(t, s);
    },
    p(l, i) {
      i & 16 && ie(s, l[4]);
    },
    d(l) {
      l && q(e);
    },
  };
}
function Xt(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u,
    f,
    d,
    m,
    g,
    w,
    h,
    _,
    E,
    T,
    y,
    D,
    L,
    j,
    P,
    $,
    te,
    G,
    X,
    ne,
    J,
    x,
    U,
    k,
    R,
    W,
    Y,
    H,
    se;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("div")),
        (l = p("button")),
        (l.textContent = "1"),
        (i = b()),
        (o = p("button")),
        (o.textContent = "2"),
        (a = b()),
        (u = p("button")),
        (u.textContent = "3"),
        (f = b()),
        (d = p("button")),
        (d.textContent = "Close"),
        (m = b()),
        (g = p("button")),
        (g.textContent = "4"),
        (w = b()),
        (h = p("button")),
        (h.textContent = "5"),
        (_ = b()),
        (E = p("button")),
        (E.textContent = "6"),
        (T = b()),
        (y = p("button")),
        (y.textContent = "Enter"),
        (D = b()),
        (L = p("button")),
        (L.textContent = "7"),
        (j = b()),
        (P = p("button")),
        (P.textContent = "8"),
        ($ = b()),
        (te = p("button")),
        (te.textContent = "9"),
        (G = b()),
        (X = p("button")),
        (X.textContent = "-"),
        (ne = b()),
        (J = p("div")),
        (x = b()),
        (U = p("button")),
        (U.textContent = "0"),
        (k = b()),
        (R = p("div")),
        (W = b()),
        (Y = p("button")),
        (Y.textContent = "Delete"),
        c(l, "class", "keypad-button svelte-s5re9g"),
        c(o, "class", "keypad-button svelte-s5re9g"),
        c(u, "class", "keypad-button svelte-s5re9g"),
        c(d, "class", "keypad-button svelte-s5re9g"),
        c(g, "class", "keypad-button svelte-s5re9g"),
        c(h, "class", "keypad-button svelte-s5re9g"),
        c(E, "class", "keypad-button svelte-s5re9g"),
        c(y, "class", "keypad-button svelte-s5re9g"),
        c(L, "class", "keypad-button svelte-s5re9g"),
        c(P, "class", "keypad-button svelte-s5re9g"),
        c(te, "class", "keypad-button svelte-s5re9g"),
        c(X, "class", "keypad-button svelte-s5re9g"),
        c(U, "class", "keypad-button svelte-s5re9g"),
        c(Y, "class", "keypad-button svelte-s5re9g"),
        c(s, "id", "buttonsContainer"),
        c(s, "class", "svelte-s5re9g"),
        c(t, "id", "keypadContainer"),
        c(t, "class", "svelte-s5re9g"),
        c(e, "id", "keypad"),
        c(e, "class", "svelte-s5re9g");
    },
    m(O, B) {
      M(O, e, B),
        r(e, t),
        r(t, s),
        r(s, l),
        r(s, i),
        r(s, o),
        r(s, a),
        r(s, u),
        r(s, f),
        r(s, d),
        r(s, m),
        r(s, g),
        r(s, w),
        r(s, h),
        r(s, _),
        r(s, E),
        r(s, T),
        r(s, y),
        r(s, D),
        r(s, L),
        r(s, j),
        r(s, P),
        r(s, $),
        r(s, te),
        r(s, G),
        r(s, X),
        r(s, ne),
        r(s, J),
        r(s, x),
        r(s, U),
        r(s, k),
        r(s, R),
        r(s, W),
        r(s, Y),
        H ||
          ((se = [
            N(l, "click", n[9]),
            N(o, "click", n[9]),
            N(u, "click", n[9]),
            N(d, "click", n[7]),
            N(g, "click", n[9]),
            N(h, "click", n[9]),
            N(E, "click", n[9]),
            N(y, "click", n[8]),
            N(L, "click", n[9]),
            N(P, "click", n[9]),
            N(te, "click", n[9]),
            N(X, "click", n[10]),
            N(U, "click", n[9]),
            N(Y, "click", n[11]),
          ]),
          (H = !0));
    },
    p: oe,
    d(O) {
      O && q(e), (H = !1), fe(se);
    },
  };
}
function ws(n) {
  let e,
    t = n[0] && jt(n);
  return {
    c() {
      t && t.c(), (e = de());
    },
    m(s, l) {
      t && t.m(s, l), M(s, e, l);
    },
    p(s, [l]) {
      s[0]
        ? t
          ? t.p(s, l)
          : ((t = jt(s)), t.c(), t.m(e.parentNode, e))
        : t && (t.d(1), (t = null));
    },
    i: oe,
    o: oe,
    d(s) {
      s && q(e), t && t.d(s);
    },
  };
}
function ys() {
  return Math.floor(Math.random() * 10);
}
function ks(n, e, t) {
  let s = !1;
  const l = setInterval(() => {
    V("tablet_closed") !== "tablet_closed" &&
      (t(0, (s = !0)), clearInterval(l));
  }, 100);
  let i = !1,
    o = [],
    a,
    u,
    f,
    d,
    m,
    g = !1,
    w = !1,
    h,
    _ = "",
    E = !1,
    T = !1,
    y = "",
    D = !1;
  const L = [
    "https://pngimg.com/uploads/fingerprint/fingerprint_PNG71.png",
    "https://pngimg.com/uploads/fingerprint/fingerprint_PNG66.png",
    "https://pngimg.com/uploads/fingerprint/fingerprint_PNG79.png",
  ];
  function j() {
    a.forEach((k) => {
      k.classList.contains("revealed") || (k.textContent = String(ys()));
    });
  }
  function P(k) {
    (a[k].textContent = String(o[k])),
      a[k].classList.add("revealed"),
      (a[k].style.color = "#39ff14");
  }
  function $() {
    (d.style.opacity = "0"),
      setTimeout(() => {
        const k = L[Math.floor(Math.random() * L.length)];
        (d.src = k), (d.style.opacity = "0.9");
      }, 400);
  }
  function te() {
    if (!o || o.length < 1) return;
    (a = document.querySelectorAll(".digit")),
      (u = document.getElementById("status")),
      (f = document.getElementById("progress")),
      (d = document.getElementById("fingerprintImg")),
      (m = document.getElementById("instruction")),
      document.getElementById("container"),
      t(2, (g = !1));
    const k = setInterval(j, 40);
    let R = 0;
    const W = setInterval(() => {
      P(R),
        R < a.length - 1
          ? $()
          : ((d.style.opacity = "0"), (u.style.opacity = "0")),
        R++,
        R >= a.length &&
          (clearInterval(W),
          clearInterval(k),
          setTimeout(() => {
            (d.style.opacity = "0"),
              (u.style.opacity = "0"),
              a.forEach((Y) => Y.classList.add("enlarged")),
              (u.textContent = "Numbers collected: " + o.join("")),
              (f.style.width = "100%"),
              t(2, (g = !0));
          }, 500),
          setTimeout(() => {
            t(3, (w = !0)),
              (h = setTimeout(() => {
                t(1, (i = !1));
              }, 1e3));
          }, 6e3));
    }, 1e3);
  }
  K("setFingerprintCode", (k) => {
    h && clearTimeout(h),
      t(3, (w = !1)),
      (o = String(k)
        .split("")
        .map((W) => parseInt(W, 10))),
      t(1, (i = !0)),
      setTimeout(() => {
        te();
      }, 100);
  }),
    K("ReshowFingerprint", (k) => {
      h && clearTimeout(h),
        t(3, (w = !1)),
        (o = String(k)
          .split("")
          .map((W) => parseInt(W, 10))),
        t(1, (i = !0)),
        t(2, (g = !0)),
        setTimeout(() => {
          (a = document.querySelectorAll(".digit")),
            a.forEach((W, Y) => {
              var H;
              (W.textContent =
                ((H = o[Y]) == null ? void 0 : H.toString()) ?? "-"),
                W.classList.add("revealed"),
                (W.style.color = "#39ff14");
            }),
            (m = document.getElementById("instruction")),
            m &&
              ((m.textContent = "Enter these numbers into the keypad now."),
              (m.style.display = "block")),
            (u = document.getElementById("status")),
            u && (u.style.display = "none"),
            (d = document.getElementById("fingerprintImg")),
            d && (d.style.display = "none");
        }, 50),
        setTimeout(() => {
          t(1, (i = !1)), t(2, (g = !1));
        }, 1e4);
    }),
    K("toggleKeypad", (k) => {
      t(5, (E = k.visible)),
        (y = k.store),
        (D = !1),
        k.visible || t(4, (_ = ""));
    }),
    K("toggleKeypadInput", (k) => {
      t(6, (T = k));
    }),
    K("setKeypadInput", (k) => {
      t(4, (_ = k));
    }),
    K("checkedKeypadCode", async (k) => {
      if (
        (t(4, (_ = "Checking code")),
        await G(3e3),
        t(4, (_ = "")),
        await G(100),
        k.result === "failed")
      ) {
        t(4, (_ = V("keypad_invalid_code"))),
          await G(2100),
          t(4, (_ = "")),
          (D = !1),
          ee("completeCheckingKeypadCode", { store: k.store, result: !1 });
        return;
      } else if (k.result === "accessdenied_correct") {
        t(4, (_ = V("keypad_invalid_access"))),
          await G(2100),
          t(4, (_ = "")),
          (D = !1),
          ee("completeCheckingKeypadCode", { store: k.store, result: !1 });
        return;
      } else if (k.result === "accessdenied_wrong") {
        t(4, (_ = V("keypad_invalid_code"))),
          await G(2100),
          t(4, (_ = "")),
          (D = !1),
          ee("completeCheckingKeypadCode", { store: k.store, result: !1 });
        return;
      } else
        k.result === "correct" &&
          (t(4, (_ = V("keypad_correct_code"))),
          await G(2100),
          t(4, (_ = "")),
          t(4, (_ = V("keypad_disabled_alarm"))),
          await G(2500),
          t(4, (_ = "")),
          await G(2e3),
          (D = !1),
          ee("completeCheckingKeypadCode", { store: k.store, result: !0 }));
    });
  const G = (k) => new Promise((R) => setTimeout(R, k));
  return [
    s,
    i,
    g,
    w,
    _,
    E,
    T,
    () => {
      D || (t(4, (_ = "")), ee("closeKeypad", y));
    },
    () => {
      D ||
        ((D = !0),
        ee("checkKeypadCode", { store: y, code: _ }),
        t(4, (_ = "")));
    },
    (k) => {
      if (D) return;
      const R = k.currentTarget;
      t(4, (_ += R.innerText)), ee("enterCodeToKeypad", _);
    },
    () => {
      D ||
        (_.length !== 0 &&
          (t(4, (_ = _.slice(0, -1))), ee("enterCodeToKeypad", _)));
    },
    () => {
      D || (_.length !== 0 && (t(4, (_ = "")), ee("enterCodeToKeypad", _)));
    },
  ];
}
class Cs extends Me {
  constructor(e) {
    super(), qe(this, e, ks, ws, we, {});
  }
}
function Yt(n, e, t) {
  const s = n.slice();
  return (s[72] = e[t]), s;
}
function Gt(n, e, t) {
  const s = n.slice();
  return (s[69] = e[t]), s;
}
function Jt(n, e, t) {
  const s = n.slice();
  return (s[75] = e[t]), s;
}
function Qt(n, e, t) {
  const s = n.slice();
  return (s[78] = e[t]), s;
}
function Zt(n) {
  let e,
    t,
    s = n[1] && $t(n),
    l = n[12] && cn(n);
  return {
    c() {
      s && s.c(), (e = b()), l && l.c(), (t = de());
    },
    m(i, o) {
      s && s.m(i, o), M(i, e, o), l && l.m(i, o), M(i, t, o);
    },
    p(i, o) {
      i[1]
        ? s
          ? s.p(i, o)
          : ((s = $t(i)), s.c(), s.m(e.parentNode, e))
        : s && (s.d(1), (s = null)),
        i[12]
          ? l
            ? l.p(i, o)
            : ((l = cn(i)), l.c(), l.m(t.parentNode, t))
          : l && (l.d(1), (l = null));
    },
    d(i) {
      i && (q(e), q(t)), s && s.d(i), l && l.d(i);
    },
  };
}
function $t(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u,
    f,
    d,
    m,
    g,
    w,
    h,
    _,
    E,
    T,
    y,
    D,
    L,
    j,
    P,
    $,
    te,
    G,
    X,
    ne,
    J,
    x,
    U,
    k,
    R,
    W,
    Y = ge(n[2]),
    H = [];
  for (let S = 0; S < Y.length; S += 1) H[S] = xt(Qt(n, Y, S));
  let se = ge(n[3]),
    O = [];
  for (let S = 0; S < se.length; S += 1) O[S] = en(Jt(n, se, S));
  let B = n[6] && tn(n);
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("button")),
        (s.innerHTML = '<i class="fas fa-times svelte-qv1w4i"></i>'),
        (l = b()),
        (i = p("div")),
        (o = p("div")),
        (a = p("div")),
        (u = p("i")),
        (f = b()),
        (d = p("span")),
        (d.textContent = `${V("tablet_stores")}`),
        (m = b()),
        (g = p("div"));
      for (let S = 0; S < H.length; S += 1) H[S].c();
      (w = b()),
        (h = p("div")),
        (_ = p("div")),
        (E = p("button")),
        (E.textContent = "−"),
        (T = b()),
        (y = p("input")),
        (D = b()),
        (L = p("button")),
        (L.textContent = "+"),
        (j = b()),
        (P = p("div")),
        ($ = p("img")),
        (G = b()),
        (X = p("div"));
      for (let S = 0; S < O.length; S += 1) O[S].c();
      (x = b()),
        (U = p("div")),
        B && B.c(),
        c(s, "class", "close-button svelte-qv1w4i"),
        c(s, "aria-label", V("tablet_closed")),
        c(u, "class", "fas fa-map-signs menu-header-icon svelte-qv1w4i"),
        c(d, "class", "svelte-qv1w4i"),
        c(a, "class", "menu-header svelte-qv1w4i"),
        c(g, "class", "menu-items svelte-qv1w4i"),
        c(o, "class", "left-menu svelte-qv1w4i"),
        c(E, "class", "zoom-button svelte-qv1w4i"),
        c(y, "type", "range"),
        c(y, "min", "1"),
        c(y, "max", "3"),
        c(y, "step", "0.01"),
        c(y, "class", "zoom-slider svelte-qv1w4i"),
        c(L, "class", "zoom-button svelte-qv1w4i"),
        c(_, "class", "zoom-controls svelte-qv1w4i"),
        at($.src, (te = "gta5.jpg")) || c($, "src", te),
        c($, "alt", "Map"),
        c($, "class", "map svelte-qv1w4i"),
        c(X, "id", "map-points"),
        c(X, "class", "svelte-qv1w4i"),
        c(P, "class", "map-viewport svelte-qv1w4i"),
        c(P, "id", "map-viewport"),
        c(
          P,
          "style",
          (ne = `transform: translate(${n[9]}px, ${n[10]}px) scale(${n[8]});`)
        ),
        c(h, "class", "map-area svelte-qv1w4i"),
        c(h, "style", (J = `cursor: ${n[11] ? "grabbing" : "grab"}`)),
        c(U, "class", "right-submenu svelte-qv1w4i"),
        c(i, "class", "map-chooser svelte-qv1w4i"),
        c(t, "class", "map-chooser-container svelte-qv1w4i"),
        c(e, "class", (k = "tablet-wrapper " + n[23] + " svelte-qv1w4i"));
    },
    m(S, Q) {
      M(S, e, Q),
        r(e, t),
        r(t, s),
        r(t, l),
        r(t, i),
        r(i, o),
        r(o, a),
        r(a, u),
        r(a, f),
        r(a, d),
        r(o, m),
        r(o, g);
      for (let A = 0; A < H.length; A += 1) H[A] && H[A].m(g, null);
      r(i, w),
        r(i, h),
        r(h, _),
        r(_, E),
        r(_, T),
        r(_, y),
        Vt(y, n[8]),
        r(_, D),
        r(_, L),
        r(h, j),
        r(h, P),
        r(P, $),
        r(P, G),
        r(P, X);
      for (let A = 0; A < O.length; A += 1) O[A] && O[A].m(X, null);
      r(i, x),
        r(i, U),
        B && B.m(U, null),
        R ||
          ((W = [
            N(s, "click", n[34]),
            N(E, "click", n[41]),
            N(y, "change", n[42]),
            N(y, "input", n[42]),
            N(y, "input", n[37]),
            N(L, "click", n[43]),
            N(h, "mousemove", n[27]),
            N(h, "mousedown", n[29]),
            N(h, "mouseup", n[30]),
            N(h, "mouseleave", n[30]),
            N(h, "wheel", n[31]),
          ]),
          (R = !0));
    },
    p(S, Q) {
      if (Q[0] & 268435524) {
        Y = ge(S[2]);
        let A;
        for (A = 0; A < Y.length; A += 1) {
          const ue = Qt(S, Y, A);
          H[A] ? H[A].p(ue, Q) : ((H[A] = xt(ue)), H[A].c(), H[A].m(g, null));
        }
        for (; A < H.length; A += 1) H[A].d(1);
        H.length = Y.length;
      }
      if ((Q[0] & 256 && Vt(y, S[8]), Q[0] & 268435784)) {
        se = ge(S[3]);
        let A;
        for (A = 0; A < se.length; A += 1) {
          const ue = Jt(S, se, A);
          O[A] ? O[A].p(ue, Q) : ((O[A] = en(ue)), O[A].c(), O[A].m(X, null));
        }
        for (; A < O.length; A += 1) O[A].d(1);
        O.length = se.length;
      }
      Q[0] & 1792 &&
        ne !==
          (ne = `transform: translate(${S[9]}px, ${S[10]}px) scale(${S[8]});`) &&
        c(P, "style", ne),
        Q[0] & 2048 &&
          J !== (J = `cursor: ${S[11] ? "grabbing" : "grab"}`) &&
          c(h, "style", J),
        S[6]
          ? B
            ? B.p(S, Q)
            : ((B = tn(S)), B.c(), B.m(U, null))
          : B && (B.d(1), (B = null)),
        Q[0] & 8388608 &&
          k !== (k = "tablet-wrapper " + S[23] + " svelte-qv1w4i") &&
          c(e, "class", k);
    },
    d(S) {
      S && q(e), ze(H, S), ze(O, S), B && B.d(), (R = !1), fe(W);
    },
  };
}
function xt(n) {
  let e,
    t,
    s,
    l = n[78].id + "",
    i,
    o,
    a,
    u,
    f;
  function d() {
    return n[40](n[78]);
  }
  return {
    c() {
      (e = p("button")),
        (t = p("i")),
        (s = b()),
        (i = F(l)),
        (o = b()),
        c(t, "class", "fas fa-store menu-icon svelte-qv1w4i"),
        c(t, "aria-label", "StoreIcon"),
        c(
          e,
          "class",
          (a =
            "menu-item " +
            (n[28](n[78].id) ? "alarm-blink" : "") +
            " " +
            (n[78].id === n[6] ? "selected" : "") +
            " svelte-qv1w4i")
        );
    },
    m(m, g) {
      M(m, e, g),
        r(e, t),
        r(e, s),
        r(e, i),
        r(e, o),
        u || ((f = N(e, "click", d)), (u = !0));
    },
    p(m, g) {
      (n = m),
        g[0] & 4 && l !== (l = n[78].id + "") && ie(i, l),
        g[0] & 68 &&
          a !==
            (a =
              "menu-item " +
              (n[28](n[78].id) ? "alarm-blink" : "") +
              " " +
              (n[78].id === n[6] ? "selected" : "") +
              " svelte-qv1w4i") &&
          c(e, "class", a);
    },
    d(m) {
      m && q(e), (u = !1), f();
    },
  };
}
function en(n) {
  let e, t, s, l, i, o;
  function a() {
    return n[44](n[75]);
  }
  return {
    c() {
      (e = p("button")),
        (t = p("i")),
        (s = b()),
        c(t, "class", "fas fa-store svelte-qv1w4i"),
        c(t, "aria-label", V("aria_store_icon")),
        c(
          e,
          "class",
          (l =
            "map-point " +
            (n[6] === n[75].name ? "selected" : "") +
            " " +
            (n[28](n[75].name) ? "alarm-blink" : "") +
            " svelte-qv1w4i")
        ),
        z(e, "top", n[75].top),
        z(e, "left", n[75].left),
        z(e, "transform", "translate(-50%, -50%) scale(" + 1 / n[8] + ")");
    },
    m(u, f) {
      M(u, e, f), r(e, t), r(e, s), i || ((o = N(e, "click", a)), (i = !0));
    },
    p(u, f) {
      (n = u),
        f[0] & 72 &&
          l !==
            (l =
              "map-point " +
              (n[6] === n[75].name ? "selected" : "") +
              " " +
              (n[28](n[75].name) ? "alarm-blink" : "") +
              " svelte-qv1w4i") &&
          c(e, "class", l),
        f[0] & 8 && z(e, "top", n[75].top),
        f[0] & 8 && z(e, "left", n[75].left),
        f[0] & 256 &&
          z(e, "transform", "translate(-50%, -50%) scale(" + 1 / n[8] + ")");
    },
    d(u) {
      u && q(e), (i = !1), o();
    },
  };
}
function tn(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a = n[6] && nn(n);
  function u(m, g) {
    if (m[7] === "alerts" && m[6]) return Ms;
    if (m[7] === "camera" && m[6]) return qs;
  }
  let f = u(n),
    d = f && f(n);
  return {
    c() {
      (e = p("div")),
        (t = p("span")),
        (t.textContent = `${V("tablet_options")}`),
        (s = b()),
        (l = p("div")),
        a && a.c(),
        (i = b()),
        (o = p("div")),
        d && d.c(),
        c(t, "class", "svelte-qv1w4i"),
        c(e, "class", "submenu-header svelte-qv1w4i"),
        c(l, "class", "submenu-tabs svelte-qv1w4i"),
        c(o, "class", "submenu-items svelte-qv1w4i");
    },
    m(m, g) {
      M(m, e, g),
        r(e, t),
        M(m, s, g),
        M(m, l, g),
        a && a.m(l, null),
        M(m, i, g),
        M(m, o, g),
        d && d.m(o, null);
    },
    p(m, g) {
      m[6]
        ? a
          ? a.p(m, g)
          : ((a = nn(m)), a.c(), a.m(l, null))
        : a && (a.d(1), (a = null)),
        f === (f = u(m)) && d
          ? d.p(m, g)
          : (d && d.d(1), (d = f && f(m)), d && (d.c(), d.m(o, null)));
    },
    d(m) {
      m && (q(e), q(s), q(l), q(i), q(o)), a && a.d(), d && d.d();
    },
  };
}
function nn(n) {
  let e,
    t = V("tablet_alerts") + "",
    s,
    l,
    i,
    o,
    a = V("tablet_camera") + "",
    u,
    f,
    d,
    m;
  return {
    c() {
      (e = p("button")),
        (s = F(t)),
        (i = b()),
        (o = p("button")),
        (u = F(a)),
        c(
          e,
          "class",
          (l =
            it(`submenu-tab ${n[7] === "alerts" ? "active" : ""}`) +
            " svelte-qv1w4i")
        ),
        c(
          o,
          "class",
          (f =
            it(`submenu-tab ${n[7] === "camera" ? "active" : ""}`) +
            " svelte-qv1w4i")
        );
    },
    m(g, w) {
      M(g, e, w),
        r(e, s),
        M(g, i, w),
        M(g, o, w),
        r(o, u),
        d || ((m = [N(e, "click", n[35]), N(o, "click", n[36])]), (d = !0));
    },
    p(g, w) {
      w[0] & 128 &&
        l !==
          (l =
            it(`submenu-tab ${g[7] === "alerts" ? "active" : ""}`) +
            " svelte-qv1w4i") &&
        c(e, "class", l),
        w[0] & 128 &&
          f !==
            (f =
              it(`submenu-tab ${g[7] === "camera" ? "active" : ""}`) +
              " svelte-qv1w4i") &&
          c(o, "class", f);
    },
    d(g) {
      g && (q(e), q(i), q(o)), (d = !1), fe(m);
    },
  };
}
function qs(n) {
  var l;
  let e,
    t = ge(((l = n[2].find(n[45])) == null ? void 0 : l.cameras) ?? []),
    s = [];
  for (let i = 0; i < t.length; i += 1) s[i] = on(Yt(n, t, i));
  return {
    c() {
      for (let i = 0; i < s.length; i += 1) s[i].c();
      e = de();
    },
    m(i, o) {
      for (let a = 0; a < s.length; a += 1) s[a] && s[a].m(i, o);
      M(i, e, o);
    },
    p(i, o) {
      var a;
      if ((o[0] & 100) | (o[1] & 4)) {
        t = ge(((a = i[2].find(i[45])) == null ? void 0 : a.cameras) ?? []);
        let u;
        for (u = 0; u < t.length; u += 1) {
          const f = Yt(i, t, u);
          s[u]
            ? s[u].p(f, o)
            : ((s[u] = on(f)), s[u].c(), s[u].m(e.parentNode, e));
        }
        for (; u < s.length; u += 1) s[u].d(1);
        s.length = t.length;
      }
    },
    d(i) {
      i && q(e), ze(s, i);
    },
  };
}
function Ms(n) {
  let e;
  function t(i, o) {
    return i[4][i[6]] && i[4][i[6]].length > 0 ? Is : Es;
  }
  let s = t(n),
    l = s(n);
  return {
    c() {
      l.c(), (e = de());
    },
    m(i, o) {
      l.m(i, o), M(i, e, o);
    },
    p(i, o) {
      s === (s = t(i)) && l
        ? l.p(i, o)
        : (l.d(1), (l = s(i)), l && (l.c(), l.m(e.parentNode, e)));
    },
    d(i) {
      i && q(e), l.d(i);
    },
  };
}
function sn(n) {
  let e;
  return {
    c() {
      (e = p("span")),
        (e.textContent = `${V("tablet_offline")}`),
        z(e, "color", "red"),
        c(e, "class", "svelte-qv1w4i");
    },
    m(t, s) {
      M(t, e, s);
    },
    d(t) {
      t && q(e);
    },
  };
}
function ln(n) {
  let e;
  return {
    c() {
      (e = p("span")),
        (e.textContent = `${V("tablet_occupied")}`),
        z(e, "color", "orange"),
        c(e, "class", "svelte-qv1w4i");
    },
    m(t, s) {
      M(t, e, s);
    },
    d(t) {
      t && q(e);
    },
  };
}
function on(n) {
  let e,
    t,
    s,
    l = V("tablet_camera_label") + "",
    i,
    o,
    a = n[72].label + "",
    u,
    f,
    d,
    m,
    g,
    w,
    h = !n[72].isOnline && sn(),
    _ =
      (n[5][n[72].cameraId] === !0 || n[5][n[72].cameraId] === "true") && ln();
  function E() {
    return n[46](n[72]);
  }
  return {
    c() {
      (e = p("button")),
        (t = p("i")),
        (s = b()),
        (i = F(l)),
        (o = b()),
        (u = F(a)),
        (f = b()),
        h && h.c(),
        (d = b()),
        _ && _.c(),
        (m = b()),
        c(t, "class", "fas fa-video submenu-icon svelte-qv1w4i"),
        c(t, "aria-label", "Camera Icon"),
        c(e, "class", "menu-item svelte-qv1w4i");
    },
    m(T, y) {
      M(T, e, y),
        r(e, t),
        r(e, s),
        r(e, i),
        r(e, o),
        r(e, u),
        r(e, f),
        h && h.m(e, null),
        r(e, d),
        _ && _.m(e, null),
        r(e, m),
        g || ((w = N(e, "click", E)), (g = !0));
    },
    p(T, y) {
      (n = T),
        y[0] & 68 && a !== (a = n[72].label + "") && ie(u, a),
        n[72].isOnline
          ? h && (h.d(1), (h = null))
          : h || ((h = sn()), h.c(), h.m(e, d)),
        n[5][n[72].cameraId] === !0 || n[5][n[72].cameraId] === "true"
          ? _ || ((_ = ln()), _.c(), _.m(e, m))
          : _ && (_.d(1), (_ = null));
    },
    d(T) {
      T && q(e), h && h.d(), _ && _.d(), (g = !1), w();
    },
  };
}
function Es(n) {
  let e,
    t,
    s,
    l = V("no_alerts") + "",
    i;
  return {
    c() {
      (e = p("button")),
        (t = p("i")),
        (s = b()),
        (i = F(l)),
        c(t, "class", "fas fa-check-circle submenu-icon svelte-qv1w4i"),
        c(t, "aria-label", "No Alert Icon"),
        c(e, "class", "menu-item svelte-qv1w4i");
    },
    m(o, a) {
      M(o, e, a), r(e, t), r(e, s), r(e, i);
    },
    p: oe,
    d(o) {
      o && q(e);
    },
  };
}
function Is(n) {
  let e,
    t = ge(n[4][n[6]]),
    s = [];
  for (let l = 0; l < t.length; l += 1) s[l] = an(Gt(n, t, l));
  return {
    c() {
      for (let l = 0; l < s.length; l += 1) s[l].c();
      e = de();
    },
    m(l, i) {
      for (let o = 0; o < s.length; o += 1) s[o] && s[o].m(l, i);
      M(l, e, i);
    },
    p(l, i) {
      if ((i[0] & 80) | (i[1] & 256)) {
        t = ge(l[4][l[6]]);
        let o;
        for (o = 0; o < t.length; o += 1) {
          const a = Gt(l, t, o);
          s[o]
            ? s[o].p(a, i)
            : ((s[o] = an(a)), s[o].c(), s[o].m(e.parentNode, e));
        }
        for (; o < s.length; o += 1) s[o].d(1);
        s.length = t.length;
      }
    },
    d(l) {
      l && q(e), ze(s, l);
    },
  };
}
function rn(n) {
  let e,
    t = fn(n[69].time) + "",
    s;
  return {
    c() {
      (e = p("span")), (s = F(t)), c(e, "class", "alert-time svelte-qv1w4i");
    },
    m(l, i) {
      M(l, e, i), r(e, s);
    },
    p(l, i) {
      i[0] & 80 && t !== (t = fn(l[69].time) + "") && ie(s, t);
    },
    d(l) {
      l && q(e);
    },
  };
}
function an(n) {
  let e,
    t,
    s,
    l = n[69].text + "",
    i,
    o,
    a,
    u,
    f,
    d = n[69].time && rn(n);
  return {
    c() {
      (e = p("button")),
        (t = p("i")),
        (s = b()),
        (i = F(l)),
        (o = b()),
        d && d.c(),
        (a = b()),
        c(t, "class", "fas fa-exclamation-triangle submenu-icon svelte-qv1w4i"),
        c(t, "aria-label", "Alert Icon"),
        c(e, "class", "menu-item svelte-qv1w4i");
    },
    m(m, g) {
      M(m, e, g),
        r(e, t),
        r(e, s),
        r(e, i),
        r(e, o),
        d && d.m(e, null),
        r(e, a),
        u || ((f = N(e, "click", n[39])), (u = !0));
    },
    p(m, g) {
      g[0] & 80 && l !== (l = m[69].text + "") && ie(i, l),
        m[69].time
          ? d
            ? d.p(m, g)
            : ((d = rn(m)), d.c(), d.m(e, a))
          : d && (d.d(1), (d = null));
    },
    d(m) {
      m && q(e), d && d.d(), (u = !1), f();
    },
  };
}
function cn(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u,
    f,
    d,
    m,
    g,
    w,
    h,
    _,
    E,
    T,
    y,
    D,
    L,
    j,
    P,
    $ = V("tablet_camera_label") + "",
    te,
    G,
    X,
    ne,
    J,
    x,
    U,
    k,
    R,
    W = V("tablet_mode_label") + "",
    Y,
    H,
    se,
    O,
    B,
    S,
    Q,
    A = V("tablet_location_label") + "",
    ue,
    Je,
    Pe,
    Qe,
    re,
    he,
    ye,
    Oe,
    Ze = V("tablet_normal_mode") + "",
    Re,
    $e,
    _e,
    Ve,
    xe,
    mt = V("tablet_night_vision") + "",
    Fe,
    et,
    ve,
    Be,
    pt,
    At = V("tablet_thermal_vision") + "",
    gt,
    ht,
    Ke,
    He,
    tt,
    v,
    C = (n[17] || n[22] === "fade-out") && un(n);
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (t.innerHTML =
          '<div class="crosshair-circle svelte-qv1w4i"></div> <div class="crosshair-line crosshair-line1 svelte-qv1w4i"><div class="line-segment segment1 svelte-qv1w4i"></div> <div class="line-segment segment2 svelte-qv1w4i"></div></div> <div class="crosshair-line crosshair-line2 svelte-qv1w4i"><div class="line-segment segment1 svelte-qv1w4i"></div> <div class="line-segment segment2 svelte-qv1w4i"></div></div>'),
        (s = b()),
        C && C.c(),
        (l = b()),
        (i = p("div")),
        (a = b()),
        (u = p("div")),
        (f = p("div")),
        (d = b()),
        (m = p("div")),
        (g = p("div")),
        (w = p("span")),
        (h = b()),
        (_ = p("span")),
        (_.textContent = `${V("tablet_rec")}`),
        (E = b()),
        (T = p("div")),
        (y = F(n[16])),
        (D = b()),
        (L = p("div")),
        (j = p("div")),
        (P = p("div")),
        (te = F($)),
        (G = b()),
        (X = F(n[13])),
        (ne = b()),
        (J = p("div")),
        (J.innerHTML = ""),
        (x = b()),
        (U = p("div")),
        (k = p("div")),
        (R = p("div")),
        (Y = F(W)),
        (H = b()),
        (se = F(n[14])),
        (O = b()),
        (B = p("div")),
        (S = p("div")),
        (Q = p("div")),
        (ue = F(A)),
        (Je = b()),
        (Pe = F(n[15])),
        (Qe = b()),
        (re = p("div")),
        (he = p("button")),
        (ye = p("i")),
        (Oe = b()),
        (Re = F(Ze)),
        ($e = b()),
        (_e = p("button")),
        (Ve = p("i")),
        (xe = b()),
        (Fe = F(mt)),
        (et = b()),
        (ve = p("button")),
        (Be = p("i")),
        (pt = b()),
        (gt = F(At)),
        (ht = b()),
        (Ke = p("div")),
        (He = p("p")),
        (He.textContent = `${V("tablet_enable_cursor")}`),
        c(t, "class", "crosshair svelte-qv1w4i"),
        c(t, "id", "crosshair"),
        c(i, "class", (o = "line-to-mugshot " + n[20] + " svelte-qv1w4i")),
        c(i, "id", "line-to-mugshot"),
        z(i, "display", n[21] ? "block" : "none"),
        c(f, "class", "static-noise svelte-qv1w4i"),
        c(w, "class", "rec-dot svelte-qv1w4i"),
        c(_, "class", "rec-text svelte-qv1w4i"),
        c(g, "class", "rec-status svelte-qv1w4i"),
        c(m, "class", "recording-indicator svelte-qv1w4i"),
        c(T, "class", "timecode svelte-qv1w4i"),
        c(T, "id", "timecode"),
        c(P, "class", "svelte-qv1w4i"),
        c(j, "class", "overlay-box svelte-qv1w4i"),
        c(L, "class", "overlay-top-left svelte-qv1w4i"),
        c(J, "class", "overlay-top-right svelte-qv1w4i"),
        c(R, "class", "svelte-qv1w4i"),
        c(k, "class", "overlay-box svelte-qv1w4i"),
        c(U, "class", "overlay-bottom-left svelte-qv1w4i"),
        c(Q, "class", "svelte-qv1w4i"),
        c(S, "class", "overlay-box svelte-qv1w4i"),
        c(B, "class", "overlay-bottom-right svelte-qv1w4i"),
        c(u, "class", "camera-overlay svelte-qv1w4i"),
        c(u, "id", "camera-overlay"),
        c(ye, "class", "fas fa-eye svelte-qv1w4i"),
        c(he, "class", "mode-button svelte-qv1w4i"),
        c(Ve, "class", "fas fa-moon svelte-qv1w4i"),
        c(_e, "class", "mode-button svelte-qv1w4i"),
        c(Be, "class", "fas fa-thermometer-half svelte-qv1w4i"),
        c(ve, "class", "mode-button svelte-qv1w4i"),
        c(He, "class", "svelte-qv1w4i"),
        c(Ke, "class", "cursor-instruction svelte-qv1w4i"),
        c(re, "id", "modes-menu"),
        c(re, "class", "modes-menu svelte-qv1w4i"),
        c(e, "class", "camera-view svelte-qv1w4i"),
        c(e, "id", "camera-view");
    },
    m(I, Z) {
      M(I, e, Z),
        r(e, t),
        r(e, s),
        C && C.m(e, null),
        r(e, l),
        r(e, i),
        r(e, a),
        r(e, u),
        r(u, f),
        r(u, d),
        r(u, m),
        r(m, g),
        r(g, w),
        r(g, h),
        r(g, _),
        r(u, E),
        r(u, T),
        r(T, y),
        r(u, D),
        r(u, L),
        r(L, j),
        r(j, P),
        r(P, te),
        r(P, G),
        r(P, X),
        r(u, ne),
        r(u, J),
        r(u, x),
        r(u, U),
        r(U, k),
        r(k, R),
        r(R, Y),
        r(R, H),
        r(R, se),
        r(u, O),
        r(u, B),
        r(B, S),
        r(S, Q),
        r(Q, ue),
        r(Q, Je),
        r(Q, Pe),
        r(e, Qe),
        r(e, re),
        r(re, he),
        r(he, ye),
        r(he, Oe),
        r(he, Re),
        r(re, $e),
        r(re, _e),
        r(_e, Ve),
        r(_e, xe),
        r(_e, Fe),
        r(re, et),
        r(re, ve),
        r(ve, Be),
        r(ve, pt),
        r(ve, gt),
        r(re, ht),
        r(re, Ke),
        r(Ke, He),
        tt ||
          ((v = [
            N(he, "click", n[47]),
            N(_e, "click", n[48]),
            N(ve, "click", n[49]),
            N(e, "contextmenu", Jn(n[38])),
          ]),
          (tt = !0));
    },
    p(I, Z) {
      I[17] || I[22] === "fade-out"
        ? C
          ? C.p(I, Z)
          : ((C = un(I)), C.c(), C.m(e, l))
        : C && (C.d(1), (C = null)),
        Z[0] & 1048576 &&
          o !== (o = "line-to-mugshot " + I[20] + " svelte-qv1w4i") &&
          c(i, "class", o),
        Z[0] & 2097152 && z(i, "display", I[21] ? "block" : "none"),
        Z[0] & 65536 && ie(y, I[16]),
        Z[0] & 8192 && ie(X, I[13]),
        Z[0] & 16384 && ie(se, I[14]),
        Z[0] & 32768 && ie(Pe, I[15]);
    },
    d(I) {
      I && q(e), C && C.d(), (tt = !1), fe(v);
    },
  };
}
function un(n) {
  let e,
    t,
    s,
    l,
    i,
    o = n[19].replace(/\n/g, "<br>") + "",
    a,
    u,
    f;
  return {
    c() {
      (e = p("div")),
        (t = p("img")),
        (l = b()),
        (i = p("div")),
        c(t, "class", "mugshot-image svelte-qv1w4i"),
        at(t.src, (s = n[18])) || c(t, "src", s),
        c(t, "alt", "Mugshot"),
        c(i, "class", "mugshot-info svelte-qv1w4i"),
        c(e, "class", (a = "mugshot-container " + n[22] + " svelte-qv1w4i")),
        c(e, "id", "mugshot-container");
    },
    m(d, m) {
      M(d, e, m),
        r(e, t),
        r(e, l),
        r(e, i),
        (i.innerHTML = o),
        u || ((f = N(e, "animationend", n[24])), (u = !0));
    },
    p(d, m) {
      m[0] & 262144 && !at(t.src, (s = d[18])) && c(t, "src", s),
        m[0] & 524288 &&
          o !== (o = d[19].replace(/\n/g, "<br>") + "") &&
          (i.innerHTML = o),
        m[0] & 4194304 &&
          a !== (a = "mugshot-container " + d[22] + " svelte-qv1w4i") &&
          c(e, "class", a);
    },
    d(d) {
      d && q(e), (u = !1), f();
    },
  };
}
function Ts(n) {
  let e,
    t,
    s,
    l = n[0] && Zt(n);
  return {
    c() {
      l && l.c(), (e = de());
    },
    m(i, o) {
      l && l.m(i, o),
        M(i, e, o),
        t || ((s = N(window, "keydown", n[25])), (t = !0));
    },
    p(i, o) {
      i[0]
        ? l
          ? l.p(i, o)
          : ((l = Zt(i)), l.c(), l.m(e.parentNode, e))
        : l && (l.d(1), (l = null));
    },
    i: oe,
    o: oe,
    d(i) {
      i && q(e), l && l.d(i), (t = !1), s();
    },
  };
}
function fn(n) {
  const e = new Date(),
    [t, s, l] = n.split(":").map(Number),
    i = new Date(e.getFullYear(), e.getMonth(), e.getDate(), t, s, l);
  let a = Math.floor((new Date().getTime() - i.getTime()) / 1e3);
  if ((a < 0 && (a = 0), a < 60)) return `${a} sec${a !== 1 ? "s" : ""} ago`;
  if (a < 3600) {
    const u = Math.floor(a / 60);
    return `${u} min${u !== 1 ? "s" : ""} ago`;
  } else if (a < 86400) {
    const u = Math.floor(a / 3600);
    return `${u} h${u !== 1 ? "s" : ""} ago`;
  } else {
    const u = Math.floor(a / 86400);
    return `${u} day${u !== 1 ? "s" : ""} ago`;
  }
}
async function Ss(n, e, t) {
  try {
    let s = `https://nui-img/${n}/${n}?id=${t}&t=${Date.now()}`;
    n === "none" && (s = "./img/failSafe.png"),
      Ns(
        s,
        e,
        function (l) {
          l &&
            fetch(`https://${GetParentResourceName()}/Answer`, {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ Answer: l, Id: t }),
            })
              .then((i) => {
                if (!i.ok) throw new Error(`HTTP error! status: ${i.status}`);
                return i.json();
              })
              .then((i) => {
                if (i.status !== "ok")
                  throw new Error(`Server error: ${i.status}`);
              });
        },
        "image/png"
      );
  } catch {}
}
function As(n, e, t, s, l, i) {
  return { x: n + t / 2, y: e };
}
function Ns(n, e, t, s) {
  const l = new Image();
  (l.crossOrigin = "Anonymous"), l.addEventListener("load", () => i(), !1);
  async function i() {
    const o = document.createElement("canvas"),
      a = o.getContext("2d");
    let u = o;
    if (e) {
      (o.height = 320), (o.width = 320), a.drawImage(l, 0, 0, 320, 320);
      const m = document.createElement("canvas"),
        g = m.getContext("2d");
      (m.height = 64),
        (m.width = 64),
        g.drawImage(o, 0, 0, 320, 320, 0, 0, 64, 64),
        (u = m);
    } else
      (o.height = l.naturalHeight),
        (o.width = l.naturalWidth),
        a.drawImage(l, 0, 0);
    const f = u.toDataURL(s || "image/png");
    o.remove(), u.remove(), l.remove(), t(f);
  }
  (l.src = n),
    (l.complete || l.complete === void 0) &&
      ((l.src =
        "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACEAAAAkCAIAAACIS8SLAAAAKklEQVRIie3NMQEAAAgDILV/55nBww8K0Enq2XwHDofD4XA4HA6Hw+E4Wwq6A0U+bfCEAAAAAElFTkSuQmCC"),
      (l.src = n));
}
function Ds(n, e, t) {
  let s = !1;
  const l = setInterval(() => {
    V("tablet_closed") !== "tablet_closed" &&
      (t(0, (s = !0)), clearInterval(l));
  }, 100);
  let i = !1,
    o,
    a = !1,
    u = !1,
    f = [],
    d = [],
    m = {},
    g = {},
    w = null,
    h = "alerts",
    _ = 1,
    E = 0,
    T = 0,
    y = !1,
    D = 0,
    L = 0,
    j = !1,
    P = !1,
    $ = !1,
    te = "--",
    G = "NORMAL",
    X = "--",
    ne = "--:--:--",
    J = !1,
    x = "",
    U = "",
    k = "",
    R = !1,
    W = "",
    Y = "fade-in",
    H = !1;
  K("openUI", () => {
    H || (t(23, (Y = "fade-in")), t(1, (a = !0)), (u = !0));
  }),
    K("closeUI", () => {
      t(1, (a = !1)), (u = !1);
    }),
    K("initCameras", (v) => {
      const C = (v == null ? void 0 : v.data) || v;
      t(2, (f = (C.stores || []).sort((I, Z) => I.id.localeCompare(Z.id)))),
        t(3, (d = C.mapPoints || [])),
        t(4, (m = C.alertsData || {})),
        (i = C.occupyCamerasEnabled ?? !1);
    }),
    K("updateAllOfflineCameras", (v) => {
      v.offlineCameras;
    }),
    K("updateOccupiedCameras", (v) => {
      v != null &&
        v.camera &&
        typeof v.status < "u" &&
        t(5, (g[v.camera] = v.status), g);
    }),
    K("updateAllOccupiedCameras", (v) => {
      t(5, (g = v.occupiedCameras || {}));
    }),
    K("updateAlerts", (v) => {
      v && t(4, (m = v));
    }),
    K("enableCameraView", (v) => {
      t(12, (P = !0)),
        (u = !1),
        t(1, (a = !1)),
        document.addEventListener("wheel", Re, { passive: !1 });
    }),
    K("disableCameraView", () => {
      t(12, (P = !1)),
        document.removeEventListener("wheel", Re, { passive: !1 }),
        fetch(`https://${GetParentResourceName()}/openUI`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({}),
        }).catch((v) => console.error("Error sending camera FOV change:", v));
    }),
    K("updateOverlay", (v) => {
      if (v) {
        const C = v;
        C.heading,
          t(13, (te = C.cameraLabel ?? "--")),
          t(14, (G = C.mode ?? "NORMAL")),
          t(15, (X = C.streetName ?? "--")),
          t(16, (ne = C.timecode ?? "--:--:--"));
      }
    }),
    K("pedMugshot", (v) => {
      se("PED", v.image, v.info);
    }),
    K("vehicleMugshot", (v) => {
      se("Vehicle", v.image, v.info);
    }),
    K("hideEntityInfo", () => {
      O();
    });
  function se(v, C, I, Z) {
    o && (clearTimeout(o), (o = void 0)),
      t(18, (x = C || "")),
      v === "PED"
        ? t(
            19,
            (U = `Name: ${I.name}
Birthdate: ${I.birthdate}`)
          )
        : v === "Vehicle"
        ? t(
            19,
            (U = `Model: ${I.name}
Plate: ${I.plate}`)
          )
        : t(19, (U = "")),
      t(17, (J = !0)),
      t(22, (W = "fade-in")),
      (j = !1),
      J &&
        (setTimeout(() => {
          t(21, (R = J));
        }, 200),
        t(20, (k = "fade-in"))),
      Fe();
  }
  function O() {
    t(22, (W = "fade-out")),
      (j = !0),
      t(20, (k = "fade-out")),
      (o = setTimeout(() => {
        W === "fade-out" &&
          (t(22, (W = "")), t(17, (J = !1)), t(18, (x = "")), t(19, (U = ""))),
          k === "fade-out" && (t(20, (k = "")), t(21, (R = !1)), (j = !1));
      }, 600));
  }
  function B() {
    W === "fade-out" && (t(17, (J = !1)), t(22, (W = "")));
  }
  function S(v) {
    v.key === "Escape" && (u || a) && Ze();
  }
  function Q(v) {
    ee("changeMode", { mode: v }),
      t(14, (G = v.toUpperCase())),
      ($ = !1),
      ee("setModesMenuActive", { active: !1 }),
      ee("setNuiFocus", { focus: !1 });
  }
  function A() {
    const v = document.getElementById("map-viewport"),
      C = document.querySelector(".map-area");
    if (v && C) {
      const I = v.clientWidth * _,
        Z = v.clientHeight * _,
        me = C.clientWidth,
        ae = C.clientHeight;
      t(9, (E = Math.min(0, Math.max(E, me - I)))),
        t(10, (T = Math.min(0, Math.max(T, ae - Z))));
    }
  }
  function ue(v) {
    var I;
    const C =
      (I = document.querySelector(".map-area")) == null
        ? void 0
        : I.getBoundingClientRect();
    if (C) {
      const Z = C.width / 2 - E,
        me = C.height / 2 - T,
        ae = v / _;
      t(8, (_ = v)),
        t(9, (E -= Z * (ae - 1))),
        t(10, (T -= me * (ae - 1))),
        A();
    }
  }
  function Je(v) {
    y && (t(9, (E = v.clientX - D)), t(10, (T = v.clientY - L)), A());
  }
  function Pe(v) {
    const C = m[v];
    if (!C || C.length === 0) return !1;
    const I = new Date();
    return C.some((Z) => {
      if (!Z.time) return !1;
      const [me, ae, Ee] = Z.time.split(":").map(Number),
        pe = new Date(),
        nt = new Date(
          pe.getFullYear(),
          pe.getMonth(),
          pe.getDate(),
          me,
          ae,
          Ee
        );
      return (I.getTime() - nt.getTime()) / 1e3 < 60;
    });
  }
  function Qe(v) {
    t(11, (y = !0)), (D = v.clientX - E), (L = v.clientY - T);
  }
  function re() {
    t(11, (y = !1));
  }
  function he(v) {
    v.preventDefault();
    const C = -v.deltaY,
      I = Math.min(Math.max(_ + (C * 0.1) / 100, 1), 3);
    ue(I);
  }
  function ye(v) {
    const C = Math.min(Math.max(_ + 0.1 * v, 1), 3);
    ue(C);
  }
  function Oe(v, C) {
    ee("occupyCamera", { cameraId: v, storeId: C }).then((I) => {
      I != null && I.success && i && t(5, (g[v] = !0), g);
    });
  }
  function Ze() {
    H ||
      ((H = !0),
      t(23, (Y = "fade-out")),
      setTimeout(() => {
        t(1, (a = !1)), (u = !1), (H = !1), ee("closeUI", {});
      }, 500));
  }
  function Re(v) {
    if (P && !$) {
      v.preventDefault();
      let C = v.deltaY;
      fetch(`https://${GetParentResourceName()}/cameraFOVChange`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ delta: C }),
      }).catch((I) => console.error("Error sending camera FOV change:", I));
    }
  }
  function $e() {
    t(7, (h = "alerts"));
  }
  function _e() {
    t(7, (h = "camera"));
  }
  function Ve(v) {
    const C = v.target;
    ue(parseFloat(C.value));
  }
  K("convert", (v) => {
    Ss(v.pMugShotTxd, v.removeImageBackGround, v.id);
  });
  async function xe(v) {
    if (P)
      if ((v.preventDefault(), $)) {
        try {
          await ee("setNuiFocus", { focus: !1 }),
            await ee("setModesMenuActive", { active: !1 });
        } catch {}
        document.body.style.cursor = "none";
        const C = document.getElementById("modes-menu");
        ($ = !1), C && C.classList.remove("modesMenuActive");
      } else {
        $ = !0;
        try {
          await ee("setNuiFocus", { focus: !0 }),
            await ee("setModesMenuActive", { active: !0 });
        } catch {}
        document.body.style.cursor = "default";
        const C = document.getElementById("modes-menu");
        C && C.classList.add("modesMenuActive");
      }
  }
  function mt() {
    ee("setWaypoint", { storeIndex: w });
  }
  function Fe() {
    const v = document.getElementById("line-to-mugshot"),
      C = document.getElementById("crosshair"),
      I = document.getElementById("mugshot-container"),
      Z = document.getElementById("camera-view");
    if (!v || !C || !I || !Z || I.offsetWidth === 0 || I.offsetHeight === 0) {
      setTimeout(Fe, 50);
      return;
    }
    j || (v.style.display = "none");
    const me = C.getBoundingClientRect(),
      ae = I.getBoundingClientRect(),
      Ee = Z.getBoundingClientRect(),
      pe = {
        x: me.left + me.width / 2 - Ee.left - 15,
        y: me.top + me.height / 2 - Ee.top,
      },
      nt = {
        x: ae.left + ae.width / 2 - Ee.left,
        y: ae.top + ae.height / 2 - Ee.top,
      },
      st = As(nt.x, nt.y, ae.width, ae.height);
    if (!st) {
      v.style.display = "none";
      return;
    }
    const Nt = st.x,
      Dt = st.y,
      Lt = Math.hypot(Nt - pe.x, Dt - pe.y),
      Pt = (Math.atan2(Dt - pe.y, Nt - pe.x) * 180) / Math.PI - 90;
    (v.style.left = `${pe.x}px`),
      (v.style.top = `${pe.y}px`),
      (v.style.height = `${Lt}px`),
      (v.style.transform = `rotate(${Pt}deg)`),
      j ||
        (Lt > 0 &&
          isFinite(Pt) &&
          setTimeout(() => {
            J &&
              I.offsetWidth > 0 &&
              I.offsetHeight > 0 &&
              ((v.style.display = "block"), (j = !0));
          }, 500));
  }
  const et = (v) => t(6, (w = v.id)),
    ve = () => ye(-1);
  function Be() {
    (_ = Zn(this.value)), t(8, _);
  }
  return [
    s,
    a,
    f,
    d,
    m,
    g,
    w,
    h,
    _,
    E,
    T,
    y,
    P,
    te,
    G,
    X,
    ne,
    J,
    x,
    U,
    k,
    R,
    W,
    Y,
    B,
    S,
    Q,
    Je,
    Pe,
    Qe,
    re,
    he,
    ye,
    Oe,
    Ze,
    $e,
    _e,
    Ve,
    xe,
    mt,
    et,
    ve,
    Be,
    () => ye(1),
    (v) => t(6, (w = v.name)),
    (v) => v.id === w,
    (v) => Oe(v.cameraId, w),
    () => Q("Normal"),
    () => Q("Night Vision"),
    () => Q("Thermal Vision"),
  ];
}
class Ls extends Me {
  constructor(e) {
    super(), qe(this, e, Ds, Ts, we, {}, null, [-1, -1, -1]);
  }
}
function Ps(n) {
  const e = n - 1;
  return e * e * e + 1;
}
function dt(
  n,
  {
    delay: e = 0,
    duration: t = 400,
    easing: s = Ps,
    x: l = 0,
    y: i = 0,
    opacity: o = 0,
  } = {}
) {
  const a = getComputedStyle(n),
    u = +a.opacity,
    f = a.transform === "none" ? "" : a.transform,
    d = u * (1 - o),
    [m, g] = Rt(l),
    [w, h] = Rt(i);
  return {
    delay: e,
    duration: t,
    easing: s,
    css: (_, E) => `
			transform: ${f} translate(${(1 - _) * m}${g}, ${(1 - _) * w}${h});
			opacity: ${u - d * E}`,
  };
}
function dn(n) {
  let e, t, s, l, i, o, a, u;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("img")),
        at(s.src, (l = Rs)) || c(s, "src", l),
        c(s, "alt", "Displayed Image"),
        c(s, "class", "svelte-msudpy"),
        c(t, "class", "contentWrapper svelte-msudpy"),
        c(t, "id", "imageContainer"),
        z(t, "transform", n[1]),
        z(t, "box-shadow", n[2]),
        c(e, "id", "hiddenContainer"),
        c(e, "class", "svelte-msudpy");
    },
    m(f, d) {
      M(f, e, d),
        r(e, t),
        r(t, s),
        (o = !0),
        a ||
          ((u = [
            N(s, "load", Vs),
            N(t, "click", Qn(n[4])),
            N(e, "click", n[3]),
          ]),
          (a = !0));
    },
    p(f, d) {
      (!o || d & 2) && z(t, "transform", f[1]),
        (!o || d & 4) && z(t, "box-shadow", f[2]);
    },
    i(f) {
      o ||
        (f &&
          Le(() => {
            o &&
              (i || (i = ft(e, dt, { y: 300, duration: 1e3 }, !0)), i.run(1));
          }),
        (o = !0));
    },
    o(f) {
      f && (i || (i = ft(e, dt, { y: 300, duration: 1e3 }, !1)), i.run(0)),
        (o = !1);
    },
    d(f) {
      f && q(e), f && i && i.end(), (a = !1), fe(u);
    },
  };
}
function Os(n) {
  let e,
    t = n[0] && dn(n);
  return {
    c() {
      t && t.c(), (e = de());
    },
    m(s, l) {
      t && t.m(s, l), M(s, e, l);
    },
    p(s, [l]) {
      s[0]
        ? t
          ? (t.p(s, l), l & 1 && le(t, 1))
          : ((t = dn(s)), t.c(), le(t, 1), t.m(e.parentNode, e))
        : t &&
          (Tt(),
          ce(t, 1, 1, () => {
            t = null;
          }),
          St());
    },
    i(s) {
      le(t);
    },
    o(s) {
      ce(t);
    },
    d(s) {
      s && q(e), t && t.d(s);
    },
  };
}
let Rs = "map.png";
function Vs() {}
function Fs(n, e, t) {
  let s = !1,
    l = "",
    i = "",
    o = 0,
    a = 0,
    u = 0,
    f = 0,
    d = !1;
  function m() {
    t(0, (s = !0));
  }
  async function g() {
    s &&
      (t(0, (s = !1)),
      await new Promise((y) => setTimeout(y, 100)),
      fetch("https://drc_storerobbery/Close", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({}),
      }));
  }
  function w(y) {
    const D = window.innerWidth / 2;
    (u = (window.innerHeight / 2 - y.clientY) / 41),
      (f = (y.clientX - D) / 41),
      d || ((d = !0), h());
  }
  function h() {
    const y = u - o,
      D = f - a;
    (o += y * 0.1),
      (a += D * 0.1),
      t(
        1,
        (l = `perspective(1000px) rotateX(${o}deg) rotateY(${a}deg) scale(1.05)`)
      );
    const L = a * 2,
      j = o * 2;
    t(2, (i = `${L}px ${j}px 20px rgba(0, 0, 0, 0.4)`)),
      Math.abs(y) > 0.1 || Math.abs(D) > 0.1
        ? requestAnimationFrame(h)
        : (d = !1);
  }
  function _(y) {
    y.key === "Escape" && g();
  }
  function E(y) {
    var D;
    ((D = y.data) == null ? void 0 : D.action) === "Show" && m();
  }
  Ln(
    () => (
      window.addEventListener("mousemove", w),
      window.addEventListener("keydown", _),
      window.addEventListener("message", E),
      () => {
        window.removeEventListener("mousemove", w),
          window.removeEventListener("keydown", _),
          window.removeEventListener("message", E);
      }
    )
  );
  function T(y) {
    is.call(this, n, y);
  }
  return [s, l, i, g, T];
}
class Bs extends Me {
  constructor(e) {
    super(), qe(this, e, Fs, Os, we, {});
  }
}
function mn(n, e, t) {
  const s = n.slice();
  return (s[6] = e[t]), s;
}
function pn(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u = n[1] && gn(n),
    f = n[2] && hn(n),
    d = n[3].length > 0 && _n(n);
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        u && u.c(),
        (s = b()),
        f && f.c(),
        (l = b()),
        d && d.c(),
        c(t, "class", (i = "textui-container " + n[4] + " svelte-uq1qrw")),
        c(e, "class", "textui-wrapper svelte-uq1qrw");
    },
    m(m, g) {
      M(m, e, g),
        r(e, t),
        u && u.m(t, null),
        r(t, s),
        f && f.m(t, null),
        r(t, l),
        d && d.m(t, null),
        (a = !0);
    },
    p(m, g) {
      m[1]
        ? u
          ? u.p(m, g)
          : ((u = gn(m)), u.c(), u.m(t, s))
        : u && (u.d(1), (u = null)),
        m[2]
          ? f
            ? f.p(m, g)
            : ((f = hn(m)), f.c(), f.m(t, l))
          : f && (f.d(1), (f = null)),
        m[3].length > 0
          ? d
            ? d.p(m, g)
            : ((d = _n(m)), d.c(), d.m(t, null))
          : d && (d.d(1), (d = null)),
        (!a ||
          (g & 16 &&
            i !== (i = "textui-container " + m[4] + " svelte-uq1qrw"))) &&
          c(t, "class", i);
    },
    i(m) {
      a ||
        (m &&
          Le(() => {
            a && (o || (o = ft(t, dt, { duration: 300, y: 20 }, !0)), o.run(1));
          }),
        (a = !0));
    },
    o(m) {
      m && (o || (o = ft(t, dt, { duration: 300, y: 20 }, !1)), o.run(0)),
        (a = !1);
    },
    d(m) {
      m && q(e), u && u.d(), f && f.d(), d && d.d(), m && o && o.end();
    },
  };
}
function gn(n) {
  let e, t;
  return {
    c() {
      (e = p("div")), (t = F(n[1])), c(e, "class", "header svelte-uq1qrw");
    },
    m(s, l) {
      M(s, e, l), r(e, t);
    },
    p(s, l) {
      l & 2 && ie(t, s[1]);
    },
    d(s) {
      s && q(e);
    },
  };
}
function hn(n) {
  let e, t;
  return {
    c() {
      (e = p("div")), (t = F(n[2])), c(e, "class", "content svelte-uq1qrw");
    },
    m(s, l) {
      M(s, e, l), r(e, t);
    },
    p(s, l) {
      l & 4 && ie(t, s[2]);
    },
    d(s) {
      s && q(e);
    },
  };
}
function _n(n) {
  let e,
    t = ge(n[3]),
    s = [];
  for (let l = 0; l < t.length; l += 1) s[l] = vn(mn(n, t, l));
  return {
    c() {
      e = p("div");
      for (let l = 0; l < s.length; l += 1) s[l].c();
      c(e, "class", "button-container svelte-uq1qrw");
    },
    m(l, i) {
      M(l, e, i);
      for (let o = 0; o < s.length; o += 1) s[o] && s[o].m(e, null);
    },
    p(l, i) {
      if (i & 8) {
        t = ge(l[3]);
        let o;
        for (o = 0; o < t.length; o += 1) {
          const a = mn(l, t, o);
          s[o] ? s[o].p(a, i) : ((s[o] = vn(a)), s[o].c(), s[o].m(e, null));
        }
        for (; o < s.length; o += 1) s[o].d(1);
        s.length = t.length;
      }
    },
    d(l) {
      l && q(e), ze(s, l);
    },
  };
}
function vn(n) {
  let e,
    t = n[6] + "",
    s;
  return {
    c() {
      (e = p("div")), (s = F(t)), c(e, "class", "button svelte-uq1qrw");
    },
    m(l, i) {
      M(l, e, i), r(e, s);
    },
    p(l, i) {
      i & 8 && t !== (t = l[6] + "") && ie(s, t);
    },
    d(l) {
      l && q(e);
    },
  };
}
function Ks(n) {
  let e,
    t = n[0] && pn(n);
  return {
    c() {
      t && t.c(), (e = de());
    },
    m(s, l) {
      t && t.m(s, l), M(s, e, l);
    },
    p(s, [l]) {
      s[0]
        ? t
          ? (t.p(s, l), l & 1 && le(t, 1))
          : ((t = pn(s)), t.c(), le(t, 1), t.m(e.parentNode, e))
        : t &&
          (Tt(),
          ce(t, 1, 1, () => {
            t = null;
          }),
          St());
    },
    i(s) {
      le(t);
    },
    o(s) {
      ce(t);
    },
    d(s) {
      s && q(e), t && t.d(s);
    },
  };
}
function Hs(n, e, t) {
  let s = !1,
    l = "",
    i = "",
    o = [],
    a = "";
  K("hideTextUI", () => {
    t(0, (s = !1)),
      t(1, (l = "")),
      t(2, (i = "")),
      t(3, (o = [])),
      t(4, (a = ""));
  }),
    K("updateTextUI", (f) => {
      if (!f || !f.text) return;
      const d = f.text
        .split(
          `
`
        )
        .map((m) => m.trim())
        .filter((m) => m.length > 0);
      t(1, (l = d[0] || "")),
        t(3, (o = [])),
        d[1] && o.push(d[1]),
        d[2] && o.push(d[2]),
        t(2, (i = d[3] || "")),
        u(l, i, o),
        t(0, (s = !0));
    }),
    K("updateTextUIinsert", (f) => {
      !f ||
        Object.keys(f).length === 0 ||
        (t(1, (l = f.header ?? "")),
        t(2, (i = f.content ?? "")),
        t(3, (o = (f.buttons || []).map((d) => d.text))),
        u(l, i, o),
        t(0, (s = !0)));
    });
  function u(f, d, m) {
    t(4, (a = ""));
    const g = d.trim().length > 0,
      w = m.length > 0,
      h = m.length === 1;
    !(f.trim().length > 0 || g) && w && h
      ? t(4, (a = "compactsmall"))
      : !g && !w
      ? t(4, (a = "compact"))
      : !g && w
      ? t(4, (a = "compactbutton"))
      : g && !w && t(4, (a = "compactdouble"));
  }
  return [s, l, i, o, a];
}
class js extends Me {
  constructor(e) {
    super(), qe(this, e, Hs, Ks, we, {});
  }
}
function bn(n) {
  let e,
    t,
    s,
    l = n[1] && wn(n),
    i = n[5] && yn(n),
    o = n[7] && kn(n);
  return {
    c() {
      l && l.c(), (e = b()), i && i.c(), (t = b()), o && o.c(), (s = de());
    },
    m(a, u) {
      l && l.m(a, u),
        M(a, e, u),
        i && i.m(a, u),
        M(a, t, u),
        o && o.m(a, u),
        M(a, s, u);
    },
    p(a, u) {
      a[1]
        ? l
          ? l.p(a, u)
          : ((l = wn(a)), l.c(), l.m(e.parentNode, e))
        : l && (l.d(1), (l = null)),
        a[5]
          ? i
            ? i.p(a, u)
            : ((i = yn(a)), i.c(), i.m(t.parentNode, t))
          : i && (i.d(1), (i = null)),
        a[7]
          ? o
            ? o.p(a, u)
            : ((o = kn(a)), o.c(), o.m(s.parentNode, s))
          : o && (o.d(1), (o = null));
    },
    d(a) {
      a && (q(e), q(t), q(s)), l && l.d(a), i && i.d(a), o && o.d(a);
    },
  };
}
function wn(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u,
    f = n[2].toFixed(1) + "",
    d,
    m = V("unit_celsius") + "",
    g,
    w,
    h,
    _,
    E,
    T,
    y,
    D,
    L,
    j = Math.floor(n[3]) + "",
    P,
    $ = V("unit_rpm") + "",
    te,
    G,
    X,
    ne,
    J,
    x,
    U,
    k,
    R,
    W = Math.floor(n[4]) + "",
    Y,
    H = V("unit_cm") + "",
    se;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("h3")),
        (s.textContent = `${V("progress_temperature_label")}`),
        (l = b()),
        (i = p("div")),
        (o = p("div")),
        (a = b()),
        (u = p("span")),
        (d = F(f)),
        (g = F(m)),
        (w = b()),
        (h = p("div")),
        (_ = p("h3")),
        (_.textContent = `${V("progress_speed_label")}`),
        (E = b()),
        (T = p("div")),
        (y = p("div")),
        (D = b()),
        (L = p("span")),
        (P = F(j)),
        (te = F($)),
        (G = b()),
        (X = p("div")),
        (ne = p("h3")),
        (ne.textContent = `${V("progress_depth_label")}`),
        (J = b()),
        (x = p("div")),
        (U = p("div")),
        (k = b()),
        (R = p("span")),
        (Y = F(W)),
        (se = F(H)),
        c(s, "class", "progress-header svelte-g3kh1u"),
        c(o, "id", "progress-temp"),
        c(o, "class", "progress-bar temp-bar svelte-g3kh1u"),
        z(o, "width", (n[2] / Ye) * 100 + "%"),
        z(o, "background-color", Cn(n[2])),
        c(u, "id", "temp-value"),
        c(u, "class", "progress-value svelte-g3kh1u"),
        c(i, "class", "progress-bar-bg svelte-g3kh1u"),
        c(t, "class", "progress-section svelte-g3kh1u"),
        c(_, "class", "progress-header svelte-g3kh1u"),
        c(y, "id", "progress-speed"),
        c(y, "class", "progress-bar speed-bar svelte-g3kh1u"),
        z(y, "width", (n[3] / Ct) * 100 + "%"),
        c(L, "id", "speed-value"),
        c(L, "class", "progress-value svelte-g3kh1u"),
        c(T, "class", "progress-bar-bg svelte-g3kh1u"),
        c(h, "class", "progress-section svelte-g3kh1u"),
        c(ne, "class", "progress-header svelte-g3kh1u"),
        c(U, "id", "progress-depth"),
        c(U, "class", "progress-bar depth-bar svelte-g3kh1u"),
        z(U, "width", (n[4] / qt) * 1e3 + "%"),
        c(R, "id", "depth-value"),
        c(R, "class", "progress-value svelte-g3kh1u"),
        c(x, "class", "progress-bar-bg svelte-g3kh1u"),
        c(X, "class", "progress-section svelte-g3kh1u"),
        c(e, "id", "progress-container"),
        c(e, "class", "show svelte-g3kh1u");
    },
    m(O, B) {
      M(O, e, B),
        r(e, t),
        r(t, s),
        r(t, l),
        r(t, i),
        r(i, o),
        r(i, a),
        r(i, u),
        r(u, d),
        r(u, g),
        r(e, w),
        r(e, h),
        r(h, _),
        r(h, E),
        r(h, T),
        r(T, y),
        r(T, D),
        r(T, L),
        r(L, P),
        r(L, te),
        r(e, G),
        r(e, X),
        r(X, ne),
        r(X, J),
        r(X, x),
        r(x, U),
        r(x, k),
        r(x, R),
        r(R, Y),
        r(R, se);
    },
    p(O, B) {
      B & 4 && z(o, "width", (O[2] / Ye) * 100 + "%"),
        B & 4 && z(o, "background-color", Cn(O[2])),
        B & 4 && f !== (f = O[2].toFixed(1) + "") && ie(d, f),
        B & 8 && z(y, "width", (O[3] / Ct) * 100 + "%"),
        B & 8 && j !== (j = Math.floor(O[3]) + "") && ie(P, j),
        B & 16 && z(U, "width", (O[4] / qt) * 1e3 + "%"),
        B & 16 && W !== (W = Math.floor(O[4]) + "") && ie(Y, W);
    },
    d(O) {
      O && q(e);
    },
  };
}
function yn(n) {
  let e,
    t,
    s,
    l,
    i,
    o,
    a,
    u,
    f = n[6].toFixed(0) + "",
    d,
    m;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("h3")),
        (s.textContent = `${V("progress_welding_label")}`),
        (l = b()),
        (i = p("div")),
        (o = p("div")),
        (a = b()),
        (u = p("span")),
        (d = F(f)),
        (m = F("%")),
        c(s, "class", "progress-header svelte-g3kh1u"),
        c(o, "id", "progress-welding"),
        c(o, "class", "progress-bar welding-bar svelte-g3kh1u"),
        z(o, "width", (n[6] / Ge) * 100 + "%"),
        z(o, "background-color", qn(n[6])),
        c(u, "id", "welding-value"),
        c(u, "class", "progress-value svelte-g3kh1u"),
        c(i, "class", "progress-bar-bg svelte-g3kh1u"),
        c(t, "class", "progress-section svelte-g3kh1u"),
        c(e, "id", "welding-container"),
        c(e, "class", "show svelte-g3kh1u");
    },
    m(g, w) {
      M(g, e, w),
        r(e, t),
        r(t, s),
        r(t, l),
        r(t, i),
        r(i, o),
        r(i, a),
        r(i, u),
        r(u, d),
        r(u, m);
    },
    p(g, w) {
      w & 64 && z(o, "width", (g[6] / Ge) * 100 + "%"),
        w & 64 && z(o, "background-color", qn(g[6])),
        w & 64 && f !== (f = g[6].toFixed(0) + "") && ie(d, f);
    },
    d(g) {
      g && q(e);
    },
  };
}
function kn(n) {
  let e,
    t,
    s,
    l,
    i,
    o = n[8].toFixed(0) + "",
    a,
    u;
  return {
    c() {
      (e = p("div")),
        (t = p("div")),
        (s = p("div")),
        (l = b()),
        (i = p("span")),
        (a = F(o)),
        (u = F("%")),
        c(s, "id", "robstatus-bar"),
        c(s, "class", "robstatus-bar svelte-g3kh1u"),
        z(s, "width", n[8] + "%"),
        z(s, "background-color", Mn(n[8])),
        c(i, "id", "robstatus-value"),
        c(i, "class", "robstatus-value svelte-g3kh1u"),
        c(t, "class", "robstatus-bar-bg svelte-g3kh1u"),
        c(e, "id", "robstatus-container"),
        c(e, "class", "show svelte-g3kh1u");
    },
    m(f, d) {
      M(f, e, d), r(e, t), r(t, s), r(t, l), r(t, i), r(i, a), r(i, u);
    },
    p(f, d) {
      d & 256 && z(s, "width", f[8] + "%"),
        d & 256 && z(s, "background-color", Mn(f[8])),
        d & 256 && o !== (o = f[8].toFixed(0) + "") && ie(a, o);
    },
    d(f) {
      f && q(e);
    },
  };
}
function Us(n) {
  let e,
    t = n[0] && bn(n);
  return {
    c() {
      t && t.c(), (e = de());
    },
    m(s, l) {
      t && t.m(s, l), M(s, e, l);
    },
    p(s, [l]) {
      s[0]
        ? t
          ? t.p(s, l)
          : ((t = bn(s)), t.c(), t.m(e.parentNode, e))
        : t && (t.d(1), (t = null));
    },
    i: oe,
    o: oe,
    d(s) {
      s && q(e), t && t.d(s);
    },
  };
}
const Ye = 1e3,
  Ct = 1e3,
  qt = 1e3,
  Ge = 100,
  Mt = 100;
function Cn(n) {
  const t = Math.max(0, Math.min(n, Ye)) / Ye,
    s = Math.floor(255 * t),
    l = Math.floor(255 * (1 - t));
  return `rgb(${s}, ${l}, 0)`;
}
function qn(n) {
  const t = Math.max(0, Math.min(n, Ge)) / Ge,
    s = Math.floor(255 * t),
    l = Math.floor(165 * (1 - t));
  return `rgb(${s}, ${l}, 0)`;
}
function Mn(n) {
  const t = Math.max(0, Math.min(n, Mt)) / Mt,
    s = Math.floor(255 * t),
    l = Math.floor(255 * (1 - t));
  return `rgb(${s}, ${l}, 0)`;
}
function Ws(n, e, t) {
  let s = !1;
  const l = setInterval(() => {
    V("tablet_closed") !== "tablet_closed" &&
      (t(0, (s = !0)), clearInterval(l));
  }, 100);
  let i = !1,
    o = 0,
    a = 0,
    u = 0;
  K("showProgress", () => {
    t(1, (i = !0));
  }),
    K("hideProgress", () => {
      t(1, (i = !1));
    }),
    K("updateProgress", (w) => {
      w &&
        (t(1, (i = !0)),
        w.DrillTemp !== void 0 &&
          t(2, (o = Math.max(0, Math.min(w.DrillTemp, Ye)))),
        w.DrillSpeed !== void 0 &&
          t(3, (a = Math.max(0, Math.min(w.DrillSpeed, Ct)))),
        w.DrillDepth !== void 0 &&
          t(4, (u = Math.max(0, Math.min(w.DrillDepth, qt)))));
    });
  let f = !1,
    d = 0;
  K("showWelding", () => {
    t(5, (f = !0));
  }),
    K("hideWelding", () => {
      t(5, (f = !1));
    }),
    K("updateWelding", (w) => {
      w &&
        w.WeldingProgress !== void 0 &&
        (t(5, (f = !0)),
        t(6, (d = Math.max(0, Math.min(w.WeldingProgress, Ge)))));
    });
  let m = !1,
    g = 0;
  return (
    K("showRobStatus", () => {
      t(7, (m = !0));
    }),
    K("hideRobStatus", () => {
      t(7, (m = !1));
    }),
    K("updateRobStatus", (w) => {
      if (!w || w.robValue === void 0) return;
      t(7, (m = !0));
      const h = Math.max(0, Math.min(w.robValue, Mt));
      t(8, (g = h));
    }),
    [s, i, o, a, u, f, d, m, g]
  );
}
class zs extends Me {
  constructor(e) {
    super(), qe(this, e, Ws, Us, we, {});
  }
}
const Xs = () => !window.invokeNative,
  En = (n, e = 1e3) => {
    if (Xs())
      for (const t of n)
        setTimeout(() => {
          window.dispatchEvent(
            new MessageEvent("message", {
              data: { action: t.action, data: t.data },
            })
          );
        }, e);
  };
function Ys(n) {
  let e, t, s, l, i, o, a, u, f, d, m, g, w;
  return (
    (t = new Bs({})),
    (l = new Cs({})),
    (o = new Ls({})),
    (u = new js({})),
    (d = new zs({})),
    (g = new vs({})),
    {
      c() {
        (e = p("main")),
          Te(t.$$.fragment),
          (s = b()),
          Te(l.$$.fragment),
          (i = b()),
          Te(o.$$.fragment),
          (a = b()),
          Te(u.$$.fragment),
          (f = b()),
          Te(d.$$.fragment),
          (m = b()),
          Te(g.$$.fragment);
      },
      m(h, _) {
        M(h, e, _),
          ke(t, e, null),
          r(e, s),
          ke(l, e, null),
          r(e, i),
          ke(o, e, null),
          r(e, a),
          ke(u, e, null),
          r(e, f),
          ke(d, e, null),
          r(e, m),
          ke(g, e, null),
          (w = !0);
      },
      p: oe,
      i(h) {
        w ||
          (le(t.$$.fragment, h),
          le(l.$$.fragment, h),
          le(o.$$.fragment, h),
          le(u.$$.fragment, h),
          le(d.$$.fragment, h),
          le(g.$$.fragment, h),
          (w = !0));
      },
      o(h) {
        ce(t.$$.fragment, h),
          ce(l.$$.fragment, h),
          ce(o.$$.fragment, h),
          ce(u.$$.fragment, h),
          ce(d.$$.fragment, h),
          ce(g.$$.fragment, h),
          (w = !1);
      },
      d(h) {
        h && q(e), Ce(t), Ce(l), Ce(o), Ce(u), Ce(d), Ce(g);
      },
    }
  );
}
function Gs(n) {
  return (
    En([{ action: "setVisible", data: !0 }]),
    En([
      {
        action: "initCameras",
        data: {
          stores: [
            {
              id: "store1",
              name: "Store 1",
              cameras: [
                {
                  id: "camera1",
                  name: "Camera 1",
                  url: "https://www.w3schools.com/w3images/lights.jpg",
                },
                {
                  id: "camera2",
                  name: "Camera 2",
                  url: "https://www.w3schools.com/w3images/nature.jpg",
                },
              ],
            },
            {
              id: "store2",
              name: "Store 2",
              cameras: [
                {
                  id: "camera3",
                  name: "Camera 3",
                  url: "https://www.w3schools.com/w3images/mountains.jpg",
                },
                {
                  id: "camera4",
                  name: "Camera 4",
                  url: "https://www.w3schools.com/w3images/forest.jpg",
                },
              ],
            },
          ],
          mapPoints: [
            { id: "store1", top: 100, left: 100 },
            { id: "store2", top: 200, left: 200 },
          ],
          alertsData: {
            store1: [
              {
                id: "alert1",
                name: "Alert 1",
                message: "Description 1",
                timestamp: "2021-09-01T12:00:00",
              },
              {
                id: "alert2",
                name: "Alert 2",
                message: "Description 2",
                timestamp: "2021-09-01T12:00:00",
              },
            ],
          },
        },
      },
    ]),
    []
  );
}
class Js extends Me {
  constructor(e) {
    super(), qe(this, e, Gs, Ys, we, {});
  }
}
new Js({ target: document.getElementById("app") });
