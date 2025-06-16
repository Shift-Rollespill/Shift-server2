function ND(e, t) {
    for (var n = 0; n < t.length; n++) {
        const r = t[n];
        if (typeof r != "string" && !Array.isArray(r)) {
            for (const i in r)
                if (i !== "default" && !(i in e)) {
                    const l = Object.getOwnPropertyDescriptor(r, i);
                    l && Object.defineProperty(e, i, l.get ? l : {
                        enumerable: !0,
                        get: () => r[i]
                    })
                }
        }
    }
    return Object.freeze(Object.defineProperty(e, Symbol.toStringTag, {
        value: "Module"
    }))
}(function() {
    const t = document.createElement("link").relList;
    if (t && t.supports && t.supports("modulepreload")) return;
    for (const i of document.querySelectorAll('link[rel="modulepreload"]')) r(i);
    new MutationObserver(i => {
        for (const l of i)
            if (l.type === "childList")
                for (const s of l.addedNodes) s.tagName === "LINK" && s.rel === "modulepreload" && r(s)
    }).observe(document, {
        childList: !0,
        subtree: !0
    });

    function n(i) {
        const l = {};
        return i.integrity && (l.integrity = i.integrity), i.referrerPolicy && (l.referrerPolicy = i.referrerPolicy), i.crossOrigin === "use-credentials" ? l.credentials = "include" : i.crossOrigin === "anonymous" ? l.credentials = "omit" : l.credentials = "same-origin", l
    }

    function r(i) {
        if (i.ep) return;
        i.ep = !0;
        const l = n(i);
        fetch(i.href, l)
    }
})();
var _u = typeof globalThis < "u" ? globalThis : typeof window < "u" ? window : typeof global < "u" ? global : typeof self < "u" ? self : {};

function so(e) {
    return e && e.__esModule && Object.prototype.hasOwnProperty.call(e, "default") ? e.default : e
}
var wS = {
        exports: {}
    },
    lf = {},
    xS = {
        exports: {}
    },
    Ne = {};
/**
 * @license React
 * react.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var Ts = Symbol.for("react.element"),
    LD = Symbol.for("react.portal"),
    MD = Symbol.for("react.fragment"),
    FD = Symbol.for("react.strict_mode"),
    zD = Symbol.for("react.profiler"),
    $D = Symbol.for("react.provider"),
    BD = Symbol.for("react.context"),
    UD = Symbol.for("react.forward_ref"),
    HD = Symbol.for("react.suspense"),
    jD = Symbol.for("react.memo"),
    WD = Symbol.for("react.lazy"),
    C1 = Symbol.iterator;

function VD(e) {
    return e === null || typeof e != "object" ? null : (e = C1 && e[C1] || e["@@iterator"], typeof e == "function" ? e : null)
}
var SS = {
        isMounted: function() {
            return !1
        },
        enqueueForceUpdate: function() {},
        enqueueReplaceState: function() {},
        enqueueSetState: function() {}
    },
    ES = Object.assign,
    CS = {};

function tu(e, t, n) {
    this.props = e, this.context = t, this.refs = CS, this.updater = n || SS
}
tu.prototype.isReactComponent = {};
tu.prototype.setState = function(e, t) {
    if (typeof e != "object" && typeof e != "function" && e != null) throw Error("setState(...): takes an object of state variables to update or a function which returns an object of state variables.");
    this.updater.enqueueSetState(this, e, t, "setState")
};
tu.prototype.forceUpdate = function(e) {
    this.updater.enqueueForceUpdate(this, e, "forceUpdate")
};

function kS() {}
kS.prototype = tu.prototype;

function tm(e, t, n) {
    this.props = e, this.context = t, this.refs = CS, this.updater = n || SS
}
var nm = tm.prototype = new kS;
nm.constructor = tm;
ES(nm, tu.prototype);
nm.isPureReactComponent = !0;
var k1 = Array.isArray,
    bS = Object.prototype.hasOwnProperty,
    rm = {
        current: null
    },
    _S = {
        key: !0,
        ref: !0,
        __self: !0,
        __source: !0
    };

function OS(e, t, n) {
    var r, i = {},
        l = null,
        s = null;
    if (t != null)
        for (r in t.ref !== void 0 && (s = t.ref), t.key !== void 0 && (l = "" + t.key), t) bS.call(t, r) && !_S.hasOwnProperty(r) && (i[r] = t[r]);
    var a = arguments.length - 2;
    if (a === 1) i.children = n;
    else if (1 < a) {
        for (var f = Array(a), d = 0; d < a; d++) f[d] = arguments[d + 2];
        i.children = f
    }
    if (e && e.defaultProps)
        for (r in a = e.defaultProps, a) i[r] === void 0 && (i[r] = a[r]);
    return {
        $$typeof: Ts,
        type: e,
        key: l,
        ref: s,
        props: i,
        _owner: rm.current
    }
}

function GD(e, t) {
    return {
        $$typeof: Ts,
        type: e.type,
        key: t,
        ref: e.ref,
        props: e.props,
        _owner: e._owner
    }
}

function im(e) {
    return typeof e == "object" && e !== null && e.$$typeof === Ts
}

function qD(e) {
    var t = {
        "=": "=0",
        ":": "=2"
    };
    return "$" + e.replace(/[=:]/g, function(n) {
        return t[n]
    })
}
var b1 = /\/+/g;

function Op(e, t) {
    return typeof e == "object" && e !== null && e.key != null ? qD("" + e.key) : t.toString(36)
}

function ec(e, t, n, r, i) {
    var l = typeof e;
    (l === "undefined" || l === "boolean") && (e = null);
    var s = !1;
    if (e === null) s = !0;
    else switch (l) {
        case "string":
        case "number":
            s = !0;
            break;
        case "object":
            switch (e.$$typeof) {
                case Ts:
                case LD:
                    s = !0
            }
    }
    if (s) return s = e, i = i(s), e = r === "" ? "." + Op(s, 0) : r, k1(i) ? (n = "", e != null && (n = e.replace(b1, "$&/") + "/"), ec(i, t, n, "", function(d) {
        return d
    })) : i != null && (im(i) && (i = GD(i, n + (!i.key || s && s.key === i.key ? "" : ("" + i.key).replace(b1, "$&/") + "/") + e)), t.push(i)), 1;
    if (s = 0, r = r === "" ? "." : r + ":", k1(e))
        for (var a = 0; a < e.length; a++) {
            l = e[a];
            var f = r + Op(l, a);
            s += ec(l, t, n, f, i)
        } else if (f = VD(e), typeof f == "function")
            for (e = f.call(e), a = 0; !(l = e.next()).done;) l = l.value, f = r + Op(l, a++), s += ec(l, t, n, f, i);
        else if (l === "object") throw t = String(e), Error("Objects are not valid as a React child (found: " + (t === "[object Object]" ? "object with keys {" + Object.keys(e).join(", ") + "}" : t) + "). If you meant to render a collection of children, use an array instead.");
    return s
}

function Ia(e, t, n) {
    if (e == null) return e;
    var r = [],
        i = 0;
    return ec(e, r, "", "", function(l) {
        return t.call(n, l, i++)
    }), r
}

function KD(e) {
    if (e._status === -1) {
        var t = e._result;
        t = t(), t.then(function(n) {
            (e._status === 0 || e._status === -1) && (e._status = 1, e._result = n)
        }, function(n) {
            (e._status === 0 || e._status === -1) && (e._status = 2, e._result = n)
        }), e._status === -1 && (e._status = 0, e._result = t)
    }
    if (e._status === 1) return e._result.default;
    throw e._result
}
var sn = {
        current: null
    },
    tc = {
        transition: null
    },
    QD = {
        ReactCurrentDispatcher: sn,
        ReactCurrentBatchConfig: tc,
        ReactCurrentOwner: rm
    };

function IS() {
    throw Error("act(...) is not supported in production builds of React.")
}
Ne.Children = {
    map: Ia,
    forEach: function(e, t, n) {
        Ia(e, function() {
            t.apply(this, arguments)
        }, n)
    },
    count: function(e) {
        var t = 0;
        return Ia(e, function() {
            t++
        }), t
    },
    toArray: function(e) {
        return Ia(e, function(t) {
            return t
        }) || []
    },
    only: function(e) {
        if (!im(e)) throw Error("React.Children.only expected to receive a single React element child.");
        return e
    }
};
Ne.Component = tu;
Ne.Fragment = MD;
Ne.Profiler = zD;
Ne.PureComponent = tm;
Ne.StrictMode = FD;
Ne.Suspense = HD;
Ne.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = QD;
Ne.act = IS;
Ne.cloneElement = function(e, t, n) {
    if (e == null) throw Error("React.cloneElement(...): The argument must be a React element, but you passed " + e + ".");
    var r = ES({}, e.props),
        i = e.key,
        l = e.ref,
        s = e._owner;
    if (t != null) {
        if (t.ref !== void 0 && (l = t.ref, s = rm.current), t.key !== void 0 && (i = "" + t.key), e.type && e.type.defaultProps) var a = e.type.defaultProps;
        for (f in t) bS.call(t, f) && !_S.hasOwnProperty(f) && (r[f] = t[f] === void 0 && a !== void 0 ? a[f] : t[f])
    }
    var f = arguments.length - 2;
    if (f === 1) r.children = n;
    else if (1 < f) {
        a = Array(f);
        for (var d = 0; d < f; d++) a[d] = arguments[d + 2];
        r.children = a
    }
    return {
        $$typeof: Ts,
        type: e.type,
        key: i,
        ref: l,
        props: r,
        _owner: s
    }
};
Ne.createContext = function(e) {
    return e = {
        $$typeof: BD,
        _currentValue: e,
        _currentValue2: e,
        _threadCount: 0,
        Provider: null,
        Consumer: null,
        _defaultValue: null,
        _globalName: null
    }, e.Provider = {
        $$typeof: $D,
        _context: e
    }, e.Consumer = e
};
Ne.createElement = OS;
Ne.createFactory = function(e) {
    var t = OS.bind(null, e);
    return t.type = e, t
};
Ne.createRef = function() {
    return {
        current: null
    }
};
Ne.forwardRef = function(e) {
    return {
        $$typeof: UD,
        render: e
    }
};
Ne.isValidElement = im;
Ne.lazy = function(e) {
    return {
        $$typeof: WD,
        _payload: {
            _status: -1,
            _result: e
        },
        _init: KD
    }
};
Ne.memo = function(e, t) {
    return {
        $$typeof: jD,
        type: e,
        compare: t === void 0 ? null : t
    }
};
Ne.startTransition = function(e) {
    var t = tc.transition;
    tc.transition = {};
    try {
        e()
    } finally {
        tc.transition = t
    }
};
Ne.unstable_act = IS;
Ne.useCallback = function(e, t) {
    return sn.current.useCallback(e, t)
};
Ne.useContext = function(e) {
    return sn.current.useContext(e)
};
Ne.useDebugValue = function() {};
Ne.useDeferredValue = function(e) {
    return sn.current.useDeferredValue(e)
};
Ne.useEffect = function(e, t) {
    return sn.current.useEffect(e, t)
};
Ne.useId = function() {
    return sn.current.useId()
};
Ne.useImperativeHandle = function(e, t, n) {
    return sn.current.useImperativeHandle(e, t, n)
};
Ne.useInsertionEffect = function(e, t) {
    return sn.current.useInsertionEffect(e, t)
};
Ne.useLayoutEffect = function(e, t) {
    return sn.current.useLayoutEffect(e, t)
};
Ne.useMemo = function(e, t) {
    return sn.current.useMemo(e, t)
};
Ne.useReducer = function(e, t, n) {
    return sn.current.useReducer(e, t, n)
};
Ne.useRef = function(e) {
    return sn.current.useRef(e)
};
Ne.useState = function(e) {
    return sn.current.useState(e)
};
Ne.useSyncExternalStore = function(e, t, n) {
    return sn.current.useSyncExternalStore(e, t, n)
};
Ne.useTransition = function() {
    return sn.current.useTransition()
};
Ne.version = "18.3.1";
xS.exports = Ne;
var R = xS.exports;
const Ve = so(R),
    TS = ND({
        __proto__: null,
        default: Ve
    }, [R]);
/**
 * @license React
 * react-jsx-runtime.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var YD = R,
    XD = Symbol.for("react.element"),
    ZD = Symbol.for("react.fragment"),
    JD = Object.prototype.hasOwnProperty,
    e2 = YD.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED.ReactCurrentOwner,
    t2 = {
        key: !0,
        ref: !0,
        __self: !0,
        __source: !0
    };

function RS(e, t, n) {
    var r, i = {},
        l = null,
        s = null;
    n !== void 0 && (l = "" + n), t.key !== void 0 && (l = "" + t.key), t.ref !== void 0 && (s = t.ref);
    for (r in t) JD.call(t, r) && !t2.hasOwnProperty(r) && (i[r] = t[r]);
    if (e && e.defaultProps)
        for (r in t = e.defaultProps, t) i[r] === void 0 && (i[r] = t[r]);
    return {
        $$typeof: XD,
        type: e,
        key: l,
        ref: s,
        props: i,
        _owner: e2.current
    }
}
lf.Fragment = ZD;
lf.jsx = RS;
lf.jsxs = RS;
wS.exports = lf;
var om = wS.exports;
const Bn = om.Fragment,
    W = om.jsx,
    we = om.jsxs;
var PS = {
        exports: {}
    },
    jn = {},
    AS = {
        exports: {}
    },
    DS = {};
/**
 * @license React
 * scheduler.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
(function(e) {
    function t($, Z) {
        var _ = $.length;
        $.push(Z);
        e: for (; 0 < _;) {
            var ne = _ - 1 >>> 1,
                ae = $[ne];
            if (0 < i(ae, Z)) $[ne] = Z, $[_] = ae, _ = ne;
            else break e
        }
    }

    function n($) {
        return $.length === 0 ? null : $[0]
    }

    function r($) {
        if ($.length === 0) return null;
        var Z = $[0],
            _ = $.pop();
        if (_ !== Z) {
            $[0] = _;
            e: for (var ne = 0, ae = $.length, T = ae >>> 1; ne < T;) {
                var de = 2 * (ne + 1) - 1,
                    Re = $[de],
                    me = de + 1,
                    Ae = $[me];
                if (0 > i(Re, _)) me < ae && 0 > i(Ae, Re) ? ($[ne] = Ae, $[me] = _, ne = me) : ($[ne] = Re, $[de] = _, ne = de);
                else if (me < ae && 0 > i(Ae, _)) $[ne] = Ae, $[me] = _, ne = me;
                else break e
            }
        }
        return Z
    }

    function i($, Z) {
        var _ = $.sortIndex - Z.sortIndex;
        return _ !== 0 ? _ : $.id - Z.id
    }
    if (typeof performance == "object" && typeof performance.now == "function") {
        var l = performance;
        e.unstable_now = function() {
            return l.now()
        }
    } else {
        var s = Date,
            a = s.now();
        e.unstable_now = function() {
            return s.now() - a
        }
    }
    var f = [],
        d = [],
        p = 1,
        h = null,
        v = 3,
        m = !1,
        E = !1,
        S = !1,
        A = typeof setTimeout == "function" ? setTimeout : null,
        y = typeof clearTimeout == "function" ? clearTimeout : null,
        x = typeof setImmediate < "u" ? setImmediate : null;
    typeof navigator < "u" && navigator.scheduling !== void 0 && navigator.scheduling.isInputPending !== void 0 && navigator.scheduling.isInputPending.bind(navigator.scheduling);

    function k($) {
        for (var Z = n(d); Z !== null;) {
            if (Z.callback === null) r(d);
            else if (Z.startTime <= $) r(d), Z.sortIndex = Z.expirationTime, t(f, Z);
            else break;
            Z = n(d)
        }
    }

    function I($) {
        if (S = !1, k($), !E)
            if (n(f) !== null) E = !0, le(D);
            else {
                var Z = n(d);
                Z !== null && oe(I, Z.startTime - $)
            }
    }

    function D($, Z) {
        E = !1, S && (S = !1, y(z), z = -1), m = !0;
        var _ = v;
        try {
            for (k(Z), h = n(f); h !== null && (!(h.expirationTime > Z) || $ && !B());) {
                var ne = h.callback;
                if (typeof ne == "function") {
                    h.callback = null, v = h.priorityLevel;
                    var ae = ne(h.expirationTime <= Z);
                    Z = e.unstable_now(), typeof ae == "function" ? h.callback = ae : h === n(f) && r(f), k(Z)
                } else r(f);
                h = n(f)
            }
            if (h !== null) var T = !0;
            else {
                var de = n(d);
                de !== null && oe(I, de.startTime - Z), T = !1
            }
            return T
        } finally {
            h = null, v = _, m = !1
        }
    }
    var O = !1,
        L = null,
        z = -1,
        G = 5,
        q = -1;

    function B() {
        return !(e.unstable_now() - q < G)
    }

    function Q() {
        if (L !== null) {
            var $ = e.unstable_now();
            q = $;
            var Z = !0;
            try {
                Z = L(!0, $)
            } finally {
                Z ? U() : (O = !1, L = null)
            }
        } else O = !1
    }
    var U;
    if (typeof x == "function") U = function() {
        x(Q)
    };
    else if (typeof MessageChannel < "u") {
        var H = new MessageChannel,
            ee = H.port2;
        H.port1.onmessage = Q, U = function() {
            ee.postMessage(null)
        }
    } else U = function() {
        A(Q, 0)
    };

    function le($) {
        L = $, O || (O = !0, U())
    }

    function oe($, Z) {
        z = A(function() {
            $(e.unstable_now())
        }, Z)
    }
    e.unstable_IdlePriority = 5, e.unstable_ImmediatePriority = 1, e.unstable_LowPriority = 4, e.unstable_NormalPriority = 3, e.unstable_Profiling = null, e.unstable_UserBlockingPriority = 2, e.unstable_cancelCallback = function($) {
        $.callback = null
    }, e.unstable_continueExecution = function() {
        E || m || (E = !0, le(D))
    }, e.unstable_forceFrameRate = function($) {
        0 > $ || 125 < $ ? console.error("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported") : G = 0 < $ ? Math.floor(1e3 / $) : 5
    }, e.unstable_getCurrentPriorityLevel = function() {
        return v
    }, e.unstable_getFirstCallbackNode = function() {
        return n(f)
    }, e.unstable_next = function($) {
        switch (v) {
            case 1:
            case 2:
            case 3:
                var Z = 3;
                break;
            default:
                Z = v
        }
        var _ = v;
        v = Z;
        try {
            return $()
        } finally {
            v = _
        }
    }, e.unstable_pauseExecution = function() {}, e.unstable_requestPaint = function() {}, e.unstable_runWithPriority = function($, Z) {
        switch ($) {
            case 1:
            case 2:
            case 3:
            case 4:
            case 5:
                break;
            default:
                $ = 3
        }
        var _ = v;
        v = $;
        try {
            return Z()
        } finally {
            v = _
        }
    }, e.unstable_scheduleCallback = function($, Z, _) {
        var ne = e.unstable_now();
        switch (typeof _ == "object" && _ !== null ? (_ = _.delay, _ = typeof _ == "number" && 0 < _ ? ne + _ : ne) : _ = ne, $) {
            case 1:
                var ae = -1;
                break;
            case 2:
                ae = 250;
                break;
            case 5:
                ae = 1073741823;
                break;
            case 4:
                ae = 1e4;
                break;
            default:
                ae = 5e3
        }
        return ae = _ + ae, $ = {
            id: p++,
            callback: Z,
            priorityLevel: $,
            startTime: _,
            expirationTime: ae,
            sortIndex: -1
        }, _ > ne ? ($.sortIndex = _, t(d, $), n(f) === null && $ === n(d) && (S ? (y(z), z = -1) : S = !0, oe(I, _ - ne))) : ($.sortIndex = ae, t(f, $), E || m || (E = !0, le(D))), $
    }, e.unstable_shouldYield = B, e.unstable_wrapCallback = function($) {
        var Z = v;
        return function() {
            var _ = v;
            v = Z;
            try {
                return $.apply(this, arguments)
            } finally {
                v = _
            }
        }
    }
})(DS);
AS.exports = DS;
var n2 = AS.exports;
/**
 * @license React
 * react-dom.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var r2 = R,
    Un = n2;

function te(e) {
    for (var t = "https://reactjs.org/docs/error-decoder.html?invariant=" + e, n = 1; n < arguments.length; n++) t += "&args[]=" + encodeURIComponent(arguments[n]);
    return "Minified React error #" + e + "; visit " + t + " for the full message or use the non-minified dev environment for full errors and additional helpful warnings."
}
var NS = new Set,
    us = {};

function Go(e, t) {
    Ul(e, t), Ul(e + "Capture", t)
}

function Ul(e, t) {
    for (us[e] = t, e = 0; e < t.length; e++) NS.add(t[e])
}
var hi = !(typeof window > "u" || typeof window.document > "u" || typeof window.document.createElement > "u"),
    Nh = Object.prototype.hasOwnProperty,
    i2 = /^[:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD][:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD\-.0-9\u00B7\u0300-\u036F\u203F-\u2040]*$/,
    _1 = {},
    O1 = {};

function o2(e) {
    return Nh.call(O1, e) ? !0 : Nh.call(_1, e) ? !1 : i2.test(e) ? O1[e] = !0 : (_1[e] = !0, !1)
}

function l2(e, t, n, r) {
    if (n !== null && n.type === 0) return !1;
    switch (typeof t) {
        case "function":
        case "symbol":
            return !0;
        case "boolean":
            return r ? !1 : n !== null ? !n.acceptsBooleans : (e = e.toLowerCase().slice(0, 5), e !== "data-" && e !== "aria-");
        default:
            return !1
    }
}

function u2(e, t, n, r) {
    if (t === null || typeof t > "u" || l2(e, t, n, r)) return !0;
    if (r) return !1;
    if (n !== null) switch (n.type) {
        case 3:
            return !t;
        case 4:
            return t === !1;
        case 5:
            return isNaN(t);
        case 6:
            return isNaN(t) || 1 > t
    }
    return !1
}

function an(e, t, n, r, i, l, s) {
    this.acceptsBooleans = t === 2 || t === 3 || t === 4, this.attributeName = r, this.attributeNamespace = i, this.mustUseProperty = n, this.propertyName = e, this.type = t, this.sanitizeURL = l, this.removeEmptyString = s
}
var Ht = {};
"children dangerouslySetInnerHTML defaultValue defaultChecked innerHTML suppressContentEditableWarning suppressHydrationWarning style".split(" ").forEach(function(e) {
    Ht[e] = new an(e, 0, !1, e, null, !1, !1)
});
[
    ["acceptCharset", "accept-charset"],
    ["className", "class"],
    ["htmlFor", "for"],
    ["httpEquiv", "http-equiv"]
].forEach(function(e) {
    var t = e[0];
    Ht[t] = new an(t, 1, !1, e[1], null, !1, !1)
});
["contentEditable", "draggable", "spellCheck", "value"].forEach(function(e) {
    Ht[e] = new an(e, 2, !1, e.toLowerCase(), null, !1, !1)
});
["autoReverse", "externalResourcesRequired", "focusable", "preserveAlpha"].forEach(function(e) {
    Ht[e] = new an(e, 2, !1, e, null, !1, !1)
});
"allowFullScreen async autoFocus autoPlay controls default defer disabled disablePictureInPicture disableRemotePlayback formNoValidate hidden loop noModule noValidate open playsInline readOnly required reversed scoped seamless itemScope".split(" ").forEach(function(e) {
    Ht[e] = new an(e, 3, !1, e.toLowerCase(), null, !1, !1)
});
["checked", "multiple", "muted", "selected"].forEach(function(e) {
    Ht[e] = new an(e, 3, !0, e, null, !1, !1)
});
["capture", "download"].forEach(function(e) {
    Ht[e] = new an(e, 4, !1, e, null, !1, !1)
});
["cols", "rows", "size", "span"].forEach(function(e) {
    Ht[e] = new an(e, 6, !1, e, null, !1, !1)
});
["rowSpan", "start"].forEach(function(e) {
    Ht[e] = new an(e, 5, !1, e.toLowerCase(), null, !1, !1)
});
var lm = /[\-:]([a-z])/g;

function um(e) {
    return e[1].toUpperCase()
}
"accent-height alignment-baseline arabic-form baseline-shift cap-height clip-path clip-rule color-interpolation color-interpolation-filters color-profile color-rendering dominant-baseline enable-background fill-opacity fill-rule flood-color flood-opacity font-family font-size font-size-adjust font-stretch font-style font-variant font-weight glyph-name glyph-orientation-horizontal glyph-orientation-vertical horiz-adv-x horiz-origin-x image-rendering letter-spacing lighting-color marker-end marker-mid marker-start overline-position overline-thickness paint-order panose-1 pointer-events rendering-intent shape-rendering stop-color stop-opacity strikethrough-position strikethrough-thickness stroke-dasharray stroke-dashoffset stroke-linecap stroke-linejoin stroke-miterlimit stroke-opacity stroke-width text-anchor text-decoration text-rendering underline-position underline-thickness unicode-bidi unicode-range units-per-em v-alphabetic v-hanging v-ideographic v-mathematical vector-effect vert-adv-y vert-origin-x vert-origin-y word-spacing writing-mode xmlns:xlink x-height".split(" ").forEach(function(e) {
    var t = e.replace(lm, um);
    Ht[t] = new an(t, 1, !1, e, null, !1, !1)
});
"xlink:actuate xlink:arcrole xlink:role xlink:show xlink:title xlink:type".split(" ").forEach(function(e) {
    var t = e.replace(lm, um);
    Ht[t] = new an(t, 1, !1, e, "http://www.w3.org/1999/xlink", !1, !1)
});
["xml:base", "xml:lang", "xml:space"].forEach(function(e) {
    var t = e.replace(lm, um);
    Ht[t] = new an(t, 1, !1, e, "http://www.w3.org/XML/1998/namespace", !1, !1)
});
["tabIndex", "crossOrigin"].forEach(function(e) {
    Ht[e] = new an(e, 1, !1, e.toLowerCase(), null, !1, !1)
});
Ht.xlinkHref = new an("xlinkHref", 1, !1, "xlink:href", "http://www.w3.org/1999/xlink", !0, !1);
["src", "href", "action", "formAction"].forEach(function(e) {
    Ht[e] = new an(e, 1, !1, e.toLowerCase(), null, !0, !0)
});

function sm(e, t, n, r) {
    var i = Ht.hasOwnProperty(t) ? Ht[t] : null;
    (i !== null ? i.type !== 0 : r || !(2 < t.length) || t[0] !== "o" && t[0] !== "O" || t[1] !== "n" && t[1] !== "N") && (u2(t, n, i, r) && (n = null), r || i === null ? o2(t) && (n === null ? e.removeAttribute(t) : e.setAttribute(t, "" + n)) : i.mustUseProperty ? e[i.propertyName] = n === null ? i.type === 3 ? !1 : "" : n : (t = i.attributeName, r = i.attributeNamespace, n === null ? e.removeAttribute(t) : (i = i.type, n = i === 3 || i === 4 && n === !0 ? "" : "" + n, r ? e.setAttributeNS(r, t, n) : e.setAttribute(t, n))))
}
var wi = r2.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED,
    Ta = Symbol.for("react.element"),
    vl = Symbol.for("react.portal"),
    yl = Symbol.for("react.fragment"),
    am = Symbol.for("react.strict_mode"),
    Lh = Symbol.for("react.profiler"),
    LS = Symbol.for("react.provider"),
    MS = Symbol.for("react.context"),
    cm = Symbol.for("react.forward_ref"),
    Mh = Symbol.for("react.suspense"),
    Fh = Symbol.for("react.suspense_list"),
    fm = Symbol.for("react.memo"),
    Li = Symbol.for("react.lazy"),
    FS = Symbol.for("react.offscreen"),
    I1 = Symbol.iterator;

function Ou(e) {
    return e === null || typeof e != "object" ? null : (e = I1 && e[I1] || e["@@iterator"], typeof e == "function" ? e : null)
}
var vt = Object.assign,
    Ip;

function zu(e) {
    if (Ip === void 0) try {
        throw Error()
    } catch (n) {
        var t = n.stack.trim().match(/\n( *(at )?)/);
        Ip = t && t[1] || ""
    }
    return `
` + Ip + e
}
var Tp = !1;

function Rp(e, t) {
    if (!e || Tp) return "";
    Tp = !0;
    var n = Error.prepareStackTrace;
    Error.prepareStackTrace = void 0;
    try {
        if (t)
            if (t = function() {
                    throw Error()
                }, Object.defineProperty(t.prototype, "props", {
                    set: function() {
                        throw Error()
                    }
                }), typeof Reflect == "object" && Reflect.construct) {
                try {
                    Reflect.construct(t, [])
                } catch (d) {
                    var r = d
                }
                Reflect.construct(e, [], t)
            } else {
                try {
                    t.call()
                } catch (d) {
                    r = d
                }
                e.call(t.prototype)
            }
        else {
            try {
                throw Error()
            } catch (d) {
                r = d
            }
            e()
        }
    } catch (d) {
        if (d && r && typeof d.stack == "string") {
            for (var i = d.stack.split(`
`), l = r.stack.split(`
`), s = i.length - 1, a = l.length - 1; 1 <= s && 0 <= a && i[s] !== l[a];) a--;
            for (; 1 <= s && 0 <= a; s--, a--)
                if (i[s] !== l[a]) {
                    if (s !== 1 || a !== 1)
                        do
                            if (s--, a--, 0 > a || i[s] !== l[a]) {
                                var f = `
` + i[s].replace(" at new ", " at ");
                                return e.displayName && f.includes("<anonymous>") && (f = f.replace("<anonymous>", e.displayName)), f
                            } while (1 <= s && 0 <= a);
                    break
                }
        }
    } finally {
        Tp = !1, Error.prepareStackTrace = n
    }
    return (e = e ? e.displayName || e.name : "") ? zu(e) : ""
}

function s2(e) {
    switch (e.tag) {
        case 5:
            return zu(e.type);
        case 16:
            return zu("Lazy");
        case 13:
            return zu("Suspense");
        case 19:
            return zu("SuspenseList");
        case 0:
        case 2:
        case 15:
            return e = Rp(e.type, !1), e;
        case 11:
            return e = Rp(e.type.render, !1), e;
        case 1:
            return e = Rp(e.type, !0), e;
        default:
            return ""
    }
}

function zh(e) {
    if (e == null) return null;
    if (typeof e == "function") return e.displayName || e.name || null;
    if (typeof e == "string") return e;
    switch (e) {
        case yl:
            return "Fragment";
        case vl:
            return "Portal";
        case Lh:
            return "Profiler";
        case am:
            return "StrictMode";
        case Mh:
            return "Suspense";
        case Fh:
            return "SuspenseList"
    }
    if (typeof e == "object") switch (e.$$typeof) {
        case MS:
            return (e.displayName || "Context") + ".Consumer";
        case LS:
            return (e._context.displayName || "Context") + ".Provider";
        case cm:
            var t = e.render;
            return e = e.displayName, e || (e = t.displayName || t.name || "", e = e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef"), e;
        case fm:
            return t = e.displayName || null, t !== null ? t : zh(e.type) || "Memo";
        case Li:
            t = e._payload, e = e._init;
            try {
                return zh(e(t))
            } catch {}
    }
    return null
}

function a2(e) {
    var t = e.type;
    switch (e.tag) {
        case 24:
            return "Cache";
        case 9:
            return (t.displayName || "Context") + ".Consumer";
        case 10:
            return (t._context.displayName || "Context") + ".Provider";
        case 18:
            return "DehydratedFragment";
        case 11:
            return e = t.render, e = e.displayName || e.name || "", t.displayName || (e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef");
        case 7:
            return "Fragment";
        case 5:
            return t;
        case 4:
            return "Portal";
        case 3:
            return "Root";
        case 6:
            return "Text";
        case 16:
            return zh(t);
        case 8:
            return t === am ? "StrictMode" : "Mode";
        case 22:
            return "Offscreen";
        case 12:
            return "Profiler";
        case 21:
            return "Scope";
        case 13:
            return "Suspense";
        case 19:
            return "SuspenseList";
        case 25:
            return "TracingMarker";
        case 1:
        case 0:
        case 17:
        case 2:
        case 14:
        case 15:
            if (typeof t == "function") return t.displayName || t.name || null;
            if (typeof t == "string") return t
    }
    return null
}

function ro(e) {
    switch (typeof e) {
        case "boolean":
        case "number":
        case "string":
        case "undefined":
            return e;
        case "object":
            return e;
        default:
            return ""
    }
}

function zS(e) {
    var t = e.type;
    return (e = e.nodeName) && e.toLowerCase() === "input" && (t === "checkbox" || t === "radio")
}

function c2(e) {
    var t = zS(e) ? "checked" : "value",
        n = Object.getOwnPropertyDescriptor(e.constructor.prototype, t),
        r = "" + e[t];
    if (!e.hasOwnProperty(t) && typeof n < "u" && typeof n.get == "function" && typeof n.set == "function") {
        var i = n.get,
            l = n.set;
        return Object.defineProperty(e, t, {
            configurable: !0,
            get: function() {
                return i.call(this)
            },
            set: function(s) {
                r = "" + s, l.call(this, s)
            }
        }), Object.defineProperty(e, t, {
            enumerable: n.enumerable
        }), {
            getValue: function() {
                return r
            },
            setValue: function(s) {
                r = "" + s
            },
            stopTracking: function() {
                e._valueTracker = null, delete e[t]
            }
        }
    }
}

function Ra(e) {
    e._valueTracker || (e._valueTracker = c2(e))
}

function $S(e) {
    if (!e) return !1;
    var t = e._valueTracker;
    if (!t) return !0;
    var n = t.getValue(),
        r = "";
    return e && (r = zS(e) ? e.checked ? "true" : "false" : e.value), e = r, e !== n ? (t.setValue(e), !0) : !1
}

function vc(e) {
    if (e = e || (typeof document < "u" ? document : void 0), typeof e > "u") return null;
    try {
        return e.activeElement || e.body
    } catch {
        return e.body
    }
}

function $h(e, t) {
    var n = t.checked;
    return vt({}, t, {
        defaultChecked: void 0,
        defaultValue: void 0,
        value: void 0,
        checked: n ?? e._wrapperState.initialChecked
    })
}

function T1(e, t) {
    var n = t.defaultValue == null ? "" : t.defaultValue,
        r = t.checked != null ? t.checked : t.defaultChecked;
    n = ro(t.value != null ? t.value : n), e._wrapperState = {
        initialChecked: r,
        initialValue: n,
        controlled: t.type === "checkbox" || t.type === "radio" ? t.checked != null : t.value != null
    }
}

function BS(e, t) {
    t = t.checked, t != null && sm(e, "checked", t, !1)
}

function Bh(e, t) {
    BS(e, t);
    var n = ro(t.value),
        r = t.type;
    if (n != null) r === "number" ? (n === 0 && e.value === "" || e.value != n) && (e.value = "" + n) : e.value !== "" + n && (e.value = "" + n);
    else if (r === "submit" || r === "reset") {
        e.removeAttribute("value");
        return
    }
    t.hasOwnProperty("value") ? Uh(e, t.type, n) : t.hasOwnProperty("defaultValue") && Uh(e, t.type, ro(t.defaultValue)), t.checked == null && t.defaultChecked != null && (e.defaultChecked = !!t.defaultChecked)
}

function R1(e, t, n) {
    if (t.hasOwnProperty("value") || t.hasOwnProperty("defaultValue")) {
        var r = t.type;
        if (!(r !== "submit" && r !== "reset" || t.value !== void 0 && t.value !== null)) return;
        t = "" + e._wrapperState.initialValue, n || t === e.value || (e.value = t), e.defaultValue = t
    }
    n = e.name, n !== "" && (e.name = ""), e.defaultChecked = !!e._wrapperState.initialChecked, n !== "" && (e.name = n)
}

function Uh(e, t, n) {
    (t !== "number" || vc(e.ownerDocument) !== e) && (n == null ? e.defaultValue = "" + e._wrapperState.initialValue : e.defaultValue !== "" + n && (e.defaultValue = "" + n))
}
var $u = Array.isArray;

function Tl(e, t, n, r) {
    if (e = e.options, t) {
        t = {};
        for (var i = 0; i < n.length; i++) t["$" + n[i]] = !0;
        for (n = 0; n < e.length; n++) i = t.hasOwnProperty("$" + e[n].value), e[n].selected !== i && (e[n].selected = i), i && r && (e[n].defaultSelected = !0)
    } else {
        for (n = "" + ro(n), t = null, i = 0; i < e.length; i++) {
            if (e[i].value === n) {
                e[i].selected = !0, r && (e[i].defaultSelected = !0);
                return
            }
            t !== null || e[i].disabled || (t = e[i])
        }
        t !== null && (t.selected = !0)
    }
}

function Hh(e, t) {
    if (t.dangerouslySetInnerHTML != null) throw Error(te(91));
    return vt({}, t, {
        value: void 0,
        defaultValue: void 0,
        children: "" + e._wrapperState.initialValue
    })
}

function P1(e, t) {
    var n = t.value;
    if (n == null) {
        if (n = t.children, t = t.defaultValue, n != null) {
            if (t != null) throw Error(te(92));
            if ($u(n)) {
                if (1 < n.length) throw Error(te(93));
                n = n[0]
            }
            t = n
        }
        t == null && (t = ""), n = t
    }
    e._wrapperState = {
        initialValue: ro(n)
    }
}

function US(e, t) {
    var n = ro(t.value),
        r = ro(t.defaultValue);
    n != null && (n = "" + n, n !== e.value && (e.value = n), t.defaultValue == null && e.defaultValue !== n && (e.defaultValue = n)), r != null && (e.defaultValue = "" + r)
}

function A1(e) {
    var t = e.textContent;
    t === e._wrapperState.initialValue && t !== "" && t !== null && (e.value = t)
}

function HS(e) {
    switch (e) {
        case "svg":
            return "http://www.w3.org/2000/svg";
        case "math":
            return "http://www.w3.org/1998/Math/MathML";
        default:
            return "http://www.w3.org/1999/xhtml"
    }
}

function jh(e, t) {
    return e == null || e === "http://www.w3.org/1999/xhtml" ? HS(t) : e === "http://www.w3.org/2000/svg" && t === "foreignObject" ? "http://www.w3.org/1999/xhtml" : e
}
var Pa, jS = function(e) {
    return typeof MSApp < "u" && MSApp.execUnsafeLocalFunction ? function(t, n, r, i) {
        MSApp.execUnsafeLocalFunction(function() {
            return e(t, n, r, i)
        })
    } : e
}(function(e, t) {
    if (e.namespaceURI !== "http://www.w3.org/2000/svg" || "innerHTML" in e) e.innerHTML = t;
    else {
        for (Pa = Pa || document.createElement("div"), Pa.innerHTML = "<svg>" + t.valueOf().toString() + "</svg>", t = Pa.firstChild; e.firstChild;) e.removeChild(e.firstChild);
        for (; t.firstChild;) e.appendChild(t.firstChild)
    }
});

function ss(e, t) {
    if (t) {
        var n = e.firstChild;
        if (n && n === e.lastChild && n.nodeType === 3) {
            n.nodeValue = t;
            return
        }
    }
    e.textContent = t
}
var Vu = {
        animationIterationCount: !0,
        aspectRatio: !0,
        borderImageOutset: !0,
        borderImageSlice: !0,
        borderImageWidth: !0,
        boxFlex: !0,
        boxFlexGroup: !0,
        boxOrdinalGroup: !0,
        columnCount: !0,
        columns: !0,
        flex: !0,
        flexGrow: !0,
        flexPositive: !0,
        flexShrink: !0,
        flexNegative: !0,
        flexOrder: !0,
        gridArea: !0,
        gridRow: !0,
        gridRowEnd: !0,
        gridRowSpan: !0,
        gridRowStart: !0,
        gridColumn: !0,
        gridColumnEnd: !0,
        gridColumnSpan: !0,
        gridColumnStart: !0,
        fontWeight: !0,
        lineClamp: !0,
        lineHeight: !0,
        opacity: !0,
        order: !0,
        orphans: !0,
        tabSize: !0,
        widows: !0,
        zIndex: !0,
        zoom: !0,
        fillOpacity: !0,
        floodOpacity: !0,
        stopOpacity: !0,
        strokeDasharray: !0,
        strokeDashoffset: !0,
        strokeMiterlimit: !0,
        strokeOpacity: !0,
        strokeWidth: !0
    },
    f2 = ["Webkit", "ms", "Moz", "O"];
Object.keys(Vu).forEach(function(e) {
    f2.forEach(function(t) {
        t = t + e.charAt(0).toUpperCase() + e.substring(1), Vu[t] = Vu[e]
    })
});

function WS(e, t, n) {
    return t == null || typeof t == "boolean" || t === "" ? "" : n || typeof t != "number" || t === 0 || Vu.hasOwnProperty(e) && Vu[e] ? ("" + t).trim() : t + "px"
}

function VS(e, t) {
    e = e.style;
    for (var n in t)
        if (t.hasOwnProperty(n)) {
            var r = n.indexOf("--") === 0,
                i = WS(n, t[n], r);
            n === "float" && (n = "cssFloat"), r ? e.setProperty(n, i) : e[n] = i
        }
}
var d2 = vt({
    menuitem: !0
}, {
    area: !0,
    base: !0,
    br: !0,
    col: !0,
    embed: !0,
    hr: !0,
    img: !0,
    input: !0,
    keygen: !0,
    link: !0,
    meta: !0,
    param: !0,
    source: !0,
    track: !0,
    wbr: !0
});

function Wh(e, t) {
    if (t) {
        if (d2[e] && (t.children != null || t.dangerouslySetInnerHTML != null)) throw Error(te(137, e));
        if (t.dangerouslySetInnerHTML != null) {
            if (t.children != null) throw Error(te(60));
            if (typeof t.dangerouslySetInnerHTML != "object" || !("__html" in t.dangerouslySetInnerHTML)) throw Error(te(61))
        }
        if (t.style != null && typeof t.style != "object") throw Error(te(62))
    }
}

function Vh(e, t) {
    if (e.indexOf("-") === -1) return typeof t.is == "string";
    switch (e) {
        case "annotation-xml":
        case "color-profile":
        case "font-face":
        case "font-face-src":
        case "font-face-uri":
        case "font-face-format":
        case "font-face-name":
        case "missing-glyph":
            return !1;
        default:
            return !0
    }
}
var Gh = null;

function dm(e) {
    return e = e.target || e.srcElement || window, e.correspondingUseElement && (e = e.correspondingUseElement), e.nodeType === 3 ? e.parentNode : e
}
var qh = null,
    Rl = null,
    Pl = null;

function D1(e) {
    if (e = As(e)) {
        if (typeof qh != "function") throw Error(te(280));
        var t = e.stateNode;
        t && (t = ff(t), qh(e.stateNode, e.type, t))
    }
}

function GS(e) {
    Rl ? Pl ? Pl.push(e) : Pl = [e] : Rl = e
}

function qS() {
    if (Rl) {
        var e = Rl,
            t = Pl;
        if (Pl = Rl = null, D1(e), t)
            for (e = 0; e < t.length; e++) D1(t[e])
    }
}

function KS(e, t) {
    return e(t)
}

function QS() {}
var Pp = !1;

function YS(e, t, n) {
    if (Pp) return e(t, n);
    Pp = !0;
    try {
        return KS(e, t, n)
    } finally {
        Pp = !1, (Rl !== null || Pl !== null) && (QS(), qS())
    }
}

function as(e, t) {
    var n = e.stateNode;
    if (n === null) return null;
    var r = ff(n);
    if (r === null) return null;
    n = r[t];
    e: switch (t) {
        case "onClick":
        case "onClickCapture":
        case "onDoubleClick":
        case "onDoubleClickCapture":
        case "onMouseDown":
        case "onMouseDownCapture":
        case "onMouseMove":
        case "onMouseMoveCapture":
        case "onMouseUp":
        case "onMouseUpCapture":
        case "onMouseEnter":
            (r = !r.disabled) || (e = e.type, r = !(e === "button" || e === "input" || e === "select" || e === "textarea")), e = !r;
            break e;
        default:
            e = !1
    }
    if (e) return null;
    if (n && typeof n != "function") throw Error(te(231, t, typeof n));
    return n
}
var Kh = !1;
if (hi) try {
    var Iu = {};
    Object.defineProperty(Iu, "passive", {
        get: function() {
            Kh = !0
        }
    }), window.addEventListener("test", Iu, Iu), window.removeEventListener("test", Iu, Iu)
} catch {
    Kh = !1
}

function p2(e, t, n, r, i, l, s, a, f) {
    var d = Array.prototype.slice.call(arguments, 3);
    try {
        t.apply(n, d)
    } catch (p) {
        this.onError(p)
    }
}
var Gu = !1,
    yc = null,
    wc = !1,
    Qh = null,
    h2 = {
        onError: function(e) {
            Gu = !0, yc = e
        }
    };

function g2(e, t, n, r, i, l, s, a, f) {
    Gu = !1, yc = null, p2.apply(h2, arguments)
}

function m2(e, t, n, r, i, l, s, a, f) {
    if (g2.apply(this, arguments), Gu) {
        if (Gu) {
            var d = yc;
            Gu = !1, yc = null
        } else throw Error(te(198));
        wc || (wc = !0, Qh = d)
    }
}

function qo(e) {
    var t = e,
        n = e;
    if (e.alternate)
        for (; t.return;) t = t.return;
    else {
        e = t;
        do t = e, t.flags & 4098 && (n = t.return), e = t.return; while (e)
    }
    return t.tag === 3 ? n : null
}

function XS(e) {
    if (e.tag === 13) {
        var t = e.memoizedState;
        if (t === null && (e = e.alternate, e !== null && (t = e.memoizedState)), t !== null) return t.dehydrated
    }
    return null
}

function N1(e) {
    if (qo(e) !== e) throw Error(te(188))
}

function v2(e) {
    var t = e.alternate;
    if (!t) {
        if (t = qo(e), t === null) throw Error(te(188));
        return t !== e ? null : e
    }
    for (var n = e, r = t;;) {
        var i = n.return;
        if (i === null) break;
        var l = i.alternate;
        if (l === null) {
            if (r = i.return, r !== null) {
                n = r;
                continue
            }
            break
        }
        if (i.child === l.child) {
            for (l = i.child; l;) {
                if (l === n) return N1(i), e;
                if (l === r) return N1(i), t;
                l = l.sibling
            }
            throw Error(te(188))
        }
        if (n.return !== r.return) n = i, r = l;
        else {
            for (var s = !1, a = i.child; a;) {
                if (a === n) {
                    s = !0, n = i, r = l;
                    break
                }
                if (a === r) {
                    s = !0, r = i, n = l;
                    break
                }
                a = a.sibling
            }
            if (!s) {
                for (a = l.child; a;) {
                    if (a === n) {
                        s = !0, n = l, r = i;
                        break
                    }
                    if (a === r) {
                        s = !0, r = l, n = i;
                        break
                    }
                    a = a.sibling
                }
                if (!s) throw Error(te(189))
            }
        }
        if (n.alternate !== r) throw Error(te(190))
    }
    if (n.tag !== 3) throw Error(te(188));
    return n.stateNode.current === n ? e : t
}

function ZS(e) {
    return e = v2(e), e !== null ? JS(e) : null
}

function JS(e) {
    if (e.tag === 5 || e.tag === 6) return e;
    for (e = e.child; e !== null;) {
        var t = JS(e);
        if (t !== null) return t;
        e = e.sibling
    }
    return null
}
var eE = Un.unstable_scheduleCallback,
    L1 = Un.unstable_cancelCallback,
    y2 = Un.unstable_shouldYield,
    w2 = Un.unstable_requestPaint,
    Ct = Un.unstable_now,
    x2 = Un.unstable_getCurrentPriorityLevel,
    pm = Un.unstable_ImmediatePriority,
    tE = Un.unstable_UserBlockingPriority,
    xc = Un.unstable_NormalPriority,
    S2 = Un.unstable_LowPriority,
    nE = Un.unstable_IdlePriority,
    uf = null,
    Hr = null;

function E2(e) {
    if (Hr && typeof Hr.onCommitFiberRoot == "function") try {
        Hr.onCommitFiberRoot(uf, e, void 0, (e.current.flags & 128) === 128)
    } catch {}
}
var br = Math.clz32 ? Math.clz32 : b2,
    C2 = Math.log,
    k2 = Math.LN2;

function b2(e) {
    return e >>>= 0, e === 0 ? 32 : 31 - (C2(e) / k2 | 0) | 0
}
var Aa = 64,
    Da = 4194304;

function Bu(e) {
    switch (e & -e) {
        case 1:
            return 1;
        case 2:
            return 2;
        case 4:
            return 4;
        case 8:
            return 8;
        case 16:
            return 16;
        case 32:
            return 32;
        case 64:
        case 128:
        case 256:
        case 512:
        case 1024:
        case 2048:
        case 4096:
        case 8192:
        case 16384:
        case 32768:
        case 65536:
        case 131072:
        case 262144:
        case 524288:
        case 1048576:
        case 2097152:
            return e & 4194240;
        case 4194304:
        case 8388608:
        case 16777216:
        case 33554432:
        case 67108864:
            return e & 130023424;
        case 134217728:
            return 134217728;
        case 268435456:
            return 268435456;
        case 536870912:
            return 536870912;
        case 1073741824:
            return 1073741824;
        default:
            return e
    }
}

function Sc(e, t) {
    var n = e.pendingLanes;
    if (n === 0) return 0;
    var r = 0,
        i = e.suspendedLanes,
        l = e.pingedLanes,
        s = n & 268435455;
    if (s !== 0) {
        var a = s & ~i;
        a !== 0 ? r = Bu(a) : (l &= s, l !== 0 && (r = Bu(l)))
    } else s = n & ~i, s !== 0 ? r = Bu(s) : l !== 0 && (r = Bu(l));
    if (r === 0) return 0;
    if (t !== 0 && t !== r && !(t & i) && (i = r & -r, l = t & -t, i >= l || i === 16 && (l & 4194240) !== 0)) return t;
    if (r & 4 && (r |= n & 16), t = e.entangledLanes, t !== 0)
        for (e = e.entanglements, t &= r; 0 < t;) n = 31 - br(t), i = 1 << n, r |= e[n], t &= ~i;
    return r
}

function _2(e, t) {
    switch (e) {
        case 1:
        case 2:
        case 4:
            return t + 250;
        case 8:
        case 16:
        case 32:
        case 64:
        case 128:
        case 256:
        case 512:
        case 1024:
        case 2048:
        case 4096:
        case 8192:
        case 16384:
        case 32768:
        case 65536:
        case 131072:
        case 262144:
        case 524288:
        case 1048576:
        case 2097152:
            return t + 5e3;
        case 4194304:
        case 8388608:
        case 16777216:
        case 33554432:
        case 67108864:
            return -1;
        case 134217728:
        case 268435456:
        case 536870912:
        case 1073741824:
            return -1;
        default:
            return -1
    }
}

function O2(e, t) {
    for (var n = e.suspendedLanes, r = e.pingedLanes, i = e.expirationTimes, l = e.pendingLanes; 0 < l;) {
        var s = 31 - br(l),
            a = 1 << s,
            f = i[s];
        f === -1 ? (!(a & n) || a & r) && (i[s] = _2(a, t)) : f <= t && (e.expiredLanes |= a), l &= ~a
    }
}

function Yh(e) {
    return e = e.pendingLanes & -1073741825, e !== 0 ? e : e & 1073741824 ? 1073741824 : 0
}

function rE() {
    var e = Aa;
    return Aa <<= 1, !(Aa & 4194240) && (Aa = 64), e
}

function Ap(e) {
    for (var t = [], n = 0; 31 > n; n++) t.push(e);
    return t
}

function Rs(e, t, n) {
    e.pendingLanes |= t, t !== 536870912 && (e.suspendedLanes = 0, e.pingedLanes = 0), e = e.eventTimes, t = 31 - br(t), e[t] = n
}

function I2(e, t) {
    var n = e.pendingLanes & ~t;
    e.pendingLanes = t, e.suspendedLanes = 0, e.pingedLanes = 0, e.expiredLanes &= t, e.mutableReadLanes &= t, e.entangledLanes &= t, t = e.entanglements;
    var r = e.eventTimes;
    for (e = e.expirationTimes; 0 < n;) {
        var i = 31 - br(n),
            l = 1 << i;
        t[i] = 0, r[i] = -1, e[i] = -1, n &= ~l
    }
}

function hm(e, t) {
    var n = e.entangledLanes |= t;
    for (e = e.entanglements; n;) {
        var r = 31 - br(n),
            i = 1 << r;
        i & t | e[r] & t && (e[r] |= t), n &= ~i
    }
}
var Ye = 0;

function iE(e) {
    return e &= -e, 1 < e ? 4 < e ? e & 268435455 ? 16 : 536870912 : 4 : 1
}
var oE, gm, lE, uE, sE, Xh = !1,
    Na = [],
    Wi = null,
    Vi = null,
    Gi = null,
    cs = new Map,
    fs = new Map,
    Fi = [],
    T2 = "mousedown mouseup touchcancel touchend touchstart auxclick dblclick pointercancel pointerdown pointerup dragend dragstart drop compositionend compositionstart keydown keypress keyup input textInput copy cut paste click change contextmenu reset submit".split(" ");

function M1(e, t) {
    switch (e) {
        case "focusin":
        case "focusout":
            Wi = null;
            break;
        case "dragenter":
        case "dragleave":
            Vi = null;
            break;
        case "mouseover":
        case "mouseout":
            Gi = null;
            break;
        case "pointerover":
        case "pointerout":
            cs.delete(t.pointerId);
            break;
        case "gotpointercapture":
        case "lostpointercapture":
            fs.delete(t.pointerId)
    }
}

function Tu(e, t, n, r, i, l) {
    return e === null || e.nativeEvent !== l ? (e = {
        blockedOn: t,
        domEventName: n,
        eventSystemFlags: r,
        nativeEvent: l,
        targetContainers: [i]
    }, t !== null && (t = As(t), t !== null && gm(t)), e) : (e.eventSystemFlags |= r, t = e.targetContainers, i !== null && t.indexOf(i) === -1 && t.push(i), e)
}

function R2(e, t, n, r, i) {
    switch (t) {
        case "focusin":
            return Wi = Tu(Wi, e, t, n, r, i), !0;
        case "dragenter":
            return Vi = Tu(Vi, e, t, n, r, i), !0;
        case "mouseover":
            return Gi = Tu(Gi, e, t, n, r, i), !0;
        case "pointerover":
            var l = i.pointerId;
            return cs.set(l, Tu(cs.get(l) || null, e, t, n, r, i)), !0;
        case "gotpointercapture":
            return l = i.pointerId, fs.set(l, Tu(fs.get(l) || null, e, t, n, r, i)), !0
    }
    return !1
}

function aE(e) {
    var t = Ro(e.target);
    if (t !== null) {
        var n = qo(t);
        if (n !== null) {
            if (t = n.tag, t === 13) {
                if (t = XS(n), t !== null) {
                    e.blockedOn = t, sE(e.priority, function() {
                        lE(n)
                    });
                    return
                }
            } else if (t === 3 && n.stateNode.current.memoizedState.isDehydrated) {
                e.blockedOn = n.tag === 3 ? n.stateNode.containerInfo : null;
                return
            }
        }
    }
    e.blockedOn = null
}

function nc(e) {
    if (e.blockedOn !== null) return !1;
    for (var t = e.targetContainers; 0 < t.length;) {
        var n = Zh(e.domEventName, e.eventSystemFlags, t[0], e.nativeEvent);
        if (n === null) {
            n = e.nativeEvent;
            var r = new n.constructor(n.type, n);
            Gh = r, n.target.dispatchEvent(r), Gh = null
        } else return t = As(n), t !== null && gm(t), e.blockedOn = n, !1;
        t.shift()
    }
    return !0
}

function F1(e, t, n) {
    nc(e) && n.delete(t)
}

function P2() {
    Xh = !1, Wi !== null && nc(Wi) && (Wi = null), Vi !== null && nc(Vi) && (Vi = null), Gi !== null && nc(Gi) && (Gi = null), cs.forEach(F1), fs.forEach(F1)
}

function Ru(e, t) {
    e.blockedOn === t && (e.blockedOn = null, Xh || (Xh = !0, Un.unstable_scheduleCallback(Un.unstable_NormalPriority, P2)))
}

function ds(e) {
    function t(i) {
        return Ru(i, e)
    }
    if (0 < Na.length) {
        Ru(Na[0], e);
        for (var n = 1; n < Na.length; n++) {
            var r = Na[n];
            r.blockedOn === e && (r.blockedOn = null)
        }
    }
    for (Wi !== null && Ru(Wi, e), Vi !== null && Ru(Vi, e), Gi !== null && Ru(Gi, e), cs.forEach(t), fs.forEach(t), n = 0; n < Fi.length; n++) r = Fi[n], r.blockedOn === e && (r.blockedOn = null);
    for (; 0 < Fi.length && (n = Fi[0], n.blockedOn === null);) aE(n), n.blockedOn === null && Fi.shift()
}
var Al = wi.ReactCurrentBatchConfig,
    Ec = !0;

function A2(e, t, n, r) {
    var i = Ye,
        l = Al.transition;
    Al.transition = null;
    try {
        Ye = 1, mm(e, t, n, r)
    } finally {
        Ye = i, Al.transition = l
    }
}

function D2(e, t, n, r) {
    var i = Ye,
        l = Al.transition;
    Al.transition = null;
    try {
        Ye = 4, mm(e, t, n, r)
    } finally {
        Ye = i, Al.transition = l
    }
}

function mm(e, t, n, r) {
    if (Ec) {
        var i = Zh(e, t, n, r);
        if (i === null) Hp(e, t, r, Cc, n), M1(e, r);
        else if (R2(i, e, t, n, r)) r.stopPropagation();
        else if (M1(e, r), t & 4 && -1 < T2.indexOf(e)) {
            for (; i !== null;) {
                var l = As(i);
                if (l !== null && oE(l), l = Zh(e, t, n, r), l === null && Hp(e, t, r, Cc, n), l === i) break;
                i = l
            }
            i !== null && r.stopPropagation()
        } else Hp(e, t, r, null, n)
    }
}
var Cc = null;

function Zh(e, t, n, r) {
    if (Cc = null, e = dm(r), e = Ro(e), e !== null)
        if (t = qo(e), t === null) e = null;
        else if (n = t.tag, n === 13) {
        if (e = XS(t), e !== null) return e;
        e = null
    } else if (n === 3) {
        if (t.stateNode.current.memoizedState.isDehydrated) return t.tag === 3 ? t.stateNode.containerInfo : null;
        e = null
    } else t !== e && (e = null);
    return Cc = e, null
}

function cE(e) {
    switch (e) {
        case "cancel":
        case "click":
        case "close":
        case "contextmenu":
        case "copy":
        case "cut":
        case "auxclick":
        case "dblclick":
        case "dragend":
        case "dragstart":
        case "drop":
        case "focusin":
        case "focusout":
        case "input":
        case "invalid":
        case "keydown":
        case "keypress":
        case "keyup":
        case "mousedown":
        case "mouseup":
        case "paste":
        case "pause":
        case "play":
        case "pointercancel":
        case "pointerdown":
        case "pointerup":
        case "ratechange":
        case "reset":
        case "resize":
        case "seeked":
        case "submit":
        case "touchcancel":
        case "touchend":
        case "touchstart":
        case "volumechange":
        case "change":
        case "selectionchange":
        case "textInput":
        case "compositionstart":
        case "compositionend":
        case "compositionupdate":
        case "beforeblur":
        case "afterblur":
        case "beforeinput":
        case "blur":
        case "fullscreenchange":
        case "focus":
        case "hashchange":
        case "popstate":
        case "select":
        case "selectstart":
            return 1;
        case "drag":
        case "dragenter":
        case "dragexit":
        case "dragleave":
        case "dragover":
        case "mousemove":
        case "mouseout":
        case "mouseover":
        case "pointermove":
        case "pointerout":
        case "pointerover":
        case "scroll":
        case "toggle":
        case "touchmove":
        case "wheel":
        case "mouseenter":
        case "mouseleave":
        case "pointerenter":
        case "pointerleave":
            return 4;
        case "message":
            switch (x2()) {
                case pm:
                    return 1;
                case tE:
                    return 4;
                case xc:
                case S2:
                    return 16;
                case nE:
                    return 536870912;
                default:
                    return 16
            }
        default:
            return 16
    }
}
var Ui = null,
    vm = null,
    rc = null;

function fE() {
    if (rc) return rc;
    var e, t = vm,
        n = t.length,
        r, i = "value" in Ui ? Ui.value : Ui.textContent,
        l = i.length;
    for (e = 0; e < n && t[e] === i[e]; e++);
    var s = n - e;
    for (r = 1; r <= s && t[n - r] === i[l - r]; r++);
    return rc = i.slice(e, 1 < r ? 1 - r : void 0)
}

function ic(e) {
    var t = e.keyCode;
    return "charCode" in e ? (e = e.charCode, e === 0 && t === 13 && (e = 13)) : e = t, e === 10 && (e = 13), 32 <= e || e === 13 ? e : 0
}

function La() {
    return !0
}

function z1() {
    return !1
}

function Wn(e) {
    function t(n, r, i, l, s) {
        this._reactName = n, this._targetInst = i, this.type = r, this.nativeEvent = l, this.target = s, this.currentTarget = null;
        for (var a in e) e.hasOwnProperty(a) && (n = e[a], this[a] = n ? n(l) : l[a]);
        return this.isDefaultPrevented = (l.defaultPrevented != null ? l.defaultPrevented : l.returnValue === !1) ? La : z1, this.isPropagationStopped = z1, this
    }
    return vt(t.prototype, {
        preventDefault: function() {
            this.defaultPrevented = !0;
            var n = this.nativeEvent;
            n && (n.preventDefault ? n.preventDefault() : typeof n.returnValue != "unknown" && (n.returnValue = !1), this.isDefaultPrevented = La)
        },
        stopPropagation: function() {
            var n = this.nativeEvent;
            n && (n.stopPropagation ? n.stopPropagation() : typeof n.cancelBubble != "unknown" && (n.cancelBubble = !0), this.isPropagationStopped = La)
        },
        persist: function() {},
        isPersistent: La
    }), t
}
var nu = {
        eventPhase: 0,
        bubbles: 0,
        cancelable: 0,
        timeStamp: function(e) {
            return e.timeStamp || Date.now()
        },
        defaultPrevented: 0,
        isTrusted: 0
    },
    ym = Wn(nu),
    Ps = vt({}, nu, {
        view: 0,
        detail: 0
    }),
    N2 = Wn(Ps),
    Dp, Np, Pu, sf = vt({}, Ps, {
        screenX: 0,
        screenY: 0,
        clientX: 0,
        clientY: 0,
        pageX: 0,
        pageY: 0,
        ctrlKey: 0,
        shiftKey: 0,
        altKey: 0,
        metaKey: 0,
        getModifierState: wm,
        button: 0,
        buttons: 0,
        relatedTarget: function(e) {
            return e.relatedTarget === void 0 ? e.fromElement === e.srcElement ? e.toElement : e.fromElement : e.relatedTarget
        },
        movementX: function(e) {
            return "movementX" in e ? e.movementX : (e !== Pu && (Pu && e.type === "mousemove" ? (Dp = e.screenX - Pu.screenX, Np = e.screenY - Pu.screenY) : Np = Dp = 0, Pu = e), Dp)
        },
        movementY: function(e) {
            return "movementY" in e ? e.movementY : Np
        }
    }),
    $1 = Wn(sf),
    L2 = vt({}, sf, {
        dataTransfer: 0
    }),
    M2 = Wn(L2),
    F2 = vt({}, Ps, {
        relatedTarget: 0
    }),
    Lp = Wn(F2),
    z2 = vt({}, nu, {
        animationName: 0,
        elapsedTime: 0,
        pseudoElement: 0
    }),
    $2 = Wn(z2),
    B2 = vt({}, nu, {
        clipboardData: function(e) {
            return "clipboardData" in e ? e.clipboardData : window.clipboardData
        }
    }),
    U2 = Wn(B2),
    H2 = vt({}, nu, {
        data: 0
    }),
    B1 = Wn(H2),
    j2 = {
        Esc: "Escape",
        Spacebar: " ",
        Left: "ArrowLeft",
        Up: "ArrowUp",
        Right: "ArrowRight",
        Down: "ArrowDown",
        Del: "Delete",
        Win: "OS",
        Menu: "ContextMenu",
        Apps: "ContextMenu",
        Scroll: "ScrollLock",
        MozPrintableKey: "Unidentified"
    },
    W2 = {
        8: "Backspace",
        9: "Tab",
        12: "Clear",
        13: "Enter",
        16: "Shift",
        17: "Control",
        18: "Alt",
        19: "Pause",
        20: "CapsLock",
        27: "Escape",
        32: " ",
        33: "PageUp",
        34: "PageDown",
        35: "End",
        36: "Home",
        37: "ArrowLeft",
        38: "ArrowUp",
        39: "ArrowRight",
        40: "ArrowDown",
        45: "Insert",
        46: "Delete",
        112: "F1",
        113: "F2",
        114: "F3",
        115: "F4",
        116: "F5",
        117: "F6",
        118: "F7",
        119: "F8",
        120: "F9",
        121: "F10",
        122: "F11",
        123: "F12",
        144: "NumLock",
        145: "ScrollLock",
        224: "Meta"
    },
    V2 = {
        Alt: "altKey",
        Control: "ctrlKey",
        Meta: "metaKey",
        Shift: "shiftKey"
    };

function G2(e) {
    var t = this.nativeEvent;
    return t.getModifierState ? t.getModifierState(e) : (e = V2[e]) ? !!t[e] : !1
}

function wm() {
    return G2
}
var q2 = vt({}, Ps, {
        key: function(e) {
            if (e.key) {
                var t = j2[e.key] || e.key;
                if (t !== "Unidentified") return t
            }
            return e.type === "keypress" ? (e = ic(e), e === 13 ? "Enter" : String.fromCharCode(e)) : e.type === "keydown" || e.type === "keyup" ? W2[e.keyCode] || "Unidentified" : ""
        },
        code: 0,
        location: 0,
        ctrlKey: 0,
        shiftKey: 0,
        altKey: 0,
        metaKey: 0,
        repeat: 0,
        locale: 0,
        getModifierState: wm,
        charCode: function(e) {
            return e.type === "keypress" ? ic(e) : 0
        },
        keyCode: function(e) {
            return e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0
        },
        which: function(e) {
            return e.type === "keypress" ? ic(e) : e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0
        }
    }),
    K2 = Wn(q2),
    Q2 = vt({}, sf, {
        pointerId: 0,
        width: 0,
        height: 0,
        pressure: 0,
        tangentialPressure: 0,
        tiltX: 0,
        tiltY: 0,
        twist: 0,
        pointerType: 0,
        isPrimary: 0
    }),
    U1 = Wn(Q2),
    Y2 = vt({}, Ps, {
        touches: 0,
        targetTouches: 0,
        changedTouches: 0,
        altKey: 0,
        metaKey: 0,
        ctrlKey: 0,
        shiftKey: 0,
        getModifierState: wm
    }),
    X2 = Wn(Y2),
    Z2 = vt({}, nu, {
        propertyName: 0,
        elapsedTime: 0,
        pseudoElement: 0
    }),
    J2 = Wn(Z2),
    eN = vt({}, sf, {
        deltaX: function(e) {
            return "deltaX" in e ? e.deltaX : "wheelDeltaX" in e ? -e.wheelDeltaX : 0
        },
        deltaY: function(e) {
            return "deltaY" in e ? e.deltaY : "wheelDeltaY" in e ? -e.wheelDeltaY : "wheelDelta" in e ? -e.wheelDelta : 0
        },
        deltaZ: 0,
        deltaMode: 0
    }),
    tN = Wn(eN),
    nN = [9, 13, 27, 32],
    xm = hi && "CompositionEvent" in window,
    qu = null;
hi && "documentMode" in document && (qu = document.documentMode);
var rN = hi && "TextEvent" in window && !qu,
    dE = hi && (!xm || qu && 8 < qu && 11 >= qu),
    H1 = String.fromCharCode(32),
    j1 = !1;

function pE(e, t) {
    switch (e) {
        case "keyup":
            return nN.indexOf(t.keyCode) !== -1;
        case "keydown":
            return t.keyCode !== 229;
        case "keypress":
        case "mousedown":
        case "focusout":
            return !0;
        default:
            return !1
    }
}

function hE(e) {
    return e = e.detail, typeof e == "object" && "data" in e ? e.data : null
}
var wl = !1;

function iN(e, t) {
    switch (e) {
        case "compositionend":
            return hE(t);
        case "keypress":
            return t.which !== 32 ? null : (j1 = !0, H1);
        case "textInput":
            return e = t.data, e === H1 && j1 ? null : e;
        default:
            return null
    }
}

function oN(e, t) {
    if (wl) return e === "compositionend" || !xm && pE(e, t) ? (e = fE(), rc = vm = Ui = null, wl = !1, e) : null;
    switch (e) {
        case "paste":
            return null;
        case "keypress":
            if (!(t.ctrlKey || t.altKey || t.metaKey) || t.ctrlKey && t.altKey) {
                if (t.char && 1 < t.char.length) return t.char;
                if (t.which) return String.fromCharCode(t.which)
            }
            return null;
        case "compositionend":
            return dE && t.locale !== "ko" ? null : t.data;
        default:
            return null
    }
}
var lN = {
    color: !0,
    date: !0,
    datetime: !0,
    "datetime-local": !0,
    email: !0,
    month: !0,
    number: !0,
    password: !0,
    range: !0,
    search: !0,
    tel: !0,
    text: !0,
    time: !0,
    url: !0,
    week: !0
};

function W1(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t === "input" ? !!lN[e.type] : t === "textarea"
}

function gE(e, t, n, r) {
    GS(r), t = kc(t, "onChange"), 0 < t.length && (n = new ym("onChange", "change", null, n, r), e.push({
        event: n,
        listeners: t
    }))
}
var Ku = null,
    ps = null;

function uN(e) {
    _E(e, 0)
}

function af(e) {
    var t = El(e);
    if ($S(t)) return e
}

function sN(e, t) {
    if (e === "change") return t
}
var mE = !1;
if (hi) {
    var Mp;
    if (hi) {
        var Fp = "oninput" in document;
        if (!Fp) {
            var V1 = document.createElement("div");
            V1.setAttribute("oninput", "return;"), Fp = typeof V1.oninput == "function"
        }
        Mp = Fp
    } else Mp = !1;
    mE = Mp && (!document.documentMode || 9 < document.documentMode)
}

function G1() {
    Ku && (Ku.detachEvent("onpropertychange", vE), ps = Ku = null)
}

function vE(e) {
    if (e.propertyName === "value" && af(ps)) {
        var t = [];
        gE(t, ps, e, dm(e)), YS(uN, t)
    }
}

function aN(e, t, n) {
    e === "focusin" ? (G1(), Ku = t, ps = n, Ku.attachEvent("onpropertychange", vE)) : e === "focusout" && G1()
}

function cN(e) {
    if (e === "selectionchange" || e === "keyup" || e === "keydown") return af(ps)
}

function fN(e, t) {
    if (e === "click") return af(t)
}

function dN(e, t) {
    if (e === "input" || e === "change") return af(t)
}

function pN(e, t) {
    return e === t && (e !== 0 || 1 / e === 1 / t) || e !== e && t !== t
}
var Or = typeof Object.is == "function" ? Object.is : pN;

function hs(e, t) {
    if (Or(e, t)) return !0;
    if (typeof e != "object" || e === null || typeof t != "object" || t === null) return !1;
    var n = Object.keys(e),
        r = Object.keys(t);
    if (n.length !== r.length) return !1;
    for (r = 0; r < n.length; r++) {
        var i = n[r];
        if (!Nh.call(t, i) || !Or(e[i], t[i])) return !1
    }
    return !0
}

function q1(e) {
    for (; e && e.firstChild;) e = e.firstChild;
    return e
}

function K1(e, t) {
    var n = q1(e);
    e = 0;
    for (var r; n;) {
        if (n.nodeType === 3) {
            if (r = e + n.textContent.length, e <= t && r >= t) return {
                node: n,
                offset: t - e
            };
            e = r
        }
        e: {
            for (; n;) {
                if (n.nextSibling) {
                    n = n.nextSibling;
                    break e
                }
                n = n.parentNode
            }
            n = void 0
        }
        n = q1(n)
    }
}

function yE(e, t) {
    return e && t ? e === t ? !0 : e && e.nodeType === 3 ? !1 : t && t.nodeType === 3 ? yE(e, t.parentNode) : "contains" in e ? e.contains(t) : e.compareDocumentPosition ? !!(e.compareDocumentPosition(t) & 16) : !1 : !1
}

function wE() {
    for (var e = window, t = vc(); t instanceof e.HTMLIFrameElement;) {
        try {
            var n = typeof t.contentWindow.location.href == "string"
        } catch {
            n = !1
        }
        if (n) e = t.contentWindow;
        else break;
        t = vc(e.document)
    }
    return t
}

function Sm(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t && (t === "input" && (e.type === "text" || e.type === "search" || e.type === "tel" || e.type === "url" || e.type === "password") || t === "textarea" || e.contentEditable === "true")
}

function hN(e) {
    var t = wE(),
        n = e.focusedElem,
        r = e.selectionRange;
    if (t !== n && n && n.ownerDocument && yE(n.ownerDocument.documentElement, n)) {
        if (r !== null && Sm(n)) {
            if (t = r.start, e = r.end, e === void 0 && (e = t), "selectionStart" in n) n.selectionStart = t, n.selectionEnd = Math.min(e, n.value.length);
            else if (e = (t = n.ownerDocument || document) && t.defaultView || window, e.getSelection) {
                e = e.getSelection();
                var i = n.textContent.length,
                    l = Math.min(r.start, i);
                r = r.end === void 0 ? l : Math.min(r.end, i), !e.extend && l > r && (i = r, r = l, l = i), i = K1(n, l);
                var s = K1(n, r);
                i && s && (e.rangeCount !== 1 || e.anchorNode !== i.node || e.anchorOffset !== i.offset || e.focusNode !== s.node || e.focusOffset !== s.offset) && (t = t.createRange(), t.setStart(i.node, i.offset), e.removeAllRanges(), l > r ? (e.addRange(t), e.extend(s.node, s.offset)) : (t.setEnd(s.node, s.offset), e.addRange(t)))
            }
        }
        for (t = [], e = n; e = e.parentNode;) e.nodeType === 1 && t.push({
            element: e,
            left: e.scrollLeft,
            top: e.scrollTop
        });
        for (typeof n.focus == "function" && n.focus(), n = 0; n < t.length; n++) e = t[n], e.element.scrollLeft = e.left, e.element.scrollTop = e.top
    }
}
var gN = hi && "documentMode" in document && 11 >= document.documentMode,
    xl = null,
    Jh = null,
    Qu = null,
    eg = !1;

function Q1(e, t, n) {
    var r = n.window === n ? n.document : n.nodeType === 9 ? n : n.ownerDocument;
    eg || xl == null || xl !== vc(r) || (r = xl, "selectionStart" in r && Sm(r) ? r = {
        start: r.selectionStart,
        end: r.selectionEnd
    } : (r = (r.ownerDocument && r.ownerDocument.defaultView || window).getSelection(), r = {
        anchorNode: r.anchorNode,
        anchorOffset: r.anchorOffset,
        focusNode: r.focusNode,
        focusOffset: r.focusOffset
    }), Qu && hs(Qu, r) || (Qu = r, r = kc(Jh, "onSelect"), 0 < r.length && (t = new ym("onSelect", "select", null, t, n), e.push({
        event: t,
        listeners: r
    }), t.target = xl)))
}

function Ma(e, t) {
    var n = {};
    return n[e.toLowerCase()] = t.toLowerCase(), n["Webkit" + e] = "webkit" + t, n["Moz" + e] = "moz" + t, n
}
var Sl = {
        animationend: Ma("Animation", "AnimationEnd"),
        animationiteration: Ma("Animation", "AnimationIteration"),
        animationstart: Ma("Animation", "AnimationStart"),
        transitionend: Ma("Transition", "TransitionEnd")
    },
    zp = {},
    xE = {};
hi && (xE = document.createElement("div").style, "AnimationEvent" in window || (delete Sl.animationend.animation, delete Sl.animationiteration.animation, delete Sl.animationstart.animation), "TransitionEvent" in window || delete Sl.transitionend.transition);

function cf(e) {
    if (zp[e]) return zp[e];
    if (!Sl[e]) return e;
    var t = Sl[e],
        n;
    for (n in t)
        if (t.hasOwnProperty(n) && n in xE) return zp[e] = t[n];
    return e
}
var SE = cf("animationend"),
    EE = cf("animationiteration"),
    CE = cf("animationstart"),
    kE = cf("transitionend"),
    bE = new Map,
    Y1 = "abort auxClick cancel canPlay canPlayThrough click close contextMenu copy cut drag dragEnd dragEnter dragExit dragLeave dragOver dragStart drop durationChange emptied encrypted ended error gotPointerCapture input invalid keyDown keyPress keyUp load loadedData loadedMetadata loadStart lostPointerCapture mouseDown mouseMove mouseOut mouseOver mouseUp paste pause play playing pointerCancel pointerDown pointerMove pointerOut pointerOver pointerUp progress rateChange reset resize seeked seeking stalled submit suspend timeUpdate touchCancel touchEnd touchStart volumeChange scroll toggle touchMove waiting wheel".split(" ");

function ao(e, t) {
    bE.set(e, t), Go(t, [e])
}
for (var $p = 0; $p < Y1.length; $p++) {
    var Bp = Y1[$p],
        mN = Bp.toLowerCase(),
        vN = Bp[0].toUpperCase() + Bp.slice(1);
    ao(mN, "on" + vN)
}
ao(SE, "onAnimationEnd");
ao(EE, "onAnimationIteration");
ao(CE, "onAnimationStart");
ao("dblclick", "onDoubleClick");
ao("focusin", "onFocus");
ao("focusout", "onBlur");
ao(kE, "onTransitionEnd");
Ul("onMouseEnter", ["mouseout", "mouseover"]);
Ul("onMouseLeave", ["mouseout", "mouseover"]);
Ul("onPointerEnter", ["pointerout", "pointerover"]);
Ul("onPointerLeave", ["pointerout", "pointerover"]);
Go("onChange", "change click focusin focusout input keydown keyup selectionchange".split(" "));
Go("onSelect", "focusout contextmenu dragend focusin keydown keyup mousedown mouseup selectionchange".split(" "));
Go("onBeforeInput", ["compositionend", "keypress", "textInput", "paste"]);
Go("onCompositionEnd", "compositionend focusout keydown keypress keyup mousedown".split(" "));
Go("onCompositionStart", "compositionstart focusout keydown keypress keyup mousedown".split(" "));
Go("onCompositionUpdate", "compositionupdate focusout keydown keypress keyup mousedown".split(" "));
var Uu = "abort canplay canplaythrough durationchange emptied encrypted ended error loadeddata loadedmetadata loadstart pause play playing progress ratechange resize seeked seeking stalled suspend timeupdate volumechange waiting".split(" "),
    yN = new Set("cancel close invalid load scroll toggle".split(" ").concat(Uu));

function X1(e, t, n) {
    var r = e.type || "unknown-event";
    e.currentTarget = n, m2(r, t, void 0, e), e.currentTarget = null
}

function _E(e, t) {
    t = (t & 4) !== 0;
    for (var n = 0; n < e.length; n++) {
        var r = e[n],
            i = r.event;
        r = r.listeners;
        e: {
            var l = void 0;
            if (t)
                for (var s = r.length - 1; 0 <= s; s--) {
                    var a = r[s],
                        f = a.instance,
                        d = a.currentTarget;
                    if (a = a.listener, f !== l && i.isPropagationStopped()) break e;
                    X1(i, a, d), l = f
                } else
                    for (s = 0; s < r.length; s++) {
                        if (a = r[s], f = a.instance, d = a.currentTarget, a = a.listener, f !== l && i.isPropagationStopped()) break e;
                        X1(i, a, d), l = f
                    }
        }
    }
    if (wc) throw e = Qh, wc = !1, Qh = null, e
}

function st(e, t) {
    var n = t[og];
    n === void 0 && (n = t[og] = new Set);
    var r = e + "__bubble";
    n.has(r) || (OE(t, e, 2, !1), n.add(r))
}

function Up(e, t, n) {
    var r = 0;
    t && (r |= 4), OE(n, e, r, t)
}
var Fa = "_reactListening" + Math.random().toString(36).slice(2);

function gs(e) {
    if (!e[Fa]) {
        e[Fa] = !0, NS.forEach(function(n) {
            n !== "selectionchange" && (yN.has(n) || Up(n, !1, e), Up(n, !0, e))
        });
        var t = e.nodeType === 9 ? e : e.ownerDocument;
        t === null || t[Fa] || (t[Fa] = !0, Up("selectionchange", !1, t))
    }
}

function OE(e, t, n, r) {
    switch (cE(t)) {
        case 1:
            var i = A2;
            break;
        case 4:
            i = D2;
            break;
        default:
            i = mm
    }
    n = i.bind(null, t, n, e), i = void 0, !Kh || t !== "touchstart" && t !== "touchmove" && t !== "wheel" || (i = !0), r ? i !== void 0 ? e.addEventListener(t, n, {
        capture: !0,
        passive: i
    }) : e.addEventListener(t, n, !0) : i !== void 0 ? e.addEventListener(t, n, {
        passive: i
    }) : e.addEventListener(t, n, !1)
}

function Hp(e, t, n, r, i) {
    var l = r;
    if (!(t & 1) && !(t & 2) && r !== null) e: for (;;) {
        if (r === null) return;
        var s = r.tag;
        if (s === 3 || s === 4) {
            var a = r.stateNode.containerInfo;
            if (a === i || a.nodeType === 8 && a.parentNode === i) break;
            if (s === 4)
                for (s = r.return; s !== null;) {
                    var f = s.tag;
                    if ((f === 3 || f === 4) && (f = s.stateNode.containerInfo, f === i || f.nodeType === 8 && f.parentNode === i)) return;
                    s = s.return
                }
            for (; a !== null;) {
                if (s = Ro(a), s === null) return;
                if (f = s.tag, f === 5 || f === 6) {
                    r = l = s;
                    continue e
                }
                a = a.parentNode
            }
        }
        r = r.return
    }
    YS(function() {
        var d = l,
            p = dm(n),
            h = [];
        e: {
            var v = bE.get(e);
            if (v !== void 0) {
                var m = ym,
                    E = e;
                switch (e) {
                    case "keypress":
                        if (ic(n) === 0) break e;
                    case "keydown":
                    case "keyup":
                        m = K2;
                        break;
                    case "focusin":
                        E = "focus", m = Lp;
                        break;
                    case "focusout":
                        E = "blur", m = Lp;
                        break;
                    case "beforeblur":
                    case "afterblur":
                        m = Lp;
                        break;
                    case "click":
                        if (n.button === 2) break e;
                    case "auxclick":
                    case "dblclick":
                    case "mousedown":
                    case "mousemove":
                    case "mouseup":
                    case "mouseout":
                    case "mouseover":
                    case "contextmenu":
                        m = $1;
                        break;
                    case "drag":
                    case "dragend":
                    case "dragenter":
                    case "dragexit":
                    case "dragleave":
                    case "dragover":
                    case "dragstart":
                    case "drop":
                        m = M2;
                        break;
                    case "touchcancel":
                    case "touchend":
                    case "touchmove":
                    case "touchstart":
                        m = X2;
                        break;
                    case SE:
                    case EE:
                    case CE:
                        m = $2;
                        break;
                    case kE:
                        m = J2;
                        break;
                    case "scroll":
                        m = N2;
                        break;
                    case "wheel":
                        m = tN;
                        break;
                    case "copy":
                    case "cut":
                    case "paste":
                        m = U2;
                        break;
                    case "gotpointercapture":
                    case "lostpointercapture":
                    case "pointercancel":
                    case "pointerdown":
                    case "pointermove":
                    case "pointerout":
                    case "pointerover":
                    case "pointerup":
                        m = U1
                }
                var S = (t & 4) !== 0,
                    A = !S && e === "scroll",
                    y = S ? v !== null ? v + "Capture" : null : v;
                S = [];
                for (var x = d, k; x !== null;) {
                    k = x;
                    var I = k.stateNode;
                    if (k.tag === 5 && I !== null && (k = I, y !== null && (I = as(x, y), I != null && S.push(ms(x, I, k)))), A) break;
                    x = x.return
                }
                0 < S.length && (v = new m(v, E, null, n, p), h.push({
                    event: v,
                    listeners: S
                }))
            }
        }
        if (!(t & 7)) {
            e: {
                if (v = e === "mouseover" || e === "pointerover", m = e === "mouseout" || e === "pointerout", v && n !== Gh && (E = n.relatedTarget || n.fromElement) && (Ro(E) || E[gi])) break e;
                if ((m || v) && (v = p.window === p ? p : (v = p.ownerDocument) ? v.defaultView || v.parentWindow : window, m ? (E = n.relatedTarget || n.toElement, m = d, E = E ? Ro(E) : null, E !== null && (A = qo(E), E !== A || E.tag !== 5 && E.tag !== 6) && (E = null)) : (m = null, E = d), m !== E)) {
                    if (S = $1, I = "onMouseLeave", y = "onMouseEnter", x = "mouse", (e === "pointerout" || e === "pointerover") && (S = U1, I = "onPointerLeave", y = "onPointerEnter", x = "pointer"), A = m == null ? v : El(m), k = E == null ? v : El(E), v = new S(I, x + "leave", m, n, p), v.target = A, v.relatedTarget = k, I = null, Ro(p) === d && (S = new S(y, x + "enter", E, n, p), S.target = k, S.relatedTarget = A, I = S), A = I, m && E) t: {
                        for (S = m, y = E, x = 0, k = S; k; k = fl(k)) x++;
                        for (k = 0, I = y; I; I = fl(I)) k++;
                        for (; 0 < x - k;) S = fl(S),
                        x--;
                        for (; 0 < k - x;) y = fl(y),
                        k--;
                        for (; x--;) {
                            if (S === y || y !== null && S === y.alternate) break t;
                            S = fl(S), y = fl(y)
                        }
                        S = null
                    }
                    else S = null;
                    m !== null && Z1(h, v, m, S, !1), E !== null && A !== null && Z1(h, A, E, S, !0)
                }
            }
            e: {
                if (v = d ? El(d) : window, m = v.nodeName && v.nodeName.toLowerCase(), m === "select" || m === "input" && v.type === "file") var D = sN;
                else if (W1(v))
                    if (mE) D = dN;
                    else {
                        D = cN;
                        var O = aN
                    }
                else(m = v.nodeName) && m.toLowerCase() === "input" && (v.type === "checkbox" || v.type === "radio") && (D = fN);
                if (D && (D = D(e, d))) {
                    gE(h, D, n, p);
                    break e
                }
                O && O(e, v, d),
                e === "focusout" && (O = v._wrapperState) && O.controlled && v.type === "number" && Uh(v, "number", v.value)
            }
            switch (O = d ? El(d) : window, e) {
                case "focusin":
                    (W1(O) || O.contentEditable === "true") && (xl = O, Jh = d, Qu = null);
                    break;
                case "focusout":
                    Qu = Jh = xl = null;
                    break;
                case "mousedown":
                    eg = !0;
                    break;
                case "contextmenu":
                case "mouseup":
                case "dragend":
                    eg = !1, Q1(h, n, p);
                    break;
                case "selectionchange":
                    if (gN) break;
                case "keydown":
                case "keyup":
                    Q1(h, n, p)
            }
            var L;
            if (xm) e: {
                switch (e) {
                    case "compositionstart":
                        var z = "onCompositionStart";
                        break e;
                    case "compositionend":
                        z = "onCompositionEnd";
                        break e;
                    case "compositionupdate":
                        z = "onCompositionUpdate";
                        break e
                }
                z = void 0
            }
            else wl ? pE(e, n) && (z = "onCompositionEnd") : e === "keydown" && n.keyCode === 229 && (z = "onCompositionStart");z && (dE && n.locale !== "ko" && (wl || z !== "onCompositionStart" ? z === "onCompositionEnd" && wl && (L = fE()) : (Ui = p, vm = "value" in Ui ? Ui.value : Ui.textContent, wl = !0)), O = kc(d, z), 0 < O.length && (z = new B1(z, e, null, n, p), h.push({
                event: z,
                listeners: O
            }), L ? z.data = L : (L = hE(n), L !== null && (z.data = L)))),
            (L = rN ? iN(e, n) : oN(e, n)) && (d = kc(d, "onBeforeInput"), 0 < d.length && (p = new B1("onBeforeInput", "beforeinput", null, n, p), h.push({
                event: p,
                listeners: d
            }), p.data = L))
        }
        _E(h, t)
    })
}

function ms(e, t, n) {
    return {
        instance: e,
        listener: t,
        currentTarget: n
    }
}

function kc(e, t) {
    for (var n = t + "Capture", r = []; e !== null;) {
        var i = e,
            l = i.stateNode;
        i.tag === 5 && l !== null && (i = l, l = as(e, n), l != null && r.unshift(ms(e, l, i)), l = as(e, t), l != null && r.push(ms(e, l, i))), e = e.return
    }
    return r
}

function fl(e) {
    if (e === null) return null;
    do e = e.return; while (e && e.tag !== 5);
    return e || null
}

function Z1(e, t, n, r, i) {
    for (var l = t._reactName, s = []; n !== null && n !== r;) {
        var a = n,
            f = a.alternate,
            d = a.stateNode;
        if (f !== null && f === r) break;
        a.tag === 5 && d !== null && (a = d, i ? (f = as(n, l), f != null && s.unshift(ms(n, f, a))) : i || (f = as(n, l), f != null && s.push(ms(n, f, a)))), n = n.return
    }
    s.length !== 0 && e.push({
        event: t,
        listeners: s
    })
}
var wN = /\r\n?/g,
    xN = /\u0000|\uFFFD/g;

function J1(e) {
    return (typeof e == "string" ? e : "" + e).replace(wN, `
`).replace(xN, "")
}

function za(e, t, n) {
    if (t = J1(t), J1(e) !== t && n) throw Error(te(425))
}

function bc() {}
var tg = null,
    ng = null;

function rg(e, t) {
    return e === "textarea" || e === "noscript" || typeof t.children == "string" || typeof t.children == "number" || typeof t.dangerouslySetInnerHTML == "object" && t.dangerouslySetInnerHTML !== null && t.dangerouslySetInnerHTML.__html != null
}
var ig = typeof setTimeout == "function" ? setTimeout : void 0,
    SN = typeof clearTimeout == "function" ? clearTimeout : void 0,
    ew = typeof Promise == "function" ? Promise : void 0,
    EN = typeof queueMicrotask == "function" ? queueMicrotask : typeof ew < "u" ? function(e) {
        return ew.resolve(null).then(e).catch(CN)
    } : ig;

function CN(e) {
    setTimeout(function() {
        throw e
    })
}

function jp(e, t) {
    var n = t,
        r = 0;
    do {
        var i = n.nextSibling;
        if (e.removeChild(n), i && i.nodeType === 8)
            if (n = i.data, n === "/$") {
                if (r === 0) {
                    e.removeChild(i), ds(t);
                    return
                }
                r--
            } else n !== "$" && n !== "$?" && n !== "$!" || r++;
        n = i
    } while (n);
    ds(t)
}

function qi(e) {
    for (; e != null; e = e.nextSibling) {
        var t = e.nodeType;
        if (t === 1 || t === 3) break;
        if (t === 8) {
            if (t = e.data, t === "$" || t === "$!" || t === "$?") break;
            if (t === "/$") return null
        }
    }
    return e
}

function tw(e) {
    e = e.previousSibling;
    for (var t = 0; e;) {
        if (e.nodeType === 8) {
            var n = e.data;
            if (n === "$" || n === "$!" || n === "$?") {
                if (t === 0) return e;
                t--
            } else n === "/$" && t++
        }
        e = e.previousSibling
    }
    return null
}
var ru = Math.random().toString(36).slice(2),
    zr = "__reactFiber$" + ru,
    vs = "__reactProps$" + ru,
    gi = "__reactContainer$" + ru,
    og = "__reactEvents$" + ru,
    kN = "__reactListeners$" + ru,
    bN = "__reactHandles$" + ru;

function Ro(e) {
    var t = e[zr];
    if (t) return t;
    for (var n = e.parentNode; n;) {
        if (t = n[gi] || n[zr]) {
            if (n = t.alternate, t.child !== null || n !== null && n.child !== null)
                for (e = tw(e); e !== null;) {
                    if (n = e[zr]) return n;
                    e = tw(e)
                }
            return t
        }
        e = n, n = e.parentNode
    }
    return null
}

function As(e) {
    return e = e[zr] || e[gi], !e || e.tag !== 5 && e.tag !== 6 && e.tag !== 13 && e.tag !== 3 ? null : e
}

function El(e) {
    if (e.tag === 5 || e.tag === 6) return e.stateNode;
    throw Error(te(33))
}

function ff(e) {
    return e[vs] || null
}
var lg = [],
    Cl = -1;

function co(e) {
    return {
        current: e
    }
}

function at(e) {
    0 > Cl || (e.current = lg[Cl], lg[Cl] = null, Cl--)
}

function it(e, t) {
    Cl++, lg[Cl] = e.current, e.current = t
}
var io = {},
    Zt = co(io),
    wn = co(!1),
    Fo = io;

function Hl(e, t) {
    var n = e.type.contextTypes;
    if (!n) return io;
    var r = e.stateNode;
    if (r && r.__reactInternalMemoizedUnmaskedChildContext === t) return r.__reactInternalMemoizedMaskedChildContext;
    var i = {},
        l;
    for (l in n) i[l] = t[l];
    return r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = t, e.__reactInternalMemoizedMaskedChildContext = i), i
}

function xn(e) {
    return e = e.childContextTypes, e != null
}

function _c() {
    at(wn), at(Zt)
}

function nw(e, t, n) {
    if (Zt.current !== io) throw Error(te(168));
    it(Zt, t), it(wn, n)
}

function IE(e, t, n) {
    var r = e.stateNode;
    if (t = t.childContextTypes, typeof r.getChildContext != "function") return n;
    r = r.getChildContext();
    for (var i in r)
        if (!(i in t)) throw Error(te(108, a2(e) || "Unknown", i));
    return vt({}, n, r)
}

function Oc(e) {
    return e = (e = e.stateNode) && e.__reactInternalMemoizedMergedChildContext || io, Fo = Zt.current, it(Zt, e), it(wn, wn.current), !0
}

function rw(e, t, n) {
    var r = e.stateNode;
    if (!r) throw Error(te(169));
    n ? (e = IE(e, t, Fo), r.__reactInternalMemoizedMergedChildContext = e, at(wn), at(Zt), it(Zt, e)) : at(wn), it(wn, n)
}
var ci = null,
    df = !1,
    Wp = !1;

function TE(e) {
    ci === null ? ci = [e] : ci.push(e)
}

function _N(e) {
    df = !0, TE(e)
}

function fo() {
    if (!Wp && ci !== null) {
        Wp = !0;
        var e = 0,
            t = Ye;
        try {
            var n = ci;
            for (Ye = 1; e < n.length; e++) {
                var r = n[e];
                do r = r(!0); while (r !== null)
            }
            ci = null, df = !1
        } catch (i) {
            throw ci !== null && (ci = ci.slice(e + 1)), eE(pm, fo), i
        } finally {
            Ye = t, Wp = !1
        }
    }
    return null
}
var kl = [],
    bl = 0,
    Ic = null,
    Tc = 0,
    rr = [],
    ir = 0,
    zo = null,
    fi = 1,
    di = "";

function ko(e, t) {
    kl[bl++] = Tc, kl[bl++] = Ic, Ic = e, Tc = t
}

function RE(e, t, n) {
    rr[ir++] = fi, rr[ir++] = di, rr[ir++] = zo, zo = e;
    var r = fi;
    e = di;
    var i = 32 - br(r) - 1;
    r &= ~(1 << i), n += 1;
    var l = 32 - br(t) + i;
    if (30 < l) {
        var s = i - i % 5;
        l = (r & (1 << s) - 1).toString(32), r >>= s, i -= s, fi = 1 << 32 - br(t) + i | n << i | r, di = l + e
    } else fi = 1 << l | n << i | r, di = e
}

function Em(e) {
    e.return !== null && (ko(e, 1), RE(e, 1, 0))
}

function Cm(e) {
    for (; e === Ic;) Ic = kl[--bl], kl[bl] = null, Tc = kl[--bl], kl[bl] = null;
    for (; e === zo;) zo = rr[--ir], rr[ir] = null, di = rr[--ir], rr[ir] = null, fi = rr[--ir], rr[ir] = null
}
var Fn = null,
    Ln = null,
    pt = !1,
    Cr = null;

function PE(e, t) {
    var n = ur(5, null, null, 0);
    n.elementType = "DELETED", n.stateNode = t, n.return = e, t = e.deletions, t === null ? (e.deletions = [n], e.flags |= 16) : t.push(n)
}

function iw(e, t) {
    switch (e.tag) {
        case 5:
            var n = e.type;
            return t = t.nodeType !== 1 || n.toLowerCase() !== t.nodeName.toLowerCase() ? null : t, t !== null ? (e.stateNode = t, Fn = e, Ln = qi(t.firstChild), !0) : !1;
        case 6:
            return t = e.pendingProps === "" || t.nodeType !== 3 ? null : t, t !== null ? (e.stateNode = t, Fn = e, Ln = null, !0) : !1;
        case 13:
            return t = t.nodeType !== 8 ? null : t, t !== null ? (n = zo !== null ? {
                id: fi,
                overflow: di
            } : null, e.memoizedState = {
                dehydrated: t,
                treeContext: n,
                retryLane: 1073741824
            }, n = ur(18, null, null, 0), n.stateNode = t, n.return = e, e.child = n, Fn = e, Ln = null, !0) : !1;
        default:
            return !1
    }
}

function ug(e) {
    return (e.mode & 1) !== 0 && (e.flags & 128) === 0
}

function sg(e) {
    if (pt) {
        var t = Ln;
        if (t) {
            var n = t;
            if (!iw(e, t)) {
                if (ug(e)) throw Error(te(418));
                t = qi(n.nextSibling);
                var r = Fn;
                t && iw(e, t) ? PE(r, n) : (e.flags = e.flags & -4097 | 2, pt = !1, Fn = e)
            }
        } else {
            if (ug(e)) throw Error(te(418));
            e.flags = e.flags & -4097 | 2, pt = !1, Fn = e
        }
    }
}

function ow(e) {
    for (e = e.return; e !== null && e.tag !== 5 && e.tag !== 3 && e.tag !== 13;) e = e.return;
    Fn = e
}

function $a(e) {
    if (e !== Fn) return !1;
    if (!pt) return ow(e), pt = !0, !1;
    var t;
    if ((t = e.tag !== 3) && !(t = e.tag !== 5) && (t = e.type, t = t !== "head" && t !== "body" && !rg(e.type, e.memoizedProps)), t && (t = Ln)) {
        if (ug(e)) throw AE(), Error(te(418));
        for (; t;) PE(e, t), t = qi(t.nextSibling)
    }
    if (ow(e), e.tag === 13) {
        if (e = e.memoizedState, e = e !== null ? e.dehydrated : null, !e) throw Error(te(317));
        e: {
            for (e = e.nextSibling, t = 0; e;) {
                if (e.nodeType === 8) {
                    var n = e.data;
                    if (n === "/$") {
                        if (t === 0) {
                            Ln = qi(e.nextSibling);
                            break e
                        }
                        t--
                    } else n !== "$" && n !== "$!" && n !== "$?" || t++
                }
                e = e.nextSibling
            }
            Ln = null
        }
    } else Ln = Fn ? qi(e.stateNode.nextSibling) : null;
    return !0
}

function AE() {
    for (var e = Ln; e;) e = qi(e.nextSibling)
}

function jl() {
    Ln = Fn = null, pt = !1
}

function km(e) {
    Cr === null ? Cr = [e] : Cr.push(e)
}
var ON = wi.ReactCurrentBatchConfig;

function Au(e, t, n) {
    if (e = n.ref, e !== null && typeof e != "function" && typeof e != "object") {
        if (n._owner) {
            if (n = n._owner, n) {
                if (n.tag !== 1) throw Error(te(309));
                var r = n.stateNode
            }
            if (!r) throw Error(te(147, e));
            var i = r,
                l = "" + e;
            return t !== null && t.ref !== null && typeof t.ref == "function" && t.ref._stringRef === l ? t.ref : (t = function(s) {
                var a = i.refs;
                s === null ? delete a[l] : a[l] = s
            }, t._stringRef = l, t)
        }
        if (typeof e != "string") throw Error(te(284));
        if (!n._owner) throw Error(te(290, e))
    }
    return e
}

function Ba(e, t) {
    throw e = Object.prototype.toString.call(t), Error(te(31, e === "[object Object]" ? "object with keys {" + Object.keys(t).join(", ") + "}" : e))
}

function lw(e) {
    var t = e._init;
    return t(e._payload)
}

function DE(e) {
    function t(y, x) {
        if (e) {
            var k = y.deletions;
            k === null ? (y.deletions = [x], y.flags |= 16) : k.push(x)
        }
    }

    function n(y, x) {
        if (!e) return null;
        for (; x !== null;) t(y, x), x = x.sibling;
        return null
    }

    function r(y, x) {
        for (y = new Map; x !== null;) x.key !== null ? y.set(x.key, x) : y.set(x.index, x), x = x.sibling;
        return y
    }

    function i(y, x) {
        return y = Xi(y, x), y.index = 0, y.sibling = null, y
    }

    function l(y, x, k) {
        return y.index = k, e ? (k = y.alternate, k !== null ? (k = k.index, k < x ? (y.flags |= 2, x) : k) : (y.flags |= 2, x)) : (y.flags |= 1048576, x)
    }

    function s(y) {
        return e && y.alternate === null && (y.flags |= 2), y
    }

    function a(y, x, k, I) {
        return x === null || x.tag !== 6 ? (x = Xp(k, y.mode, I), x.return = y, x) : (x = i(x, k), x.return = y, x)
    }

    function f(y, x, k, I) {
        var D = k.type;
        return D === yl ? p(y, x, k.props.children, I, k.key) : x !== null && (x.elementType === D || typeof D == "object" && D !== null && D.$$typeof === Li && lw(D) === x.type) ? (I = i(x, k.props), I.ref = Au(y, x, k), I.return = y, I) : (I = fc(k.type, k.key, k.props, null, y.mode, I), I.ref = Au(y, x, k), I.return = y, I)
    }

    function d(y, x, k, I) {
        return x === null || x.tag !== 4 || x.stateNode.containerInfo !== k.containerInfo || x.stateNode.implementation !== k.implementation ? (x = Zp(k, y.mode, I), x.return = y, x) : (x = i(x, k.children || []), x.return = y, x)
    }

    function p(y, x, k, I, D) {
        return x === null || x.tag !== 7 ? (x = Lo(k, y.mode, I, D), x.return = y, x) : (x = i(x, k), x.return = y, x)
    }

    function h(y, x, k) {
        if (typeof x == "string" && x !== "" || typeof x == "number") return x = Xp("" + x, y.mode, k), x.return = y, x;
        if (typeof x == "object" && x !== null) {
            switch (x.$$typeof) {
                case Ta:
                    return k = fc(x.type, x.key, x.props, null, y.mode, k), k.ref = Au(y, null, x), k.return = y, k;
                case vl:
                    return x = Zp(x, y.mode, k), x.return = y, x;
                case Li:
                    var I = x._init;
                    return h(y, I(x._payload), k)
            }
            if ($u(x) || Ou(x)) return x = Lo(x, y.mode, k, null), x.return = y, x;
            Ba(y, x)
        }
        return null
    }

    function v(y, x, k, I) {
        var D = x !== null ? x.key : null;
        if (typeof k == "string" && k !== "" || typeof k == "number") return D !== null ? null : a(y, x, "" + k, I);
        if (typeof k == "object" && k !== null) {
            switch (k.$$typeof) {
                case Ta:
                    return k.key === D ? f(y, x, k, I) : null;
                case vl:
                    return k.key === D ? d(y, x, k, I) : null;
                case Li:
                    return D = k._init, v(y, x, D(k._payload), I)
            }
            if ($u(k) || Ou(k)) return D !== null ? null : p(y, x, k, I, null);
            Ba(y, k)
        }
        return null
    }

    function m(y, x, k, I, D) {
        if (typeof I == "string" && I !== "" || typeof I == "number") return y = y.get(k) || null, a(x, y, "" + I, D);
        if (typeof I == "object" && I !== null) {
            switch (I.$$typeof) {
                case Ta:
                    return y = y.get(I.key === null ? k : I.key) || null, f(x, y, I, D);
                case vl:
                    return y = y.get(I.key === null ? k : I.key) || null, d(x, y, I, D);
                case Li:
                    var O = I._init;
                    return m(y, x, k, O(I._payload), D)
            }
            if ($u(I) || Ou(I)) return y = y.get(k) || null, p(x, y, I, D, null);
            Ba(x, I)
        }
        return null
    }

    function E(y, x, k, I) {
        for (var D = null, O = null, L = x, z = x = 0, G = null; L !== null && z < k.length; z++) {
            L.index > z ? (G = L, L = null) : G = L.sibling;
            var q = v(y, L, k[z], I);
            if (q === null) {
                L === null && (L = G);
                break
            }
            e && L && q.alternate === null && t(y, L), x = l(q, x, z), O === null ? D = q : O.sibling = q, O = q, L = G
        }
        if (z === k.length) return n(y, L), pt && ko(y, z), D;
        if (L === null) {
            for (; z < k.length; z++) L = h(y, k[z], I), L !== null && (x = l(L, x, z), O === null ? D = L : O.sibling = L, O = L);
            return pt && ko(y, z), D
        }
        for (L = r(y, L); z < k.length; z++) G = m(L, y, z, k[z], I), G !== null && (e && G.alternate !== null && L.delete(G.key === null ? z : G.key), x = l(G, x, z), O === null ? D = G : O.sibling = G, O = G);
        return e && L.forEach(function(B) {
            return t(y, B)
        }), pt && ko(y, z), D
    }

    function S(y, x, k, I) {
        var D = Ou(k);
        if (typeof D != "function") throw Error(te(150));
        if (k = D.call(k), k == null) throw Error(te(151));
        for (var O = D = null, L = x, z = x = 0, G = null, q = k.next(); L !== null && !q.done; z++, q = k.next()) {
            L.index > z ? (G = L, L = null) : G = L.sibling;
            var B = v(y, L, q.value, I);
            if (B === null) {
                L === null && (L = G);
                break
            }
            e && L && B.alternate === null && t(y, L), x = l(B, x, z), O === null ? D = B : O.sibling = B, O = B, L = G
        }
        if (q.done) return n(y, L), pt && ko(y, z), D;
        if (L === null) {
            for (; !q.done; z++, q = k.next()) q = h(y, q.value, I), q !== null && (x = l(q, x, z), O === null ? D = q : O.sibling = q, O = q);
            return pt && ko(y, z), D
        }
        for (L = r(y, L); !q.done; z++, q = k.next()) q = m(L, y, z, q.value, I), q !== null && (e && q.alternate !== null && L.delete(q.key === null ? z : q.key), x = l(q, x, z), O === null ? D = q : O.sibling = q, O = q);
        return e && L.forEach(function(Q) {
            return t(y, Q)
        }), pt && ko(y, z), D
    }

    function A(y, x, k, I) {
        if (typeof k == "object" && k !== null && k.type === yl && k.key === null && (k = k.props.children), typeof k == "object" && k !== null) {
            switch (k.$$typeof) {
                case Ta:
                    e: {
                        for (var D = k.key, O = x; O !== null;) {
                            if (O.key === D) {
                                if (D = k.type, D === yl) {
                                    if (O.tag === 7) {
                                        n(y, O.sibling), x = i(O, k.props.children), x.return = y, y = x;
                                        break e
                                    }
                                } else if (O.elementType === D || typeof D == "object" && D !== null && D.$$typeof === Li && lw(D) === O.type) {
                                    n(y, O.sibling), x = i(O, k.props), x.ref = Au(y, O, k), x.return = y, y = x;
                                    break e
                                }
                                n(y, O);
                                break
                            } else t(y, O);
                            O = O.sibling
                        }
                        k.type === yl ? (x = Lo(k.props.children, y.mode, I, k.key), x.return = y, y = x) : (I = fc(k.type, k.key, k.props, null, y.mode, I), I.ref = Au(y, x, k), I.return = y, y = I)
                    }
                    return s(y);
                case vl:
                    e: {
                        for (O = k.key; x !== null;) {
                            if (x.key === O)
                                if (x.tag === 4 && x.stateNode.containerInfo === k.containerInfo && x.stateNode.implementation === k.implementation) {
                                    n(y, x.sibling), x = i(x, k.children || []), x.return = y, y = x;
                                    break e
                                } else {
                                    n(y, x);
                                    break
                                }
                            else t(y, x);
                            x = x.sibling
                        }
                        x = Zp(k, y.mode, I),
                        x.return = y,
                        y = x
                    }
                    return s(y);
                case Li:
                    return O = k._init, A(y, x, O(k._payload), I)
            }
            if ($u(k)) return E(y, x, k, I);
            if (Ou(k)) return S(y, x, k, I);
            Ba(y, k)
        }
        return typeof k == "string" && k !== "" || typeof k == "number" ? (k = "" + k, x !== null && x.tag === 6 ? (n(y, x.sibling), x = i(x, k), x.return = y, y = x) : (n(y, x), x = Xp(k, y.mode, I), x.return = y, y = x), s(y)) : n(y, x)
    }
    return A
}
var Wl = DE(!0),
    NE = DE(!1),
    Rc = co(null),
    Pc = null,
    _l = null,
    bm = null;

function _m() {
    bm = _l = Pc = null
}

function Om(e) {
    var t = Rc.current;
    at(Rc), e._currentValue = t
}

function ag(e, t, n) {
    for (; e !== null;) {
        var r = e.alternate;
        if ((e.childLanes & t) !== t ? (e.childLanes |= t, r !== null && (r.childLanes |= t)) : r !== null && (r.childLanes & t) !== t && (r.childLanes |= t), e === n) break;
        e = e.return
    }
}

function Dl(e, t) {
    Pc = e, bm = _l = null, e = e.dependencies, e !== null && e.firstContext !== null && (e.lanes & t && (vn = !0), e.firstContext = null)
}

function ar(e) {
    var t = e._currentValue;
    if (bm !== e)
        if (e = {
                context: e,
                memoizedValue: t,
                next: null
            }, _l === null) {
            if (Pc === null) throw Error(te(308));
            _l = e, Pc.dependencies = {
                lanes: 0,
                firstContext: e
            }
        } else _l = _l.next = e;
    return t
}
var Po = null;

function Im(e) {
    Po === null ? Po = [e] : Po.push(e)
}

function LE(e, t, n, r) {
    var i = t.interleaved;
    return i === null ? (n.next = n, Im(t)) : (n.next = i.next, i.next = n), t.interleaved = n, mi(e, r)
}

function mi(e, t) {
    e.lanes |= t;
    var n = e.alternate;
    for (n !== null && (n.lanes |= t), n = e, e = e.return; e !== null;) e.childLanes |= t, n = e.alternate, n !== null && (n.childLanes |= t), n = e, e = e.return;
    return n.tag === 3 ? n.stateNode : null
}
var Mi = !1;

function Tm(e) {
    e.updateQueue = {
        baseState: e.memoizedState,
        firstBaseUpdate: null,
        lastBaseUpdate: null,
        shared: {
            pending: null,
            interleaved: null,
            lanes: 0
        },
        effects: null
    }
}

function ME(e, t) {
    e = e.updateQueue, t.updateQueue === e && (t.updateQueue = {
        baseState: e.baseState,
        firstBaseUpdate: e.firstBaseUpdate,
        lastBaseUpdate: e.lastBaseUpdate,
        shared: e.shared,
        effects: e.effects
    })
}

function pi(e, t) {
    return {
        eventTime: e,
        lane: t,
        tag: 0,
        payload: null,
        callback: null,
        next: null
    }
}

function Ki(e, t, n) {
    var r = e.updateQueue;
    if (r === null) return null;
    if (r = r.shared, $e & 2) {
        var i = r.pending;
        return i === null ? t.next = t : (t.next = i.next, i.next = t), r.pending = t, mi(e, n)
    }
    return i = r.interleaved, i === null ? (t.next = t, Im(r)) : (t.next = i.next, i.next = t), r.interleaved = t, mi(e, n)
}

function oc(e, t, n) {
    if (t = t.updateQueue, t !== null && (t = t.shared, (n & 4194240) !== 0)) {
        var r = t.lanes;
        r &= e.pendingLanes, n |= r, t.lanes = n, hm(e, n)
    }
}

function uw(e, t) {
    var n = e.updateQueue,
        r = e.alternate;
    if (r !== null && (r = r.updateQueue, n === r)) {
        var i = null,
            l = null;
        if (n = n.firstBaseUpdate, n !== null) {
            do {
                var s = {
                    eventTime: n.eventTime,
                    lane: n.lane,
                    tag: n.tag,
                    payload: n.payload,
                    callback: n.callback,
                    next: null
                };
                l === null ? i = l = s : l = l.next = s, n = n.next
            } while (n !== null);
            l === null ? i = l = t : l = l.next = t
        } else i = l = t;
        n = {
            baseState: r.baseState,
            firstBaseUpdate: i,
            lastBaseUpdate: l,
            shared: r.shared,
            effects: r.effects
        }, e.updateQueue = n;
        return
    }
    e = n.lastBaseUpdate, e === null ? n.firstBaseUpdate = t : e.next = t, n.lastBaseUpdate = t
}

function Ac(e, t, n, r) {
    var i = e.updateQueue;
    Mi = !1;
    var l = i.firstBaseUpdate,
        s = i.lastBaseUpdate,
        a = i.shared.pending;
    if (a !== null) {
        i.shared.pending = null;
        var f = a,
            d = f.next;
        f.next = null, s === null ? l = d : s.next = d, s = f;
        var p = e.alternate;
        p !== null && (p = p.updateQueue, a = p.lastBaseUpdate, a !== s && (a === null ? p.firstBaseUpdate = d : a.next = d, p.lastBaseUpdate = f))
    }
    if (l !== null) {
        var h = i.baseState;
        s = 0, p = d = f = null, a = l;
        do {
            var v = a.lane,
                m = a.eventTime;
            if ((r & v) === v) {
                p !== null && (p = p.next = {
                    eventTime: m,
                    lane: 0,
                    tag: a.tag,
                    payload: a.payload,
                    callback: a.callback,
                    next: null
                });
                e: {
                    var E = e,
                        S = a;
                    switch (v = t, m = n, S.tag) {
                        case 1:
                            if (E = S.payload, typeof E == "function") {
                                h = E.call(m, h, v);
                                break e
                            }
                            h = E;
                            break e;
                        case 3:
                            E.flags = E.flags & -65537 | 128;
                        case 0:
                            if (E = S.payload, v = typeof E == "function" ? E.call(m, h, v) : E, v == null) break e;
                            h = vt({}, h, v);
                            break e;
                        case 2:
                            Mi = !0
                    }
                }
                a.callback !== null && a.lane !== 0 && (e.flags |= 64, v = i.effects, v === null ? i.effects = [a] : v.push(a))
            } else m = {
                eventTime: m,
                lane: v,
                tag: a.tag,
                payload: a.payload,
                callback: a.callback,
                next: null
            }, p === null ? (d = p = m, f = h) : p = p.next = m, s |= v;
            if (a = a.next, a === null) {
                if (a = i.shared.pending, a === null) break;
                v = a, a = v.next, v.next = null, i.lastBaseUpdate = v, i.shared.pending = null
            }
        } while (1);
        if (p === null && (f = h), i.baseState = f, i.firstBaseUpdate = d, i.lastBaseUpdate = p, t = i.shared.interleaved, t !== null) {
            i = t;
            do s |= i.lane, i = i.next; while (i !== t)
        } else l === null && (i.shared.lanes = 0);
        Bo |= s, e.lanes = s, e.memoizedState = h
    }
}

function sw(e, t, n) {
    if (e = t.effects, t.effects = null, e !== null)
        for (t = 0; t < e.length; t++) {
            var r = e[t],
                i = r.callback;
            if (i !== null) {
                if (r.callback = null, r = n, typeof i != "function") throw Error(te(191, i));
                i.call(r)
            }
        }
}
var Ds = {},
    jr = co(Ds),
    ys = co(Ds),
    ws = co(Ds);

function Ao(e) {
    if (e === Ds) throw Error(te(174));
    return e
}

function Rm(e, t) {
    switch (it(ws, t), it(ys, e), it(jr, Ds), e = t.nodeType, e) {
        case 9:
        case 11:
            t = (t = t.documentElement) ? t.namespaceURI : jh(null, "");
            break;
        default:
            e = e === 8 ? t.parentNode : t, t = e.namespaceURI || null, e = e.tagName, t = jh(t, e)
    }
    at(jr), it(jr, t)
}

function Vl() {
    at(jr), at(ys), at(ws)
}

function FE(e) {
    Ao(ws.current);
    var t = Ao(jr.current),
        n = jh(t, e.type);
    t !== n && (it(ys, e), it(jr, n))
}

function Pm(e) {
    ys.current === e && (at(jr), at(ys))
}
var gt = co(0);

function Dc(e) {
    for (var t = e; t !== null;) {
        if (t.tag === 13) {
            var n = t.memoizedState;
            if (n !== null && (n = n.dehydrated, n === null || n.data === "$?" || n.data === "$!")) return t
        } else if (t.tag === 19 && t.memoizedProps.revealOrder !== void 0) {
            if (t.flags & 128) return t
        } else if (t.child !== null) {
            t.child.return = t, t = t.child;
            continue
        }
        if (t === e) break;
        for (; t.sibling === null;) {
            if (t.return === null || t.return === e) return null;
            t = t.return
        }
        t.sibling.return = t.return, t = t.sibling
    }
    return null
}
var Vp = [];

function Am() {
    for (var e = 0; e < Vp.length; e++) Vp[e]._workInProgressVersionPrimary = null;
    Vp.length = 0
}
var lc = wi.ReactCurrentDispatcher,
    Gp = wi.ReactCurrentBatchConfig,
    $o = 0,
    mt = null,
    Tt = null,
    Dt = null,
    Nc = !1,
    Yu = !1,
    xs = 0,
    IN = 0;

function Gt() {
    throw Error(te(321))
}

function Dm(e, t) {
    if (t === null) return !1;
    for (var n = 0; n < t.length && n < e.length; n++)
        if (!Or(e[n], t[n])) return !1;
    return !0
}

function Nm(e, t, n, r, i, l) {
    if ($o = l, mt = t, t.memoizedState = null, t.updateQueue = null, t.lanes = 0, lc.current = e === null || e.memoizedState === null ? AN : DN, e = n(r, i), Yu) {
        l = 0;
        do {
            if (Yu = !1, xs = 0, 25 <= l) throw Error(te(301));
            l += 1, Dt = Tt = null, t.updateQueue = null, lc.current = NN, e = n(r, i)
        } while (Yu)
    }
    if (lc.current = Lc, t = Tt !== null && Tt.next !== null, $o = 0, Dt = Tt = mt = null, Nc = !1, t) throw Error(te(300));
    return e
}

function Lm() {
    var e = xs !== 0;
    return xs = 0, e
}

function Mr() {
    var e = {
        memoizedState: null,
        baseState: null,
        baseQueue: null,
        queue: null,
        next: null
    };
    return Dt === null ? mt.memoizedState = Dt = e : Dt = Dt.next = e, Dt
}

function cr() {
    if (Tt === null) {
        var e = mt.alternate;
        e = e !== null ? e.memoizedState : null
    } else e = Tt.next;
    var t = Dt === null ? mt.memoizedState : Dt.next;
    if (t !== null) Dt = t, Tt = e;
    else {
        if (e === null) throw Error(te(310));
        Tt = e, e = {
            memoizedState: Tt.memoizedState,
            baseState: Tt.baseState,
            baseQueue: Tt.baseQueue,
            queue: Tt.queue,
            next: null
        }, Dt === null ? mt.memoizedState = Dt = e : Dt = Dt.next = e
    }
    return Dt
}

function Ss(e, t) {
    return typeof t == "function" ? t(e) : t
}

function qp(e) {
    var t = cr(),
        n = t.queue;
    if (n === null) throw Error(te(311));
    n.lastRenderedReducer = e;
    var r = Tt,
        i = r.baseQueue,
        l = n.pending;
    if (l !== null) {
        if (i !== null) {
            var s = i.next;
            i.next = l.next, l.next = s
        }
        r.baseQueue = i = l, n.pending = null
    }
    if (i !== null) {
        l = i.next, r = r.baseState;
        var a = s = null,
            f = null,
            d = l;
        do {
            var p = d.lane;
            if (($o & p) === p) f !== null && (f = f.next = {
                lane: 0,
                action: d.action,
                hasEagerState: d.hasEagerState,
                eagerState: d.eagerState,
                next: null
            }), r = d.hasEagerState ? d.eagerState : e(r, d.action);
            else {
                var h = {
                    lane: p,
                    action: d.action,
                    hasEagerState: d.hasEagerState,
                    eagerState: d.eagerState,
                    next: null
                };
                f === null ? (a = f = h, s = r) : f = f.next = h, mt.lanes |= p, Bo |= p
            }
            d = d.next
        } while (d !== null && d !== l);
        f === null ? s = r : f.next = a, Or(r, t.memoizedState) || (vn = !0), t.memoizedState = r, t.baseState = s, t.baseQueue = f, n.lastRenderedState = r
    }
    if (e = n.interleaved, e !== null) {
        i = e;
        do l = i.lane, mt.lanes |= l, Bo |= l, i = i.next; while (i !== e)
    } else i === null && (n.lanes = 0);
    return [t.memoizedState, n.dispatch]
}

function Kp(e) {
    var t = cr(),
        n = t.queue;
    if (n === null) throw Error(te(311));
    n.lastRenderedReducer = e;
    var r = n.dispatch,
        i = n.pending,
        l = t.memoizedState;
    if (i !== null) {
        n.pending = null;
        var s = i = i.next;
        do l = e(l, s.action), s = s.next; while (s !== i);
        Or(l, t.memoizedState) || (vn = !0), t.memoizedState = l, t.baseQueue === null && (t.baseState = l), n.lastRenderedState = l
    }
    return [l, r]
}

function zE() {}

function $E(e, t) {
    var n = mt,
        r = cr(),
        i = t(),
        l = !Or(r.memoizedState, i);
    if (l && (r.memoizedState = i, vn = !0), r = r.queue, Mm(HE.bind(null, n, r, e), [e]), r.getSnapshot !== t || l || Dt !== null && Dt.memoizedState.tag & 1) {
        if (n.flags |= 2048, Es(9, UE.bind(null, n, r, i, t), void 0, null), Nt === null) throw Error(te(349));
        $o & 30 || BE(n, t, i)
    }
    return i
}

function BE(e, t, n) {
    e.flags |= 16384, e = {
        getSnapshot: t,
        value: n
    }, t = mt.updateQueue, t === null ? (t = {
        lastEffect: null,
        stores: null
    }, mt.updateQueue = t, t.stores = [e]) : (n = t.stores, n === null ? t.stores = [e] : n.push(e))
}

function UE(e, t, n, r) {
    t.value = n, t.getSnapshot = r, jE(t) && WE(e)
}

function HE(e, t, n) {
    return n(function() {
        jE(t) && WE(e)
    })
}

function jE(e) {
    var t = e.getSnapshot;
    e = e.value;
    try {
        var n = t();
        return !Or(e, n)
    } catch {
        return !0
    }
}

function WE(e) {
    var t = mi(e, 1);
    t !== null && _r(t, e, 1, -1)
}

function aw(e) {
    var t = Mr();
    return typeof e == "function" && (e = e()), t.memoizedState = t.baseState = e, e = {
        pending: null,
        interleaved: null,
        lanes: 0,
        dispatch: null,
        lastRenderedReducer: Ss,
        lastRenderedState: e
    }, t.queue = e, e = e.dispatch = PN.bind(null, mt, e), [t.memoizedState, e]
}

function Es(e, t, n, r) {
    return e = {
        tag: e,
        create: t,
        destroy: n,
        deps: r,
        next: null
    }, t = mt.updateQueue, t === null ? (t = {
        lastEffect: null,
        stores: null
    }, mt.updateQueue = t, t.lastEffect = e.next = e) : (n = t.lastEffect, n === null ? t.lastEffect = e.next = e : (r = n.next, n.next = e, e.next = r, t.lastEffect = e)), e
}

function VE() {
    return cr().memoizedState
}

function uc(e, t, n, r) {
    var i = Mr();
    mt.flags |= e, i.memoizedState = Es(1 | t, n, void 0, r === void 0 ? null : r)
}

function pf(e, t, n, r) {
    var i = cr();
    r = r === void 0 ? null : r;
    var l = void 0;
    if (Tt !== null) {
        var s = Tt.memoizedState;
        if (l = s.destroy, r !== null && Dm(r, s.deps)) {
            i.memoizedState = Es(t, n, l, r);
            return
        }
    }
    mt.flags |= e, i.memoizedState = Es(1 | t, n, l, r)
}

function cw(e, t) {
    return uc(8390656, 8, e, t)
}

function Mm(e, t) {
    return pf(2048, 8, e, t)
}

function GE(e, t) {
    return pf(4, 2, e, t)
}

function qE(e, t) {
    return pf(4, 4, e, t)
}

function KE(e, t) {
    if (typeof t == "function") return e = e(), t(e),
        function() {
            t(null)
        };
    if (t != null) return e = e(), t.current = e,
        function() {
            t.current = null
        }
}

function QE(e, t, n) {
    return n = n != null ? n.concat([e]) : null, pf(4, 4, KE.bind(null, t, e), n)
}

function Fm() {}

function YE(e, t) {
    var n = cr();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && Dm(t, r[1]) ? r[0] : (n.memoizedState = [e, t], e)
}

function XE(e, t) {
    var n = cr();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && Dm(t, r[1]) ? r[0] : (e = e(), n.memoizedState = [e, t], e)
}

function ZE(e, t, n) {
    return $o & 21 ? (Or(n, t) || (n = rE(), mt.lanes |= n, Bo |= n, e.baseState = !0), t) : (e.baseState && (e.baseState = !1, vn = !0), e.memoizedState = n)
}

function TN(e, t) {
    var n = Ye;
    Ye = n !== 0 && 4 > n ? n : 4, e(!0);
    var r = Gp.transition;
    Gp.transition = {};
    try {
        e(!1), t()
    } finally {
        Ye = n, Gp.transition = r
    }
}

function JE() {
    return cr().memoizedState
}

function RN(e, t, n) {
    var r = Yi(e);
    if (n = {
            lane: r,
            action: n,
            hasEagerState: !1,
            eagerState: null,
            next: null
        }, eC(e)) tC(t, n);
    else if (n = LE(e, t, n, r), n !== null) {
        var i = un();
        _r(n, e, r, i), nC(n, t, r)
    }
}

function PN(e, t, n) {
    var r = Yi(e),
        i = {
            lane: r,
            action: n,
            hasEagerState: !1,
            eagerState: null,
            next: null
        };
    if (eC(e)) tC(t, i);
    else {
        var l = e.alternate;
        if (e.lanes === 0 && (l === null || l.lanes === 0) && (l = t.lastRenderedReducer, l !== null)) try {
            var s = t.lastRenderedState,
                a = l(s, n);
            if (i.hasEagerState = !0, i.eagerState = a, Or(a, s)) {
                var f = t.interleaved;
                f === null ? (i.next = i, Im(t)) : (i.next = f.next, f.next = i), t.interleaved = i;
                return
            }
        } catch {} finally {}
        n = LE(e, t, i, r), n !== null && (i = un(), _r(n, e, r, i), nC(n, t, r))
    }
}

function eC(e) {
    var t = e.alternate;
    return e === mt || t !== null && t === mt
}

function tC(e, t) {
    Yu = Nc = !0;
    var n = e.pending;
    n === null ? t.next = t : (t.next = n.next, n.next = t), e.pending = t
}

function nC(e, t, n) {
    if (n & 4194240) {
        var r = t.lanes;
        r &= e.pendingLanes, n |= r, t.lanes = n, hm(e, n)
    }
}
var Lc = {
        readContext: ar,
        useCallback: Gt,
        useContext: Gt,
        useEffect: Gt,
        useImperativeHandle: Gt,
        useInsertionEffect: Gt,
        useLayoutEffect: Gt,
        useMemo: Gt,
        useReducer: Gt,
        useRef: Gt,
        useState: Gt,
        useDebugValue: Gt,
        useDeferredValue: Gt,
        useTransition: Gt,
        useMutableSource: Gt,
        useSyncExternalStore: Gt,
        useId: Gt,
        unstable_isNewReconciler: !1
    },
    AN = {
        readContext: ar,
        useCallback: function(e, t) {
            return Mr().memoizedState = [e, t === void 0 ? null : t], e
        },
        useContext: ar,
        useEffect: cw,
        useImperativeHandle: function(e, t, n) {
            return n = n != null ? n.concat([e]) : null, uc(4194308, 4, KE.bind(null, t, e), n)
        },
        useLayoutEffect: function(e, t) {
            return uc(4194308, 4, e, t)
        },
        useInsertionEffect: function(e, t) {
            return uc(4, 2, e, t)
        },
        useMemo: function(e, t) {
            var n = Mr();
            return t = t === void 0 ? null : t, e = e(), n.memoizedState = [e, t], e
        },
        useReducer: function(e, t, n) {
            var r = Mr();
            return t = n !== void 0 ? n(t) : t, r.memoizedState = r.baseState = t, e = {
                pending: null,
                interleaved: null,
                lanes: 0,
                dispatch: null,
                lastRenderedReducer: e,
                lastRenderedState: t
            }, r.queue = e, e = e.dispatch = RN.bind(null, mt, e), [r.memoizedState, e]
        },
        useRef: function(e) {
            var t = Mr();
            return e = {
                current: e
            }, t.memoizedState = e
        },
        useState: aw,
        useDebugValue: Fm,
        useDeferredValue: function(e) {
            return Mr().memoizedState = e
        },
        useTransition: function() {
            var e = aw(!1),
                t = e[0];
            return e = TN.bind(null, e[1]), Mr().memoizedState = e, [t, e]
        },
        useMutableSource: function() {},
        useSyncExternalStore: function(e, t, n) {
            var r = mt,
                i = Mr();
            if (pt) {
                if (n === void 0) throw Error(te(407));
                n = n()
            } else {
                if (n = t(), Nt === null) throw Error(te(349));
                $o & 30 || BE(r, t, n)
            }
            i.memoizedState = n;
            var l = {
                value: n,
                getSnapshot: t
            };
            return i.queue = l, cw(HE.bind(null, r, l, e), [e]), r.flags |= 2048, Es(9, UE.bind(null, r, l, n, t), void 0, null), n
        },
        useId: function() {
            var e = Mr(),
                t = Nt.identifierPrefix;
            if (pt) {
                var n = di,
                    r = fi;
                n = (r & ~(1 << 32 - br(r) - 1)).toString(32) + n, t = ":" + t + "R" + n, n = xs++, 0 < n && (t += "H" + n.toString(32)), t += ":"
            } else n = IN++, t = ":" + t + "r" + n.toString(32) + ":";
            return e.memoizedState = t
        },
        unstable_isNewReconciler: !1
    },
    DN = {
        readContext: ar,
        useCallback: YE,
        useContext: ar,
        useEffect: Mm,
        useImperativeHandle: QE,
        useInsertionEffect: GE,
        useLayoutEffect: qE,
        useMemo: XE,
        useReducer: qp,
        useRef: VE,
        useState: function() {
            return qp(Ss)
        },
        useDebugValue: Fm,
        useDeferredValue: function(e) {
            var t = cr();
            return ZE(t, Tt.memoizedState, e)
        },
        useTransition: function() {
            var e = qp(Ss)[0],
                t = cr().memoizedState;
            return [e, t]
        },
        useMutableSource: zE,
        useSyncExternalStore: $E,
        useId: JE,
        unstable_isNewReconciler: !1
    },
    NN = {
        readContext: ar,
        useCallback: YE,
        useContext: ar,
        useEffect: Mm,
        useImperativeHandle: QE,
        useInsertionEffect: GE,
        useLayoutEffect: qE,
        useMemo: XE,
        useReducer: Kp,
        useRef: VE,
        useState: function() {
            return Kp(Ss)
        },
        useDebugValue: Fm,
        useDeferredValue: function(e) {
            var t = cr();
            return Tt === null ? t.memoizedState = e : ZE(t, Tt.memoizedState, e)
        },
        useTransition: function() {
            var e = Kp(Ss)[0],
                t = cr().memoizedState;
            return [e, t]
        },
        useMutableSource: zE,
        useSyncExternalStore: $E,
        useId: JE,
        unstable_isNewReconciler: !1
    };

function Sr(e, t) {
    if (e && e.defaultProps) {
        t = vt({}, t), e = e.defaultProps;
        for (var n in e) t[n] === void 0 && (t[n] = e[n]);
        return t
    }
    return t
}

function cg(e, t, n, r) {
    t = e.memoizedState, n = n(r, t), n = n == null ? t : vt({}, t, n), e.memoizedState = n, e.lanes === 0 && (e.updateQueue.baseState = n)
}
var hf = {
    isMounted: function(e) {
        return (e = e._reactInternals) ? qo(e) === e : !1
    },
    enqueueSetState: function(e, t, n) {
        e = e._reactInternals;
        var r = un(),
            i = Yi(e),
            l = pi(r, i);
        l.payload = t, n != null && (l.callback = n), t = Ki(e, l, i), t !== null && (_r(t, e, i, r), oc(t, e, i))
    },
    enqueueReplaceState: function(e, t, n) {
        e = e._reactInternals;
        var r = un(),
            i = Yi(e),
            l = pi(r, i);
        l.tag = 1, l.payload = t, n != null && (l.callback = n), t = Ki(e, l, i), t !== null && (_r(t, e, i, r), oc(t, e, i))
    },
    enqueueForceUpdate: function(e, t) {
        e = e._reactInternals;
        var n = un(),
            r = Yi(e),
            i = pi(n, r);
        i.tag = 2, t != null && (i.callback = t), t = Ki(e, i, r), t !== null && (_r(t, e, r, n), oc(t, e, r))
    }
};

function fw(e, t, n, r, i, l, s) {
    return e = e.stateNode, typeof e.shouldComponentUpdate == "function" ? e.shouldComponentUpdate(r, l, s) : t.prototype && t.prototype.isPureReactComponent ? !hs(n, r) || !hs(i, l) : !0
}

function rC(e, t, n) {
    var r = !1,
        i = io,
        l = t.contextType;
    return typeof l == "object" && l !== null ? l = ar(l) : (i = xn(t) ? Fo : Zt.current, r = t.contextTypes, l = (r = r != null) ? Hl(e, i) : io), t = new t(n, l), e.memoizedState = t.state !== null && t.state !== void 0 ? t.state : null, t.updater = hf, e.stateNode = t, t._reactInternals = e, r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = i, e.__reactInternalMemoizedMaskedChildContext = l), t
}

function dw(e, t, n, r) {
    e = t.state, typeof t.componentWillReceiveProps == "function" && t.componentWillReceiveProps(n, r), typeof t.UNSAFE_componentWillReceiveProps == "function" && t.UNSAFE_componentWillReceiveProps(n, r), t.state !== e && hf.enqueueReplaceState(t, t.state, null)
}

function fg(e, t, n, r) {
    var i = e.stateNode;
    i.props = n, i.state = e.memoizedState, i.refs = {}, Tm(e);
    var l = t.contextType;
    typeof l == "object" && l !== null ? i.context = ar(l) : (l = xn(t) ? Fo : Zt.current, i.context = Hl(e, l)), i.state = e.memoizedState, l = t.getDerivedStateFromProps, typeof l == "function" && (cg(e, t, l, n), i.state = e.memoizedState), typeof t.getDerivedStateFromProps == "function" || typeof i.getSnapshotBeforeUpdate == "function" || typeof i.UNSAFE_componentWillMount != "function" && typeof i.componentWillMount != "function" || (t = i.state, typeof i.componentWillMount == "function" && i.componentWillMount(), typeof i.UNSAFE_componentWillMount == "function" && i.UNSAFE_componentWillMount(), t !== i.state && hf.enqueueReplaceState(i, i.state, null), Ac(e, n, i, r), i.state = e.memoizedState), typeof i.componentDidMount == "function" && (e.flags |= 4194308)
}

function Gl(e, t) {
    try {
        var n = "",
            r = t;
        do n += s2(r), r = r.return; while (r);
        var i = n
    } catch (l) {
        i = `
Error generating stack: ` + l.message + `
` + l.stack
    }
    return {
        value: e,
        source: t,
        stack: i,
        digest: null
    }
}

function Qp(e, t, n) {
    return {
        value: e,
        source: null,
        stack: n ?? null,
        digest: t ?? null
    }
}

function dg(e, t) {
    try {
        console.error(t.value)
    } catch (n) {
        setTimeout(function() {
            throw n
        })
    }
}
var LN = typeof WeakMap == "function" ? WeakMap : Map;

function iC(e, t, n) {
    n = pi(-1, n), n.tag = 3, n.payload = {
        element: null
    };
    var r = t.value;
    return n.callback = function() {
        Fc || (Fc = !0, Eg = r), dg(e, t)
    }, n
}

function oC(e, t, n) {
    n = pi(-1, n), n.tag = 3;
    var r = e.type.getDerivedStateFromError;
    if (typeof r == "function") {
        var i = t.value;
        n.payload = function() {
            return r(i)
        }, n.callback = function() {
            dg(e, t)
        }
    }
    var l = e.stateNode;
    return l !== null && typeof l.componentDidCatch == "function" && (n.callback = function() {
        dg(e, t), typeof r != "function" && (Qi === null ? Qi = new Set([this]) : Qi.add(this));
        var s = t.stack;
        this.componentDidCatch(t.value, {
            componentStack: s !== null ? s : ""
        })
    }), n
}

function pw(e, t, n) {
    var r = e.pingCache;
    if (r === null) {
        r = e.pingCache = new LN;
        var i = new Set;
        r.set(t, i)
    } else i = r.get(t), i === void 0 && (i = new Set, r.set(t, i));
    i.has(n) || (i.add(n), e = QN.bind(null, e, t, n), t.then(e, e))
}

function hw(e) {
    do {
        var t;
        if ((t = e.tag === 13) && (t = e.memoizedState, t = t !== null ? t.dehydrated !== null : !0), t) return e;
        e = e.return
    } while (e !== null);
    return null
}

function gw(e, t, n, r, i) {
    return e.mode & 1 ? (e.flags |= 65536, e.lanes = i, e) : (e === t ? e.flags |= 65536 : (e.flags |= 128, n.flags |= 131072, n.flags &= -52805, n.tag === 1 && (n.alternate === null ? n.tag = 17 : (t = pi(-1, 1), t.tag = 2, Ki(n, t, 1))), n.lanes |= 1), e)
}
var MN = wi.ReactCurrentOwner,
    vn = !1;

function rn(e, t, n, r) {
    t.child = e === null ? NE(t, null, n, r) : Wl(t, e.child, n, r)
}

function mw(e, t, n, r, i) {
    n = n.render;
    var l = t.ref;
    return Dl(t, i), r = Nm(e, t, n, r, l, i), n = Lm(), e !== null && !vn ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~i, vi(e, t, i)) : (pt && n && Em(t), t.flags |= 1, rn(e, t, r, i), t.child)
}

function vw(e, t, n, r, i) {
    if (e === null) {
        var l = n.type;
        return typeof l == "function" && !Vm(l) && l.defaultProps === void 0 && n.compare === null && n.defaultProps === void 0 ? (t.tag = 15, t.type = l, lC(e, t, l, r, i)) : (e = fc(n.type, null, r, t, t.mode, i), e.ref = t.ref, e.return = t, t.child = e)
    }
    if (l = e.child, !(e.lanes & i)) {
        var s = l.memoizedProps;
        if (n = n.compare, n = n !== null ? n : hs, n(s, r) && e.ref === t.ref) return vi(e, t, i)
    }
    return t.flags |= 1, e = Xi(l, r), e.ref = t.ref, e.return = t, t.child = e
}

function lC(e, t, n, r, i) {
    if (e !== null) {
        var l = e.memoizedProps;
        if (hs(l, r) && e.ref === t.ref)
            if (vn = !1, t.pendingProps = r = l, (e.lanes & i) !== 0) e.flags & 131072 && (vn = !0);
            else return t.lanes = e.lanes, vi(e, t, i)
    }
    return pg(e, t, n, r, i)
}

function uC(e, t, n) {
    var r = t.pendingProps,
        i = r.children,
        l = e !== null ? e.memoizedState : null;
    if (r.mode === "hidden")
        if (!(t.mode & 1)) t.memoizedState = {
            baseLanes: 0,
            cachePool: null,
            transitions: null
        }, it(Il, Dn), Dn |= n;
        else {
            if (!(n & 1073741824)) return e = l !== null ? l.baseLanes | n : n, t.lanes = t.childLanes = 1073741824, t.memoizedState = {
                baseLanes: e,
                cachePool: null,
                transitions: null
            }, t.updateQueue = null, it(Il, Dn), Dn |= e, null;
            t.memoizedState = {
                baseLanes: 0,
                cachePool: null,
                transitions: null
            }, r = l !== null ? l.baseLanes : n, it(Il, Dn), Dn |= r
        }
    else l !== null ? (r = l.baseLanes | n, t.memoizedState = null) : r = n, it(Il, Dn), Dn |= r;
    return rn(e, t, i, n), t.child
}

function sC(e, t) {
    var n = t.ref;
    (e === null && n !== null || e !== null && e.ref !== n) && (t.flags |= 512, t.flags |= 2097152)
}

function pg(e, t, n, r, i) {
    var l = xn(n) ? Fo : Zt.current;
    return l = Hl(t, l), Dl(t, i), n = Nm(e, t, n, r, l, i), r = Lm(), e !== null && !vn ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~i, vi(e, t, i)) : (pt && r && Em(t), t.flags |= 1, rn(e, t, n, i), t.child)
}

function yw(e, t, n, r, i) {
    if (xn(n)) {
        var l = !0;
        Oc(t)
    } else l = !1;
    if (Dl(t, i), t.stateNode === null) sc(e, t), rC(t, n, r), fg(t, n, r, i), r = !0;
    else if (e === null) {
        var s = t.stateNode,
            a = t.memoizedProps;
        s.props = a;
        var f = s.context,
            d = n.contextType;
        typeof d == "object" && d !== null ? d = ar(d) : (d = xn(n) ? Fo : Zt.current, d = Hl(t, d));
        var p = n.getDerivedStateFromProps,
            h = typeof p == "function" || typeof s.getSnapshotBeforeUpdate == "function";
        h || typeof s.UNSAFE_componentWillReceiveProps != "function" && typeof s.componentWillReceiveProps != "function" || (a !== r || f !== d) && dw(t, s, r, d), Mi = !1;
        var v = t.memoizedState;
        s.state = v, Ac(t, r, s, i), f = t.memoizedState, a !== r || v !== f || wn.current || Mi ? (typeof p == "function" && (cg(t, n, p, r), f = t.memoizedState), (a = Mi || fw(t, n, a, r, v, f, d)) ? (h || typeof s.UNSAFE_componentWillMount != "function" && typeof s.componentWillMount != "function" || (typeof s.componentWillMount == "function" && s.componentWillMount(), typeof s.UNSAFE_componentWillMount == "function" && s.UNSAFE_componentWillMount()), typeof s.componentDidMount == "function" && (t.flags |= 4194308)) : (typeof s.componentDidMount == "function" && (t.flags |= 4194308), t.memoizedProps = r, t.memoizedState = f), s.props = r, s.state = f, s.context = d, r = a) : (typeof s.componentDidMount == "function" && (t.flags |= 4194308), r = !1)
    } else {
        s = t.stateNode, ME(e, t), a = t.memoizedProps, d = t.type === t.elementType ? a : Sr(t.type, a), s.props = d, h = t.pendingProps, v = s.context, f = n.contextType, typeof f == "object" && f !== null ? f = ar(f) : (f = xn(n) ? Fo : Zt.current, f = Hl(t, f));
        var m = n.getDerivedStateFromProps;
        (p = typeof m == "function" || typeof s.getSnapshotBeforeUpdate == "function") || typeof s.UNSAFE_componentWillReceiveProps != "function" && typeof s.componentWillReceiveProps != "function" || (a !== h || v !== f) && dw(t, s, r, f), Mi = !1, v = t.memoizedState, s.state = v, Ac(t, r, s, i);
        var E = t.memoizedState;
        a !== h || v !== E || wn.current || Mi ? (typeof m == "function" && (cg(t, n, m, r), E = t.memoizedState), (d = Mi || fw(t, n, d, r, v, E, f) || !1) ? (p || typeof s.UNSAFE_componentWillUpdate != "function" && typeof s.componentWillUpdate != "function" || (typeof s.componentWillUpdate == "function" && s.componentWillUpdate(r, E, f), typeof s.UNSAFE_componentWillUpdate == "function" && s.UNSAFE_componentWillUpdate(r, E, f)), typeof s.componentDidUpdate == "function" && (t.flags |= 4), typeof s.getSnapshotBeforeUpdate == "function" && (t.flags |= 1024)) : (typeof s.componentDidUpdate != "function" || a === e.memoizedProps && v === e.memoizedState || (t.flags |= 4), typeof s.getSnapshotBeforeUpdate != "function" || a === e.memoizedProps && v === e.memoizedState || (t.flags |= 1024), t.memoizedProps = r, t.memoizedState = E), s.props = r, s.state = E, s.context = f, r = d) : (typeof s.componentDidUpdate != "function" || a === e.memoizedProps && v === e.memoizedState || (t.flags |= 4), typeof s.getSnapshotBeforeUpdate != "function" || a === e.memoizedProps && v === e.memoizedState || (t.flags |= 1024), r = !1)
    }
    return hg(e, t, n, r, l, i)
}

function hg(e, t, n, r, i, l) {
    sC(e, t);
    var s = (t.flags & 128) !== 0;
    if (!r && !s) return i && rw(t, n, !1), vi(e, t, l);
    r = t.stateNode, MN.current = t;
    var a = s && typeof n.getDerivedStateFromError != "function" ? null : r.render();
    return t.flags |= 1, e !== null && s ? (t.child = Wl(t, e.child, null, l), t.child = Wl(t, null, a, l)) : rn(e, t, a, l), t.memoizedState = r.state, i && rw(t, n, !0), t.child
}

function aC(e) {
    var t = e.stateNode;
    t.pendingContext ? nw(e, t.pendingContext, t.pendingContext !== t.context) : t.context && nw(e, t.context, !1), Rm(e, t.containerInfo)
}

function ww(e, t, n, r, i) {
    return jl(), km(i), t.flags |= 256, rn(e, t, n, r), t.child
}
var gg = {
    dehydrated: null,
    treeContext: null,
    retryLane: 0
};

function mg(e) {
    return {
        baseLanes: e,
        cachePool: null,
        transitions: null
    }
}

function cC(e, t, n) {
    var r = t.pendingProps,
        i = gt.current,
        l = !1,
        s = (t.flags & 128) !== 0,
        a;
    if ((a = s) || (a = e !== null && e.memoizedState === null ? !1 : (i & 2) !== 0), a ? (l = !0, t.flags &= -129) : (e === null || e.memoizedState !== null) && (i |= 1), it(gt, i & 1), e === null) return sg(t), e = t.memoizedState, e !== null && (e = e.dehydrated, e !== null) ? (t.mode & 1 ? e.data === "$!" ? t.lanes = 8 : t.lanes = 1073741824 : t.lanes = 1, null) : (s = r.children, e = r.fallback, l ? (r = t.mode, l = t.child, s = {
        mode: "hidden",
        children: s
    }, !(r & 1) && l !== null ? (l.childLanes = 0, l.pendingProps = s) : l = vf(s, r, 0, null), e = Lo(e, r, n, null), l.return = t, e.return = t, l.sibling = e, t.child = l, t.child.memoizedState = mg(n), t.memoizedState = gg, e) : zm(t, s));
    if (i = e.memoizedState, i !== null && (a = i.dehydrated, a !== null)) return FN(e, t, s, r, a, i, n);
    if (l) {
        l = r.fallback, s = t.mode, i = e.child, a = i.sibling;
        var f = {
            mode: "hidden",
            children: r.children
        };
        return !(s & 1) && t.child !== i ? (r = t.child, r.childLanes = 0, r.pendingProps = f, t.deletions = null) : (r = Xi(i, f), r.subtreeFlags = i.subtreeFlags & 14680064), a !== null ? l = Xi(a, l) : (l = Lo(l, s, n, null), l.flags |= 2), l.return = t, r.return = t, r.sibling = l, t.child = r, r = l, l = t.child, s = e.child.memoizedState, s = s === null ? mg(n) : {
            baseLanes: s.baseLanes | n,
            cachePool: null,
            transitions: s.transitions
        }, l.memoizedState = s, l.childLanes = e.childLanes & ~n, t.memoizedState = gg, r
    }
    return l = e.child, e = l.sibling, r = Xi(l, {
        mode: "visible",
        children: r.children
    }), !(t.mode & 1) && (r.lanes = n), r.return = t, r.sibling = null, e !== null && (n = t.deletions, n === null ? (t.deletions = [e], t.flags |= 16) : n.push(e)), t.child = r, t.memoizedState = null, r
}

function zm(e, t) {
    return t = vf({
        mode: "visible",
        children: t
    }, e.mode, 0, null), t.return = e, e.child = t
}

function Ua(e, t, n, r) {
    return r !== null && km(r), Wl(t, e.child, null, n), e = zm(t, t.pendingProps.children), e.flags |= 2, t.memoizedState = null, e
}

function FN(e, t, n, r, i, l, s) {
    if (n) return t.flags & 256 ? (t.flags &= -257, r = Qp(Error(te(422))), Ua(e, t, s, r)) : t.memoizedState !== null ? (t.child = e.child, t.flags |= 128, null) : (l = r.fallback, i = t.mode, r = vf({
        mode: "visible",
        children: r.children
    }, i, 0, null), l = Lo(l, i, s, null), l.flags |= 2, r.return = t, l.return = t, r.sibling = l, t.child = r, t.mode & 1 && Wl(t, e.child, null, s), t.child.memoizedState = mg(s), t.memoizedState = gg, l);
    if (!(t.mode & 1)) return Ua(e, t, s, null);
    if (i.data === "$!") {
        if (r = i.nextSibling && i.nextSibling.dataset, r) var a = r.dgst;
        return r = a, l = Error(te(419)), r = Qp(l, r, void 0), Ua(e, t, s, r)
    }
    if (a = (s & e.childLanes) !== 0, vn || a) {
        if (r = Nt, r !== null) {
            switch (s & -s) {
                case 4:
                    i = 2;
                    break;
                case 16:
                    i = 8;
                    break;
                case 64:
                case 128:
                case 256:
                case 512:
                case 1024:
                case 2048:
                case 4096:
                case 8192:
                case 16384:
                case 32768:
                case 65536:
                case 131072:
                case 262144:
                case 524288:
                case 1048576:
                case 2097152:
                case 4194304:
                case 8388608:
                case 16777216:
                case 33554432:
                case 67108864:
                    i = 32;
                    break;
                case 536870912:
                    i = 268435456;
                    break;
                default:
                    i = 0
            }
            i = i & (r.suspendedLanes | s) ? 0 : i, i !== 0 && i !== l.retryLane && (l.retryLane = i, mi(e, i), _r(r, e, i, -1))
        }
        return Wm(), r = Qp(Error(te(421))), Ua(e, t, s, r)
    }
    return i.data === "$?" ? (t.flags |= 128, t.child = e.child, t = YN.bind(null, e), i._reactRetry = t, null) : (e = l.treeContext, Ln = qi(i.nextSibling), Fn = t, pt = !0, Cr = null, e !== null && (rr[ir++] = fi, rr[ir++] = di, rr[ir++] = zo, fi = e.id, di = e.overflow, zo = t), t = zm(t, r.children), t.flags |= 4096, t)
}

function xw(e, t, n) {
    e.lanes |= t;
    var r = e.alternate;
    r !== null && (r.lanes |= t), ag(e.return, t, n)
}

function Yp(e, t, n, r, i) {
    var l = e.memoizedState;
    l === null ? e.memoizedState = {
        isBackwards: t,
        rendering: null,
        renderingStartTime: 0,
        last: r,
        tail: n,
        tailMode: i
    } : (l.isBackwards = t, l.rendering = null, l.renderingStartTime = 0, l.last = r, l.tail = n, l.tailMode = i)
}

function fC(e, t, n) {
    var r = t.pendingProps,
        i = r.revealOrder,
        l = r.tail;
    if (rn(e, t, r.children, n), r = gt.current, r & 2) r = r & 1 | 2, t.flags |= 128;
    else {
        if (e !== null && e.flags & 128) e: for (e = t.child; e !== null;) {
            if (e.tag === 13) e.memoizedState !== null && xw(e, n, t);
            else if (e.tag === 19) xw(e, n, t);
            else if (e.child !== null) {
                e.child.return = e, e = e.child;
                continue
            }
            if (e === t) break e;
            for (; e.sibling === null;) {
                if (e.return === null || e.return === t) break e;
                e = e.return
            }
            e.sibling.return = e.return, e = e.sibling
        }
        r &= 1
    }
    if (it(gt, r), !(t.mode & 1)) t.memoizedState = null;
    else switch (i) {
        case "forwards":
            for (n = t.child, i = null; n !== null;) e = n.alternate, e !== null && Dc(e) === null && (i = n), n = n.sibling;
            n = i, n === null ? (i = t.child, t.child = null) : (i = n.sibling, n.sibling = null), Yp(t, !1, i, n, l);
            break;
        case "backwards":
            for (n = null, i = t.child, t.child = null; i !== null;) {
                if (e = i.alternate, e !== null && Dc(e) === null) {
                    t.child = i;
                    break
                }
                e = i.sibling, i.sibling = n, n = i, i = e
            }
            Yp(t, !0, n, null, l);
            break;
        case "together":
            Yp(t, !1, null, null, void 0);
            break;
        default:
            t.memoizedState = null
    }
    return t.child
}

function sc(e, t) {
    !(t.mode & 1) && e !== null && (e.alternate = null, t.alternate = null, t.flags |= 2)
}

function vi(e, t, n) {
    if (e !== null && (t.dependencies = e.dependencies), Bo |= t.lanes, !(n & t.childLanes)) return null;
    if (e !== null && t.child !== e.child) throw Error(te(153));
    if (t.child !== null) {
        for (e = t.child, n = Xi(e, e.pendingProps), t.child = n, n.return = t; e.sibling !== null;) e = e.sibling, n = n.sibling = Xi(e, e.pendingProps), n.return = t;
        n.sibling = null
    }
    return t.child
}

function zN(e, t, n) {
    switch (t.tag) {
        case 3:
            aC(t), jl();
            break;
        case 5:
            FE(t);
            break;
        case 1:
            xn(t.type) && Oc(t);
            break;
        case 4:
            Rm(t, t.stateNode.containerInfo);
            break;
        case 10:
            var r = t.type._context,
                i = t.memoizedProps.value;
            it(Rc, r._currentValue), r._currentValue = i;
            break;
        case 13:
            if (r = t.memoizedState, r !== null) return r.dehydrated !== null ? (it(gt, gt.current & 1), t.flags |= 128, null) : n & t.child.childLanes ? cC(e, t, n) : (it(gt, gt.current & 1), e = vi(e, t, n), e !== null ? e.sibling : null);
            it(gt, gt.current & 1);
            break;
        case 19:
            if (r = (n & t.childLanes) !== 0, e.flags & 128) {
                if (r) return fC(e, t, n);
                t.flags |= 128
            }
            if (i = t.memoizedState, i !== null && (i.rendering = null, i.tail = null, i.lastEffect = null), it(gt, gt.current), r) break;
            return null;
        case 22:
        case 23:
            return t.lanes = 0, uC(e, t, n)
    }
    return vi(e, t, n)
}
var dC, vg, pC, hC;
dC = function(e, t) {
    for (var n = t.child; n !== null;) {
        if (n.tag === 5 || n.tag === 6) e.appendChild(n.stateNode);
        else if (n.tag !== 4 && n.child !== null) {
            n.child.return = n, n = n.child;
            continue
        }
        if (n === t) break;
        for (; n.sibling === null;) {
            if (n.return === null || n.return === t) return;
            n = n.return
        }
        n.sibling.return = n.return, n = n.sibling
    }
};
vg = function() {};
pC = function(e, t, n, r) {
    var i = e.memoizedProps;
    if (i !== r) {
        e = t.stateNode, Ao(jr.current);
        var l = null;
        switch (n) {
            case "input":
                i = $h(e, i), r = $h(e, r), l = [];
                break;
            case "select":
                i = vt({}, i, {
                    value: void 0
                }), r = vt({}, r, {
                    value: void 0
                }), l = [];
                break;
            case "textarea":
                i = Hh(e, i), r = Hh(e, r), l = [];
                break;
            default:
                typeof i.onClick != "function" && typeof r.onClick == "function" && (e.onclick = bc)
        }
        Wh(n, r);
        var s;
        n = null;
        for (d in i)
            if (!r.hasOwnProperty(d) && i.hasOwnProperty(d) && i[d] != null)
                if (d === "style") {
                    var a = i[d];
                    for (s in a) a.hasOwnProperty(s) && (n || (n = {}), n[s] = "")
                } else d !== "dangerouslySetInnerHTML" && d !== "children" && d !== "suppressContentEditableWarning" && d !== "suppressHydrationWarning" && d !== "autoFocus" && (us.hasOwnProperty(d) ? l || (l = []) : (l = l || []).push(d, null));
        for (d in r) {
            var f = r[d];
            if (a = i?.[d], r.hasOwnProperty(d) && f !== a && (f != null || a != null))
                if (d === "style")
                    if (a) {
                        for (s in a) !a.hasOwnProperty(s) || f && f.hasOwnProperty(s) || (n || (n = {}), n[s] = "");
                        for (s in f) f.hasOwnProperty(s) && a[s] !== f[s] && (n || (n = {}), n[s] = f[s])
                    } else n || (l || (l = []), l.push(d, n)), n = f;
            else d === "dangerouslySetInnerHTML" ? (f = f ? f.__html : void 0, a = a ? a.__html : void 0, f != null && a !== f && (l = l || []).push(d, f)) : d === "children" ? typeof f != "string" && typeof f != "number" || (l = l || []).push(d, "" + f) : d !== "suppressContentEditableWarning" && d !== "suppressHydrationWarning" && (us.hasOwnProperty(d) ? (f != null && d === "onScroll" && st("scroll", e), l || a === f || (l = [])) : (l = l || []).push(d, f))
        }
        n && (l = l || []).push("style", n);
        var d = l;
        (t.updateQueue = d) && (t.flags |= 4)
    }
};
hC = function(e, t, n, r) {
    n !== r && (t.flags |= 4)
};

function Du(e, t) {
    if (!pt) switch (e.tailMode) {
        case "hidden":
            t = e.tail;
            for (var n = null; t !== null;) t.alternate !== null && (n = t), t = t.sibling;
            n === null ? e.tail = null : n.sibling = null;
            break;
        case "collapsed":
            n = e.tail;
            for (var r = null; n !== null;) n.alternate !== null && (r = n), n = n.sibling;
            r === null ? t || e.tail === null ? e.tail = null : e.tail.sibling = null : r.sibling = null
    }
}

function qt(e) {
    var t = e.alternate !== null && e.alternate.child === e.child,
        n = 0,
        r = 0;
    if (t)
        for (var i = e.child; i !== null;) n |= i.lanes | i.childLanes, r |= i.subtreeFlags & 14680064, r |= i.flags & 14680064, i.return = e, i = i.sibling;
    else
        for (i = e.child; i !== null;) n |= i.lanes | i.childLanes, r |= i.subtreeFlags, r |= i.flags, i.return = e, i = i.sibling;
    return e.subtreeFlags |= r, e.childLanes = n, t
}

function $N(e, t, n) {
    var r = t.pendingProps;
    switch (Cm(t), t.tag) {
        case 2:
        case 16:
        case 15:
        case 0:
        case 11:
        case 7:
        case 8:
        case 12:
        case 9:
        case 14:
            return qt(t), null;
        case 1:
            return xn(t.type) && _c(), qt(t), null;
        case 3:
            return r = t.stateNode, Vl(), at(wn), at(Zt), Am(), r.pendingContext && (r.context = r.pendingContext, r.pendingContext = null), (e === null || e.child === null) && ($a(t) ? t.flags |= 4 : e === null || e.memoizedState.isDehydrated && !(t.flags & 256) || (t.flags |= 1024, Cr !== null && (bg(Cr), Cr = null))), vg(e, t), qt(t), null;
        case 5:
            Pm(t);
            var i = Ao(ws.current);
            if (n = t.type, e !== null && t.stateNode != null) pC(e, t, n, r, i), e.ref !== t.ref && (t.flags |= 512, t.flags |= 2097152);
            else {
                if (!r) {
                    if (t.stateNode === null) throw Error(te(166));
                    return qt(t), null
                }
                if (e = Ao(jr.current), $a(t)) {
                    r = t.stateNode, n = t.type;
                    var l = t.memoizedProps;
                    switch (r[zr] = t, r[vs] = l, e = (t.mode & 1) !== 0, n) {
                        case "dialog":
                            st("cancel", r), st("close", r);
                            break;
                        case "iframe":
                        case "object":
                        case "embed":
                            st("load", r);
                            break;
                        case "video":
                        case "audio":
                            for (i = 0; i < Uu.length; i++) st(Uu[i], r);
                            break;
                        case "source":
                            st("error", r);
                            break;
                        case "img":
                        case "image":
                        case "link":
                            st("error", r), st("load", r);
                            break;
                        case "details":
                            st("toggle", r);
                            break;
                        case "input":
                            T1(r, l), st("invalid", r);
                            break;
                        case "select":
                            r._wrapperState = {
                                wasMultiple: !!l.multiple
                            }, st("invalid", r);
                            break;
                        case "textarea":
                            P1(r, l), st("invalid", r)
                    }
                    Wh(n, l), i = null;
                    for (var s in l)
                        if (l.hasOwnProperty(s)) {
                            var a = l[s];
                            s === "children" ? typeof a == "string" ? r.textContent !== a && (l.suppressHydrationWarning !== !0 && za(r.textContent, a, e), i = ["children", a]) : typeof a == "number" && r.textContent !== "" + a && (l.suppressHydrationWarning !== !0 && za(r.textContent, a, e), i = ["children", "" + a]) : us.hasOwnProperty(s) && a != null && s === "onScroll" && st("scroll", r)
                        } switch (n) {
                        case "input":
                            Ra(r), R1(r, l, !0);
                            break;
                        case "textarea":
                            Ra(r), A1(r);
                            break;
                        case "select":
                        case "option":
                            break;
                        default:
                            typeof l.onClick == "function" && (r.onclick = bc)
                    }
                    r = i, t.updateQueue = r, r !== null && (t.flags |= 4)
                } else {
                    s = i.nodeType === 9 ? i : i.ownerDocument, e === "http://www.w3.org/1999/xhtml" && (e = HS(n)), e === "http://www.w3.org/1999/xhtml" ? n === "script" ? (e = s.createElement("div"), e.innerHTML = "<script><\/script>", e = e.removeChild(e.firstChild)) : typeof r.is == "string" ? e = s.createElement(n, {
                        is: r.is
                    }) : (e = s.createElement(n), n === "select" && (s = e, r.multiple ? s.multiple = !0 : r.size && (s.size = r.size))) : e = s.createElementNS(e, n), e[zr] = t, e[vs] = r, dC(e, t, !1, !1), t.stateNode = e;
                    e: {
                        switch (s = Vh(n, r), n) {
                            case "dialog":
                                st("cancel", e), st("close", e), i = r;
                                break;
                            case "iframe":
                            case "object":
                            case "embed":
                                st("load", e), i = r;
                                break;
                            case "video":
                            case "audio":
                                for (i = 0; i < Uu.length; i++) st(Uu[i], e);
                                i = r;
                                break;
                            case "source":
                                st("error", e), i = r;
                                break;
                            case "img":
                            case "image":
                            case "link":
                                st("error", e), st("load", e), i = r;
                                break;
                            case "details":
                                st("toggle", e), i = r;
                                break;
                            case "input":
                                T1(e, r), i = $h(e, r), st("invalid", e);
                                break;
                            case "option":
                                i = r;
                                break;
                            case "select":
                                e._wrapperState = {
                                    wasMultiple: !!r.multiple
                                }, i = vt({}, r, {
                                    value: void 0
                                }), st("invalid", e);
                                break;
                            case "textarea":
                                P1(e, r), i = Hh(e, r), st("invalid", e);
                                break;
                            default:
                                i = r
                        }
                        Wh(n, i),
                        a = i;
                        for (l in a)
                            if (a.hasOwnProperty(l)) {
                                var f = a[l];
                                l === "style" ? VS(e, f) : l === "dangerouslySetInnerHTML" ? (f = f ? f.__html : void 0, f != null && jS(e, f)) : l === "children" ? typeof f == "string" ? (n !== "textarea" || f !== "") && ss(e, f) : typeof f == "number" && ss(e, "" + f) : l !== "suppressContentEditableWarning" && l !== "suppressHydrationWarning" && l !== "autoFocus" && (us.hasOwnProperty(l) ? f != null && l === "onScroll" && st("scroll", e) : f != null && sm(e, l, f, s))
                            } switch (n) {
                            case "input":
                                Ra(e), R1(e, r, !1);
                                break;
                            case "textarea":
                                Ra(e), A1(e);
                                break;
                            case "option":
                                r.value != null && e.setAttribute("value", "" + ro(r.value));
                                break;
                            case "select":
                                e.multiple = !!r.multiple, l = r.value, l != null ? Tl(e, !!r.multiple, l, !1) : r.defaultValue != null && Tl(e, !!r.multiple, r.defaultValue, !0);
                                break;
                            default:
                                typeof i.onClick == "function" && (e.onclick = bc)
                        }
                        switch (n) {
                            case "button":
                            case "input":
                            case "select":
                            case "textarea":
                                r = !!r.autoFocus;
                                break e;
                            case "img":
                                r = !0;
                                break e;
                            default:
                                r = !1
                        }
                    }
                    r && (t.flags |= 4)
                }
                t.ref !== null && (t.flags |= 512, t.flags |= 2097152)
            }
            return qt(t), null;
        case 6:
            if (e && t.stateNode != null) hC(e, t, e.memoizedProps, r);
            else {
                if (typeof r != "string" && t.stateNode === null) throw Error(te(166));
                if (n = Ao(ws.current), Ao(jr.current), $a(t)) {
                    if (r = t.stateNode, n = t.memoizedProps, r[zr] = t, (l = r.nodeValue !== n) && (e = Fn, e !== null)) switch (e.tag) {
                        case 3:
                            za(r.nodeValue, n, (e.mode & 1) !== 0);
                            break;
                        case 5:
                            e.memoizedProps.suppressHydrationWarning !== !0 && za(r.nodeValue, n, (e.mode & 1) !== 0)
                    }
                    l && (t.flags |= 4)
                } else r = (n.nodeType === 9 ? n : n.ownerDocument).createTextNode(r), r[zr] = t, t.stateNode = r
            }
            return qt(t), null;
        case 13:
            if (at(gt), r = t.memoizedState, e === null || e.memoizedState !== null && e.memoizedState.dehydrated !== null) {
                if (pt && Ln !== null && t.mode & 1 && !(t.flags & 128)) AE(), jl(), t.flags |= 98560, l = !1;
                else if (l = $a(t), r !== null && r.dehydrated !== null) {
                    if (e === null) {
                        if (!l) throw Error(te(318));
                        if (l = t.memoizedState, l = l !== null ? l.dehydrated : null, !l) throw Error(te(317));
                        l[zr] = t
                    } else jl(), !(t.flags & 128) && (t.memoizedState = null), t.flags |= 4;
                    qt(t), l = !1
                } else Cr !== null && (bg(Cr), Cr = null), l = !0;
                if (!l) return t.flags & 65536 ? t : null
            }
            return t.flags & 128 ? (t.lanes = n, t) : (r = r !== null, r !== (e !== null && e.memoizedState !== null) && r && (t.child.flags |= 8192, t.mode & 1 && (e === null || gt.current & 1 ? Rt === 0 && (Rt = 3) : Wm())), t.updateQueue !== null && (t.flags |= 4), qt(t), null);
        case 4:
            return Vl(), vg(e, t), e === null && gs(t.stateNode.containerInfo), qt(t), null;
        case 10:
            return Om(t.type._context), qt(t), null;
        case 17:
            return xn(t.type) && _c(), qt(t), null;
        case 19:
            if (at(gt), l = t.memoizedState, l === null) return qt(t), null;
            if (r = (t.flags & 128) !== 0, s = l.rendering, s === null)
                if (r) Du(l, !1);
                else {
                    if (Rt !== 0 || e !== null && e.flags & 128)
                        for (e = t.child; e !== null;) {
                            if (s = Dc(e), s !== null) {
                                for (t.flags |= 128, Du(l, !1), r = s.updateQueue, r !== null && (t.updateQueue = r, t.flags |= 4), t.subtreeFlags = 0, r = n, n = t.child; n !== null;) l = n, e = r, l.flags &= 14680066, s = l.alternate, s === null ? (l.childLanes = 0, l.lanes = e, l.child = null, l.subtreeFlags = 0, l.memoizedProps = null, l.memoizedState = null, l.updateQueue = null, l.dependencies = null, l.stateNode = null) : (l.childLanes = s.childLanes, l.lanes = s.lanes, l.child = s.child, l.subtreeFlags = 0, l.deletions = null, l.memoizedProps = s.memoizedProps, l.memoizedState = s.memoizedState, l.updateQueue = s.updateQueue, l.type = s.type, e = s.dependencies, l.dependencies = e === null ? null : {
                                    lanes: e.lanes,
                                    firstContext: e.firstContext
                                }), n = n.sibling;
                                return it(gt, gt.current & 1 | 2), t.child
                            }
                            e = e.sibling
                        }
                    l.tail !== null && Ct() > ql && (t.flags |= 128, r = !0, Du(l, !1), t.lanes = 4194304)
                }
            else {
                if (!r)
                    if (e = Dc(s), e !== null) {
                        if (t.flags |= 128, r = !0, n = e.updateQueue, n !== null && (t.updateQueue = n, t.flags |= 4), Du(l, !0), l.tail === null && l.tailMode === "hidden" && !s.alternate && !pt) return qt(t), null
                    } else 2 * Ct() - l.renderingStartTime > ql && n !== 1073741824 && (t.flags |= 128, r = !0, Du(l, !1), t.lanes = 4194304);
                l.isBackwards ? (s.sibling = t.child, t.child = s) : (n = l.last, n !== null ? n.sibling = s : t.child = s, l.last = s)
            }
            return l.tail !== null ? (t = l.tail, l.rendering = t, l.tail = t.sibling, l.renderingStartTime = Ct(), t.sibling = null, n = gt.current, it(gt, r ? n & 1 | 2 : n & 1), t) : (qt(t), null);
        case 22:
        case 23:
            return jm(), r = t.memoizedState !== null, e !== null && e.memoizedState !== null !== r && (t.flags |= 8192), r && t.mode & 1 ? Dn & 1073741824 && (qt(t), t.subtreeFlags & 6 && (t.flags |= 8192)) : qt(t), null;
        case 24:
            return null;
        case 25:
            return null
    }
    throw Error(te(156, t.tag))
}

function BN(e, t) {
    switch (Cm(t), t.tag) {
        case 1:
            return xn(t.type) && _c(), e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
        case 3:
            return Vl(), at(wn), at(Zt), Am(), e = t.flags, e & 65536 && !(e & 128) ? (t.flags = e & -65537 | 128, t) : null;
        case 5:
            return Pm(t), null;
        case 13:
            if (at(gt), e = t.memoizedState, e !== null && e.dehydrated !== null) {
                if (t.alternate === null) throw Error(te(340));
                jl()
            }
            return e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
        case 19:
            return at(gt), null;
        case 4:
            return Vl(), null;
        case 10:
            return Om(t.type._context), null;
        case 22:
        case 23:
            return jm(), null;
        case 24:
            return null;
        default:
            return null
    }
}
var Ha = !1,
    Yt = !1,
    UN = typeof WeakSet == "function" ? WeakSet : Set,
    ce = null;

function Ol(e, t) {
    var n = e.ref;
    if (n !== null)
        if (typeof n == "function") try {
            n(null)
        } catch (r) {
            xt(e, t, r)
        } else n.current = null
}

function yg(e, t, n) {
    try {
        n()
    } catch (r) {
        xt(e, t, r)
    }
}
var Sw = !1;

function HN(e, t) {
    if (tg = Ec, e = wE(), Sm(e)) {
        if ("selectionStart" in e) var n = {
            start: e.selectionStart,
            end: e.selectionEnd
        };
        else e: {
            n = (n = e.ownerDocument) && n.defaultView || window;
            var r = n.getSelection && n.getSelection();
            if (r && r.rangeCount !== 0) {
                n = r.anchorNode;
                var i = r.anchorOffset,
                    l = r.focusNode;
                r = r.focusOffset;
                try {
                    n.nodeType, l.nodeType
                } catch {
                    n = null;
                    break e
                }
                var s = 0,
                    a = -1,
                    f = -1,
                    d = 0,
                    p = 0,
                    h = e,
                    v = null;
                t: for (;;) {
                    for (var m; h !== n || i !== 0 && h.nodeType !== 3 || (a = s + i), h !== l || r !== 0 && h.nodeType !== 3 || (f = s + r), h.nodeType === 3 && (s += h.nodeValue.length), (m = h.firstChild) !== null;) v = h, h = m;
                    for (;;) {
                        if (h === e) break t;
                        if (v === n && ++d === i && (a = s), v === l && ++p === r && (f = s), (m = h.nextSibling) !== null) break;
                        h = v, v = h.parentNode
                    }
                    h = m
                }
                n = a === -1 || f === -1 ? null : {
                    start: a,
                    end: f
                }
            } else n = null
        }
        n = n || {
            start: 0,
            end: 0
        }
    } else n = null;
    for (ng = {
            focusedElem: e,
            selectionRange: n
        }, Ec = !1, ce = t; ce !== null;)
        if (t = ce, e = t.child, (t.subtreeFlags & 1028) !== 0 && e !== null) e.return = t, ce = e;
        else
            for (; ce !== null;) {
                t = ce;
                try {
                    var E = t.alternate;
                    if (t.flags & 1024) switch (t.tag) {
                        case 0:
                        case 11:
                        case 15:
                            break;
                        case 1:
                            if (E !== null) {
                                var S = E.memoizedProps,
                                    A = E.memoizedState,
                                    y = t.stateNode,
                                    x = y.getSnapshotBeforeUpdate(t.elementType === t.type ? S : Sr(t.type, S), A);
                                y.__reactInternalSnapshotBeforeUpdate = x
                            }
                            break;
                        case 3:
                            var k = t.stateNode.containerInfo;
                            k.nodeType === 1 ? k.textContent = "" : k.nodeType === 9 && k.documentElement && k.removeChild(k.documentElement);
                            break;
                        case 5:
                        case 6:
                        case 4:
                        case 17:
                            break;
                        default:
                            throw Error(te(163))
                    }
                } catch (I) {
                    xt(t, t.return, I)
                }
                if (e = t.sibling, e !== null) {
                    e.return = t.return, ce = e;
                    break
                }
                ce = t.return
            }
    return E = Sw, Sw = !1, E
}

function Xu(e, t, n) {
    var r = t.updateQueue;
    if (r = r !== null ? r.lastEffect : null, r !== null) {
        var i = r = r.next;
        do {
            if ((i.tag & e) === e) {
                var l = i.destroy;
                i.destroy = void 0, l !== void 0 && yg(t, n, l)
            }
            i = i.next
        } while (i !== r)
    }
}

function gf(e, t) {
    if (t = t.updateQueue, t = t !== null ? t.lastEffect : null, t !== null) {
        var n = t = t.next;
        do {
            if ((n.tag & e) === e) {
                var r = n.create;
                n.destroy = r()
            }
            n = n.next
        } while (n !== t)
    }
}

function wg(e) {
    var t = e.ref;
    if (t !== null) {
        var n = e.stateNode;
        switch (e.tag) {
            case 5:
                e = n;
                break;
            default:
                e = n
        }
        typeof t == "function" ? t(e) : t.current = e
    }
}

function gC(e) {
    var t = e.alternate;
    t !== null && (e.alternate = null, gC(t)), e.child = null, e.deletions = null, e.sibling = null, e.tag === 5 && (t = e.stateNode, t !== null && (delete t[zr], delete t[vs], delete t[og], delete t[kN], delete t[bN])), e.stateNode = null, e.return = null, e.dependencies = null, e.memoizedProps = null, e.memoizedState = null, e.pendingProps = null, e.stateNode = null, e.updateQueue = null
}

function mC(e) {
    return e.tag === 5 || e.tag === 3 || e.tag === 4
}

function Ew(e) {
    e: for (;;) {
        for (; e.sibling === null;) {
            if (e.return === null || mC(e.return)) return null;
            e = e.return
        }
        for (e.sibling.return = e.return, e = e.sibling; e.tag !== 5 && e.tag !== 6 && e.tag !== 18;) {
            if (e.flags & 2 || e.child === null || e.tag === 4) continue e;
            e.child.return = e, e = e.child
        }
        if (!(e.flags & 2)) return e.stateNode
    }
}

function xg(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.nodeType === 8 ? n.parentNode.insertBefore(e, t) : n.insertBefore(e, t) : (n.nodeType === 8 ? (t = n.parentNode, t.insertBefore(e, n)) : (t = n, t.appendChild(e)), n = n._reactRootContainer, n != null || t.onclick !== null || (t.onclick = bc));
    else if (r !== 4 && (e = e.child, e !== null))
        for (xg(e, t, n), e = e.sibling; e !== null;) xg(e, t, n), e = e.sibling
}

function Sg(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.insertBefore(e, t) : n.appendChild(e);
    else if (r !== 4 && (e = e.child, e !== null))
        for (Sg(e, t, n), e = e.sibling; e !== null;) Sg(e, t, n), e = e.sibling
}
var $t = null,
    Er = !1;

function Pi(e, t, n) {
    for (n = n.child; n !== null;) vC(e, t, n), n = n.sibling
}

function vC(e, t, n) {
    if (Hr && typeof Hr.onCommitFiberUnmount == "function") try {
        Hr.onCommitFiberUnmount(uf, n)
    } catch {}
    switch (n.tag) {
        case 5:
            Yt || Ol(n, t);
        case 6:
            var r = $t,
                i = Er;
            $t = null, Pi(e, t, n), $t = r, Er = i, $t !== null && (Er ? (e = $t, n = n.stateNode, e.nodeType === 8 ? e.parentNode.removeChild(n) : e.removeChild(n)) : $t.removeChild(n.stateNode));
            break;
        case 18:
            $t !== null && (Er ? (e = $t, n = n.stateNode, e.nodeType === 8 ? jp(e.parentNode, n) : e.nodeType === 1 && jp(e, n), ds(e)) : jp($t, n.stateNode));
            break;
        case 4:
            r = $t, i = Er, $t = n.stateNode.containerInfo, Er = !0, Pi(e, t, n), $t = r, Er = i;
            break;
        case 0:
        case 11:
        case 14:
        case 15:
            if (!Yt && (r = n.updateQueue, r !== null && (r = r.lastEffect, r !== null))) {
                i = r = r.next;
                do {
                    var l = i,
                        s = l.destroy;
                    l = l.tag, s !== void 0 && (l & 2 || l & 4) && yg(n, t, s), i = i.next
                } while (i !== r)
            }
            Pi(e, t, n);
            break;
        case 1:
            if (!Yt && (Ol(n, t), r = n.stateNode, typeof r.componentWillUnmount == "function")) try {
                r.props = n.memoizedProps, r.state = n.memoizedState, r.componentWillUnmount()
            } catch (a) {
                xt(n, t, a)
            }
            Pi(e, t, n);
            break;
        case 21:
            Pi(e, t, n);
            break;
        case 22:
            n.mode & 1 ? (Yt = (r = Yt) || n.memoizedState !== null, Pi(e, t, n), Yt = r) : Pi(e, t, n);
            break;
        default:
            Pi(e, t, n)
    }
}

function Cw(e) {
    var t = e.updateQueue;
    if (t !== null) {
        e.updateQueue = null;
        var n = e.stateNode;
        n === null && (n = e.stateNode = new UN), t.forEach(function(r) {
            var i = XN.bind(null, e, r);
            n.has(r) || (n.add(r), r.then(i, i))
        })
    }
}

function xr(e, t) {
    var n = t.deletions;
    if (n !== null)
        for (var r = 0; r < n.length; r++) {
            var i = n[r];
            try {
                var l = e,
                    s = t,
                    a = s;
                e: for (; a !== null;) {
                    switch (a.tag) {
                        case 5:
                            $t = a.stateNode, Er = !1;
                            break e;
                        case 3:
                            $t = a.stateNode.containerInfo, Er = !0;
                            break e;
                        case 4:
                            $t = a.stateNode.containerInfo, Er = !0;
                            break e
                    }
                    a = a.return
                }
                if ($t === null) throw Error(te(160));
                vC(l, s, i), $t = null, Er = !1;
                var f = i.alternate;
                f !== null && (f.return = null), i.return = null
            } catch (d) {
                xt(i, t, d)
            }
        }
    if (t.subtreeFlags & 12854)
        for (t = t.child; t !== null;) yC(t, e), t = t.sibling
}

function yC(e, t) {
    var n = e.alternate,
        r = e.flags;
    switch (e.tag) {
        case 0:
        case 11:
        case 14:
        case 15:
            if (xr(t, e), Lr(e), r & 4) {
                try {
                    Xu(3, e, e.return), gf(3, e)
                } catch (S) {
                    xt(e, e.return, S)
                }
                try {
                    Xu(5, e, e.return)
                } catch (S) {
                    xt(e, e.return, S)
                }
            }
            break;
        case 1:
            xr(t, e), Lr(e), r & 512 && n !== null && Ol(n, n.return);
            break;
        case 5:
            if (xr(t, e), Lr(e), r & 512 && n !== null && Ol(n, n.return), e.flags & 32) {
                var i = e.stateNode;
                try {
                    ss(i, "")
                } catch (S) {
                    xt(e, e.return, S)
                }
            }
            if (r & 4 && (i = e.stateNode, i != null)) {
                var l = e.memoizedProps,
                    s = n !== null ? n.memoizedProps : l,
                    a = e.type,
                    f = e.updateQueue;
                if (e.updateQueue = null, f !== null) try {
                    a === "input" && l.type === "radio" && l.name != null && BS(i, l), Vh(a, s);
                    var d = Vh(a, l);
                    for (s = 0; s < f.length; s += 2) {
                        var p = f[s],
                            h = f[s + 1];
                        p === "style" ? VS(i, h) : p === "dangerouslySetInnerHTML" ? jS(i, h) : p === "children" ? ss(i, h) : sm(i, p, h, d)
                    }
                    switch (a) {
                        case "input":
                            Bh(i, l);
                            break;
                        case "textarea":
                            US(i, l);
                            break;
                        case "select":
                            var v = i._wrapperState.wasMultiple;
                            i._wrapperState.wasMultiple = !!l.multiple;
                            var m = l.value;
                            m != null ? Tl(i, !!l.multiple, m, !1) : v !== !!l.multiple && (l.defaultValue != null ? Tl(i, !!l.multiple, l.defaultValue, !0) : Tl(i, !!l.multiple, l.multiple ? [] : "", !1))
                    }
                    i[vs] = l
                } catch (S) {
                    xt(e, e.return, S)
                }
            }
            break;
        case 6:
            if (xr(t, e), Lr(e), r & 4) {
                if (e.stateNode === null) throw Error(te(162));
                i = e.stateNode, l = e.memoizedProps;
                try {
                    i.nodeValue = l
                } catch (S) {
                    xt(e, e.return, S)
                }
            }
            break;
        case 3:
            if (xr(t, e), Lr(e), r & 4 && n !== null && n.memoizedState.isDehydrated) try {
                ds(t.containerInfo)
            } catch (S) {
                xt(e, e.return, S)
            }
            break;
        case 4:
            xr(t, e), Lr(e);
            break;
        case 13:
            xr(t, e), Lr(e), i = e.child, i.flags & 8192 && (l = i.memoizedState !== null, i.stateNode.isHidden = l, !l || i.alternate !== null && i.alternate.memoizedState !== null || (Um = Ct())), r & 4 && Cw(e);
            break;
        case 22:
            if (p = n !== null && n.memoizedState !== null, e.mode & 1 ? (Yt = (d = Yt) || p, xr(t, e), Yt = d) : xr(t, e), Lr(e), r & 8192) {
                if (d = e.memoizedState !== null, (e.stateNode.isHidden = d) && !p && e.mode & 1)
                    for (ce = e, p = e.child; p !== null;) {
                        for (h = ce = p; ce !== null;) {
                            switch (v = ce, m = v.child, v.tag) {
                                case 0:
                                case 11:
                                case 14:
                                case 15:
                                    Xu(4, v, v.return);
                                    break;
                                case 1:
                                    Ol(v, v.return);
                                    var E = v.stateNode;
                                    if (typeof E.componentWillUnmount == "function") {
                                        r = v, n = v.return;
                                        try {
                                            t = r, E.props = t.memoizedProps, E.state = t.memoizedState, E.componentWillUnmount()
                                        } catch (S) {
                                            xt(r, n, S)
                                        }
                                    }
                                    break;
                                case 5:
                                    Ol(v, v.return);
                                    break;
                                case 22:
                                    if (v.memoizedState !== null) {
                                        bw(h);
                                        continue
                                    }
                            }
                            m !== null ? (m.return = v, ce = m) : bw(h)
                        }
                        p = p.sibling
                    }
                e: for (p = null, h = e;;) {
                    if (h.tag === 5) {
                        if (p === null) {
                            p = h;
                            try {
                                i = h.stateNode, d ? (l = i.style, typeof l.setProperty == "function" ? l.setProperty("display", "none", "important") : l.display = "none") : (a = h.stateNode, f = h.memoizedProps.style, s = f != null && f.hasOwnProperty("display") ? f.display : null, a.style.display = WS("display", s))
                            } catch (S) {
                                xt(e, e.return, S)
                            }
                        }
                    } else if (h.tag === 6) {
                        if (p === null) try {
                            h.stateNode.nodeValue = d ? "" : h.memoizedProps
                        } catch (S) {
                            xt(e, e.return, S)
                        }
                    } else if ((h.tag !== 22 && h.tag !== 23 || h.memoizedState === null || h === e) && h.child !== null) {
                        h.child.return = h, h = h.child;
                        continue
                    }
                    if (h === e) break e;
                    for (; h.sibling === null;) {
                        if (h.return === null || h.return === e) break e;
                        p === h && (p = null), h = h.return
                    }
                    p === h && (p = null), h.sibling.return = h.return, h = h.sibling
                }
            }
            break;
        case 19:
            xr(t, e), Lr(e), r & 4 && Cw(e);
            break;
        case 21:
            break;
        default:
            xr(t, e), Lr(e)
    }
}

function Lr(e) {
    var t = e.flags;
    if (t & 2) {
        try {
            e: {
                for (var n = e.return; n !== null;) {
                    if (mC(n)) {
                        var r = n;
                        break e
                    }
                    n = n.return
                }
                throw Error(te(160))
            }
            switch (r.tag) {
                case 5:
                    var i = r.stateNode;
                    r.flags & 32 && (ss(i, ""), r.flags &= -33);
                    var l = Ew(e);
                    Sg(e, l, i);
                    break;
                case 3:
                case 4:
                    var s = r.stateNode.containerInfo,
                        a = Ew(e);
                    xg(e, a, s);
                    break;
                default:
                    throw Error(te(161))
            }
        }
        catch (f) {
            xt(e, e.return, f)
        }
        e.flags &= -3
    }
    t & 4096 && (e.flags &= -4097)
}

function jN(e, t, n) {
    ce = e, wC(e)
}

function wC(e, t, n) {
    for (var r = (e.mode & 1) !== 0; ce !== null;) {
        var i = ce,
            l = i.child;
        if (i.tag === 22 && r) {
            var s = i.memoizedState !== null || Ha;
            if (!s) {
                var a = i.alternate,
                    f = a !== null && a.memoizedState !== null || Yt;
                a = Ha;
                var d = Yt;
                if (Ha = s, (Yt = f) && !d)
                    for (ce = i; ce !== null;) s = ce, f = s.child, s.tag === 22 && s.memoizedState !== null ? _w(i) : f !== null ? (f.return = s, ce = f) : _w(i);
                for (; l !== null;) ce = l, wC(l), l = l.sibling;
                ce = i, Ha = a, Yt = d
            }
            kw(e)
        } else i.subtreeFlags & 8772 && l !== null ? (l.return = i, ce = l) : kw(e)
    }
}

function kw(e) {
    for (; ce !== null;) {
        var t = ce;
        if (t.flags & 8772) {
            var n = t.alternate;
            try {
                if (t.flags & 8772) switch (t.tag) {
                    case 0:
                    case 11:
                    case 15:
                        Yt || gf(5, t);
                        break;
                    case 1:
                        var r = t.stateNode;
                        if (t.flags & 4 && !Yt)
                            if (n === null) r.componentDidMount();
                            else {
                                var i = t.elementType === t.type ? n.memoizedProps : Sr(t.type, n.memoizedProps);
                                r.componentDidUpdate(i, n.memoizedState, r.__reactInternalSnapshotBeforeUpdate)
                            } var l = t.updateQueue;
                        l !== null && sw(t, l, r);
                        break;
                    case 3:
                        var s = t.updateQueue;
                        if (s !== null) {
                            if (n = null, t.child !== null) switch (t.child.tag) {
                                case 5:
                                    n = t.child.stateNode;
                                    break;
                                case 1:
                                    n = t.child.stateNode
                            }
                            sw(t, s, n)
                        }
                        break;
                    case 5:
                        var a = t.stateNode;
                        if (n === null && t.flags & 4) {
                            n = a;
                            var f = t.memoizedProps;
                            switch (t.type) {
                                case "button":
                                case "input":
                                case "select":
                                case "textarea":
                                    f.autoFocus && n.focus();
                                    break;
                                case "img":
                                    f.src && (n.src = f.src)
                            }
                        }
                        break;
                    case 6:
                        break;
                    case 4:
                        break;
                    case 12:
                        break;
                    case 13:
                        if (t.memoizedState === null) {
                            var d = t.alternate;
                            if (d !== null) {
                                var p = d.memoizedState;
                                if (p !== null) {
                                    var h = p.dehydrated;
                                    h !== null && ds(h)
                                }
                            }
                        }
                        break;
                    case 19:
                    case 17:
                    case 21:
                    case 22:
                    case 23:
                    case 25:
                        break;
                    default:
                        throw Error(te(163))
                }
                Yt || t.flags & 512 && wg(t)
            } catch (v) {
                xt(t, t.return, v)
            }
        }
        if (t === e) {
            ce = null;
            break
        }
        if (n = t.sibling, n !== null) {
            n.return = t.return, ce = n;
            break
        }
        ce = t.return
    }
}

function bw(e) {
    for (; ce !== null;) {
        var t = ce;
        if (t === e) {
            ce = null;
            break
        }
        var n = t.sibling;
        if (n !== null) {
            n.return = t.return, ce = n;
            break
        }
        ce = t.return
    }
}

function _w(e) {
    for (; ce !== null;) {
        var t = ce;
        try {
            switch (t.tag) {
                case 0:
                case 11:
                case 15:
                    var n = t.return;
                    try {
                        gf(4, t)
                    } catch (f) {
                        xt(t, n, f)
                    }
                    break;
                case 1:
                    var r = t.stateNode;
                    if (typeof r.componentDidMount == "function") {
                        var i = t.return;
                        try {
                            r.componentDidMount()
                        } catch (f) {
                            xt(t, i, f)
                        }
                    }
                    var l = t.return;
                    try {
                        wg(t)
                    } catch (f) {
                        xt(t, l, f)
                    }
                    break;
                case 5:
                    var s = t.return;
                    try {
                        wg(t)
                    } catch (f) {
                        xt(t, s, f)
                    }
            }
        } catch (f) {
            xt(t, t.return, f)
        }
        if (t === e) {
            ce = null;
            break
        }
        var a = t.sibling;
        if (a !== null) {
            a.return = t.return, ce = a;
            break
        }
        ce = t.return
    }
}
var WN = Math.ceil,
    Mc = wi.ReactCurrentDispatcher,
    $m = wi.ReactCurrentOwner,
    sr = wi.ReactCurrentBatchConfig,
    $e = 0,
    Nt = null,
    _t = null,
    Ut = 0,
    Dn = 0,
    Il = co(0),
    Rt = 0,
    Cs = null,
    Bo = 0,
    mf = 0,
    Bm = 0,
    Zu = null,
    gn = null,
    Um = 0,
    ql = 1 / 0,
    si = null,
    Fc = !1,
    Eg = null,
    Qi = null,
    ja = !1,
    Hi = null,
    zc = 0,
    Ju = 0,
    Cg = null,
    ac = -1,
    cc = 0;

function un() {
    return $e & 6 ? Ct() : ac !== -1 ? ac : ac = Ct()
}

function Yi(e) {
    return e.mode & 1 ? $e & 2 && Ut !== 0 ? Ut & -Ut : ON.transition !== null ? (cc === 0 && (cc = rE()), cc) : (e = Ye, e !== 0 || (e = window.event, e = e === void 0 ? 16 : cE(e.type)), e) : 1
}

function _r(e, t, n, r) {
    if (50 < Ju) throw Ju = 0, Cg = null, Error(te(185));
    Rs(e, n, r), (!($e & 2) || e !== Nt) && (e === Nt && (!($e & 2) && (mf |= n), Rt === 4 && zi(e, Ut)), Sn(e, r), n === 1 && $e === 0 && !(t.mode & 1) && (ql = Ct() + 500, df && fo()))
}

function Sn(e, t) {
    var n = e.callbackNode;
    O2(e, t);
    var r = Sc(e, e === Nt ? Ut : 0);
    if (r === 0) n !== null && L1(n), e.callbackNode = null, e.callbackPriority = 0;
    else if (t = r & -r, e.callbackPriority !== t) {
        if (n != null && L1(n), t === 1) e.tag === 0 ? _N(Ow.bind(null, e)) : TE(Ow.bind(null, e)), EN(function() {
            !($e & 6) && fo()
        }), n = null;
        else {
            switch (iE(r)) {
                case 1:
                    n = pm;
                    break;
                case 4:
                    n = tE;
                    break;
                case 16:
                    n = xc;
                    break;
                case 536870912:
                    n = nE;
                    break;
                default:
                    n = xc
            }
            n = OC(n, xC.bind(null, e))
        }
        e.callbackPriority = t, e.callbackNode = n
    }
}

function xC(e, t) {
    if (ac = -1, cc = 0, $e & 6) throw Error(te(327));
    var n = e.callbackNode;
    if (Nl() && e.callbackNode !== n) return null;
    var r = Sc(e, e === Nt ? Ut : 0);
    if (r === 0) return null;
    if (r & 30 || r & e.expiredLanes || t) t = $c(e, r);
    else {
        t = r;
        var i = $e;
        $e |= 2;
        var l = EC();
        (Nt !== e || Ut !== t) && (si = null, ql = Ct() + 500, No(e, t));
        do try {
            qN();
            break
        } catch (a) {
            SC(e, a)
        }
        while (1);
        _m(), Mc.current = l, $e = i, _t !== null ? t = 0 : (Nt = null, Ut = 0, t = Rt)
    }
    if (t !== 0) {
        if (t === 2 && (i = Yh(e), i !== 0 && (r = i, t = kg(e, i))), t === 1) throw n = Cs, No(e, 0), zi(e, r), Sn(e, Ct()), n;
        if (t === 6) zi(e, r);
        else {
            if (i = e.current.alternate, !(r & 30) && !VN(i) && (t = $c(e, r), t === 2 && (l = Yh(e), l !== 0 && (r = l, t = kg(e, l))), t === 1)) throw n = Cs, No(e, 0), zi(e, r), Sn(e, Ct()), n;
            switch (e.finishedWork = i, e.finishedLanes = r, t) {
                case 0:
                case 1:
                    throw Error(te(345));
                case 2:
                    bo(e, gn, si);
                    break;
                case 3:
                    if (zi(e, r), (r & 130023424) === r && (t = Um + 500 - Ct(), 10 < t)) {
                        if (Sc(e, 0) !== 0) break;
                        if (i = e.suspendedLanes, (i & r) !== r) {
                            un(), e.pingedLanes |= e.suspendedLanes & i;
                            break
                        }
                        e.timeoutHandle = ig(bo.bind(null, e, gn, si), t);
                        break
                    }
                    bo(e, gn, si);
                    break;
                case 4:
                    if (zi(e, r), (r & 4194240) === r) break;
                    for (t = e.eventTimes, i = -1; 0 < r;) {
                        var s = 31 - br(r);
                        l = 1 << s, s = t[s], s > i && (i = s), r &= ~l
                    }
                    if (r = i, r = Ct() - r, r = (120 > r ? 120 : 480 > r ? 480 : 1080 > r ? 1080 : 1920 > r ? 1920 : 3e3 > r ? 3e3 : 4320 > r ? 4320 : 1960 * WN(r / 1960)) - r, 10 < r) {
                        e.timeoutHandle = ig(bo.bind(null, e, gn, si), r);
                        break
                    }
                    bo(e, gn, si);
                    break;
                case 5:
                    bo(e, gn, si);
                    break;
                default:
                    throw Error(te(329))
            }
        }
    }
    return Sn(e, Ct()), e.callbackNode === n ? xC.bind(null, e) : null
}

function kg(e, t) {
    var n = Zu;
    return e.current.memoizedState.isDehydrated && (No(e, t).flags |= 256), e = $c(e, t), e !== 2 && (t = gn, gn = n, t !== null && bg(t)), e
}

function bg(e) {
    gn === null ? gn = e : gn.push.apply(gn, e)
}

function VN(e) {
    for (var t = e;;) {
        if (t.flags & 16384) {
            var n = t.updateQueue;
            if (n !== null && (n = n.stores, n !== null))
                for (var r = 0; r < n.length; r++) {
                    var i = n[r],
                        l = i.getSnapshot;
                    i = i.value;
                    try {
                        if (!Or(l(), i)) return !1
                    } catch {
                        return !1
                    }
                }
        }
        if (n = t.child, t.subtreeFlags & 16384 && n !== null) n.return = t, t = n;
        else {
            if (t === e) break;
            for (; t.sibling === null;) {
                if (t.return === null || t.return === e) return !0;
                t = t.return
            }
            t.sibling.return = t.return, t = t.sibling
        }
    }
    return !0
}

function zi(e, t) {
    for (t &= ~Bm, t &= ~mf, e.suspendedLanes |= t, e.pingedLanes &= ~t, e = e.expirationTimes; 0 < t;) {
        var n = 31 - br(t),
            r = 1 << n;
        e[n] = -1, t &= ~r
    }
}

function Ow(e) {
    if ($e & 6) throw Error(te(327));
    Nl();
    var t = Sc(e, 0);
    if (!(t & 1)) return Sn(e, Ct()), null;
    var n = $c(e, t);
    if (e.tag !== 0 && n === 2) {
        var r = Yh(e);
        r !== 0 && (t = r, n = kg(e, r))
    }
    if (n === 1) throw n = Cs, No(e, 0), zi(e, t), Sn(e, Ct()), n;
    if (n === 6) throw Error(te(345));
    return e.finishedWork = e.current.alternate, e.finishedLanes = t, bo(e, gn, si), Sn(e, Ct()), null
}

function Hm(e, t) {
    var n = $e;
    $e |= 1;
    try {
        return e(t)
    } finally {
        $e = n, $e === 0 && (ql = Ct() + 500, df && fo())
    }
}

function Uo(e) {
    Hi !== null && Hi.tag === 0 && !($e & 6) && Nl();
    var t = $e;
    $e |= 1;
    var n = sr.transition,
        r = Ye;
    try {
        if (sr.transition = null, Ye = 1, e) return e()
    } finally {
        Ye = r, sr.transition = n, $e = t, !($e & 6) && fo()
    }
}

function jm() {
    Dn = Il.current, at(Il)
}

function No(e, t) {
    e.finishedWork = null, e.finishedLanes = 0;
    var n = e.timeoutHandle;
    if (n !== -1 && (e.timeoutHandle = -1, SN(n)), _t !== null)
        for (n = _t.return; n !== null;) {
            var r = n;
            switch (Cm(r), r.tag) {
                case 1:
                    r = r.type.childContextTypes, r != null && _c();
                    break;
                case 3:
                    Vl(), at(wn), at(Zt), Am();
                    break;
                case 5:
                    Pm(r);
                    break;
                case 4:
                    Vl();
                    break;
                case 13:
                    at(gt);
                    break;
                case 19:
                    at(gt);
                    break;
                case 10:
                    Om(r.type._context);
                    break;
                case 22:
                case 23:
                    jm()
            }
            n = n.return
        }
    if (Nt = e, _t = e = Xi(e.current, null), Ut = Dn = t, Rt = 0, Cs = null, Bm = mf = Bo = 0, gn = Zu = null, Po !== null) {
        for (t = 0; t < Po.length; t++)
            if (n = Po[t], r = n.interleaved, r !== null) {
                n.interleaved = null;
                var i = r.next,
                    l = n.pending;
                if (l !== null) {
                    var s = l.next;
                    l.next = i, r.next = s
                }
                n.pending = r
            } Po = null
    }
    return e
}

function SC(e, t) {
    do {
        var n = _t;
        try {
            if (_m(), lc.current = Lc, Nc) {
                for (var r = mt.memoizedState; r !== null;) {
                    var i = r.queue;
                    i !== null && (i.pending = null), r = r.next
                }
                Nc = !1
            }
            if ($o = 0, Dt = Tt = mt = null, Yu = !1, xs = 0, $m.current = null, n === null || n.return === null) {
                Rt = 1, Cs = t, _t = null;
                break
            }
            e: {
                var l = e,
                    s = n.return,
                    a = n,
                    f = t;
                if (t = Ut, a.flags |= 32768, f !== null && typeof f == "object" && typeof f.then == "function") {
                    var d = f,
                        p = a,
                        h = p.tag;
                    if (!(p.mode & 1) && (h === 0 || h === 11 || h === 15)) {
                        var v = p.alternate;
                        v ? (p.updateQueue = v.updateQueue, p.memoizedState = v.memoizedState, p.lanes = v.lanes) : (p.updateQueue = null, p.memoizedState = null)
                    }
                    var m = hw(s);
                    if (m !== null) {
                        m.flags &= -257, gw(m, s, a, l, t), m.mode & 1 && pw(l, d, t), t = m, f = d;
                        var E = t.updateQueue;
                        if (E === null) {
                            var S = new Set;
                            S.add(f), t.updateQueue = S
                        } else E.add(f);
                        break e
                    } else {
                        if (!(t & 1)) {
                            pw(l, d, t), Wm();
                            break e
                        }
                        f = Error(te(426))
                    }
                } else if (pt && a.mode & 1) {
                    var A = hw(s);
                    if (A !== null) {
                        !(A.flags & 65536) && (A.flags |= 256), gw(A, s, a, l, t), km(Gl(f, a));
                        break e
                    }
                }
                l = f = Gl(f, a),
                Rt !== 4 && (Rt = 2),
                Zu === null ? Zu = [l] : Zu.push(l),
                l = s;do {
                    switch (l.tag) {
                        case 3:
                            l.flags |= 65536, t &= -t, l.lanes |= t;
                            var y = iC(l, f, t);
                            uw(l, y);
                            break e;
                        case 1:
                            a = f;
                            var x = l.type,
                                k = l.stateNode;
                            if (!(l.flags & 128) && (typeof x.getDerivedStateFromError == "function" || k !== null && typeof k.componentDidCatch == "function" && (Qi === null || !Qi.has(k)))) {
                                l.flags |= 65536, t &= -t, l.lanes |= t;
                                var I = oC(l, a, t);
                                uw(l, I);
                                break e
                            }
                    }
                    l = l.return
                } while (l !== null)
            }
            kC(n)
        } catch (D) {
            t = D, _t === n && n !== null && (_t = n = n.return);
            continue
        }
        break
    } while (1)
}

function EC() {
    var e = Mc.current;
    return Mc.current = Lc, e === null ? Lc : e
}

function Wm() {
    (Rt === 0 || Rt === 3 || Rt === 2) && (Rt = 4), Nt === null || !(Bo & 268435455) && !(mf & 268435455) || zi(Nt, Ut)
}

function $c(e, t) {
    var n = $e;
    $e |= 2;
    var r = EC();
    (Nt !== e || Ut !== t) && (si = null, No(e, t));
    do try {
        GN();
        break
    } catch (i) {
        SC(e, i)
    }
    while (1);
    if (_m(), $e = n, Mc.current = r, _t !== null) throw Error(te(261));
    return Nt = null, Ut = 0, Rt
}

function GN() {
    for (; _t !== null;) CC(_t)
}

function qN() {
    for (; _t !== null && !y2();) CC(_t)
}

function CC(e) {
    var t = _C(e.alternate, e, Dn);
    e.memoizedProps = e.pendingProps, t === null ? kC(e) : _t = t, $m.current = null
}

function kC(e) {
    var t = e;
    do {
        var n = t.alternate;
        if (e = t.return, t.flags & 32768) {
            if (n = BN(n, t), n !== null) {
                n.flags &= 32767, _t = n;
                return
            }
            if (e !== null) e.flags |= 32768, e.subtreeFlags = 0, e.deletions = null;
            else {
                Rt = 6, _t = null;
                return
            }
        } else if (n = $N(n, t, Dn), n !== null) {
            _t = n;
            return
        }
        if (t = t.sibling, t !== null) {
            _t = t;
            return
        }
        _t = t = e
    } while (t !== null);
    Rt === 0 && (Rt = 5)
}

function bo(e, t, n) {
    var r = Ye,
        i = sr.transition;
    try {
        sr.transition = null, Ye = 1, KN(e, t, n, r)
    } finally {
        sr.transition = i, Ye = r
    }
    return null
}

function KN(e, t, n, r) {
    do Nl(); while (Hi !== null);
    if ($e & 6) throw Error(te(327));
    n = e.finishedWork;
    var i = e.finishedLanes;
    if (n === null) return null;
    if (e.finishedWork = null, e.finishedLanes = 0, n === e.current) throw Error(te(177));
    e.callbackNode = null, e.callbackPriority = 0;
    var l = n.lanes | n.childLanes;
    if (I2(e, l), e === Nt && (_t = Nt = null, Ut = 0), !(n.subtreeFlags & 2064) && !(n.flags & 2064) || ja || (ja = !0, OC(xc, function() {
            return Nl(), null
        })), l = (n.flags & 15990) !== 0, n.subtreeFlags & 15990 || l) {
        l = sr.transition, sr.transition = null;
        var s = Ye;
        Ye = 1;
        var a = $e;
        $e |= 4, $m.current = null, HN(e, n), yC(n, e), hN(ng), Ec = !!tg, ng = tg = null, e.current = n, jN(n), w2(), $e = a, Ye = s, sr.transition = l
    } else e.current = n;
    if (ja && (ja = !1, Hi = e, zc = i), l = e.pendingLanes, l === 0 && (Qi = null), E2(n.stateNode), Sn(e, Ct()), t !== null)
        for (r = e.onRecoverableError, n = 0; n < t.length; n++) i = t[n], r(i.value, {
            componentStack: i.stack,
            digest: i.digest
        });
    if (Fc) throw Fc = !1, e = Eg, Eg = null, e;
    return zc & 1 && e.tag !== 0 && Nl(), l = e.pendingLanes, l & 1 ? e === Cg ? Ju++ : (Ju = 0, Cg = e) : Ju = 0, fo(), null
}

function Nl() {
    if (Hi !== null) {
        var e = iE(zc),
            t = sr.transition,
            n = Ye;
        try {
            if (sr.transition = null, Ye = 16 > e ? 16 : e, Hi === null) var r = !1;
            else {
                if (e = Hi, Hi = null, zc = 0, $e & 6) throw Error(te(331));
                var i = $e;
                for ($e |= 4, ce = e.current; ce !== null;) {
                    var l = ce,
                        s = l.child;
                    if (ce.flags & 16) {
                        var a = l.deletions;
                        if (a !== null) {
                            for (var f = 0; f < a.length; f++) {
                                var d = a[f];
                                for (ce = d; ce !== null;) {
                                    var p = ce;
                                    switch (p.tag) {
                                        case 0:
                                        case 11:
                                        case 15:
                                            Xu(8, p, l)
                                    }
                                    var h = p.child;
                                    if (h !== null) h.return = p, ce = h;
                                    else
                                        for (; ce !== null;) {
                                            p = ce;
                                            var v = p.sibling,
                                                m = p.return;
                                            if (gC(p), p === d) {
                                                ce = null;
                                                break
                                            }
                                            if (v !== null) {
                                                v.return = m, ce = v;
                                                break
                                            }
                                            ce = m
                                        }
                                }
                            }
                            var E = l.alternate;
                            if (E !== null) {
                                var S = E.child;
                                if (S !== null) {
                                    E.child = null;
                                    do {
                                        var A = S.sibling;
                                        S.sibling = null, S = A
                                    } while (S !== null)
                                }
                            }
                            ce = l
                        }
                    }
                    if (l.subtreeFlags & 2064 && s !== null) s.return = l, ce = s;
                    else e: for (; ce !== null;) {
                        if (l = ce, l.flags & 2048) switch (l.tag) {
                            case 0:
                            case 11:
                            case 15:
                                Xu(9, l, l.return)
                        }
                        var y = l.sibling;
                        if (y !== null) {
                            y.return = l.return, ce = y;
                            break e
                        }
                        ce = l.return
                    }
                }
                var x = e.current;
                for (ce = x; ce !== null;) {
                    s = ce;
                    var k = s.child;
                    if (s.subtreeFlags & 2064 && k !== null) k.return = s, ce = k;
                    else e: for (s = x; ce !== null;) {
                        if (a = ce, a.flags & 2048) try {
                            switch (a.tag) {
                                case 0:
                                case 11:
                                case 15:
                                    gf(9, a)
                            }
                        } catch (D) {
                            xt(a, a.return, D)
                        }
                        if (a === s) {
                            ce = null;
                            break e
                        }
                        var I = a.sibling;
                        if (I !== null) {
                            I.return = a.return, ce = I;
                            break e
                        }
                        ce = a.return
                    }
                }
                if ($e = i, fo(), Hr && typeof Hr.onPostCommitFiberRoot == "function") try {
                    Hr.onPostCommitFiberRoot(uf, e)
                } catch {}
                r = !0
            }
            return r
        } finally {
            Ye = n, sr.transition = t
        }
    }
    return !1
}

function Iw(e, t, n) {
    t = Gl(n, t), t = iC(e, t, 1), e = Ki(e, t, 1), t = un(), e !== null && (Rs(e, 1, t), Sn(e, t))
}

function xt(e, t, n) {
    if (e.tag === 3) Iw(e, e, n);
    else
        for (; t !== null;) {
            if (t.tag === 3) {
                Iw(t, e, n);
                break
            } else if (t.tag === 1) {
                var r = t.stateNode;
                if (typeof t.type.getDerivedStateFromError == "function" || typeof r.componentDidCatch == "function" && (Qi === null || !Qi.has(r))) {
                    e = Gl(n, e), e = oC(t, e, 1), t = Ki(t, e, 1), e = un(), t !== null && (Rs(t, 1, e), Sn(t, e));
                    break
                }
            }
            t = t.return
        }
}

function QN(e, t, n) {
    var r = e.pingCache;
    r !== null && r.delete(t), t = un(), e.pingedLanes |= e.suspendedLanes & n, Nt === e && (Ut & n) === n && (Rt === 4 || Rt === 3 && (Ut & 130023424) === Ut && 500 > Ct() - Um ? No(e, 0) : Bm |= n), Sn(e, t)
}

function bC(e, t) {
    t === 0 && (e.mode & 1 ? (t = Da, Da <<= 1, !(Da & 130023424) && (Da = 4194304)) : t = 1);
    var n = un();
    e = mi(e, t), e !== null && (Rs(e, t, n), Sn(e, n))
}

function YN(e) {
    var t = e.memoizedState,
        n = 0;
    t !== null && (n = t.retryLane), bC(e, n)
}

function XN(e, t) {
    var n = 0;
    switch (e.tag) {
        case 13:
            var r = e.stateNode,
                i = e.memoizedState;
            i !== null && (n = i.retryLane);
            break;
        case 19:
            r = e.stateNode;
            break;
        default:
            throw Error(te(314))
    }
    r !== null && r.delete(t), bC(e, n)
}
var _C;
_C = function(e, t, n) {
    if (e !== null)
        if (e.memoizedProps !== t.pendingProps || wn.current) vn = !0;
        else {
            if (!(e.lanes & n) && !(t.flags & 128)) return vn = !1, zN(e, t, n);
            vn = !!(e.flags & 131072)
        }
    else vn = !1, pt && t.flags & 1048576 && RE(t, Tc, t.index);
    switch (t.lanes = 0, t.tag) {
        case 2:
            var r = t.type;
            sc(e, t), e = t.pendingProps;
            var i = Hl(t, Zt.current);
            Dl(t, n), i = Nm(null, t, r, e, i, n);
            var l = Lm();
            return t.flags |= 1, typeof i == "object" && i !== null && typeof i.render == "function" && i.$$typeof === void 0 ? (t.tag = 1, t.memoizedState = null, t.updateQueue = null, xn(r) ? (l = !0, Oc(t)) : l = !1, t.memoizedState = i.state !== null && i.state !== void 0 ? i.state : null, Tm(t), i.updater = hf, t.stateNode = i, i._reactInternals = t, fg(t, r, e, n), t = hg(null, t, r, !0, l, n)) : (t.tag = 0, pt && l && Em(t), rn(null, t, i, n), t = t.child), t;
        case 16:
            r = t.elementType;
            e: {
                switch (sc(e, t), e = t.pendingProps, i = r._init, r = i(r._payload), t.type = r, i = t.tag = JN(r), e = Sr(r, e), i) {
                    case 0:
                        t = pg(null, t, r, e, n);
                        break e;
                    case 1:
                        t = yw(null, t, r, e, n);
                        break e;
                    case 11:
                        t = mw(null, t, r, e, n);
                        break e;
                    case 14:
                        t = vw(null, t, r, Sr(r.type, e), n);
                        break e
                }
                throw Error(te(306, r, ""))
            }
            return t;
        case 0:
            return r = t.type, i = t.pendingProps, i = t.elementType === r ? i : Sr(r, i), pg(e, t, r, i, n);
        case 1:
            return r = t.type, i = t.pendingProps, i = t.elementType === r ? i : Sr(r, i), yw(e, t, r, i, n);
        case 3:
            e: {
                if (aC(t), e === null) throw Error(te(387));r = t.pendingProps,
                l = t.memoizedState,
                i = l.element,
                ME(e, t),
                Ac(t, r, null, n);
                var s = t.memoizedState;
                if (r = s.element, l.isDehydrated)
                    if (l = {
                            element: r,
                            isDehydrated: !1,
                            cache: s.cache,
                            pendingSuspenseBoundaries: s.pendingSuspenseBoundaries,
                            transitions: s.transitions
                        }, t.updateQueue.baseState = l, t.memoizedState = l, t.flags & 256) {
                        i = Gl(Error(te(423)), t), t = ww(e, t, r, n, i);
                        break e
                    } else if (r !== i) {
                    i = Gl(Error(te(424)), t), t = ww(e, t, r, n, i);
                    break e
                } else
                    for (Ln = qi(t.stateNode.containerInfo.firstChild), Fn = t, pt = !0, Cr = null, n = NE(t, null, r, n), t.child = n; n;) n.flags = n.flags & -3 | 4096, n = n.sibling;
                else {
                    if (jl(), r === i) {
                        t = vi(e, t, n);
                        break e
                    }
                    rn(e, t, r, n)
                }
                t = t.child
            }
            return t;
        case 5:
            return FE(t), e === null && sg(t), r = t.type, i = t.pendingProps, l = e !== null ? e.memoizedProps : null, s = i.children, rg(r, i) ? s = null : l !== null && rg(r, l) && (t.flags |= 32), sC(e, t), rn(e, t, s, n), t.child;
        case 6:
            return e === null && sg(t), null;
        case 13:
            return cC(e, t, n);
        case 4:
            return Rm(t, t.stateNode.containerInfo), r = t.pendingProps, e === null ? t.child = Wl(t, null, r, n) : rn(e, t, r, n), t.child;
        case 11:
            return r = t.type, i = t.pendingProps, i = t.elementType === r ? i : Sr(r, i), mw(e, t, r, i, n);
        case 7:
            return rn(e, t, t.pendingProps, n), t.child;
        case 8:
            return rn(e, t, t.pendingProps.children, n), t.child;
        case 12:
            return rn(e, t, t.pendingProps.children, n), t.child;
        case 10:
            e: {
                if (r = t.type._context, i = t.pendingProps, l = t.memoizedProps, s = i.value, it(Rc, r._currentValue), r._currentValue = s, l !== null)
                    if (Or(l.value, s)) {
                        if (l.children === i.children && !wn.current) {
                            t = vi(e, t, n);
                            break e
                        }
                    } else
                        for (l = t.child, l !== null && (l.return = t); l !== null;) {
                            var a = l.dependencies;
                            if (a !== null) {
                                s = l.child;
                                for (var f = a.firstContext; f !== null;) {
                                    if (f.context === r) {
                                        if (l.tag === 1) {
                                            f = pi(-1, n & -n), f.tag = 2;
                                            var d = l.updateQueue;
                                            if (d !== null) {
                                                d = d.shared;
                                                var p = d.pending;
                                                p === null ? f.next = f : (f.next = p.next, p.next = f), d.pending = f
                                            }
                                        }
                                        l.lanes |= n, f = l.alternate, f !== null && (f.lanes |= n), ag(l.return, n, t), a.lanes |= n;
                                        break
                                    }
                                    f = f.next
                                }
                            } else if (l.tag === 10) s = l.type === t.type ? null : l.child;
                            else if (l.tag === 18) {
                                if (s = l.return, s === null) throw Error(te(341));
                                s.lanes |= n, a = s.alternate, a !== null && (a.lanes |= n), ag(s, n, t), s = l.sibling
                            } else s = l.child;
                            if (s !== null) s.return = l;
                            else
                                for (s = l; s !== null;) {
                                    if (s === t) {
                                        s = null;
                                        break
                                    }
                                    if (l = s.sibling, l !== null) {
                                        l.return = s.return, s = l;
                                        break
                                    }
                                    s = s.return
                                }
                            l = s
                        }
                rn(e, t, i.children, n),
                t = t.child
            }
            return t;
        case 9:
            return i = t.type, r = t.pendingProps.children, Dl(t, n), i = ar(i), r = r(i), t.flags |= 1, rn(e, t, r, n), t.child;
        case 14:
            return r = t.type, i = Sr(r, t.pendingProps), i = Sr(r.type, i), vw(e, t, r, i, n);
        case 15:
            return lC(e, t, t.type, t.pendingProps, n);
        case 17:
            return r = t.type, i = t.pendingProps, i = t.elementType === r ? i : Sr(r, i), sc(e, t), t.tag = 1, xn(r) ? (e = !0, Oc(t)) : e = !1, Dl(t, n), rC(t, r, i), fg(t, r, i, n), hg(null, t, r, !0, e, n);
        case 19:
            return fC(e, t, n);
        case 22:
            return uC(e, t, n)
    }
    throw Error(te(156, t.tag))
};

function OC(e, t) {
    return eE(e, t)
}

function ZN(e, t, n, r) {
    this.tag = e, this.key = n, this.sibling = this.child = this.return = this.stateNode = this.type = this.elementType = null, this.index = 0, this.ref = null, this.pendingProps = t, this.dependencies = this.memoizedState = this.updateQueue = this.memoizedProps = null, this.mode = r, this.subtreeFlags = this.flags = 0, this.deletions = null, this.childLanes = this.lanes = 0, this.alternate = null
}

function ur(e, t, n, r) {
    return new ZN(e, t, n, r)
}

function Vm(e) {
    return e = e.prototype, !(!e || !e.isReactComponent)
}

function JN(e) {
    if (typeof e == "function") return Vm(e) ? 1 : 0;
    if (e != null) {
        if (e = e.$$typeof, e === cm) return 11;
        if (e === fm) return 14
    }
    return 2
}

function Xi(e, t) {
    var n = e.alternate;
    return n === null ? (n = ur(e.tag, t, e.key, e.mode), n.elementType = e.elementType, n.type = e.type, n.stateNode = e.stateNode, n.alternate = e, e.alternate = n) : (n.pendingProps = t, n.type = e.type, n.flags = 0, n.subtreeFlags = 0, n.deletions = null), n.flags = e.flags & 14680064, n.childLanes = e.childLanes, n.lanes = e.lanes, n.child = e.child, n.memoizedProps = e.memoizedProps, n.memoizedState = e.memoizedState, n.updateQueue = e.updateQueue, t = e.dependencies, n.dependencies = t === null ? null : {
        lanes: t.lanes,
        firstContext: t.firstContext
    }, n.sibling = e.sibling, n.index = e.index, n.ref = e.ref, n
}

function fc(e, t, n, r, i, l) {
    var s = 2;
    if (r = e, typeof e == "function") Vm(e) && (s = 1);
    else if (typeof e == "string") s = 5;
    else e: switch (e) {
        case yl:
            return Lo(n.children, i, l, t);
        case am:
            s = 8, i |= 8;
            break;
        case Lh:
            return e = ur(12, n, t, i | 2), e.elementType = Lh, e.lanes = l, e;
        case Mh:
            return e = ur(13, n, t, i), e.elementType = Mh, e.lanes = l, e;
        case Fh:
            return e = ur(19, n, t, i), e.elementType = Fh, e.lanes = l, e;
        case FS:
            return vf(n, i, l, t);
        default:
            if (typeof e == "object" && e !== null) switch (e.$$typeof) {
                case LS:
                    s = 10;
                    break e;
                case MS:
                    s = 9;
                    break e;
                case cm:
                    s = 11;
                    break e;
                case fm:
                    s = 14;
                    break e;
                case Li:
                    s = 16, r = null;
                    break e
            }
            throw Error(te(130, e == null ? e : typeof e, ""))
    }
    return t = ur(s, n, t, i), t.elementType = e, t.type = r, t.lanes = l, t
}

function Lo(e, t, n, r) {
    return e = ur(7, e, r, t), e.lanes = n, e
}

function vf(e, t, n, r) {
    return e = ur(22, e, r, t), e.elementType = FS, e.lanes = n, e.stateNode = {
        isHidden: !1
    }, e
}

function Xp(e, t, n) {
    return e = ur(6, e, null, t), e.lanes = n, e
}

function Zp(e, t, n) {
    return t = ur(4, e.children !== null ? e.children : [], e.key, t), t.lanes = n, t.stateNode = {
        containerInfo: e.containerInfo,
        pendingChildren: null,
        implementation: e.implementation
    }, t
}

function eL(e, t, n, r, i) {
    this.tag = t, this.containerInfo = e, this.finishedWork = this.pingCache = this.current = this.pendingChildren = null, this.timeoutHandle = -1, this.callbackNode = this.pendingContext = this.context = null, this.callbackPriority = 0, this.eventTimes = Ap(0), this.expirationTimes = Ap(-1), this.entangledLanes = this.finishedLanes = this.mutableReadLanes = this.expiredLanes = this.pingedLanes = this.suspendedLanes = this.pendingLanes = 0, this.entanglements = Ap(0), this.identifierPrefix = r, this.onRecoverableError = i, this.mutableSourceEagerHydrationData = null
}

function Gm(e, t, n, r, i, l, s, a, f) {
    return e = new eL(e, t, n, a, f), t === 1 ? (t = 1, l === !0 && (t |= 8)) : t = 0, l = ur(3, null, null, t), e.current = l, l.stateNode = e, l.memoizedState = {
        element: r,
        isDehydrated: n,
        cache: null,
        transitions: null,
        pendingSuspenseBoundaries: null
    }, Tm(l), e
}

function tL(e, t, n) {
    var r = 3 < arguments.length && arguments[3] !== void 0 ? arguments[3] : null;
    return {
        $$typeof: vl,
        key: r == null ? null : "" + r,
        children: e,
        containerInfo: t,
        implementation: n
    }
}

function IC(e) {
    if (!e) return io;
    e = e._reactInternals;
    e: {
        if (qo(e) !== e || e.tag !== 1) throw Error(te(170));
        var t = e;do {
            switch (t.tag) {
                case 3:
                    t = t.stateNode.context;
                    break e;
                case 1:
                    if (xn(t.type)) {
                        t = t.stateNode.__reactInternalMemoizedMergedChildContext;
                        break e
                    }
            }
            t = t.return
        } while (t !== null);
        throw Error(te(171))
    }
    if (e.tag === 1) {
        var n = e.type;
        if (xn(n)) return IE(e, n, t)
    }
    return t
}

function TC(e, t, n, r, i, l, s, a, f) {
    return e = Gm(n, r, !0, e, i, l, s, a, f), e.context = IC(null), n = e.current, r = un(), i = Yi(n), l = pi(r, i), l.callback = t ?? null, Ki(n, l, i), e.current.lanes = i, Rs(e, i, r), Sn(e, r), e
}

function yf(e, t, n, r) {
    var i = t.current,
        l = un(),
        s = Yi(i);
    return n = IC(n), t.context === null ? t.context = n : t.pendingContext = n, t = pi(l, s), t.payload = {
        element: e
    }, r = r === void 0 ? null : r, r !== null && (t.callback = r), e = Ki(i, t, s), e !== null && (_r(e, i, s, l), oc(e, i, s)), s
}

function Bc(e) {
    if (e = e.current, !e.child) return null;
    switch (e.child.tag) {
        case 5:
            return e.child.stateNode;
        default:
            return e.child.stateNode
    }
}

function Tw(e, t) {
    if (e = e.memoizedState, e !== null && e.dehydrated !== null) {
        var n = e.retryLane;
        e.retryLane = n !== 0 && n < t ? n : t
    }
}

function qm(e, t) {
    Tw(e, t), (e = e.alternate) && Tw(e, t)
}

function nL() {
    return null
}
var RC = typeof reportError == "function" ? reportError : function(e) {
    console.error(e)
};

function Km(e) {
    this._internalRoot = e
}
wf.prototype.render = Km.prototype.render = function(e) {
    var t = this._internalRoot;
    if (t === null) throw Error(te(409));
    yf(e, t, null, null)
};
wf.prototype.unmount = Km.prototype.unmount = function() {
    var e = this._internalRoot;
    if (e !== null) {
        this._internalRoot = null;
        var t = e.containerInfo;
        Uo(function() {
            yf(null, e, null, null)
        }), t[gi] = null
    }
};

function wf(e) {
    this._internalRoot = e
}
wf.prototype.unstable_scheduleHydration = function(e) {
    if (e) {
        var t = uE();
        e = {
            blockedOn: null,
            target: e,
            priority: t
        };
        for (var n = 0; n < Fi.length && t !== 0 && t < Fi[n].priority; n++);
        Fi.splice(n, 0, e), n === 0 && aE(e)
    }
};

function Qm(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11)
}

function xf(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11 && (e.nodeType !== 8 || e.nodeValue !== " react-mount-point-unstable "))
}

function Rw() {}

function rL(e, t, n, r, i) {
    if (i) {
        if (typeof r == "function") {
            var l = r;
            r = function() {
                var d = Bc(s);
                l.call(d)
            }
        }
        var s = TC(t, r, e, 0, null, !1, !1, "", Rw);
        return e._reactRootContainer = s, e[gi] = s.current, gs(e.nodeType === 8 ? e.parentNode : e), Uo(), s
    }
    for (; i = e.lastChild;) e.removeChild(i);
    if (typeof r == "function") {
        var a = r;
        r = function() {
            var d = Bc(f);
            a.call(d)
        }
    }
    var f = Gm(e, 0, !1, null, null, !1, !1, "", Rw);
    return e._reactRootContainer = f, e[gi] = f.current, gs(e.nodeType === 8 ? e.parentNode : e), Uo(function() {
        yf(t, f, n, r)
    }), f
}

function Sf(e, t, n, r, i) {
    var l = n._reactRootContainer;
    if (l) {
        var s = l;
        if (typeof i == "function") {
            var a = i;
            i = function() {
                var f = Bc(s);
                a.call(f)
            }
        }
        yf(t, s, e, i)
    } else s = rL(n, t, e, i, r);
    return Bc(s)
}
oE = function(e) {
    switch (e.tag) {
        case 3:
            var t = e.stateNode;
            if (t.current.memoizedState.isDehydrated) {
                var n = Bu(t.pendingLanes);
                n !== 0 && (hm(t, n | 1), Sn(t, Ct()), !($e & 6) && (ql = Ct() + 500, fo()))
            }
            break;
        case 13:
            Uo(function() {
                var r = mi(e, 1);
                if (r !== null) {
                    var i = un();
                    _r(r, e, 1, i)
                }
            }), qm(e, 1)
    }
};
gm = function(e) {
    if (e.tag === 13) {
        var t = mi(e, 134217728);
        if (t !== null) {
            var n = un();
            _r(t, e, 134217728, n)
        }
        qm(e, 134217728)
    }
};
lE = function(e) {
    if (e.tag === 13) {
        var t = Yi(e),
            n = mi(e, t);
        if (n !== null) {
            var r = un();
            _r(n, e, t, r)
        }
        qm(e, t)
    }
};
uE = function() {
    return Ye
};
sE = function(e, t) {
    var n = Ye;
    try {
        return Ye = e, t()
    } finally {
        Ye = n
    }
};
qh = function(e, t, n) {
    switch (t) {
        case "input":
            if (Bh(e, n), t = n.name, n.type === "radio" && t != null) {
                for (n = e; n.parentNode;) n = n.parentNode;
                for (n = n.querySelectorAll("input[name=" + JSON.stringify("" + t) + '][type="radio"]'), t = 0; t < n.length; t++) {
                    var r = n[t];
                    if (r !== e && r.form === e.form) {
                        var i = ff(r);
                        if (!i) throw Error(te(90));
                        $S(r), Bh(r, i)
                    }
                }
            }
            break;
        case "textarea":
            US(e, n);
            break;
        case "select":
            t = n.value, t != null && Tl(e, !!n.multiple, t, !1)
    }
};
KS = Hm;
QS = Uo;
var iL = {
        usingClientEntryPoint: !1,
        Events: [As, El, ff, GS, qS, Hm]
    },
    Nu = {
        findFiberByHostInstance: Ro,
        bundleType: 0,
        version: "18.3.1",
        rendererPackageName: "react-dom"
    },
    oL = {
        bundleType: Nu.bundleType,
        version: Nu.version,
        rendererPackageName: Nu.rendererPackageName,
        rendererConfig: Nu.rendererConfig,
        overrideHookState: null,
        overrideHookStateDeletePath: null,
        overrideHookStateRenamePath: null,
        overrideProps: null,
        overridePropsDeletePath: null,
        overridePropsRenamePath: null,
        setErrorHandler: null,
        setSuspenseHandler: null,
        scheduleUpdate: null,
        currentDispatcherRef: wi.ReactCurrentDispatcher,
        findHostInstanceByFiber: function(e) {
            return e = ZS(e), e === null ? null : e.stateNode
        },
        findFiberByHostInstance: Nu.findFiberByHostInstance || nL,
        findHostInstancesForRefresh: null,
        scheduleRefresh: null,
        scheduleRoot: null,
        setRefreshHandler: null,
        getCurrentFiber: null,
        reconcilerVersion: "18.3.1-next-f1338f8080-20240426"
    };
if (typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ < "u") {
    var Wa = __REACT_DEVTOOLS_GLOBAL_HOOK__;
    if (!Wa.isDisabled && Wa.supportsFiber) try {
        uf = Wa.inject(oL), Hr = Wa
    } catch {}
}
jn.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = iL;
jn.createPortal = function(e, t) {
    var n = 2 < arguments.length && arguments[2] !== void 0 ? arguments[2] : null;
    if (!Qm(t)) throw Error(te(200));
    return tL(e, t, null, n)
};
jn.createRoot = function(e, t) {
    if (!Qm(e)) throw Error(te(299));
    var n = !1,
        r = "",
        i = RC;
    return t != null && (t.unstable_strictMode === !0 && (n = !0), t.identifierPrefix !== void 0 && (r = t.identifierPrefix), t.onRecoverableError !== void 0 && (i = t.onRecoverableError)), t = Gm(e, 1, !1, null, null, n, !1, r, i), e[gi] = t.current, gs(e.nodeType === 8 ? e.parentNode : e), new Km(t)
};
jn.findDOMNode = function(e) {
    if (e == null) return null;
    if (e.nodeType === 1) return e;
    var t = e._reactInternals;
    if (t === void 0) throw typeof e.render == "function" ? Error(te(188)) : (e = Object.keys(e).join(","), Error(te(268, e)));
    return e = ZS(t), e = e === null ? null : e.stateNode, e
};
jn.flushSync = function(e) {
    return Uo(e)
};
jn.hydrate = function(e, t, n) {
    if (!xf(t)) throw Error(te(200));
    return Sf(null, e, t, !0, n)
};
jn.hydrateRoot = function(e, t, n) {
    if (!Qm(e)) throw Error(te(405));
    var r = n != null && n.hydratedSources || null,
        i = !1,
        l = "",
        s = RC;
    if (n != null && (n.unstable_strictMode === !0 && (i = !0), n.identifierPrefix !== void 0 && (l = n.identifierPrefix), n.onRecoverableError !== void 0 && (s = n.onRecoverableError)), t = TC(t, null, e, 1, n ?? null, i, !1, l, s), e[gi] = t.current, gs(e), r)
        for (e = 0; e < r.length; e++) n = r[e], i = n._getVersion, i = i(n._source), t.mutableSourceEagerHydrationData == null ? t.mutableSourceEagerHydrationData = [n, i] : t.mutableSourceEagerHydrationData.push(n, i);
    return new wf(t)
};
jn.render = function(e, t, n) {
    if (!xf(t)) throw Error(te(200));
    return Sf(null, e, t, !1, n)
};
jn.unmountComponentAtNode = function(e) {
    if (!xf(e)) throw Error(te(40));
    return e._reactRootContainer ? (Uo(function() {
        Sf(null, null, e, !1, function() {
            e._reactRootContainer = null, e[gi] = null
        })
    }), !0) : !1
};
jn.unstable_batchedUpdates = Hm;
jn.unstable_renderSubtreeIntoContainer = function(e, t, n, r) {
    if (!xf(n)) throw Error(te(200));
    if (e == null || e._reactInternals === void 0) throw Error(te(38));
    return Sf(e, t, n, !1, r)
};
jn.version = "18.3.1-next-f1338f8080-20240426";

function PC() {
    if (!(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ > "u" || typeof __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE != "function")) try {
        __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE(PC)
    } catch (e) {
        console.error(e)
    }
}
PC(), PS.exports = jn;
var iu = PS.exports;
const Va = so(iu);
var AC, Pw = iu;
AC = Pw.createRoot, Pw.hydrateRoot;
var DC = {
        exports: {}
    },
    NC = {};
/**
 * @license React
 * use-sync-external-store-shim.production.js
 *
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var Kl = R;

function lL(e, t) {
    return e === t && (e !== 0 || 1 / e === 1 / t) || e !== e && t !== t
}
var uL = typeof Object.is == "function" ? Object.is : lL,
    sL = Kl.useState,
    aL = Kl.useEffect,
    cL = Kl.useLayoutEffect,
    fL = Kl.useDebugValue;

function dL(e, t) {
    var n = t(),
        r = sL({
            inst: {
                value: n,
                getSnapshot: t
            }
        }),
        i = r[0].inst,
        l = r[1];
    return cL(function() {
        i.value = n, i.getSnapshot = t, Jp(i) && l({
            inst: i
        })
    }, [e, n, t]), aL(function() {
        return Jp(i) && l({
            inst: i
        }), e(function() {
            Jp(i) && l({
                inst: i
            })
        })
    }, [e]), fL(n), n
}

function Jp(e) {
    var t = e.getSnapshot;
    e = e.value;
    try {
        var n = t();
        return !uL(e, n)
    } catch {
        return !0
    }
}

function pL(e, t) {
    return t()
}
var hL = typeof window > "u" || typeof window.document > "u" || typeof window.document.createElement > "u" ? pL : dL;
NC.useSyncExternalStore = Kl.useSyncExternalStore !== void 0 ? Kl.useSyncExternalStore : hL;
DC.exports = NC;
var gL = DC.exports,
    LC = {
        exports: {}
    },
    MC = {};
/**
 * @license React
 * use-sync-external-store-shim/with-selector.production.js
 *
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var Ef = R,
    mL = gL;

function vL(e, t) {
    return e === t && (e !== 0 || 1 / e === 1 / t) || e !== e && t !== t
}
var yL = typeof Object.is == "function" ? Object.is : vL,
    wL = mL.useSyncExternalStore,
    xL = Ef.useRef,
    SL = Ef.useEffect,
    EL = Ef.useMemo,
    CL = Ef.useDebugValue;
MC.useSyncExternalStoreWithSelector = function(e, t, n, r, i) {
    var l = xL(null);
    if (l.current === null) {
        var s = {
            hasValue: !1,
            value: null
        };
        l.current = s
    } else s = l.current;
    l = EL(function() {
        function f(m) {
            if (!d) {
                if (d = !0, p = m, m = r(m), i !== void 0 && s.hasValue) {
                    var E = s.value;
                    if (i(E, m)) return h = E
                }
                return h = m
            }
            if (E = h, yL(p, m)) return E;
            var S = r(m);
            return i !== void 0 && i(E, S) ? (p = m, E) : (p = m, h = S)
        }
        var d = !1,
            p, h, v = n === void 0 ? null : n;
        return [function() {
            return f(t())
        }, v === null ? void 0 : function() {
            return f(v())
        }]
    }, [t, n, r, i]);
    var a = wL(e, l[0], l[1]);
    return SL(function() {
        s.hasValue = !0, s.value = a
    }, [a]), CL(a), a
};
LC.exports = MC;
var kL = LC.exports;

function bL(e) {
    e()
}
let FC = bL;
const _L = e => FC = e,
    OL = () => FC,
    Aw = Symbol.for("react-redux-context"),
    Dw = typeof globalThis < "u" ? globalThis : {};

function IL() {
    var e;
    if (!R.createContext) return {};
    const t = (e = Dw[Aw]) != null ? e : Dw[Aw] = new Map;
    let n = t.get(R.createContext);
    return n || (n = R.createContext(null), t.set(R.createContext, n)), n
}
const oo = IL();

function Ym(e = oo) {
    return function() {
        return R.useContext(e)
    }
}
const zC = Ym(),
    TL = () => {
        throw new Error("uSES not initialized!")
    };
let $C = TL;
const RL = e => {
        $C = e
    },
    PL = (e, t) => e === t;

function AL(e = oo) {
    const t = e === oo ? zC : Ym(e);
    return function(r, i = {}) {
        const {
            equalityFn: l = PL,
            stabilityCheck: s = void 0,
            noopCheck: a = void 0
        } = typeof i == "function" ? {
            equalityFn: i
        } : i, {
            store: f,
            subscription: d,
            getServerState: p,
            stabilityCheck: h,
            noopCheck: v
        } = t();
        R.useRef(!0);
        const m = R.useCallback({
                [r.name](S) {
                    return r(S)
                }
            } [r.name], [r, h, s]),
            E = $C(d.addNestedSub, f.getState, p || f.getState, m, l);
        return R.useDebugValue(E), E
    }
}
const DL = AL();

function Uc() {
    return Uc = Object.assign ? Object.assign.bind() : function(e) {
        for (var t = 1; t < arguments.length; t++) {
            var n = arguments[t];
            for (var r in n)({}).hasOwnProperty.call(n, r) && (e[r] = n[r])
        }
        return e
    }, Uc.apply(null, arguments)
}

function Xm(e, t) {
    if (e == null) return {};
    var n = {};
    for (var r in e)
        if ({}.hasOwnProperty.call(e, r)) {
            if (t.indexOf(r) !== -1) continue;
            n[r] = e[r]
        } return n
}
var BC = {
        exports: {}
    },
    Xe = {};
/** @license React v16.13.1
 * react-is.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var Lt = typeof Symbol == "function" && Symbol.for,
    Zm = Lt ? Symbol.for("react.element") : 60103,
    Jm = Lt ? Symbol.for("react.portal") : 60106,
    Cf = Lt ? Symbol.for("react.fragment") : 60107,
    kf = Lt ? Symbol.for("react.strict_mode") : 60108,
    bf = Lt ? Symbol.for("react.profiler") : 60114,
    _f = Lt ? Symbol.for("react.provider") : 60109,
    Of = Lt ? Symbol.for("react.context") : 60110,
    ev = Lt ? Symbol.for("react.async_mode") : 60111,
    If = Lt ? Symbol.for("react.concurrent_mode") : 60111,
    Tf = Lt ? Symbol.for("react.forward_ref") : 60112,
    Rf = Lt ? Symbol.for("react.suspense") : 60113,
    NL = Lt ? Symbol.for("react.suspense_list") : 60120,
    Pf = Lt ? Symbol.for("react.memo") : 60115,
    Af = Lt ? Symbol.for("react.lazy") : 60116,
    LL = Lt ? Symbol.for("react.block") : 60121,
    ML = Lt ? Symbol.for("react.fundamental") : 60117,
    FL = Lt ? Symbol.for("react.responder") : 60118,
    zL = Lt ? Symbol.for("react.scope") : 60119;

function Vn(e) {
    if (typeof e == "object" && e !== null) {
        var t = e.$$typeof;
        switch (t) {
            case Zm:
                switch (e = e.type, e) {
                    case ev:
                    case If:
                    case Cf:
                    case bf:
                    case kf:
                    case Rf:
                        return e;
                    default:
                        switch (e = e && e.$$typeof, e) {
                            case Of:
                            case Tf:
                            case Af:
                            case Pf:
                            case _f:
                                return e;
                            default:
                                return t
                        }
                }
            case Jm:
                return t
        }
    }
}

function UC(e) {
    return Vn(e) === If
}
Xe.AsyncMode = ev;
Xe.ConcurrentMode = If;
Xe.ContextConsumer = Of;
Xe.ContextProvider = _f;
Xe.Element = Zm;
Xe.ForwardRef = Tf;
Xe.Fragment = Cf;
Xe.Lazy = Af;
Xe.Memo = Pf;
Xe.Portal = Jm;
Xe.Profiler = bf;
Xe.StrictMode = kf;
Xe.Suspense = Rf;
Xe.isAsyncMode = function(e) {
    return UC(e) || Vn(e) === ev
};
Xe.isConcurrentMode = UC;
Xe.isContextConsumer = function(e) {
    return Vn(e) === Of
};
Xe.isContextProvider = function(e) {
    return Vn(e) === _f
};
Xe.isElement = function(e) {
    return typeof e == "object" && e !== null && e.$$typeof === Zm
};
Xe.isForwardRef = function(e) {
    return Vn(e) === Tf
};
Xe.isFragment = function(e) {
    return Vn(e) === Cf
};
Xe.isLazy = function(e) {
    return Vn(e) === Af
};
Xe.isMemo = function(e) {
    return Vn(e) === Pf
};
Xe.isPortal = function(e) {
    return Vn(e) === Jm
};
Xe.isProfiler = function(e) {
    return Vn(e) === bf
};
Xe.isStrictMode = function(e) {
    return Vn(e) === kf
};
Xe.isSuspense = function(e) {
    return Vn(e) === Rf
};
Xe.isValidElementType = function(e) {
    return typeof e == "string" || typeof e == "function" || e === Cf || e === If || e === bf || e === kf || e === Rf || e === NL || typeof e == "object" && e !== null && (e.$$typeof === Af || e.$$typeof === Pf || e.$$typeof === _f || e.$$typeof === Of || e.$$typeof === Tf || e.$$typeof === ML || e.$$typeof === FL || e.$$typeof === zL || e.$$typeof === LL)
};
Xe.typeOf = Vn;
BC.exports = Xe;
var $L = BC.exports,
    HC = $L,
    BL = {
        $$typeof: !0,
        render: !0,
        defaultProps: !0,
        displayName: !0,
        propTypes: !0
    },
    UL = {
        $$typeof: !0,
        compare: !0,
        defaultProps: !0,
        displayName: !0,
        propTypes: !0,
        type: !0
    },
    jC = {};
jC[HC.ForwardRef] = BL;
jC[HC.Memo] = UL;
var Je = {};
/**
 * @license React
 * react-is.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var tv = Symbol.for("react.element"),
    nv = Symbol.for("react.portal"),
    Df = Symbol.for("react.fragment"),
    Nf = Symbol.for("react.strict_mode"),
    Lf = Symbol.for("react.profiler"),
    Mf = Symbol.for("react.provider"),
    Ff = Symbol.for("react.context"),
    HL = Symbol.for("react.server_context"),
    zf = Symbol.for("react.forward_ref"),
    $f = Symbol.for("react.suspense"),
    Bf = Symbol.for("react.suspense_list"),
    Uf = Symbol.for("react.memo"),
    Hf = Symbol.for("react.lazy"),
    jL = Symbol.for("react.offscreen"),
    WC;
WC = Symbol.for("react.module.reference");

function fr(e) {
    if (typeof e == "object" && e !== null) {
        var t = e.$$typeof;
        switch (t) {
            case tv:
                switch (e = e.type, e) {
                    case Df:
                    case Lf:
                    case Nf:
                    case $f:
                    case Bf:
                        return e;
                    default:
                        switch (e = e && e.$$typeof, e) {
                            case HL:
                            case Ff:
                            case zf:
                            case Hf:
                            case Uf:
                            case Mf:
                                return e;
                            default:
                                return t
                        }
                }
            case nv:
                return t
        }
    }
}
Je.ContextConsumer = Ff;
Je.ContextProvider = Mf;
Je.Element = tv;
Je.ForwardRef = zf;
Je.Fragment = Df;
Je.Lazy = Hf;
Je.Memo = Uf;
Je.Portal = nv;
Je.Profiler = Lf;
Je.StrictMode = Nf;
Je.Suspense = $f;
Je.SuspenseList = Bf;
Je.isAsyncMode = function() {
    return !1
};
Je.isConcurrentMode = function() {
    return !1
};
Je.isContextConsumer = function(e) {
    return fr(e) === Ff
};
Je.isContextProvider = function(e) {
    return fr(e) === Mf
};
Je.isElement = function(e) {
    return typeof e == "object" && e !== null && e.$$typeof === tv
};
Je.isForwardRef = function(e) {
    return fr(e) === zf
};
Je.isFragment = function(e) {
    return fr(e) === Df
};
Je.isLazy = function(e) {
    return fr(e) === Hf
};
Je.isMemo = function(e) {
    return fr(e) === Uf
};
Je.isPortal = function(e) {
    return fr(e) === nv
};
Je.isProfiler = function(e) {
    return fr(e) === Lf
};
Je.isStrictMode = function(e) {
    return fr(e) === Nf
};
Je.isSuspense = function(e) {
    return fr(e) === $f
};
Je.isSuspenseList = function(e) {
    return fr(e) === Bf
};
Je.isValidElementType = function(e) {
    return typeof e == "string" || typeof e == "function" || e === Df || e === Lf || e === Nf || e === $f || e === Bf || e === jL || typeof e == "object" && e !== null && (e.$$typeof === Hf || e.$$typeof === Uf || e.$$typeof === Mf || e.$$typeof === Ff || e.$$typeof === zf || e.$$typeof === WC || e.getModuleId !== void 0)
};
Je.typeOf = fr;

function WL() {
    const e = OL();
    let t = null,
        n = null;
    return {
        clear() {
            t = null, n = null
        },
        notify() {
            e(() => {
                let r = t;
                for (; r;) r.callback(), r = r.next
            })
        },
        get() {
            let r = [],
                i = t;
            for (; i;) r.push(i), i = i.next;
            return r
        },
        subscribe(r) {
            let i = !0,
                l = n = {
                    callback: r,
                    next: null,
                    prev: n
                };
            return l.prev ? l.prev.next = l : t = l,
                function() {
                    !i || t === null || (i = !1, l.next ? l.next.prev = l.prev : n = l.prev, l.prev ? l.prev.next = l.next : t = l.next)
                }
        }
    }
}
const Nw = {
    notify() {},
    get: () => []
};

function VL(e, t) {
    let n, r = Nw,
        i = 0,
        l = !1;

    function s(S) {
        p();
        const A = r.subscribe(S);
        let y = !1;
        return () => {
            y || (y = !0, A(), h())
        }
    }

    function a() {
        r.notify()
    }

    function f() {
        E.onStateChange && E.onStateChange()
    }

    function d() {
        return l
    }

    function p() {
        i++, n || (n = t ? t.addNestedSub(f) : e.subscribe(f), r = WL())
    }

    function h() {
        i--, n && i === 0 && (n(), n = void 0, r.clear(), r = Nw)
    }

    function v() {
        l || (l = !0, p())
    }

    function m() {
        l && (l = !1, h())
    }
    const E = {
        addNestedSub: s,
        notifyNestedSubs: a,
        handleChangeWrapper: f,
        isSubscribed: d,
        trySubscribe: v,
        tryUnsubscribe: m,
        getListeners: () => r
    };
    return E
}
const GL = typeof window < "u" && typeof window.document < "u" && typeof window.document.createElement < "u",
    qL = GL ? R.useLayoutEffect : R.useEffect;

function KL({
    store: e,
    context: t,
    children: n,
    serverState: r,
    stabilityCheck: i = "once",
    noopCheck: l = "once"
}) {
    const s = R.useMemo(() => {
            const d = VL(e);
            return {
                store: e,
                subscription: d,
                getServerState: r ? () => r : void 0,
                stabilityCheck: i,
                noopCheck: l
            }
        }, [e, r, i, l]),
        a = R.useMemo(() => e.getState(), [e]);
    qL(() => {
        const {
            subscription: d
        } = s;
        return d.onStateChange = d.notifyNestedSubs, d.trySubscribe(), a !== e.getState() && d.notifyNestedSubs(), () => {
            d.tryUnsubscribe(), d.onStateChange = void 0
        }
    }, [s, a]);
    const f = t || oo;
    return R.createElement(f.Provider, {
        value: s
    }, n)
}

function VC(e = oo) {
    const t = e === oo ? zC : Ym(e);
    return function() {
        const {
            store: r
        } = t();
        return r
    }
}
const QL = VC();

function YL(e = oo) {
    const t = e === oo ? QL : VC(e);
    return function() {
        return t().dispatch
    }
}
const XL = YL();
RL(kL.useSyncExternalStoreWithSelector);
_L(iu.unstable_batchedUpdates);
const GC = R.createContext({
    dragDropManager: void 0
});

function ks(e) {
    "@babel/helpers - typeof";
    return ks = typeof Symbol == "function" && typeof Symbol.iterator == "symbol" ? function(t) {
        return typeof t
    } : function(t) {
        return t && typeof Symbol == "function" && t.constructor === Symbol && t !== Symbol.prototype ? "symbol" : typeof t
    }, ks(e)
}

function ZL(e, t) {
    if (ks(e) != "object" || !e) return e;
    var n = e[Symbol.toPrimitive];
    if (n !== void 0) {
        var r = n.call(e, t || "default");
        if (ks(r) != "object") return r;
        throw new TypeError("@@toPrimitive must return a primitive value.")
    }
    return (t === "string" ? String : Number)(e)
}

function JL(e) {
    var t = ZL(e, "string");
    return ks(t) == "symbol" ? t : t + ""
}

function eM(e, t, n) {
    return (t = JL(t)) in e ? Object.defineProperty(e, t, {
        value: n,
        enumerable: !0,
        configurable: !0,
        writable: !0
    }) : e[t] = n, e
}

function Lw(e, t) {
    var n = Object.keys(e);
    if (Object.getOwnPropertySymbols) {
        var r = Object.getOwnPropertySymbols(e);
        t && (r = r.filter(function(i) {
            return Object.getOwnPropertyDescriptor(e, i).enumerable
        })), n.push.apply(n, r)
    }
    return n
}

function Mw(e) {
    for (var t = 1; t < arguments.length; t++) {
        var n = arguments[t] != null ? arguments[t] : {};
        t % 2 ? Lw(Object(n), !0).forEach(function(r) {
            eM(e, r, n[r])
        }) : Object.getOwnPropertyDescriptors ? Object.defineProperties(e, Object.getOwnPropertyDescriptors(n)) : Lw(Object(n)).forEach(function(r) {
            Object.defineProperty(e, r, Object.getOwnPropertyDescriptor(n, r))
        })
    }
    return e
}

function Kt(e) {
    return "Minified Redux error #" + e + "; visit https://redux.js.org/Errors?code=" + e + " for the full message or use the non-minified dev environment for full errors. "
}
var Fw = function() {
        return typeof Symbol == "function" && Symbol.observable || "@@observable"
    }(),
    eh = function() {
        return Math.random().toString(36).substring(7).split("").join(".")
    },
    Hc = {
        INIT: "@@redux/INIT" + eh(),
        REPLACE: "@@redux/REPLACE" + eh(),
        PROBE_UNKNOWN_ACTION: function() {
            return "@@redux/PROBE_UNKNOWN_ACTION" + eh()
        }
    };

function tM(e) {
    if (typeof e != "object" || e === null) return !1;
    for (var t = e; Object.getPrototypeOf(t) !== null;) t = Object.getPrototypeOf(t);
    return Object.getPrototypeOf(e) === t
}

function rv(e, t, n) {
    var r;
    if (typeof t == "function" && typeof n == "function" || typeof n == "function" && typeof arguments[3] == "function") throw new Error(Kt(0));
    if (typeof t == "function" && typeof n > "u" && (n = t, t = void 0), typeof n < "u") {
        if (typeof n != "function") throw new Error(Kt(1));
        return n(rv)(e, t)
    }
    if (typeof e != "function") throw new Error(Kt(2));
    var i = e,
        l = t,
        s = [],
        a = s,
        f = !1;

    function d() {
        a === s && (a = s.slice())
    }

    function p() {
        if (f) throw new Error(Kt(3));
        return l
    }

    function h(S) {
        if (typeof S != "function") throw new Error(Kt(4));
        if (f) throw new Error(Kt(5));
        var A = !0;
        return d(), a.push(S),
            function() {
                if (A) {
                    if (f) throw new Error(Kt(6));
                    A = !1, d();
                    var x = a.indexOf(S);
                    a.splice(x, 1), s = null
                }
            }
    }

    function v(S) {
        if (!tM(S)) throw new Error(Kt(7));
        if (typeof S.type > "u") throw new Error(Kt(8));
        if (f) throw new Error(Kt(9));
        try {
            f = !0, l = i(l, S)
        } finally {
            f = !1
        }
        for (var A = s = a, y = 0; y < A.length; y++) {
            var x = A[y];
            x()
        }
        return S
    }

    function m(S) {
        if (typeof S != "function") throw new Error(Kt(10));
        i = S, v({
            type: Hc.REPLACE
        })
    }

    function E() {
        var S, A = h;
        return S = {
            subscribe: function(x) {
                if (typeof x != "object" || x === null) throw new Error(Kt(11));

                function k() {
                    x.next && x.next(p())
                }
                k();
                var I = A(k);
                return {
                    unsubscribe: I
                }
            }
        }, S[Fw] = function() {
            return this
        }, S
    }
    return v({
        type: Hc.INIT
    }), r = {
        dispatch: v,
        subscribe: h,
        getState: p,
        replaceReducer: m
    }, r[Fw] = E, r
}

function nM(e) {
    Object.keys(e).forEach(function(t) {
        var n = e[t],
            r = n(void 0, {
                type: Hc.INIT
            });
        if (typeof r > "u") throw new Error(Kt(12));
        if (typeof n(void 0, {
                type: Hc.PROBE_UNKNOWN_ACTION()
            }) > "u") throw new Error(Kt(13))
    })
}

function rM(e) {
    for (var t = Object.keys(e), n = {}, r = 0; r < t.length; r++) {
        var i = t[r];
        typeof e[i] == "function" && (n[i] = e[i])
    }
    var l = Object.keys(n),
        s;
    try {
        nM(n)
    } catch (a) {
        s = a
    }
    return function(f, d) {
        if (f === void 0 && (f = {}), s) throw s;
        for (var p = !1, h = {}, v = 0; v < l.length; v++) {
            var m = l[v],
                E = n[m],
                S = f[m],
                A = E(S, d);
            if (typeof A > "u") throw d && d.type, new Error(Kt(14));
            h[m] = A, p = p || A !== S
        }
        return p = p || l.length !== Object.keys(f).length, p ? h : f
    }
}

function jc() {
    for (var e = arguments.length, t = new Array(e), n = 0; n < e; n++) t[n] = arguments[n];
    return t.length === 0 ? function(r) {
        return r
    } : t.length === 1 ? t[0] : t.reduce(function(r, i) {
        return function() {
            return r(i.apply(void 0, arguments))
        }
    })
}

function iM() {
    for (var e = arguments.length, t = new Array(e), n = 0; n < e; n++) t[n] = arguments[n];
    return function(r) {
        return function() {
            var i = r.apply(void 0, arguments),
                l = function() {
                    throw new Error(Kt(15))
                },
                s = {
                    getState: i.getState,
                    dispatch: function() {
                        return l.apply(void 0, arguments)
                    }
                },
                a = t.map(function(f) {
                    return f(s)
                });
            return l = jc.apply(void 0, a)(i.dispatch), Mw(Mw({}, i), {}, {
                dispatch: l
            })
        }
    }
}

function be(e, t, ...n) {
    if (oM() && t === void 0) throw new Error("invariant requires an error message argument");
    if (!e) {
        let r;
        if (t === void 0) r = new Error("Minified exception occurred; use the non-minified dev environment for the full error message and additional helpful warnings.");
        else {
            let i = 0;
            r = new Error(t.replace(/%s/g, function() {
                return n[i++]
            })), r.name = "Invariant Violation"
        }
        throw r.framesToPop = 1, r
    }
}

function oM() {
    return typeof process < "u" && {}.NODE_ENV === "production"
}

function lM(e, t, n) {
    return t.split(".").reduce((r, i) => r && r[i] ? r[i] : n || null, e)
}

function uM(e, t) {
    return e.filter(n => n !== t)
}

function qC(e) {
    return typeof e == "object"
}

function sM(e, t) {
    const n = new Map,
        r = l => {
            n.set(l, n.has(l) ? n.get(l) + 1 : 1)
        };
    e.forEach(r), t.forEach(r);
    const i = [];
    return n.forEach((l, s) => {
        l === 1 && i.push(s)
    }), i
}

function aM(e, t) {
    return e.filter(n => t.indexOf(n) > -1)
}
const iv = "dnd-core/INIT_COORDS",
    jf = "dnd-core/BEGIN_DRAG",
    ov = "dnd-core/PUBLISH_DRAG_SOURCE",
    Wf = "dnd-core/HOVER",
    Vf = "dnd-core/DROP",
    Gf = "dnd-core/END_DRAG";

function zw(e, t) {
    return {
        type: iv,
        payload: {
            sourceClientOffset: t || null,
            clientOffset: e || null
        }
    }
}
const cM = {
    type: iv,
    payload: {
        clientOffset: null,
        sourceClientOffset: null
    }
};

function fM(e) {
    return function(n = [], r = {
        publishSource: !0
    }) {
        const {
            publishSource: i = !0,
            clientOffset: l,
            getSourceClientOffset: s
        } = r, a = e.getMonitor(), f = e.getRegistry();
        e.dispatch(zw(l)), dM(n, a, f);
        const d = gM(n, a);
        if (d == null) {
            e.dispatch(cM);
            return
        }
        let p = null;
        if (l) {
            if (!s) throw new Error("getSourceClientOffset must be defined");
            pM(s), p = s(d)
        }
        e.dispatch(zw(l, p));
        const v = f.getSource(d).beginDrag(a, d);
        if (v == null) return;
        hM(v), f.pinSource(d);
        const m = f.getSourceType(d);
        return {
            type: jf,
            payload: {
                itemType: m,
                item: v,
                sourceId: d,
                clientOffset: l || null,
                sourceClientOffset: p || null,
                isSourcePublic: !!i
            }
        }
    }
}

function dM(e, t, n) {
    be(!t.isDragging(), "Cannot call beginDrag while dragging."), e.forEach(function(r) {
        be(n.getSource(r), "Expected sourceIds to be registered.")
    })
}

function pM(e) {
    be(typeof e == "function", "When clientOffset is provided, getSourceClientOffset must be a function.")
}

function hM(e) {
    be(qC(e), "Item must be an object.")
}

function gM(e, t) {
    let n = null;
    for (let r = e.length - 1; r >= 0; r--)
        if (t.canDragSource(e[r])) {
            n = e[r];
            break
        } return n
}

function mM(e, t, n) {
    return t in e ? Object.defineProperty(e, t, {
        value: n,
        enumerable: !0,
        configurable: !0,
        writable: !0
    }) : e[t] = n, e
}

function vM(e) {
    for (var t = 1; t < arguments.length; t++) {
        var n = arguments[t] != null ? arguments[t] : {},
            r = Object.keys(n);
        typeof Object.getOwnPropertySymbols == "function" && (r = r.concat(Object.getOwnPropertySymbols(n).filter(function(i) {
            return Object.getOwnPropertyDescriptor(n, i).enumerable
        }))), r.forEach(function(i) {
            mM(e, i, n[i])
        })
    }
    return e
}

function yM(e) {
    return function(n = {}) {
        const r = e.getMonitor(),
            i = e.getRegistry();
        wM(r), EM(r).forEach((s, a) => {
            const f = xM(s, a, i, r),
                d = {
                    type: Vf,
                    payload: {
                        dropResult: vM({}, n, f)
                    }
                };
            e.dispatch(d)
        })
    }
}

function wM(e) {
    be(e.isDragging(), "Cannot call drop while not dragging."), be(!e.didDrop(), "Cannot call drop twice during one drag operation.")
}

function xM(e, t, n, r) {
    const i = n.getTarget(e);
    let l = i ? i.drop(r, e) : void 0;
    return SM(l), typeof l > "u" && (l = t === 0 ? {} : r.getDropResult()), l
}

function SM(e) {
    be(typeof e > "u" || qC(e), "Drop result must either be an object or undefined.")
}

function EM(e) {
    const t = e.getTargetIds().filter(e.canDropOnTarget, e);
    return t.reverse(), t
}

function CM(e) {
    return function() {
        const n = e.getMonitor(),
            r = e.getRegistry();
        kM(n);
        const i = n.getSourceId();
        return i != null && (r.getSource(i, !0).endDrag(n, i), r.unpinSource()), {
            type: Gf
        }
    }
}

function kM(e) {
    be(e.isDragging(), "Cannot call endDrag while not dragging.")
}

function _g(e, t) {
    return t === null ? e === null : Array.isArray(e) ? e.some(n => n === t) : e === t
}

function bM(e) {
    return function(n, {
        clientOffset: r
    } = {}) {
        _M(n);
        const i = n.slice(0),
            l = e.getMonitor(),
            s = e.getRegistry(),
            a = l.getItemType();
        return IM(i, s, a), OM(i, l, s), TM(i, l, s), {
            type: Wf,
            payload: {
                targetIds: i,
                clientOffset: r || null
            }
        }
    }
}

function _M(e) {
    be(Array.isArray(e), "Expected targetIds to be an array.")
}

function OM(e, t, n) {
    be(t.isDragging(), "Cannot call hover while not dragging."), be(!t.didDrop(), "Cannot call hover after drop.");
    for (let r = 0; r < e.length; r++) {
        const i = e[r];
        be(e.lastIndexOf(i) === r, "Expected targetIds to be unique in the passed array.");
        const l = n.getTarget(i);
        be(l, "Expected targetIds to be registered.")
    }
}

function IM(e, t, n) {
    for (let r = e.length - 1; r >= 0; r--) {
        const i = e[r],
            l = t.getTargetType(i);
        _g(l, n) || e.splice(r, 1)
    }
}

function TM(e, t, n) {
    e.forEach(function(r) {
        n.getTarget(r).hover(t, r)
    })
}

function RM(e) {
    return function() {
        if (e.getMonitor().isDragging()) return {
            type: ov
        }
    }
}

function PM(e) {
    return {
        beginDrag: fM(e),
        publishDragSource: RM(e),
        hover: bM(e),
        drop: yM(e),
        endDrag: CM(e)
    }
}
class AM {
    receiveBackend(t) {
        this.backend = t
    }
    getMonitor() {
        return this.monitor
    }
    getBackend() {
        return this.backend
    }
    getRegistry() {
        return this.monitor.registry
    }
    getActions() {
        const t = this,
            {
                dispatch: n
            } = this.store;

        function r(l) {
            return (...s) => {
                const a = l.apply(t, s);
                typeof a < "u" && n(a)
            }
        }
        const i = PM(this);
        return Object.keys(i).reduce((l, s) => {
            const a = i[s];
            return l[s] = r(a), l
        }, {})
    }
    dispatch(t) {
        this.store.dispatch(t)
    }
    constructor(t, n) {
        this.isSetUp = !1, this.handleRefCountChange = () => {
            const r = this.store.getState().refCount > 0;
            this.backend && (r && !this.isSetUp ? (this.backend.setup(), this.isSetUp = !0) : !r && this.isSetUp && (this.backend.teardown(), this.isSetUp = !1))
        }, this.store = t, this.monitor = n, t.subscribe(this.handleRefCountChange)
    }
}

function DM(e, t) {
    return {
        x: e.x + t.x,
        y: e.y + t.y
    }
}

function KC(e, t) {
    return {
        x: e.x - t.x,
        y: e.y - t.y
    }
}

function NM(e) {
    const {
        clientOffset: t,
        initialClientOffset: n,
        initialSourceClientOffset: r
    } = e;
    return !t || !n || !r ? null : KC(DM(t, r), n)
}

function LM(e) {
    const {
        clientOffset: t,
        initialClientOffset: n
    } = e;
    return !t || !n ? null : KC(t, n)
}
const es = [],
    lv = [];
es.__IS_NONE__ = !0;
lv.__IS_ALL__ = !0;

function MM(e, t) {
    return e === es ? !1 : e === lv || typeof t > "u" ? !0 : aM(t, e).length > 0
}
class FM {
    subscribeToStateChange(t, n = {}) {
        const {
            handlerIds: r
        } = n;
        be(typeof t == "function", "listener must be a function."), be(typeof r > "u" || Array.isArray(r), "handlerIds, when specified, must be an array of strings.");
        let i = this.store.getState().stateId;
        const l = () => {
            const s = this.store.getState(),
                a = s.stateId;
            try {
                a === i || a === i + 1 && !MM(s.dirtyHandlerIds, r) || t()
            } finally {
                i = a
            }
        };
        return this.store.subscribe(l)
    }
    subscribeToOffsetChange(t) {
        be(typeof t == "function", "listener must be a function.");
        let n = this.store.getState().dragOffset;
        const r = () => {
            const i = this.store.getState().dragOffset;
            i !== n && (n = i, t())
        };
        return this.store.subscribe(r)
    }
    canDragSource(t) {
        if (!t) return !1;
        const n = this.registry.getSource(t);
        return be(n, `Expected to find a valid source. sourceId=${t}`), this.isDragging() ? !1 : n.canDrag(this, t)
    }
    canDropOnTarget(t) {
        if (!t) return !1;
        const n = this.registry.getTarget(t);
        if (be(n, `Expected to find a valid target. targetId=${t}`), !this.isDragging() || this.didDrop()) return !1;
        const r = this.registry.getTargetType(t),
            i = this.getItemType();
        return _g(r, i) && n.canDrop(this, t)
    }
    isDragging() {
        return !!this.getItemType()
    }
    isDraggingSource(t) {
        if (!t) return !1;
        const n = this.registry.getSource(t, !0);
        if (be(n, `Expected to find a valid source. sourceId=${t}`), !this.isDragging() || !this.isSourcePublic()) return !1;
        const r = this.registry.getSourceType(t),
            i = this.getItemType();
        return r !== i ? !1 : n.isDragging(this, t)
    }
    isOverTarget(t, n = {
        shallow: !1
    }) {
        if (!t) return !1;
        const {
            shallow: r
        } = n;
        if (!this.isDragging()) return !1;
        const i = this.registry.getTargetType(t),
            l = this.getItemType();
        if (l && !_g(i, l)) return !1;
        const s = this.getTargetIds();
        if (!s.length) return !1;
        const a = s.indexOf(t);
        return r ? a === s.length - 1 : a > -1
    }
    getItemType() {
        return this.store.getState().dragOperation.itemType
    }
    getItem() {
        return this.store.getState().dragOperation.item
    }
    getSourceId() {
        return this.store.getState().dragOperation.sourceId
    }
    getTargetIds() {
        return this.store.getState().dragOperation.targetIds
    }
    getDropResult() {
        return this.store.getState().dragOperation.dropResult
    }
    didDrop() {
        return this.store.getState().dragOperation.didDrop
    }
    isSourcePublic() {
        return !!this.store.getState().dragOperation.isSourcePublic
    }
    getInitialClientOffset() {
        return this.store.getState().dragOffset.initialClientOffset
    }
    getInitialSourceClientOffset() {
        return this.store.getState().dragOffset.initialSourceClientOffset
    }
    getClientOffset() {
        return this.store.getState().dragOffset.clientOffset
    }
    getSourceClientOffset() {
        return NM(this.store.getState().dragOffset)
    }
    getDifferenceFromInitialOffset() {
        return LM(this.store.getState().dragOffset)
    }
    constructor(t, n) {
        this.store = t, this.registry = n
    }
}
const $w = typeof global < "u" ? global : self,
    QC = $w.MutationObserver || $w.WebKitMutationObserver;

function YC(e) {
    return function() {
        const n = setTimeout(i, 0),
            r = setInterval(i, 50);

        function i() {
            clearTimeout(n), clearInterval(r), e()
        }
    }
}

function zM(e) {
    let t = 1;
    const n = new QC(e),
        r = document.createTextNode("");
    return n.observe(r, {
            characterData: !0
        }),
        function() {
            t = -t, r.data = t
        }
}
const $M = typeof QC == "function" ? zM : YC;
class BM {
    enqueueTask(t) {
        const {
            queue: n,
            requestFlush: r
        } = this;
        n.length || (r(), this.flushing = !0), n[n.length] = t
    }
    constructor() {
        this.queue = [], this.pendingErrors = [], this.flushing = !1, this.index = 0, this.capacity = 1024, this.flush = () => {
            const {
                queue: t
            } = this;
            for (; this.index < t.length;) {
                const n = this.index;
                if (this.index++, t[n].call(), this.index > this.capacity) {
                    for (let r = 0, i = t.length - this.index; r < i; r++) t[r] = t[r + this.index];
                    t.length -= this.index, this.index = 0
                }
            }
            t.length = 0, this.index = 0, this.flushing = !1
        }, this.registerPendingError = t => {
            this.pendingErrors.push(t), this.requestErrorThrow()
        }, this.requestFlush = $M(this.flush), this.requestErrorThrow = YC(() => {
            if (this.pendingErrors.length) throw this.pendingErrors.shift()
        })
    }
}
class UM {
    call() {
        try {
            this.task && this.task()
        } catch (t) {
            this.onError(t)
        } finally {
            this.task = null, this.release(this)
        }
    }
    constructor(t, n) {
        this.onError = t, this.release = n, this.task = null
    }
}
class HM {
    create(t) {
        const n = this.freeTasks,
            r = n.length ? n.pop() : new UM(this.onError, i => n[n.length] = i);
        return r.task = t, r
    }
    constructor(t) {
        this.onError = t, this.freeTasks = []
    }
}
const XC = new BM,
    jM = new HM(XC.registerPendingError);

function WM(e) {
    XC.enqueueTask(jM.create(e))
}
const uv = "dnd-core/ADD_SOURCE",
    sv = "dnd-core/ADD_TARGET",
    av = "dnd-core/REMOVE_SOURCE",
    qf = "dnd-core/REMOVE_TARGET";

function VM(e) {
    return {
        type: uv,
        payload: {
            sourceId: e
        }
    }
}

function GM(e) {
    return {
        type: sv,
        payload: {
            targetId: e
        }
    }
}

function qM(e) {
    return {
        type: av,
        payload: {
            sourceId: e
        }
    }
}

function KM(e) {
    return {
        type: qf,
        payload: {
            targetId: e
        }
    }
}

function QM(e) {
    be(typeof e.canDrag == "function", "Expected canDrag to be a function."), be(typeof e.beginDrag == "function", "Expected beginDrag to be a function."), be(typeof e.endDrag == "function", "Expected endDrag to be a function.")
}

function YM(e) {
    be(typeof e.canDrop == "function", "Expected canDrop to be a function."), be(typeof e.hover == "function", "Expected hover to be a function."), be(typeof e.drop == "function", "Expected beginDrag to be a function.")
}

function Og(e, t) {
    if (t && Array.isArray(e)) {
        e.forEach(n => Og(n, !1));
        return
    }
    be(typeof e == "string" || typeof e == "symbol", t ? "Type can only be a string, a symbol, or an array of either." : "Type can only be a string or a symbol.")
}
var or;
(function(e) {
    e.SOURCE = "SOURCE", e.TARGET = "TARGET"
})(or || (or = {}));
let XM = 0;

function ZM() {
    return XM++
}

function JM(e) {
    const t = ZM().toString();
    switch (e) {
        case or.SOURCE:
            return `S${t}`;
        case or.TARGET:
            return `T${t}`;
        default:
            throw new Error(`Unknown Handler Role: ${e}`)
    }
}

function Bw(e) {
    switch (e[0]) {
        case "S":
            return or.SOURCE;
        case "T":
            return or.TARGET;
        default:
            throw new Error(`Cannot parse handler ID: ${e}`)
    }
}

function Uw(e, t) {
    const n = e.entries();
    let r = !1;
    do {
        const {
            done: i,
            value: [, l]
        } = n.next();
        if (l === t) return !0;
        r = !!i
    } while (!r);
    return !1
}
class eF {
    addSource(t, n) {
        Og(t), QM(n);
        const r = this.addHandler(or.SOURCE, t, n);
        return this.store.dispatch(VM(r)), r
    }
    addTarget(t, n) {
        Og(t, !0), YM(n);
        const r = this.addHandler(or.TARGET, t, n);
        return this.store.dispatch(GM(r)), r
    }
    containsHandler(t) {
        return Uw(this.dragSources, t) || Uw(this.dropTargets, t)
    }
    getSource(t, n = !1) {
        return be(this.isSourceId(t), "Expected a valid source ID."), n && t === this.pinnedSourceId ? this.pinnedSource : this.dragSources.get(t)
    }
    getTarget(t) {
        return be(this.isTargetId(t), "Expected a valid target ID."), this.dropTargets.get(t)
    }
    getSourceType(t) {
        return be(this.isSourceId(t), "Expected a valid source ID."), this.types.get(t)
    }
    getTargetType(t) {
        return be(this.isTargetId(t), "Expected a valid target ID."), this.types.get(t)
    }
    isSourceId(t) {
        return Bw(t) === or.SOURCE
    }
    isTargetId(t) {
        return Bw(t) === or.TARGET
    }
    removeSource(t) {
        be(this.getSource(t), "Expected an existing source."), this.store.dispatch(qM(t)), WM(() => {
            this.dragSources.delete(t), this.types.delete(t)
        })
    }
    removeTarget(t) {
        be(this.getTarget(t), "Expected an existing target."), this.store.dispatch(KM(t)), this.dropTargets.delete(t), this.types.delete(t)
    }
    pinSource(t) {
        const n = this.getSource(t);
        be(n, "Expected an existing source."), this.pinnedSourceId = t, this.pinnedSource = n
    }
    unpinSource() {
        be(this.pinnedSource, "No source is pinned at the time."), this.pinnedSourceId = null, this.pinnedSource = null
    }
    addHandler(t, n, r) {
        const i = JM(t);
        return this.types.set(i, n), t === or.SOURCE ? this.dragSources.set(i, r) : t === or.TARGET && this.dropTargets.set(i, r), i
    }
    constructor(t) {
        this.types = new Map, this.dragSources = new Map, this.dropTargets = new Map, this.pinnedSourceId = null, this.pinnedSource = null, this.store = t
    }
}
const tF = (e, t) => e === t;

function nF(e, t) {
    return !e && !t ? !0 : !e || !t ? !1 : e.x === t.x && e.y === t.y
}

function rF(e, t, n = tF) {
    if (e.length !== t.length) return !1;
    for (let r = 0; r < e.length; ++r)
        if (!n(e[r], t[r])) return !1;
    return !0
}

function iF(e = es, t) {
    switch (t.type) {
        case Wf:
            break;
        case uv:
        case sv:
        case qf:
        case av:
            return es;
        case jf:
        case ov:
        case Gf:
        case Vf:
        default:
            return lv
    }
    const {
        targetIds: n = [],
        prevTargetIds: r = []
    } = t.payload, i = sM(n, r);
    if (!(i.length > 0 || !rF(n, r))) return es;
    const s = r[r.length - 1],
        a = n[n.length - 1];
    return s !== a && (s && i.push(s), a && i.push(a)), i
}

function oF(e, t, n) {
    return t in e ? Object.defineProperty(e, t, {
        value: n,
        enumerable: !0,
        configurable: !0,
        writable: !0
    }) : e[t] = n, e
}

function lF(e) {
    for (var t = 1; t < arguments.length; t++) {
        var n = arguments[t] != null ? arguments[t] : {},
            r = Object.keys(n);
        typeof Object.getOwnPropertySymbols == "function" && (r = r.concat(Object.getOwnPropertySymbols(n).filter(function(i) {
            return Object.getOwnPropertyDescriptor(n, i).enumerable
        }))), r.forEach(function(i) {
            oF(e, i, n[i])
        })
    }
    return e
}
const Hw = {
    initialSourceClientOffset: null,
    initialClientOffset: null,
    clientOffset: null
};

function uF(e = Hw, t) {
    const {
        payload: n
    } = t;
    switch (t.type) {
        case iv:
        case jf:
            return {
                initialSourceClientOffset: n.sourceClientOffset, initialClientOffset: n.clientOffset, clientOffset: n.clientOffset
            };
        case Wf:
            return nF(e.clientOffset, n.clientOffset) ? e : lF({}, e, {
                clientOffset: n.clientOffset
            });
        case Gf:
        case Vf:
            return Hw;
        default:
            return e
    }
}

function sF(e, t, n) {
    return t in e ? Object.defineProperty(e, t, {
        value: n,
        enumerable: !0,
        configurable: !0,
        writable: !0
    }) : e[t] = n, e
}

function dl(e) {
    for (var t = 1; t < arguments.length; t++) {
        var n = arguments[t] != null ? arguments[t] : {},
            r = Object.keys(n);
        typeof Object.getOwnPropertySymbols == "function" && (r = r.concat(Object.getOwnPropertySymbols(n).filter(function(i) {
            return Object.getOwnPropertyDescriptor(n, i).enumerable
        }))), r.forEach(function(i) {
            sF(e, i, n[i])
        })
    }
    return e
}
const aF = {
    itemType: null,
    item: null,
    sourceId: null,
    targetIds: [],
    dropResult: null,
    didDrop: !1,
    isSourcePublic: null
};

function cF(e = aF, t) {
    const {
        payload: n
    } = t;
    switch (t.type) {
        case jf:
            return dl({}, e, {
                itemType: n.itemType,
                item: n.item,
                sourceId: n.sourceId,
                isSourcePublic: n.isSourcePublic,
                dropResult: null,
                didDrop: !1
            });
        case ov:
            return dl({}, e, {
                isSourcePublic: !0
            });
        case Wf:
            return dl({}, e, {
                targetIds: n.targetIds
            });
        case qf:
            return e.targetIds.indexOf(n.targetId) === -1 ? e : dl({}, e, {
                targetIds: uM(e.targetIds, n.targetId)
            });
        case Vf:
            return dl({}, e, {
                dropResult: n.dropResult,
                didDrop: !0,
                targetIds: []
            });
        case Gf:
            return dl({}, e, {
                itemType: null,
                item: null,
                sourceId: null,
                dropResult: null,
                didDrop: !1,
                isSourcePublic: null,
                targetIds: []
            });
        default:
            return e
    }
}

function fF(e = 0, t) {
    switch (t.type) {
        case uv:
        case sv:
            return e + 1;
        case av:
        case qf:
            return e - 1;
        default:
            return e
    }
}

function dF(e = 0) {
    return e + 1
}

function pF(e, t, n) {
    return t in e ? Object.defineProperty(e, t, {
        value: n,
        enumerable: !0,
        configurable: !0,
        writable: !0
    }) : e[t] = n, e
}

function hF(e) {
    for (var t = 1; t < arguments.length; t++) {
        var n = arguments[t] != null ? arguments[t] : {},
            r = Object.keys(n);
        typeof Object.getOwnPropertySymbols == "function" && (r = r.concat(Object.getOwnPropertySymbols(n).filter(function(i) {
            return Object.getOwnPropertyDescriptor(n, i).enumerable
        }))), r.forEach(function(i) {
            pF(e, i, n[i])
        })
    }
    return e
}

function gF(e = {}, t) {
    return {
        dirtyHandlerIds: iF(e.dirtyHandlerIds, {
            type: t.type,
            payload: hF({}, t.payload, {
                prevTargetIds: lM(e, "dragOperation.targetIds", [])
            })
        }),
        dragOffset: uF(e.dragOffset, t),
        refCount: fF(e.refCount, t),
        dragOperation: cF(e.dragOperation, t),
        stateId: dF(e.stateId)
    }
}

function mF(e, t = void 0, n = {}, r = !1) {
    const i = vF(r),
        l = new FM(i, new eF(i)),
        s = new AM(i, l),
        a = e(s, t, n);
    return s.receiveBackend(a), s
}

function vF(e) {
    const t = typeof window < "u" && window.__REDUX_DEVTOOLS_EXTENSION__;
    return rv(gF, e && t && t({
        name: "dnd-core",
        instanceId: "dnd-core"
    }))
}

function yF(e, t) {
    if (e == null) return {};
    var n = wF(e, t),
        r, i;
    if (Object.getOwnPropertySymbols) {
        var l = Object.getOwnPropertySymbols(e);
        for (i = 0; i < l.length; i++) r = l[i], !(t.indexOf(r) >= 0) && Object.prototype.propertyIsEnumerable.call(e, r) && (n[r] = e[r])
    }
    return n
}

function wF(e, t) {
    if (e == null) return {};
    var n = {},
        r = Object.keys(e),
        i, l;
    for (l = 0; l < r.length; l++) i = r[l], !(t.indexOf(i) >= 0) && (n[i] = e[i]);
    return n
}
let jw = 0;
const dc = Symbol.for("__REACT_DND_CONTEXT_INSTANCE__");
var xF = R.memo(function(t) {
    var {
        children: n
    } = t, r = yF(t, ["children"]);
    const [i, l] = SF(r);
    return R.useEffect(() => {
        if (l) {
            const s = ZC();
            return ++jw, () => {
                --jw === 0 && (s[dc] = null)
            }
        }
    }, []), W(GC.Provider, {
        value: i,
        children: n
    })
});

function SF(e) {
    if ("manager" in e) return [{
        dragDropManager: e.manager
    }, !1];
    const t = EF(e.backend, e.context, e.options, e.debugMode),
        n = !e.context;
    return [t, n]
}

function EF(e, t = ZC(), n, r) {
    const i = t;
    return i[dc] || (i[dc] = {
        dragDropManager: mF(e, t, n, r)
    }), i[dc]
}

function ZC() {
    return typeof global < "u" ? global : window
}
var CF = function e(t, n) {
    if (t === n) return !0;
    if (t && n && typeof t == "object" && typeof n == "object") {
        if (t.constructor !== n.constructor) return !1;
        var r, i, l;
        if (Array.isArray(t)) {
            if (r = t.length, r != n.length) return !1;
            for (i = r; i-- !== 0;)
                if (!e(t[i], n[i])) return !1;
            return !0
        }
        if (t.constructor === RegExp) return t.source === n.source && t.flags === n.flags;
        if (t.valueOf !== Object.prototype.valueOf) return t.valueOf() === n.valueOf();
        if (t.toString !== Object.prototype.toString) return t.toString() === n.toString();
        if (l = Object.keys(t), r = l.length, r !== Object.keys(n).length) return !1;
        for (i = r; i-- !== 0;)
            if (!Object.prototype.hasOwnProperty.call(n, l[i])) return !1;
        for (i = r; i-- !== 0;) {
            var s = l[i];
            if (!e(t[s], n[s])) return !1
        }
        return !0
    }
    return t !== t && n !== n
};
const kF = so(CF),
    Ho = typeof window < "u" ? R.useLayoutEffect : R.useEffect;

function JC(e, t, n) {
    const [r, i] = R.useState(() => t(e)), l = R.useCallback(() => {
        const s = t(e);
        kF(r, s) || (i(s), n && n())
    }, [r, e, n]);
    return Ho(l), [r, l]
}

function bF(e, t, n) {
    const [r, i] = JC(e, t, n);
    return Ho(function() {
        const s = e.getHandlerId();
        if (s != null) return e.subscribeToStateChange(i, {
            handlerIds: [s]
        })
    }, [e, i]), r
}

function ek(e, t, n) {
    return bF(t, e || (() => ({})), () => n.reconnect())
}

function tk(e, t) {
    const n = [...t || []];
    return t == null && typeof e != "function" && n.push(e), R.useMemo(() => typeof e == "function" ? e() : e, n)
}

function _F(e) {
    return R.useMemo(() => e.hooks.dragSource(), [e])
}

function OF(e) {
    return R.useMemo(() => e.hooks.dragPreview(), [e])
}
let th = !1,
    nh = !1;
class IF {
    receiveHandlerId(t) {
        this.sourceId = t
    }
    getHandlerId() {
        return this.sourceId
    }
    canDrag() {
        be(!th, "You may not call monitor.canDrag() inside your canDrag() implementation. Read more: http://react-dnd.github.io/react-dnd/docs/api/drag-source-monitor");
        try {
            return th = !0, this.internalMonitor.canDragSource(this.sourceId)
        } finally {
            th = !1
        }
    }
    isDragging() {
        if (!this.sourceId) return !1;
        be(!nh, "You may not call monitor.isDragging() inside your isDragging() implementation. Read more: http://react-dnd.github.io/react-dnd/docs/api/drag-source-monitor");
        try {
            return nh = !0, this.internalMonitor.isDraggingSource(this.sourceId)
        } finally {
            nh = !1
        }
    }
    subscribeToStateChange(t, n) {
        return this.internalMonitor.subscribeToStateChange(t, n)
    }
    isDraggingSource(t) {
        return this.internalMonitor.isDraggingSource(t)
    }
    isOverTarget(t, n) {
        return this.internalMonitor.isOverTarget(t, n)
    }
    getTargetIds() {
        return this.internalMonitor.getTargetIds()
    }
    isSourcePublic() {
        return this.internalMonitor.isSourcePublic()
    }
    getSourceId() {
        return this.internalMonitor.getSourceId()
    }
    subscribeToOffsetChange(t) {
        return this.internalMonitor.subscribeToOffsetChange(t)
    }
    canDragSource(t) {
        return this.internalMonitor.canDragSource(t)
    }
    canDropOnTarget(t) {
        return this.internalMonitor.canDropOnTarget(t)
    }
    getItemType() {
        return this.internalMonitor.getItemType()
    }
    getItem() {
        return this.internalMonitor.getItem()
    }
    getDropResult() {
        return this.internalMonitor.getDropResult()
    }
    didDrop() {
        return this.internalMonitor.didDrop()
    }
    getInitialClientOffset() {
        return this.internalMonitor.getInitialClientOffset()
    }
    getInitialSourceClientOffset() {
        return this.internalMonitor.getInitialSourceClientOffset()
    }
    getSourceClientOffset() {
        return this.internalMonitor.getSourceClientOffset()
    }
    getClientOffset() {
        return this.internalMonitor.getClientOffset()
    }
    getDifferenceFromInitialOffset() {
        return this.internalMonitor.getDifferenceFromInitialOffset()
    }
    constructor(t) {
        this.sourceId = null, this.internalMonitor = t.getMonitor()
    }
}
let rh = !1;
class TF {
    receiveHandlerId(t) {
        this.targetId = t
    }
    getHandlerId() {
        return this.targetId
    }
    subscribeToStateChange(t, n) {
        return this.internalMonitor.subscribeToStateChange(t, n)
    }
    canDrop() {
        if (!this.targetId) return !1;
        be(!rh, "You may not call monitor.canDrop() inside your canDrop() implementation. Read more: http://react-dnd.github.io/react-dnd/docs/api/drop-target-monitor");
        try {
            return rh = !0, this.internalMonitor.canDropOnTarget(this.targetId)
        } finally {
            rh = !1
        }
    }
    isOver(t) {
        return this.targetId ? this.internalMonitor.isOverTarget(this.targetId, t) : !1
    }
    getItemType() {
        return this.internalMonitor.getItemType()
    }
    getItem() {
        return this.internalMonitor.getItem()
    }
    getDropResult() {
        return this.internalMonitor.getDropResult()
    }
    didDrop() {
        return this.internalMonitor.didDrop()
    }
    getInitialClientOffset() {
        return this.internalMonitor.getInitialClientOffset()
    }
    getInitialSourceClientOffset() {
        return this.internalMonitor.getInitialSourceClientOffset()
    }
    getSourceClientOffset() {
        return this.internalMonitor.getSourceClientOffset()
    }
    getClientOffset() {
        return this.internalMonitor.getClientOffset()
    }
    getDifferenceFromInitialOffset() {
        return this.internalMonitor.getDifferenceFromInitialOffset()
    }
    constructor(t) {
        this.targetId = null, this.internalMonitor = t.getMonitor()
    }
}

function RF(e, t, n) {
    const r = n.getRegistry(),
        i = r.addTarget(e, t);
    return [i, () => r.removeTarget(i)]
}

function PF(e, t, n) {
    const r = n.getRegistry(),
        i = r.addSource(e, t);
    return [i, () => r.removeSource(i)]
}

function Ig(e, t, n, r) {
    let i = n ? n.call(r, e, t) : void 0;
    if (i !== void 0) return !!i;
    if (e === t) return !0;
    if (typeof e != "object" || !e || typeof t != "object" || !t) return !1;
    const l = Object.keys(e),
        s = Object.keys(t);
    if (l.length !== s.length) return !1;
    const a = Object.prototype.hasOwnProperty.bind(t);
    for (let f = 0; f < l.length; f++) {
        const d = l[f];
        if (!a(d)) return !1;
        const p = e[d],
            h = t[d];
        if (i = n ? n.call(r, p, h, d) : void 0, i === !1 || i === void 0 && p !== h) return !1
    }
    return !0
}

function Tg(e) {
    return e !== null && typeof e == "object" && Object.prototype.hasOwnProperty.call(e, "current")
}

function AF(e) {
    if (typeof e.type == "string") return;
    const t = e.type.displayName || e.type.name || "the component";
    throw new Error(`Only native element nodes can now be passed to React DnD connectors.You can either wrap ${t} into a <div>, or turn it into a drag source or a drop target itself.`)
}

function DF(e) {
    return (t = null, n = null) => {
        if (!R.isValidElement(t)) {
            const l = t;
            return e(l, n), l
        }
        const r = t;
        return AF(r), NF(r, n ? l => e(l, n) : e)
    }
}

function nk(e) {
    const t = {};
    return Object.keys(e).forEach(n => {
        const r = e[n];
        if (n.endsWith("Ref")) t[n] = e[n];
        else {
            const i = DF(r);
            t[n] = () => i
        }
    }), t
}

function Ww(e, t) {
    typeof e == "function" ? e(t) : e.current = t
}

function NF(e, t) {
    const n = e.ref;
    return be(typeof n != "string", "Cannot connect React DnD to an element with an existing string ref. Please convert it to use a callback ref instead, or wrap it into a <span> or <div>. Read more: https://reactjs.org/docs/refs-and-the-dom.html#callback-refs"), n ? R.cloneElement(e, {
        ref: r => {
            Ww(n, r), Ww(t, r)
        }
    }) : R.cloneElement(e, {
        ref: t
    })
}
class LF {
    receiveHandlerId(t) {
        this.handlerId !== t && (this.handlerId = t, this.reconnect())
    }
    get connectTarget() {
        return this.dragSource
    }
    get dragSourceOptions() {
        return this.dragSourceOptionsInternal
    }
    set dragSourceOptions(t) {
        this.dragSourceOptionsInternal = t
    }
    get dragPreviewOptions() {
        return this.dragPreviewOptionsInternal
    }
    set dragPreviewOptions(t) {
        this.dragPreviewOptionsInternal = t
    }
    reconnect() {
        const t = this.reconnectDragSource();
        this.reconnectDragPreview(t)
    }
    reconnectDragSource() {
        const t = this.dragSource,
            n = this.didHandlerIdChange() || this.didConnectedDragSourceChange() || this.didDragSourceOptionsChange();
        return n && this.disconnectDragSource(), this.handlerId ? t ? (n && (this.lastConnectedHandlerId = this.handlerId, this.lastConnectedDragSource = t, this.lastConnectedDragSourceOptions = this.dragSourceOptions, this.dragSourceUnsubscribe = this.backend.connectDragSource(this.handlerId, t, this.dragSourceOptions)), n) : (this.lastConnectedDragSource = t, n) : n
    }
    reconnectDragPreview(t = !1) {
        const n = this.dragPreview,
            r = t || this.didHandlerIdChange() || this.didConnectedDragPreviewChange() || this.didDragPreviewOptionsChange();
        if (r && this.disconnectDragPreview(), !!this.handlerId) {
            if (!n) {
                this.lastConnectedDragPreview = n;
                return
            }
            r && (this.lastConnectedHandlerId = this.handlerId, this.lastConnectedDragPreview = n, this.lastConnectedDragPreviewOptions = this.dragPreviewOptions, this.dragPreviewUnsubscribe = this.backend.connectDragPreview(this.handlerId, n, this.dragPreviewOptions))
        }
    }
    didHandlerIdChange() {
        return this.lastConnectedHandlerId !== this.handlerId
    }
    didConnectedDragSourceChange() {
        return this.lastConnectedDragSource !== this.dragSource
    }
    didConnectedDragPreviewChange() {
        return this.lastConnectedDragPreview !== this.dragPreview
    }
    didDragSourceOptionsChange() {
        return !Ig(this.lastConnectedDragSourceOptions, this.dragSourceOptions)
    }
    didDragPreviewOptionsChange() {
        return !Ig(this.lastConnectedDragPreviewOptions, this.dragPreviewOptions)
    }
    disconnectDragSource() {
        this.dragSourceUnsubscribe && (this.dragSourceUnsubscribe(), this.dragSourceUnsubscribe = void 0)
    }
    disconnectDragPreview() {
        this.dragPreviewUnsubscribe && (this.dragPreviewUnsubscribe(), this.dragPreviewUnsubscribe = void 0, this.dragPreviewNode = null, this.dragPreviewRef = null)
    }
    get dragSource() {
        return this.dragSourceNode || this.dragSourceRef && this.dragSourceRef.current
    }
    get dragPreview() {
        return this.dragPreviewNode || this.dragPreviewRef && this.dragPreviewRef.current
    }
    clearDragSource() {
        this.dragSourceNode = null, this.dragSourceRef = null
    }
    clearDragPreview() {
        this.dragPreviewNode = null, this.dragPreviewRef = null
    }
    constructor(t) {
        this.hooks = nk({
            dragSource: (n, r) => {
                this.clearDragSource(), this.dragSourceOptions = r || null, Tg(n) ? this.dragSourceRef = n : this.dragSourceNode = n, this.reconnectDragSource()
            },
            dragPreview: (n, r) => {
                this.clearDragPreview(), this.dragPreviewOptions = r || null, Tg(n) ? this.dragPreviewRef = n : this.dragPreviewNode = n, this.reconnectDragPreview()
            }
        }), this.handlerId = null, this.dragSourceRef = null, this.dragSourceOptionsInternal = null, this.dragPreviewRef = null, this.dragPreviewOptionsInternal = null, this.lastConnectedHandlerId = null, this.lastConnectedDragSource = null, this.lastConnectedDragSourceOptions = null, this.lastConnectedDragPreview = null, this.lastConnectedDragPreviewOptions = null, this.backend = t
    }
}
class MF {
    get connectTarget() {
        return this.dropTarget
    }
    reconnect() {
        const t = this.didHandlerIdChange() || this.didDropTargetChange() || this.didOptionsChange();
        t && this.disconnectDropTarget();
        const n = this.dropTarget;
        if (this.handlerId) {
            if (!n) {
                this.lastConnectedDropTarget = n;
                return
            }
            t && (this.lastConnectedHandlerId = this.handlerId, this.lastConnectedDropTarget = n, this.lastConnectedDropTargetOptions = this.dropTargetOptions, this.unsubscribeDropTarget = this.backend.connectDropTarget(this.handlerId, n, this.dropTargetOptions))
        }
    }
    receiveHandlerId(t) {
        t !== this.handlerId && (this.handlerId = t, this.reconnect())
    }
    get dropTargetOptions() {
        return this.dropTargetOptionsInternal
    }
    set dropTargetOptions(t) {
        this.dropTargetOptionsInternal = t
    }
    didHandlerIdChange() {
        return this.lastConnectedHandlerId !== this.handlerId
    }
    didDropTargetChange() {
        return this.lastConnectedDropTarget !== this.dropTarget
    }
    didOptionsChange() {
        return !Ig(this.lastConnectedDropTargetOptions, this.dropTargetOptions)
    }
    disconnectDropTarget() {
        this.unsubscribeDropTarget && (this.unsubscribeDropTarget(), this.unsubscribeDropTarget = void 0)
    }
    get dropTarget() {
        return this.dropTargetNode || this.dropTargetRef && this.dropTargetRef.current
    }
    clearDropTarget() {
        this.dropTargetRef = null, this.dropTargetNode = null
    }
    constructor(t) {
        this.hooks = nk({
            dropTarget: (n, r) => {
                this.clearDropTarget(), this.dropTargetOptions = r, Tg(n) ? this.dropTargetRef = n : this.dropTargetNode = n, this.reconnect()
            }
        }), this.handlerId = null, this.dropTargetRef = null, this.dropTargetOptionsInternal = null, this.lastConnectedHandlerId = null, this.lastConnectedDropTarget = null, this.lastConnectedDropTargetOptions = null, this.backend = t
    }
}

function xi() {
    const {
        dragDropManager: e
    } = R.useContext(GC);
    return be(e != null, "Expected drag drop context"), e
}

function FF(e, t) {
    const n = xi(),
        r = R.useMemo(() => new LF(n.getBackend()), [n]);
    return Ho(() => (r.dragSourceOptions = e || null, r.reconnect(), () => r.disconnectDragSource()), [r, e]), Ho(() => (r.dragPreviewOptions = t || null, r.reconnect(), () => r.disconnectDragPreview()), [r, t]), r
}

function zF() {
    const e = xi();
    return R.useMemo(() => new IF(e), [e])
}
class $F {
    beginDrag() {
        const t = this.spec,
            n = this.monitor;
        let r = null;
        return typeof t.item == "object" ? r = t.item : typeof t.item == "function" ? r = t.item(n) : r = {}, r ?? null
    }
    canDrag() {
        const t = this.spec,
            n = this.monitor;
        return typeof t.canDrag == "boolean" ? t.canDrag : typeof t.canDrag == "function" ? t.canDrag(n) : !0
    }
    isDragging(t, n) {
        const r = this.spec,
            i = this.monitor,
            {
                isDragging: l
            } = r;
        return l ? l(i) : n === t.getSourceId()
    }
    endDrag() {
        const t = this.spec,
            n = this.monitor,
            r = this.connector,
            {
                end: i
            } = t;
        i && i(n.getItem(), n), r.reconnect()
    }
    constructor(t, n, r) {
        this.spec = t, this.monitor = n, this.connector = r
    }
}

function BF(e, t, n) {
    const r = R.useMemo(() => new $F(e, t, n), [t, n]);
    return R.useEffect(() => {
        r.spec = e
    }, [e]), r
}

function UF(e) {
    return R.useMemo(() => {
        const t = e.type;
        return be(t != null, "spec.type must be defined"), t
    }, [e])
}

function HF(e, t, n) {
    const r = xi(),
        i = BF(e, t, n),
        l = UF(e);
    Ho(function() {
        if (l != null) {
            const [a, f] = PF(l, i, r);
            return t.receiveHandlerId(a), n.receiveHandlerId(a), f
        }
    }, [r, t, n, i, l])
}

function jF(e, t) {
    const n = tk(e, t);
    be(!n.begin, "useDrag::spec.begin was deprecated in v14. Replace spec.begin() with spec.item(). (see more here - https://react-dnd.github.io/react-dnd/docs/api/use-drag)");
    const r = zF(),
        i = FF(n.options, n.previewOptions);
    return HF(n, r, i), [ek(n.collect, r, i), _F(i), OF(i)]
}

function WF(e) {
    const n = xi().getMonitor(),
        [r, i] = JC(n, e);
    return R.useEffect(() => n.subscribeToOffsetChange(i)), R.useEffect(() => n.subscribeToStateChange(i)), r
}

function VF(e) {
    return R.useMemo(() => e.hooks.dropTarget(), [e])
}

function GF(e) {
    const t = xi(),
        n = R.useMemo(() => new MF(t.getBackend()), [t]);
    return Ho(() => (n.dropTargetOptions = e || null, n.reconnect(), () => n.disconnectDropTarget()), [e]), n
}

function qF() {
    const e = xi();
    return R.useMemo(() => new TF(e), [e])
}

function KF(e) {
    const {
        accept: t
    } = e;
    return R.useMemo(() => (be(e.accept != null, "accept must be defined"), Array.isArray(t) ? t : [t]), [t])
}
class QF {
    canDrop() {
        const t = this.spec,
            n = this.monitor;
        return t.canDrop ? t.canDrop(n.getItem(), n) : !0
    }
    hover() {
        const t = this.spec,
            n = this.monitor;
        t.hover && t.hover(n.getItem(), n)
    }
    drop() {
        const t = this.spec,
            n = this.monitor;
        if (t.drop) return t.drop(n.getItem(), n)
    }
    constructor(t, n) {
        this.spec = t, this.monitor = n
    }
}

function YF(e, t) {
    const n = R.useMemo(() => new QF(e, t), [t]);
    return R.useEffect(() => {
        n.spec = e
    }, [e]), n
}

function XF(e, t, n) {
    const r = xi(),
        i = YF(e, t),
        l = KF(e);
    Ho(function() {
        const [a, f] = RF(l, i, r);
        return t.receiveHandlerId(a), n.receiveHandlerId(a), f
    }, [r, t, i, n, l.map(s => s.toString()).join("|")])
}

function ZF(e, t) {
    const n = tk(e, t),
        r = qF(),
        i = GF(n.options);
    return XF(n, r, i), [ek(n.collect, r, i), VF(i)]
}
var Zi;
(function(e) {
    e.mouse = "mouse", e.touch = "touch", e.keyboard = "keyboard"
})(Zi || (Zi = {}));
class JF {
    get delay() {
        var t;
        return (t = this.args.delay) !== null && t !== void 0 ? t : 0
    }
    get scrollAngleRanges() {
        return this.args.scrollAngleRanges
    }
    get getDropTargetElementsAtPoint() {
        return this.args.getDropTargetElementsAtPoint
    }
    get ignoreContextMenu() {
        var t;
        return (t = this.args.ignoreContextMenu) !== null && t !== void 0 ? t : !1
    }
    get enableHoverOutsideTarget() {
        var t;
        return (t = this.args.enableHoverOutsideTarget) !== null && t !== void 0 ? t : !1
    }
    get enableKeyboardEvents() {
        var t;
        return (t = this.args.enableKeyboardEvents) !== null && t !== void 0 ? t : !1
    }
    get enableMouseEvents() {
        var t;
        return (t = this.args.enableMouseEvents) !== null && t !== void 0 ? t : !1
    }
    get enableTouchEvents() {
        var t;
        return (t = this.args.enableTouchEvents) !== null && t !== void 0 ? t : !0
    }
    get touchSlop() {
        return this.args.touchSlop || 0
    }
    get delayTouchStart() {
        var t, n, r, i;
        return (i = (r = (t = this.args) === null || t === void 0 ? void 0 : t.delayTouchStart) !== null && r !== void 0 ? r : (n = this.args) === null || n === void 0 ? void 0 : n.delay) !== null && i !== void 0 ? i : 0
    }
    get delayMouseStart() {
        var t, n, r, i;
        return (i = (r = (t = this.args) === null || t === void 0 ? void 0 : t.delayMouseStart) !== null && r !== void 0 ? r : (n = this.args) === null || n === void 0 ? void 0 : n.delay) !== null && i !== void 0 ? i : 0
    }
    get window() {
        if (this.context && this.context.window) return this.context.window;
        if (typeof window < "u") return window
    }
    get document() {
        var t;
        if (!((t = this.context) === null || t === void 0) && t.document) return this.context.document;
        if (this.window) return this.window.document
    }
    get rootElement() {
        var t;
        return ((t = this.args) === null || t === void 0 ? void 0 : t.rootElement) || this.document
    }
    constructor(t, n) {
        this.args = t, this.context = n
    }
}

function e3(e, t, n, r) {
    return Math.sqrt(Math.pow(Math.abs(n - e), 2) + Math.pow(Math.abs(r - t), 2))
}

function t3(e, t, n, r, i) {
    if (!i) return !1;
    const l = Math.atan2(r - t, n - e) * 180 / Math.PI + 180;
    for (let s = 0; s < i.length; ++s) {
        const a = i[s];
        if (a && (a.start == null || l >= a.start) && (a.end == null || l <= a.end)) return !0
    }
    return !1
}
const n3 = {
        Left: 1,
        Right: 2,
        Center: 4
    },
    r3 = {
        Left: 0,
        Center: 1,
        Right: 2
    };

function ih(e) {
    return e.button === void 0 || e.button === r3.Left
}

function i3(e) {
    return e.buttons === void 0 || (e.buttons & n3.Left) === 0
}

function rk(e) {
    return !!e.targetTouches
}
const o3 = 1;

function l3(e) {
    const t = e.nodeType === o3 ? e : e.parentElement;
    if (!t) return;
    const {
        top: n,
        left: r
    } = t.getBoundingClientRect();
    return {
        x: r,
        y: n
    }
}

function u3(e, t) {
    if (e.targetTouches.length === 1) return Wc(e.targetTouches[0]);
    if (t && e.touches.length === 1 && e.touches[0].target === t.target) return Wc(e.touches[0])
}

function Wc(e, t) {
    return rk(e) ? u3(e, t) : {
        x: e.clientX,
        y: e.clientY
    }
}
const Vw = (() => {
        let e = !1;
        try {
            addEventListener("test", () => {}, Object.defineProperty({}, "passive", {
                get() {
                    return e = !0, !0
                }
            }))
        } catch {}
        return e
    })(),
    Lu = {
        [Zi.mouse]: {
            start: "mousedown",
            move: "mousemove",
            end: "mouseup",
            contextmenu: "contextmenu"
        },
        [Zi.touch]: {
            start: "touchstart",
            move: "touchmove",
            end: "touchend"
        },
        [Zi.keyboard]: {
            keydown: "keydown"
        }
    };
class ts {
    profile() {
        var t;
        return {
            sourceNodes: this.sourceNodes.size,
            sourcePreviewNodes: this.sourcePreviewNodes.size,
            sourcePreviewNodeOptions: this.sourcePreviewNodeOptions.size,
            targetNodes: this.targetNodes.size,
            dragOverTargetIds: ((t = this.dragOverTargetIds) === null || t === void 0 ? void 0 : t.length) || 0
        }
    }
    get document() {
        return this.options.document
    }
    setup() {
        const t = this.options.rootElement;
        t && (be(!ts.isSetUp, "Cannot have two Touch backends at the same time."), ts.isSetUp = !0, this.addEventListener(t, "start", this.getTopMoveStartHandler()), this.addEventListener(t, "start", this.handleTopMoveStartCapture, !0), this.addEventListener(t, "move", this.handleTopMove), this.addEventListener(t, "move", this.handleTopMoveCapture, !0), this.addEventListener(t, "end", this.handleTopMoveEndCapture, !0), this.options.enableMouseEvents && !this.options.ignoreContextMenu && this.addEventListener(t, "contextmenu", this.handleTopMoveEndCapture), this.options.enableKeyboardEvents && this.addEventListener(t, "keydown", this.handleCancelOnEscape, !0))
    }
    teardown() {
        const t = this.options.rootElement;
        t && (ts.isSetUp = !1, this._mouseClientOffset = {}, this.removeEventListener(t, "start", this.handleTopMoveStartCapture, !0), this.removeEventListener(t, "start", this.handleTopMoveStart), this.removeEventListener(t, "move", this.handleTopMoveCapture, !0), this.removeEventListener(t, "move", this.handleTopMove), this.removeEventListener(t, "end", this.handleTopMoveEndCapture, !0), this.options.enableMouseEvents && !this.options.ignoreContextMenu && this.removeEventListener(t, "contextmenu", this.handleTopMoveEndCapture), this.options.enableKeyboardEvents && this.removeEventListener(t, "keydown", this.handleCancelOnEscape, !0), this.uninstallSourceNodeRemovalObserver())
    }
    addEventListener(t, n, r, i = !1) {
        const l = Vw ? {
            capture: i,
            passive: !1
        } : i;
        this.listenerTypes.forEach(function(s) {
            const a = Lu[s][n];
            a && t.addEventListener(a, r, l)
        })
    }
    removeEventListener(t, n, r, i = !1) {
        const l = Vw ? {
            capture: i,
            passive: !1
        } : i;
        this.listenerTypes.forEach(function(s) {
            const a = Lu[s][n];
            a && t.removeEventListener(a, r, l)
        })
    }
    connectDragSource(t, n) {
        const r = this.handleMoveStart.bind(this, t);
        return this.sourceNodes.set(t, n), this.addEventListener(n, "start", r), () => {
            this.sourceNodes.delete(t), this.removeEventListener(n, "start", r)
        }
    }
    connectDragPreview(t, n, r) {
        return this.sourcePreviewNodeOptions.set(t, r), this.sourcePreviewNodes.set(t, n), () => {
            this.sourcePreviewNodes.delete(t), this.sourcePreviewNodeOptions.delete(t)
        }
    }
    connectDropTarget(t, n) {
        const r = this.options.rootElement;
        if (!this.document || !r) return () => {};
        const i = l => {
            if (!this.document || !r || !this.monitor.isDragging()) return;
            let s;
            switch (l.type) {
                case Lu.mouse.move:
                    s = {
                        x: l.clientX,
                        y: l.clientY
                    };
                    break;
                case Lu.touch.move:
                    var a, f;
                    s = {
                        x: ((a = l.touches[0]) === null || a === void 0 ? void 0 : a.clientX) || 0,
                        y: ((f = l.touches[0]) === null || f === void 0 ? void 0 : f.clientY) || 0
                    };
                    break
            }
            const d = s != null ? this.document.elementFromPoint(s.x, s.y) : void 0,
                p = d && n.contains(d);
            if (d === n || p) return this.handleMove(l, t)
        };
        return this.addEventListener(this.document.body, "move", i), this.targetNodes.set(t, n), () => {
            this.document && (this.targetNodes.delete(t), this.removeEventListener(this.document.body, "move", i))
        }
    }
    getTopMoveStartHandler() {
        return !this.options.delayTouchStart && !this.options.delayMouseStart ? this.handleTopMoveStart : this.handleTopMoveStartDelay
    }
    installSourceNodeRemovalObserver(t) {
        this.uninstallSourceNodeRemovalObserver(), this.draggedSourceNode = t, this.draggedSourceNodeRemovalObserver = new MutationObserver(() => {
            t && !t.parentElement && (this.resurrectSourceNode(), this.uninstallSourceNodeRemovalObserver())
        }), !(!t || !t.parentElement) && this.draggedSourceNodeRemovalObserver.observe(t.parentElement, {
            childList: !0
        })
    }
    resurrectSourceNode() {
        this.document && this.draggedSourceNode && (this.draggedSourceNode.style.display = "none", this.draggedSourceNode.removeAttribute("data-reactid"), this.document.body.appendChild(this.draggedSourceNode))
    }
    uninstallSourceNodeRemovalObserver() {
        this.draggedSourceNodeRemovalObserver && this.draggedSourceNodeRemovalObserver.disconnect(), this.draggedSourceNodeRemovalObserver = void 0, this.draggedSourceNode = void 0
    }
    constructor(t, n, r) {
        this.getSourceClientOffset = i => {
            const l = this.sourceNodes.get(i);
            return l && l3(l)
        }, this.handleTopMoveStartCapture = i => {
            ih(i) && (this.moveStartSourceIds = [])
        }, this.handleMoveStart = i => {
            Array.isArray(this.moveStartSourceIds) && this.moveStartSourceIds.unshift(i)
        }, this.handleTopMoveStart = i => {
            if (!ih(i)) return;
            const l = Wc(i);
            l && (rk(i) && (this.lastTargetTouchFallback = i.targetTouches[0]), this._mouseClientOffset = l), this.waitingForDelay = !1
        }, this.handleTopMoveStartDelay = i => {
            if (!ih(i)) return;
            const l = i.type === Lu.touch.start ? this.options.delayTouchStart : this.options.delayMouseStart;
            this.timeout = setTimeout(this.handleTopMoveStart.bind(this, i), l), this.waitingForDelay = !0
        }, this.handleTopMoveCapture = () => {
            this.dragOverTargetIds = []
        }, this.handleMove = (i, l) => {
            this.dragOverTargetIds && this.dragOverTargetIds.unshift(l)
        }, this.handleTopMove = i => {
            if (this.timeout && clearTimeout(this.timeout), !this.document || this.waitingForDelay) return;
            const {
                moveStartSourceIds: l,
                dragOverTargetIds: s
            } = this, a = this.options.enableHoverOutsideTarget, f = Wc(i, this.lastTargetTouchFallback);
            if (!f) return;
            if (this._isScrolling || !this.monitor.isDragging() && t3(this._mouseClientOffset.x || 0, this._mouseClientOffset.y || 0, f.x, f.y, this.options.scrollAngleRanges)) {
                this._isScrolling = !0;
                return
            }
            if (!this.monitor.isDragging() && this._mouseClientOffset.hasOwnProperty("x") && l && e3(this._mouseClientOffset.x || 0, this._mouseClientOffset.y || 0, f.x, f.y) > (this.options.touchSlop ? this.options.touchSlop : 0) && (this.moveStartSourceIds = void 0, this.actions.beginDrag(l, {
                    clientOffset: this._mouseClientOffset,
                    getSourceClientOffset: this.getSourceClientOffset,
                    publishSource: !1
                })), !this.monitor.isDragging()) return;
            const d = this.sourceNodes.get(this.monitor.getSourceId());
            this.installSourceNodeRemovalObserver(d), this.actions.publishDragSource(), i.cancelable && i.preventDefault();
            const p = (s || []).map(E => this.targetNodes.get(E)).filter(E => !!E),
                h = this.options.getDropTargetElementsAtPoint ? this.options.getDropTargetElementsAtPoint(f.x, f.y, p) : this.document.elementsFromPoint(f.x, f.y),
                v = [];
            for (const E in h) {
                if (!h.hasOwnProperty(E)) continue;
                let S = h[E];
                for (S != null && v.push(S); S;) S = S.parentElement, S && v.indexOf(S) === -1 && v.push(S)
            }
            const m = v.filter(E => p.indexOf(E) > -1).map(E => this._getDropTargetId(E)).filter(E => !!E).filter((E, S, A) => A.indexOf(E) === S);
            if (a)
                for (const E in this.targetNodes) {
                    const S = this.targetNodes.get(E);
                    if (d && S && S.contains(d) && m.indexOf(E) === -1) {
                        m.unshift(E);
                        break
                    }
                }
            m.reverse(), this.actions.hover(m, {
                clientOffset: f
            })
        }, this._getDropTargetId = i => {
            const l = this.targetNodes.keys();
            let s = l.next();
            for (; s.done === !1;) {
                const a = s.value;
                if (i === this.targetNodes.get(a)) return a;
                s = l.next()
            }
        }, this.handleTopMoveEndCapture = i => {
            if (this._isScrolling = !1, this.lastTargetTouchFallback = void 0, !!i3(i)) {
                if (!this.monitor.isDragging() || this.monitor.didDrop()) {
                    this.moveStartSourceIds = void 0;
                    return
                }
                i.cancelable && i.preventDefault(), this._mouseClientOffset = {}, this.uninstallSourceNodeRemovalObserver(), this.actions.drop(), this.actions.endDrag()
            }
        }, this.handleCancelOnEscape = i => {
            i.key === "Escape" && this.monitor.isDragging() && (this._mouseClientOffset = {}, this.uninstallSourceNodeRemovalObserver(), this.actions.endDrag())
        }, this.options = new JF(r, n), this.actions = t.getActions(), this.monitor = t.getMonitor(), this.sourceNodes = new Map, this.sourcePreviewNodes = new Map, this.sourcePreviewNodeOptions = new Map, this.targetNodes = new Map, this.listenerTypes = [], this._mouseClientOffset = {}, this._isScrolling = !1, this.options.enableMouseEvents && this.listenerTypes.push(Zi.mouse), this.options.enableTouchEvents && this.listenerTypes.push(Zi.touch), this.options.enableKeyboardEvents && this.listenerTypes.push(Zi.keyboard)
    }
}
const s3 = function(t, n = {}, r = {}) {
    return new ts(t, n, r)
};

function kr(e) {
    for (var t = arguments.length, n = Array(t > 1 ? t - 1 : 0), r = 1; r < t; r++) n[r - 1] = arguments[r];
    throw Error("[Immer] minified error nr: " + e + (n.length ? " " + n.map(function(i) {
        return "'" + i + "'"
    }).join(",") : "") + ". Find the full error at: https://bit.ly/3cXEKWf")
}

function lo(e) {
    return !!e && !!e[dt]
}

function yi(e) {
    var t;
    return !!e && (function(n) {
        if (!n || typeof n != "object") return !1;
        var r = Object.getPrototypeOf(n);
        if (r === null) return !0;
        var i = Object.hasOwnProperty.call(r, "constructor") && r.constructor;
        return i === Object || typeof i == "function" && Function.toString.call(i) === m3
    }(e) || Array.isArray(e) || !!e[Zw] || !!(!((t = e.constructor) === null || t === void 0) && t[Zw]) || cv(e) || fv(e))
}

function jo(e, t, n) {
    n === void 0 && (n = !1), ou(e) === 0 ? (n ? Object.keys : Ml)(e).forEach(function(r) {
        n && typeof r == "symbol" || t(r, e[r], e)
    }) : e.forEach(function(r, i) {
        return t(i, r, e)
    })
}

function ou(e) {
    var t = e[dt];
    return t ? t.i > 3 ? t.i - 4 : t.i : Array.isArray(e) ? 1 : cv(e) ? 2 : fv(e) ? 3 : 0
}

function Ll(e, t) {
    return ou(e) === 2 ? e.has(t) : Object.prototype.hasOwnProperty.call(e, t)
}

function a3(e, t) {
    return ou(e) === 2 ? e.get(t) : e[t]
}

function ik(e, t, n) {
    var r = ou(e);
    r === 2 ? e.set(t, n) : r === 3 ? e.add(n) : e[t] = n
}

function ok(e, t) {
    return e === t ? e !== 0 || 1 / e == 1 / t : e != e && t != t
}

function cv(e) {
    return h3 && e instanceof Map
}

function fv(e) {
    return g3 && e instanceof Set
}

function _o(e) {
    return e.o || e.t
}

function dv(e) {
    if (Array.isArray(e)) return Array.prototype.slice.call(e);
    var t = uk(e);
    delete t[dt];
    for (var n = Ml(t), r = 0; r < n.length; r++) {
        var i = n[r],
            l = t[i];
        l.writable === !1 && (l.writable = !0, l.configurable = !0), (l.get || l.set) && (t[i] = {
            configurable: !0,
            writable: !0,
            enumerable: l.enumerable,
            value: e[i]
        })
    }
    return Object.create(Object.getPrototypeOf(e), t)
}

function pv(e, t) {
    return t === void 0 && (t = !1), hv(e) || lo(e) || !yi(e) || (ou(e) > 1 && (e.set = e.add = e.clear = e.delete = c3), Object.freeze(e), t && jo(e, function(n, r) {
        return pv(r, !0)
    }, !0)), e
}

function c3() {
    kr(2)
}

function hv(e) {
    return e == null || typeof e != "object" || Object.isFrozen(e)
}

function Wr(e) {
    var t = Ng[e];
    return t || kr(18, e), t
}

function f3(e, t) {
    Ng[e] || (Ng[e] = t)
}

function Rg() {
    return bs
}

function oh(e, t) {
    t && (Wr("Patches"), e.u = [], e.s = [], e.v = t)
}

function Vc(e) {
    Pg(e), e.p.forEach(d3), e.p = null
}

function Pg(e) {
    e === bs && (bs = e.l)
}

function Gw(e) {
    return bs = {
        p: [],
        l: bs,
        h: e,
        m: !0,
        _: 0
    }
}

function d3(e) {
    var t = e[dt];
    t.i === 0 || t.i === 1 ? t.j() : t.g = !0
}

function lh(e, t) {
    t._ = t.p.length;
    var n = t.p[0],
        r = e !== void 0 && e !== n;
    return t.h.O || Wr("ES5").S(t, e, r), r ? (n[dt].P && (Vc(t), kr(4)), yi(e) && (e = Gc(t, e), t.l || qc(t, e)), t.u && Wr("Patches").M(n[dt].t, e, t.u, t.s)) : e = Gc(t, n, []), Vc(t), t.u && t.v(t.u, t.s), e !== lk ? e : void 0
}

function Gc(e, t, n) {
    if (hv(t)) return t;
    var r = t[dt];
    if (!r) return jo(t, function(a, f) {
        return qw(e, r, t, a, f, n)
    }, !0), t;
    if (r.A !== e) return t;
    if (!r.P) return qc(e, r.t, !0), r.t;
    if (!r.I) {
        r.I = !0, r.A._--;
        var i = r.i === 4 || r.i === 5 ? r.o = dv(r.k) : r.o,
            l = i,
            s = !1;
        r.i === 3 && (l = new Set(i), i.clear(), s = !0), jo(l, function(a, f) {
            return qw(e, r, i, a, f, n, s)
        }), qc(e, i, !1), n && e.u && Wr("Patches").N(r, n, e.u, e.s)
    }
    return r.o
}

function qw(e, t, n, r, i, l, s) {
    if (lo(i)) {
        var a = Gc(e, i, l && t && t.i !== 3 && !Ll(t.R, r) ? l.concat(r) : void 0);
        if (ik(n, r, a), !lo(a)) return;
        e.m = !1
    } else s && n.add(i);
    if (yi(i) && !hv(i)) {
        if (!e.h.D && e._ < 1) return;
        Gc(e, i), t && t.A.l || qc(e, i)
    }
}

function qc(e, t, n) {
    n === void 0 && (n = !1), !e.l && e.h.D && e.m && pv(t, n)
}

function uh(e, t) {
    var n = e[dt];
    return (n ? _o(n) : e)[t]
}

function Kw(e, t) {
    if (t in e)
        for (var n = Object.getPrototypeOf(e); n;) {
            var r = Object.getOwnPropertyDescriptor(n, t);
            if (r) return r;
            n = Object.getPrototypeOf(n)
        }
}

function $i(e) {
    e.P || (e.P = !0, e.l && $i(e.l))
}

function sh(e) {
    e.o || (e.o = dv(e.t))
}

function Ag(e, t, n) {
    var r = cv(t) ? Wr("MapSet").F(t, n) : fv(t) ? Wr("MapSet").T(t, n) : e.O ? function(i, l) {
        var s = Array.isArray(i),
            a = {
                i: s ? 1 : 0,
                A: l ? l.A : Rg(),
                P: !1,
                I: !1,
                R: {},
                l,
                t: i,
                k: null,
                o: null,
                j: null,
                C: !1
            },
            f = a,
            d = _s;
        s && (f = [a], d = Hu);
        var p = Proxy.revocable(f, d),
            h = p.revoke,
            v = p.proxy;
        return a.k = v, a.j = h, v
    }(t, n) : Wr("ES5").J(t, n);
    return (n ? n.A : Rg()).p.push(r), r
}

function Dg(e) {
    return lo(e) || kr(22, e),
        function t(n) {
            if (!yi(n)) return n;
            var r, i = n[dt],
                l = ou(n);
            if (i) {
                if (!i.P && (i.i < 4 || !Wr("ES5").K(i))) return i.t;
                i.I = !0, r = Qw(n, l), i.I = !1
            } else r = Qw(n, l);
            return jo(r, function(s, a) {
                i && a3(i.t, s) === a || ik(r, s, t(a))
            }), l === 3 ? new Set(r) : r
        }(e)
}

function Qw(e, t) {
    switch (t) {
        case 2:
            return new Map(e);
        case 3:
            return Array.from(e)
    }
    return dv(e)
}

function p3() {
    function e(l, s) {
        var a = i[l];
        return a ? a.enumerable = s : i[l] = a = {
            configurable: !0,
            enumerable: s,
            get: function() {
                var f = this[dt];
                return _s.get(f, l)
            },
            set: function(f) {
                var d = this[dt];
                _s.set(d, l, f)
            }
        }, a
    }

    function t(l) {
        for (var s = l.length - 1; s >= 0; s--) {
            var a = l[s][dt];
            if (!a.P) switch (a.i) {
                case 5:
                    r(a) && $i(a);
                    break;
                case 4:
                    n(a) && $i(a)
            }
        }
    }

    function n(l) {
        for (var s = l.t, a = l.k, f = Ml(a), d = f.length - 1; d >= 0; d--) {
            var p = f[d];
            if (p !== dt) {
                var h = s[p];
                if (h === void 0 && !Ll(s, p)) return !0;
                var v = a[p],
                    m = v && v[dt];
                if (m ? m.t !== h : !ok(v, h)) return !0
            }
        }
        var E = !!s[dt];
        return f.length !== Ml(s).length + (E ? 0 : 1)
    }

    function r(l) {
        var s = l.k;
        if (s.length !== l.t.length) return !0;
        var a = Object.getOwnPropertyDescriptor(s, s.length - 1);
        if (a && !a.get) return !0;
        for (var f = 0; f < s.length; f++)
            if (!s.hasOwnProperty(f)) return !0;
        return !1
    }
    var i = {};
    f3("ES5", {
        J: function(l, s) {
            var a = Array.isArray(l),
                f = function(p, h) {
                    if (p) {
                        for (var v = Array(h.length), m = 0; m < h.length; m++) Object.defineProperty(v, "" + m, e(m, !0));
                        return v
                    }
                    var E = uk(h);
                    delete E[dt];
                    for (var S = Ml(E), A = 0; A < S.length; A++) {
                        var y = S[A];
                        E[y] = e(y, p || !!E[y].enumerable)
                    }
                    return Object.create(Object.getPrototypeOf(h), E)
                }(a, l),
                d = {
                    i: a ? 5 : 4,
                    A: s ? s.A : Rg(),
                    P: !1,
                    I: !1,
                    R: {},
                    l: s,
                    t: l,
                    k: f,
                    o: null,
                    g: !1,
                    C: !1
                };
            return Object.defineProperty(f, dt, {
                value: d,
                writable: !0
            }), f
        },
        S: function(l, s, a) {
            a ? lo(s) && s[dt].A === l && t(l.p) : (l.u && function f(d) {
                if (d && typeof d == "object") {
                    var p = d[dt];
                    if (p) {
                        var h = p.t,
                            v = p.k,
                            m = p.R,
                            E = p.i;
                        if (E === 4) jo(v, function(k) {
                            k !== dt && (h[k] !== void 0 || Ll(h, k) ? m[k] || f(v[k]) : (m[k] = !0, $i(p)))
                        }), jo(h, function(k) {
                            v[k] !== void 0 || Ll(v, k) || (m[k] = !1, $i(p))
                        });
                        else if (E === 5) {
                            if (r(p) && ($i(p), m.length = !0), v.length < h.length)
                                for (var S = v.length; S < h.length; S++) m[S] = !1;
                            else
                                for (var A = h.length; A < v.length; A++) m[A] = !0;
                            for (var y = Math.min(v.length, h.length), x = 0; x < y; x++) v.hasOwnProperty(x) || (m[x] = !0), m[x] === void 0 && f(v[x])
                        }
                    }
                }
            }(l.p[0]), t(l.p))
        },
        K: function(l) {
            return l.i === 4 ? n(l) : r(l)
        }
    })
}
var Yw, bs, gv = typeof Symbol < "u" && typeof Symbol("x") == "symbol",
    h3 = typeof Map < "u",
    g3 = typeof Set < "u",
    Xw = typeof Proxy < "u" && Proxy.revocable !== void 0 && typeof Reflect < "u",
    lk = gv ? Symbol.for("immer-nothing") : ((Yw = {})["immer-nothing"] = !0, Yw),
    Zw = gv ? Symbol.for("immer-draftable") : "__$immer_draftable",
    dt = gv ? Symbol.for("immer-state") : "__$immer_state",
    m3 = "" + Object.prototype.constructor,
    Ml = typeof Reflect < "u" && Reflect.ownKeys ? Reflect.ownKeys : Object.getOwnPropertySymbols !== void 0 ? function(e) {
        return Object.getOwnPropertyNames(e).concat(Object.getOwnPropertySymbols(e))
    } : Object.getOwnPropertyNames,
    uk = Object.getOwnPropertyDescriptors || function(e) {
        var t = {};
        return Ml(e).forEach(function(n) {
            t[n] = Object.getOwnPropertyDescriptor(e, n)
        }), t
    },
    Ng = {},
    _s = {
        get: function(e, t) {
            if (t === dt) return e;
            var n = _o(e);
            if (!Ll(n, t)) return function(i, l, s) {
                var a, f = Kw(l, s);
                return f ? "value" in f ? f.value : (a = f.get) === null || a === void 0 ? void 0 : a.call(i.k) : void 0
            }(e, n, t);
            var r = n[t];
            return e.I || !yi(r) ? r : r === uh(e.t, t) ? (sh(e), e.o[t] = Ag(e.A.h, r, e)) : r
        },
        has: function(e, t) {
            return t in _o(e)
        },
        ownKeys: function(e) {
            return Reflect.ownKeys(_o(e))
        },
        set: function(e, t, n) {
            var r = Kw(_o(e), t);
            if (r?.set) return r.set.call(e.k, n), !0;
            if (!e.P) {
                var i = uh(_o(e), t),
                    l = i?.[dt];
                if (l && l.t === n) return e.o[t] = n, e.R[t] = !1, !0;
                if (ok(n, i) && (n !== void 0 || Ll(e.t, t))) return !0;
                sh(e), $i(e)
            }
            return e.o[t] === n && (n !== void 0 || t in e.o) || Number.isNaN(n) && Number.isNaN(e.o[t]) || (e.o[t] = n, e.R[t] = !0), !0
        },
        deleteProperty: function(e, t) {
            return uh(e.t, t) !== void 0 || t in e.t ? (e.R[t] = !1, sh(e), $i(e)) : delete e.R[t], e.o && delete e.o[t], !0
        },
        getOwnPropertyDescriptor: function(e, t) {
            var n = _o(e),
                r = Reflect.getOwnPropertyDescriptor(n, t);
            return r && {
                writable: !0,
                configurable: e.i !== 1 || t !== "length",
                enumerable: r.enumerable,
                value: n[t]
            }
        },
        defineProperty: function() {
            kr(11)
        },
        getPrototypeOf: function(e) {
            return Object.getPrototypeOf(e.t)
        },
        setPrototypeOf: function() {
            kr(12)
        }
    },
    Hu = {};
jo(_s, function(e, t) {
    Hu[e] = function() {
        return arguments[0] = arguments[0][0], t.apply(this, arguments)
    }
}), Hu.deleteProperty = function(e, t) {
    return Hu.set.call(this, e, t, void 0)
}, Hu.set = function(e, t, n) {
    return _s.set.call(this, e[0], t, n, e[0])
};
var v3 = function() {
        function e(n) {
            var r = this;
            this.O = Xw, this.D = !0, this.produce = function(i, l, s) {
                if (typeof i == "function" && typeof l != "function") {
                    var a = l;
                    l = i;
                    var f = r;
                    return function(S) {
                        var A = this;
                        S === void 0 && (S = a);
                        for (var y = arguments.length, x = Array(y > 1 ? y - 1 : 0), k = 1; k < y; k++) x[k - 1] = arguments[k];
                        return f.produce(S, function(I) {
                            var D;
                            return (D = l).call.apply(D, [A, I].concat(x))
                        })
                    }
                }
                var d;
                if (typeof l != "function" && kr(6), s !== void 0 && typeof s != "function" && kr(7), yi(i)) {
                    var p = Gw(r),
                        h = Ag(r, i, void 0),
                        v = !0;
                    try {
                        d = l(h), v = !1
                    } finally {
                        v ? Vc(p) : Pg(p)
                    }
                    return typeof Promise < "u" && d instanceof Promise ? d.then(function(S) {
                        return oh(p, s), lh(S, p)
                    }, function(S) {
                        throw Vc(p), S
                    }) : (oh(p, s), lh(d, p))
                }
                if (!i || typeof i != "object") {
                    if ((d = l(i)) === void 0 && (d = i), d === lk && (d = void 0), r.D && pv(d, !0), s) {
                        var m = [],
                            E = [];
                        Wr("Patches").M(i, d, m, E), s(m, E)
                    }
                    return d
                }
                kr(21, i)
            }, this.produceWithPatches = function(i, l) {
                if (typeof i == "function") return function(d) {
                    for (var p = arguments.length, h = Array(p > 1 ? p - 1 : 0), v = 1; v < p; v++) h[v - 1] = arguments[v];
                    return r.produceWithPatches(d, function(m) {
                        return i.apply(void 0, [m].concat(h))
                    })
                };
                var s, a, f = r.produce(i, l, function(d, p) {
                    s = d, a = p
                });
                return typeof Promise < "u" && f instanceof Promise ? f.then(function(d) {
                    return [d, s, a]
                }) : [f, s, a]
            }, typeof n?.useProxies == "boolean" && this.setUseProxies(n.useProxies), typeof n?.autoFreeze == "boolean" && this.setAutoFreeze(n.autoFreeze)
        }
        var t = e.prototype;
        return t.createDraft = function(n) {
            yi(n) || kr(8), lo(n) && (n = Dg(n));
            var r = Gw(this),
                i = Ag(this, n, void 0);
            return i[dt].C = !0, Pg(r), i
        }, t.finishDraft = function(n, r) {
            var i = n && n[dt],
                l = i.A;
            return oh(l, r), lh(void 0, l)
        }, t.setAutoFreeze = function(n) {
            this.D = n
        }, t.setUseProxies = function(n) {
            n && !Xw && kr(20), this.O = n
        }, t.applyPatches = function(n, r) {
            var i;
            for (i = r.length - 1; i >= 0; i--) {
                var l = r[i];
                if (l.path.length === 0 && l.op === "replace") {
                    n = l.value;
                    break
                }
            }
            i > -1 && (r = r.slice(i + 1));
            var s = Wr("Patches").$;
            return lo(n) ? s(n, r) : this.produce(n, function(a) {
                return s(a, r)
            })
        }, e
    }(),
    Hn = new v3,
    sk = Hn.produce;
Hn.produceWithPatches.bind(Hn);
Hn.setAutoFreeze.bind(Hn);
Hn.setUseProxies.bind(Hn);
Hn.applyPatches.bind(Hn);
Hn.createDraft.bind(Hn);
Hn.finishDraft.bind(Hn);

function ak(e) {
    var t = function(r) {
        var i = r.dispatch,
            l = r.getState;
        return function(s) {
            return function(a) {
                return typeof a == "function" ? a(i, l, e) : s(a)
            }
        }
    };
    return t
}
var ck = ak();
ck.withExtraArgument = ak;
const Jw = ck;
var fk = globalThis && globalThis.__extends || function() {
        var e = function(t, n) {
            return e = Object.setPrototypeOf || {
                __proto__: []
            }
            instanceof Array && function(r, i) {
                r.__proto__ = i
            } || function(r, i) {
                for (var l in i) Object.prototype.hasOwnProperty.call(i, l) && (r[l] = i[l])
            }, e(t, n)
        };
        return function(t, n) {
            if (typeof n != "function" && n !== null) throw new TypeError("Class extends value " + String(n) + " is not a constructor or null");
            e(t, n);

            function r() {
                this.constructor = t
            }
            t.prototype = n === null ? Object.create(n) : (r.prototype = n.prototype, new r)
        }
    }(),
    y3 = globalThis && globalThis.__generator || function(e, t) {
        var n = {
                label: 0,
                sent: function() {
                    if (l[0] & 1) throw l[1];
                    return l[1]
                },
                trys: [],
                ops: []
            },
            r, i, l, s;
        return s = {
            next: a(0),
            throw: a(1),
            return: a(2)
        }, typeof Symbol == "function" && (s[Symbol.iterator] = function() {
            return this
        }), s;

        function a(d) {
            return function(p) {
                return f([d, p])
            }
        }

        function f(d) {
            if (r) throw new TypeError("Generator is already executing.");
            for (; n;) try {
                if (r = 1, i && (l = d[0] & 2 ? i.return : d[0] ? i.throw || ((l = i.return) && l.call(i), 0) : i.next) && !(l = l.call(i, d[1])).done) return l;
                switch (i = 0, l && (d = [d[0] & 2, l.value]), d[0]) {
                    case 0:
                    case 1:
                        l = d;
                        break;
                    case 4:
                        return n.label++, {
                            value: d[1],
                            done: !1
                        };
                    case 5:
                        n.label++, i = d[1], d = [0];
                        continue;
                    case 7:
                        d = n.ops.pop(), n.trys.pop();
                        continue;
                    default:
                        if (l = n.trys, !(l = l.length > 0 && l[l.length - 1]) && (d[0] === 6 || d[0] === 2)) {
                            n = 0;
                            continue
                        }
                        if (d[0] === 3 && (!l || d[1] > l[0] && d[1] < l[3])) {
                            n.label = d[1];
                            break
                        }
                        if (d[0] === 6 && n.label < l[1]) {
                            n.label = l[1], l = d;
                            break
                        }
                        if (l && n.label < l[2]) {
                            n.label = l[2], n.ops.push(d);
                            break
                        }
                        l[2] && n.ops.pop(), n.trys.pop();
                        continue
                }
                d = t.call(e, n)
            } catch (p) {
                d = [6, p], i = 0
            } finally {
                r = l = 0
            }
            if (d[0] & 5) throw d[1];
            return {
                value: d[0] ? d[1] : void 0,
                done: !0
            }
        }
    },
    Ql = globalThis && globalThis.__spreadArray || function(e, t) {
        for (var n = 0, r = t.length, i = e.length; n < r; n++, i++) e[i] = t[n];
        return e
    },
    w3 = Object.defineProperty,
    x3 = Object.defineProperties,
    S3 = Object.getOwnPropertyDescriptors,
    ex = Object.getOwnPropertySymbols,
    E3 = Object.prototype.hasOwnProperty,
    C3 = Object.prototype.propertyIsEnumerable,
    tx = function(e, t, n) {
        return t in e ? w3(e, t, {
            enumerable: !0,
            configurable: !0,
            writable: !0,
            value: n
        }) : e[t] = n
    },
    Ji = function(e, t) {
        for (var n in t || (t = {})) E3.call(t, n) && tx(e, n, t[n]);
        if (ex)
            for (var r = 0, i = ex(t); r < i.length; r++) {
                var n = i[r];
                C3.call(t, n) && tx(e, n, t[n])
            }
        return e
    },
    ah = function(e, t) {
        return x3(e, S3(t))
    },
    k3 = function(e, t, n) {
        return new Promise(function(r, i) {
            var l = function(f) {
                    try {
                        a(n.next(f))
                    } catch (d) {
                        i(d)
                    }
                },
                s = function(f) {
                    try {
                        a(n.throw(f))
                    } catch (d) {
                        i(d)
                    }
                },
                a = function(f) {
                    return f.done ? r(f.value) : Promise.resolve(f.value).then(l, s)
                };
            a((n = n.apply(e, t)).next())
        })
    },
    b3 = typeof window < "u" && window.__REDUX_DEVTOOLS_EXTENSION_COMPOSE__ ? window.__REDUX_DEVTOOLS_EXTENSION_COMPOSE__ : function() {
        if (arguments.length !== 0) return typeof arguments[0] == "object" ? jc : jc.apply(null, arguments)
    };

function _3(e) {
    if (typeof e != "object" || e === null) return !1;
    var t = Object.getPrototypeOf(e);
    if (t === null) return !0;
    for (var n = t; Object.getPrototypeOf(n) !== null;) n = Object.getPrototypeOf(n);
    return t === n
}
var O3 = function(e) {
    return e && typeof e.match == "function"
};

function eo(e, t) {
    function n() {
        for (var r = [], i = 0; i < arguments.length; i++) r[i] = arguments[i];
        if (t) {
            var l = t.apply(void 0, r);
            if (!l) throw new Error("prepareAction did not return an object");
            return Ji(Ji({
                type: e,
                payload: l.payload
            }, "meta" in l && {
                meta: l.meta
            }), "error" in l && {
                error: l.error
            })
        }
        return {
            type: e,
            payload: r[0]
        }
    }
    return n.toString = function() {
        return "" + e
    }, n.type = e, n.match = function(r) {
        return r.type === e
    }, n
}
var I3 = function(e) {
        fk(t, e);

        function t() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            var i = e.apply(this, n) || this;
            return Object.setPrototypeOf(i, t.prototype), i
        }
        return Object.defineProperty(t, Symbol.species, {
            get: function() {
                return t
            },
            enumerable: !1,
            configurable: !0
        }), t.prototype.concat = function() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            return e.prototype.concat.apply(this, n)
        }, t.prototype.prepend = function() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            return n.length === 1 && Array.isArray(n[0]) ? new(t.bind.apply(t, Ql([void 0], n[0].concat(this)))) : new(t.bind.apply(t, Ql([void 0], n.concat(this))))
        }, t
    }(Array),
    T3 = function(e) {
        fk(t, e);

        function t() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            var i = e.apply(this, n) || this;
            return Object.setPrototypeOf(i, t.prototype), i
        }
        return Object.defineProperty(t, Symbol.species, {
            get: function() {
                return t
            },
            enumerable: !1,
            configurable: !0
        }), t.prototype.concat = function() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            return e.prototype.concat.apply(this, n)
        }, t.prototype.prepend = function() {
            for (var n = [], r = 0; r < arguments.length; r++) n[r] = arguments[r];
            return n.length === 1 && Array.isArray(n[0]) ? new(t.bind.apply(t, Ql([void 0], n[0].concat(this)))) : new(t.bind.apply(t, Ql([void 0], n.concat(this))))
        }, t
    }(Array);

function Lg(e) {
    return yi(e) ? sk(e, function() {}) : e
}

function R3(e) {
    return typeof e == "boolean"
}

function P3() {
    return function(t) {
        return A3(t)
    }
}

function A3(e) {
    e === void 0 && (e = {});
    var t = e.thunk,
        n = t === void 0 ? !0 : t;
    e.immutableCheck, e.serializableCheck, e.actionCreatorCheck;
    var r = new I3;
    return n && (R3(n) ? r.push(Jw) : r.push(Jw.withExtraArgument(n.extraArgument))), r
}
var D3 = !0;

function N3(e) {
    var t = P3(),
        n = e || {},
        r = n.reducer,
        i = r === void 0 ? void 0 : r,
        l = n.middleware,
        s = l === void 0 ? t() : l,
        a = n.devTools,
        f = a === void 0 ? !0 : a,
        d = n.preloadedState,
        p = d === void 0 ? void 0 : d,
        h = n.enhancers,
        v = h === void 0 ? void 0 : h,
        m;
    if (typeof i == "function") m = i;
    else if (_3(i)) m = rM(i);
    else throw new Error('"reducer" is a required argument, and must be a function or an object of functions that can be passed to combineReducers');
    var E = s;
    typeof E == "function" && (E = E(t));
    var S = iM.apply(void 0, E),
        A = jc;
    f && (A = b3(Ji({
        trace: !D3
    }, typeof f == "object" && f)));
    var y = new T3(S),
        x = y;
    Array.isArray(v) ? x = Ql([S], v) : typeof v == "function" && (x = v(y));
    var k = A.apply(void 0, x);
    return rv(m, p, k)
}

function dk(e) {
    var t = {},
        n = [],
        r, i = {
            addCase: function(l, s) {
                var a = typeof l == "string" ? l : l.type;
                if (!a) throw new Error("`builder.addCase` cannot be called with an empty action type");
                if (a in t) throw new Error("`builder.addCase` cannot be called with two reducers for the same action type");
                return t[a] = s, i
            },
            addMatcher: function(l, s) {
                return n.push({
                    matcher: l,
                    reducer: s
                }), i
            },
            addDefaultCase: function(l) {
                return r = l, i
            }
        };
    return e(i), [t, n, r]
}

function L3(e) {
    return typeof e == "function"
}

function M3(e, t, n, r) {
    n === void 0 && (n = []);
    var i = typeof t == "function" ? dk(t) : [t, n, r],
        l = i[0],
        s = i[1],
        a = i[2],
        f;
    if (L3(e)) f = function() {
        return Lg(e())
    };
    else {
        var d = Lg(e);
        f = function() {
            return d
        }
    }

    function p(h, v) {
        h === void 0 && (h = f());
        var m = Ql([l[v.type]], s.filter(function(E) {
            var S = E.matcher;
            return S(v)
        }).map(function(E) {
            var S = E.reducer;
            return S
        }));
        return m.filter(function(E) {
            return !!E
        }).length === 0 && (m = [a]), m.reduce(function(E, S) {
            if (S)
                if (lo(E)) {
                    var A = E,
                        y = S(A, v);
                    return y === void 0 ? E : y
                } else {
                    if (yi(E)) return sk(E, function(x) {
                        return S(x, v)
                    });
                    var y = S(E, v);
                    if (y === void 0) {
                        if (E === null) return E;
                        throw Error("A case reducer on a non-draftable value must not return undefined")
                    }
                    return y
                } return E
        }, h)
    }
    return p.getInitialState = f, p
}

function F3(e, t) {
    return e + "/" + t
}

function Kf(e) {
    var t = e.name;
    if (!t) throw new Error("`name` is a required option for createSlice");
    typeof process < "u";
    var n = typeof e.initialState == "function" ? e.initialState : Lg(e.initialState),
        r = e.reducers || {},
        i = Object.keys(r),
        l = {},
        s = {},
        a = {};
    i.forEach(function(p) {
        var h = r[p],
            v = F3(t, p),
            m, E;
        "reducer" in h ? (m = h.reducer, E = h.prepare) : m = h, l[p] = m, s[v] = m, a[p] = E ? eo(v, E) : eo(v)
    });

    function f() {
        var p = typeof e.extraReducers == "function" ? dk(e.extraReducers) : [e.extraReducers],
            h = p[0],
            v = h === void 0 ? {} : h,
            m = p[1],
            E = m === void 0 ? [] : m,
            S = p[2],
            A = S === void 0 ? void 0 : S,
            y = Ji(Ji({}, v), s);
        return M3(n, function(x) {
            for (var k in y) x.addCase(k, y[k]);
            for (var I = 0, D = E; I < D.length; I++) {
                var O = D[I];
                x.addMatcher(O.matcher, O.reducer)
            }
            A && x.addDefaultCase(A)
        })
    }
    var d;
    return {
        name: t,
        reducer: function(p, h) {
            return d || (d = f()), d(p, h)
        },
        actions: a,
        caseReducers: l,
        getInitialState: function() {
            return d || (d = f()), d.getInitialState()
        }
    }
}
var z3 = "ModuleSymbhasOwnPr-0123456789ABCDEFGHNRVfgctiUvz_KqYTJkLxpZXIjQW",
    $3 = function(e) {
        e === void 0 && (e = 21);
        for (var t = "", n = e; n--;) t += z3[Math.random() * 64 | 0];
        return t
    },
    B3 = ["name", "message", "stack", "code"],
    ch = function() {
        function e(t, n) {
            this.payload = t, this.meta = n
        }
        return e
    }(),
    nx = function() {
        function e(t, n) {
            this.payload = t, this.meta = n
        }
        return e
    }(),
    U3 = function(e) {
        if (typeof e == "object" && e !== null) {
            for (var t = {}, n = 0, r = B3; n < r.length; n++) {
                var i = r[n];
                typeof e[i] == "string" && (t[i] = e[i])
            }
            return t
        }
        return {
            message: String(e)
        }
    },
    mv = function() {
        function e(t, n, r) {
            var i = eo(t + "/fulfilled", function(d, p, h, v) {
                    return {
                        payload: d,
                        meta: ah(Ji({}, v || {}), {
                            arg: h,
                            requestId: p,
                            requestStatus: "fulfilled"
                        })
                    }
                }),
                l = eo(t + "/pending", function(d, p, h) {
                    return {
                        payload: void 0,
                        meta: ah(Ji({}, h || {}), {
                            arg: p,
                            requestId: d,
                            requestStatus: "pending"
                        })
                    }
                }),
                s = eo(t + "/rejected", function(d, p, h, v, m) {
                    return {
                        payload: v,
                        error: (r && r.serializeError || U3)(d || "Rejected"),
                        meta: ah(Ji({}, m || {}), {
                            arg: h,
                            requestId: p,
                            rejectedWithValue: !!v,
                            requestStatus: "rejected",
                            aborted: d?.name === "AbortError",
                            condition: d?.name === "ConditionError"
                        })
                    }
                }),
                a = typeof AbortController < "u" ? AbortController : function() {
                    function d() {
                        this.signal = {
                            aborted: !1,
                            addEventListener: function() {},
                            dispatchEvent: function() {
                                return !1
                            },
                            onabort: function() {},
                            removeEventListener: function() {},
                            reason: void 0,
                            throwIfAborted: function() {}
                        }
                    }
                    return d.prototype.abort = function() {}, d
                }();

            function f(d) {
                return function(p, h, v) {
                    var m = r?.idGenerator ? r.idGenerator(d) : $3(),
                        E = new a,
                        S;

                    function A(x) {
                        S = x, E.abort()
                    }
                    var y = function() {
                        return k3(this, null, function() {
                            var x, k, I, D, O, L, z;
                            return y3(this, function(G) {
                                switch (G.label) {
                                    case 0:
                                        return G.trys.push([0, 4, , 5]), D = (x = r?.condition) == null ? void 0 : x.call(r, d, {
                                            getState: h,
                                            extra: v
                                        }), j3(D) ? [4, D] : [3, 2];
                                    case 1:
                                        D = G.sent(), G.label = 2;
                                    case 2:
                                        if (D === !1 || E.signal.aborted) throw {
                                            name: "ConditionError",
                                            message: "Aborted due to condition callback returning false."
                                        };
                                        return O = new Promise(function(q, B) {
                                            return E.signal.addEventListener("abort", function() {
                                                return B({
                                                    name: "AbortError",
                                                    message: S || "Aborted"
                                                })
                                            })
                                        }), p(l(m, d, (k = r?.getPendingMeta) == null ? void 0 : k.call(r, {
                                            requestId: m,
                                            arg: d
                                        }, {
                                            getState: h,
                                            extra: v
                                        }))), [4, Promise.race([O, Promise.resolve(n(d, {
                                            dispatch: p,
                                            getState: h,
                                            extra: v,
                                            requestId: m,
                                            signal: E.signal,
                                            abort: A,
                                            rejectWithValue: function(q, B) {
                                                return new ch(q, B)
                                            },
                                            fulfillWithValue: function(q, B) {
                                                return new nx(q, B)
                                            }
                                        })).then(function(q) {
                                            if (q instanceof ch) throw q;
                                            return q instanceof nx ? i(q.payload, m, d, q.meta) : i(q, m, d)
                                        })])];
                                    case 3:
                                        return I = G.sent(), [3, 5];
                                    case 4:
                                        return L = G.sent(), I = L instanceof ch ? s(null, m, d, L.payload, L.meta) : s(L, m, d), [3, 5];
                                    case 5:
                                        return z = r && !r.dispatchConditionRejection && s.match(I) && I.meta.condition, z || p(I), [2, I]
                                }
                            })
                        })
                    }();
                    return Object.assign(y, {
                        abort: A,
                        requestId: m,
                        arg: d,
                        unwrap: function() {
                            return y.then(H3)
                        }
                    })
                }
            }
            return Object.assign(f, {
                pending: l,
                rejected: s,
                fulfilled: i,
                typePrefix: t
            })
        }
        return e.withTypes = function() {
            return e
        }, e
    }();

function H3(e) {
    if (e.meta && e.meta.rejectedWithValue) throw e.payload;
    if (e.error) throw e.error;
    return e.payload
}

function j3(e) {
    return e !== null && typeof e == "object" && typeof e.then == "function"
}
var W3 = function(e, t) {
    return O3(e) ? e.match(t) : e(t)
};

function vv() {
    for (var e = [], t = 0; t < arguments.length; t++) e[t] = arguments[t];
    return function(n) {
        return e.some(function(r) {
            return W3(r, n)
        })
    }
}

function yv(e, t) {
    if (!e || !e.meta) return !1;
    var n = typeof e.meta.requestId == "string",
        r = t.indexOf(e.meta.requestStatus) > -1;
    return n && r
}

function wv(e) {
    return typeof e[0] == "function" && "pending" in e[0] && "fulfilled" in e[0] && "rejected" in e[0]
}

function pk() {
    for (var e = [], t = 0; t < arguments.length; t++) e[t] = arguments[t];
    return e.length === 0 ? function(n) {
        return yv(n, ["pending"])
    } : wv(e) ? function(n) {
        var r = e.map(function(l) {
                return l.pending
            }),
            i = vv.apply(void 0, r);
        return i(n)
    } : pk()(e[0])
}

function hk() {
    for (var e = [], t = 0; t < arguments.length; t++) e[t] = arguments[t];
    return e.length === 0 ? function(n) {
        return yv(n, ["rejected"])
    } : wv(e) ? function(n) {
        var r = e.map(function(l) {
                return l.rejected
            }),
            i = vv.apply(void 0, r);
        return i(n)
    } : hk()(e[0])
}

function gk() {
    for (var e = [], t = 0; t < arguments.length; t++) e[t] = arguments[t];
    return e.length === 0 ? function(n) {
        return yv(n, ["fulfilled"])
    } : wv(e) ? function(n) {
        var r = e.map(function(l) {
                return l.fulfilled
            }),
            i = vv.apply(void 0, r);
        return i(n)
    } : gk()(e[0])
}
var xv = "listenerMiddleware";
eo(xv + "/add");
eo(xv + "/removeAll");
eo(xv + "/remove");
var rx;
typeof queueMicrotask == "function" && queueMicrotask.bind(typeof window < "u" ? window : typeof global < "u" ? global : globalThis);
p3();
var Xt = (e => (e.PLAYER = "player", e.SHOP = "shop", e.CONTAINER = "container", e.CRAFTING = "crafting", e))(Xt || {}),
    Kc = {
        exports: {}
    };
/**
 * @license
 * Lodash <https://lodash.com/>
 * Copyright OpenJS Foundation and other contributors <https://openjsf.org/>
 * Released under MIT license <https://lodash.com/license>
 * Based on Underscore.js 1.8.3 <http://underscorejs.org/LICENSE>
 * Copyright Jeremy Ashkenas, DocumentCloud and Investigative Reporters & Editors
 */
Kc.exports;
(function(e, t) {
    (function() {
        var n, r = "4.17.21",
            i = 200,
            l = "Unsupported core-js use. Try https://npms.io/search?q=ponyfill.",
            s = "Expected a function",
            a = "Invalid `variable` option passed into `_.template`",
            f = "__lodash_hash_undefined__",
            d = 500,
            p = "__lodash_placeholder__",
            h = 1,
            v = 2,
            m = 4,
            E = 1,
            S = 2,
            A = 1,
            y = 2,
            x = 4,
            k = 8,
            I = 16,
            D = 32,
            O = 64,
            L = 128,
            z = 256,
            G = 512,
            q = 30,
            B = "...",
            Q = 800,
            U = 16,
            H = 1,
            ee = 2,
            le = 3,
            oe = 1 / 0,
            $ = 9007199254740991,
            Z = 17976931348623157e292,
            _ = 0 / 0,
            ne = 4294967295,
            ae = ne - 1,
            T = ne >>> 1,
            de = [
                ["ary", L],
                ["bind", A],
                ["bindKey", y],
                ["curry", k],
                ["curryRight", I],
                ["flip", G],
                ["partial", D],
                ["partialRight", O],
                ["rearg", z]
            ],
            Re = "[object Arguments]",
            me = "[object Array]",
            Ae = "[object AsyncFunction]",
            Se = "[object Boolean]",
            Me = "[object Date]",
            Ie = "[object DOMException]",
            Be = "[object Error]",
            Fe = "[object Function]",
            qe = "[object GeneratorFunction]",
            yt = "[object Map]",
            Gn = "[object Number]",
            he = "[object Null]",
            ct = "[object Object]",
            Mt = "[object Promise]",
            Cn = "[object Proxy]",
            kn = "[object RegExp]",
            jt = "[object Set]",
            Rr = "[object String]",
            Yr = "[object Symbol]",
            Yo = "[object Undefined]",
            Pr = "[object WeakMap]",
            qn = "[object WeakSet]",
            V = "[object ArrayBuffer]",
            re = "[object DataView]",
            pe = "[object Float32Array]",
            Ue = "[object Float64Array]",
            He = "[object Int8Array]",
            Jt = "[object Int16Array]",
            Kn = "[object Int32Array]",
            bn = "[object Uint8Array]",
            Xr = "[object Uint8ClampedArray]",
            Zr = "[object Uint16Array]",
            lt = "[object Uint32Array]",
            cu = /\b__p \+= '';/g,
            gr = /\b(__p \+=) '' \+/g,
            r_ = /(__e\(.*?\)|\b__t\)) \+\n'';/g,
            Kv = /&(?:amp|lt|gt|quot|#39);/g,
            Qv = /[&<>"']/g,
            i_ = RegExp(Kv.source),
            o_ = RegExp(Qv.source),
            l_ = /<%-([\s\S]+?)%>/g,
            u_ = /<%([\s\S]+?)%>/g,
            Yv = /<%=([\s\S]+?)%>/g,
            s_ = /\.|\[(?:[^[\]]*|(["'])(?:(?!\1)[^\\]|\\.)*?\1)\]/,
            a_ = /^\w*$/,
            c_ = /[^.[\]]+|\[(?:(-?\d+(?:\.\d+)?)|(["'])((?:(?!\2)[^\\]|\\.)*?)\2)\]|(?=(?:\.|\[\])(?:\.|\[\]|$))/g,
            gd = /[\\^$.*+?()[\]{}|]/g,
            f_ = RegExp(gd.source),
            md = /^\s+/,
            d_ = /\s/,
            p_ = /\{(?:\n\/\* \[wrapped with .+\] \*\/)?\n?/,
            h_ = /\{\n\/\* \[wrapped with (.+)\] \*/,
            g_ = /,? & /,
            m_ = /[^\x00-\x2f\x3a-\x40\x5b-\x60\x7b-\x7f]+/g,
            v_ = /[()=,{}\[\]\/\s]/,
            y_ = /\\(\\)?/g,
            w_ = /\$\{([^\\}]*(?:\\.[^\\}]*)*)\}/g,
            Xv = /\w*$/,
            x_ = /^[-+]0x[0-9a-f]+$/i,
            S_ = /^0b[01]+$/i,
            E_ = /^\[object .+?Constructor\]$/,
            C_ = /^0o[0-7]+$/i,
            k_ = /^(?:0|[1-9]\d*)$/,
            b_ = /[\xc0-\xd6\xd8-\xf6\xf8-\xff\u0100-\u017f]/g,
            Bs = /($^)/,
            __ = /['\n\r\u2028\u2029\\]/g,
            Us = "\\ud800-\\udfff",
            O_ = "\\u0300-\\u036f",
            I_ = "\\ufe20-\\ufe2f",
            T_ = "\\u20d0-\\u20ff",
            Zv = O_ + I_ + T_,
            Jv = "\\u2700-\\u27bf",
            ey = "a-z\\xdf-\\xf6\\xf8-\\xff",
            R_ = "\\xac\\xb1\\xd7\\xf7",
            P_ = "\\x00-\\x2f\\x3a-\\x40\\x5b-\\x60\\x7b-\\xbf",
            A_ = "\\u2000-\\u206f",
            D_ = " \\t\\x0b\\f\\xa0\\ufeff\\n\\r\\u2028\\u2029\\u1680\\u180e\\u2000\\u2001\\u2002\\u2003\\u2004\\u2005\\u2006\\u2007\\u2008\\u2009\\u200a\\u202f\\u205f\\u3000",
            ty = "A-Z\\xc0-\\xd6\\xd8-\\xde",
            ny = "\\ufe0e\\ufe0f",
            ry = R_ + P_ + A_ + D_,
            vd = "['’]",
            N_ = "[" + Us + "]",
            iy = "[" + ry + "]",
            Hs = "[" + Zv + "]",
            oy = "\\d+",
            L_ = "[" + Jv + "]",
            ly = "[" + ey + "]",
            uy = "[^" + Us + ry + oy + Jv + ey + ty + "]",
            yd = "\\ud83c[\\udffb-\\udfff]",
            M_ = "(?:" + Hs + "|" + yd + ")",
            sy = "[^" + Us + "]",
            wd = "(?:\\ud83c[\\udde6-\\uddff]){2}",
            xd = "[\\ud800-\\udbff][\\udc00-\\udfff]",
            Xo = "[" + ty + "]",
            ay = "\\u200d",
            cy = "(?:" + ly + "|" + uy + ")",
            F_ = "(?:" + Xo + "|" + uy + ")",
            fy = "(?:" + vd + "(?:d|ll|m|re|s|t|ve))?",
            dy = "(?:" + vd + "(?:D|LL|M|RE|S|T|VE))?",
            py = M_ + "?",
            hy = "[" + ny + "]?",
            z_ = "(?:" + ay + "(?:" + [sy, wd, xd].join("|") + ")" + hy + py + ")*",
            $_ = "\\d*(?:1st|2nd|3rd|(?![123])\\dth)(?=\\b|[A-Z_])",
            B_ = "\\d*(?:1ST|2ND|3RD|(?![123])\\dTH)(?=\\b|[a-z_])",
            gy = hy + py + z_,
            U_ = "(?:" + [L_, wd, xd].join("|") + ")" + gy,
            H_ = "(?:" + [sy + Hs + "?", Hs, wd, xd, N_].join("|") + ")",
            j_ = RegExp(vd, "g"),
            W_ = RegExp(Hs, "g"),
            Sd = RegExp(yd + "(?=" + yd + ")|" + H_ + gy, "g"),
            V_ = RegExp([Xo + "?" + ly + "+" + fy + "(?=" + [iy, Xo, "$"].join("|") + ")", F_ + "+" + dy + "(?=" + [iy, Xo + cy, "$"].join("|") + ")", Xo + "?" + cy + "+" + fy, Xo + "+" + dy, B_, $_, oy, U_].join("|"), "g"),
            G_ = RegExp("[" + ay + Us + Zv + ny + "]"),
            q_ = /[a-z][A-Z]|[A-Z]{2}[a-z]|[0-9][a-zA-Z]|[a-zA-Z][0-9]|[^a-zA-Z0-9 ]/,
            K_ = ["Array", "Buffer", "DataView", "Date", "Error", "Float32Array", "Float64Array", "Function", "Int8Array", "Int16Array", "Int32Array", "Map", "Math", "Object", "Promise", "RegExp", "Set", "String", "Symbol", "TypeError", "Uint8Array", "Uint8ClampedArray", "Uint16Array", "Uint32Array", "WeakMap", "_", "clearTimeout", "isFinite", "parseInt", "setTimeout"],
            Q_ = -1,
            ut = {};
        ut[pe] = ut[Ue] = ut[He] = ut[Jt] = ut[Kn] = ut[bn] = ut[Xr] = ut[Zr] = ut[lt] = !0, ut[Re] = ut[me] = ut[V] = ut[Se] = ut[re] = ut[Me] = ut[Be] = ut[Fe] = ut[yt] = ut[Gn] = ut[ct] = ut[kn] = ut[jt] = ut[Rr] = ut[Pr] = !1;
        var nt = {};
        nt[Re] = nt[me] = nt[V] = nt[re] = nt[Se] = nt[Me] = nt[pe] = nt[Ue] = nt[He] = nt[Jt] = nt[Kn] = nt[yt] = nt[Gn] = nt[ct] = nt[kn] = nt[jt] = nt[Rr] = nt[Yr] = nt[bn] = nt[Xr] = nt[Zr] = nt[lt] = !0, nt[Be] = nt[Fe] = nt[Pr] = !1;
        var Y_ = {
                À: "A",
                Á: "A",
                Â: "A",
                Ã: "A",
                Ä: "A",
                Å: "A",
                à: "a",
                á: "a",
                â: "a",
                ã: "a",
                ä: "a",
                å: "a",
                Ç: "C",
                ç: "c",
                Ð: "D",
                ð: "d",
                È: "E",
                É: "E",
                Ê: "E",
                Ë: "E",
                è: "e",
                é: "e",
                ê: "e",
                ë: "e",
                Ì: "I",
                Í: "I",
                Î: "I",
                Ï: "I",
                ì: "i",
                í: "i",
                î: "i",
                ï: "i",
                Ñ: "N",
                ñ: "n",
                Ò: "O",
                Ó: "O",
                Ô: "O",
                Õ: "O",
                Ö: "O",
                Ø: "O",
                ò: "o",
                ó: "o",
                ô: "o",
                õ: "o",
                ö: "o",
                ø: "o",
                Ù: "U",
                Ú: "U",
                Û: "U",
                Ü: "U",
                ù: "u",
                ú: "u",
                û: "u",
                ü: "u",
                Ý: "Y",
                ý: "y",
                ÿ: "y",
                Æ: "Ae",
                æ: "ae",
                Þ: "Th",
                þ: "th",
                ß: "ss",
                Ā: "A",
                Ă: "A",
                Ą: "A",
                ā: "a",
                ă: "a",
                ą: "a",
                Ć: "C",
                Ĉ: "C",
                Ċ: "C",
                Č: "C",
                ć: "c",
                ĉ: "c",
                ċ: "c",
                č: "c",
                Ď: "D",
                Đ: "D",
                ď: "d",
                đ: "d",
                Ē: "E",
                Ĕ: "E",
                Ė: "E",
                Ę: "E",
                Ě: "E",
                ē: "e",
                ĕ: "e",
                ė: "e",
                ę: "e",
                ě: "e",
                Ĝ: "G",
                Ğ: "G",
                Ġ: "G",
                Ģ: "G",
                ĝ: "g",
                ğ: "g",
                ġ: "g",
                ģ: "g",
                Ĥ: "H",
                Ħ: "H",
                ĥ: "h",
                ħ: "h",
                Ĩ: "I",
                Ī: "I",
                Ĭ: "I",
                Į: "I",
                İ: "I",
                ĩ: "i",
                ī: "i",
                ĭ: "i",
                į: "i",
                ı: "i",
                Ĵ: "J",
                ĵ: "j",
                Ķ: "K",
                ķ: "k",
                ĸ: "k",
                Ĺ: "L",
                Ļ: "L",
                Ľ: "L",
                Ŀ: "L",
                Ł: "L",
                ĺ: "l",
                ļ: "l",
                ľ: "l",
                ŀ: "l",
                ł: "l",
                Ń: "N",
                Ņ: "N",
                Ň: "N",
                Ŋ: "N",
                ń: "n",
                ņ: "n",
                ň: "n",
                ŋ: "n",
                Ō: "O",
                Ŏ: "O",
                Ő: "O",
                ō: "o",
                ŏ: "o",
                ő: "o",
                Ŕ: "R",
                Ŗ: "R",
                Ř: "R",
                ŕ: "r",
                ŗ: "r",
                ř: "r",
                Ś: "S",
                Ŝ: "S",
                Ş: "S",
                Š: "S",
                ś: "s",
                ŝ: "s",
                ş: "s",
                š: "s",
                Ţ: "T",
                Ť: "T",
                Ŧ: "T",
                ţ: "t",
                ť: "t",
                ŧ: "t",
                Ũ: "U",
                Ū: "U",
                Ŭ: "U",
                Ů: "U",
                Ű: "U",
                Ų: "U",
                ũ: "u",
                ū: "u",
                ŭ: "u",
                ů: "u",
                ű: "u",
                ų: "u",
                Ŵ: "W",
                ŵ: "w",
                Ŷ: "Y",
                ŷ: "y",
                Ÿ: "Y",
                Ź: "Z",
                Ż: "Z",
                Ž: "Z",
                ź: "z",
                ż: "z",
                ž: "z",
                Ĳ: "IJ",
                ĳ: "ij",
                Œ: "Oe",
                œ: "oe",
                ŉ: "'n",
                ſ: "s"
            },
            X_ = {
                "&": "&amp;",
                "<": "&lt;",
                ">": "&gt;",
                '"': "&quot;",
                "'": "&#39;"
            },
            Z_ = {
                "&amp;": "&",
                "&lt;": "<",
                "&gt;": ">",
                "&quot;": '"',
                "&#39;": "'"
            },
            J_ = {
                "\\": "\\",
                "'": "'",
                "\n": "n",
                "\r": "r",
                "\u2028": "u2028",
                "\u2029": "u2029"
            },
            eO = parseFloat,
            tO = parseInt,
            my = typeof _u == "object" && _u && _u.Object === Object && _u,
            nO = typeof self == "object" && self && self.Object === Object && self,
            Ft = my || nO || Function("return this")(),
            Ed = t && !t.nodeType && t,
            go = Ed && !0 && e && !e.nodeType && e,
            vy = go && go.exports === Ed,
            Cd = vy && my.process,
            Qn = function() {
                try {
                    var M = go && go.require && go.require("util").types;
                    return M || Cd && Cd.binding && Cd.binding("util")
                } catch {}
            }(),
            yy = Qn && Qn.isArrayBuffer,
            wy = Qn && Qn.isDate,
            xy = Qn && Qn.isMap,
            Sy = Qn && Qn.isRegExp,
            Ey = Qn && Qn.isSet,
            Cy = Qn && Qn.isTypedArray;

        function _n(M, K, j) {
            switch (j.length) {
                case 0:
                    return M.call(K);
                case 1:
                    return M.call(K, j[0]);
                case 2:
                    return M.call(K, j[0], j[1]);
                case 3:
                    return M.call(K, j[0], j[1], j[2])
            }
            return M.apply(K, j)
        }

        function rO(M, K, j, se) {
            for (var Ee = -1, je = M == null ? 0 : M.length; ++Ee < je;) {
                var Ot = M[Ee];
                K(se, Ot, j(Ot), M)
            }
            return se
        }

        function Yn(M, K) {
            for (var j = -1, se = M == null ? 0 : M.length; ++j < se && K(M[j], j, M) !== !1;);
            return M
        }

        function iO(M, K) {
            for (var j = M == null ? 0 : M.length; j-- && K(M[j], j, M) !== !1;);
            return M
        }

        function ky(M, K) {
            for (var j = -1, se = M == null ? 0 : M.length; ++j < se;)
                if (!K(M[j], j, M)) return !1;
            return !0
        }

        function Ei(M, K) {
            for (var j = -1, se = M == null ? 0 : M.length, Ee = 0, je = []; ++j < se;) {
                var Ot = M[j];
                K(Ot, j, M) && (je[Ee++] = Ot)
            }
            return je
        }

        function js(M, K) {
            var j = M == null ? 0 : M.length;
            return !!j && Zo(M, K, 0) > -1
        }

        function kd(M, K, j) {
            for (var se = -1, Ee = M == null ? 0 : M.length; ++se < Ee;)
                if (j(K, M[se])) return !0;
            return !1
        }

        function ft(M, K) {
            for (var j = -1, se = M == null ? 0 : M.length, Ee = Array(se); ++j < se;) Ee[j] = K(M[j], j, M);
            return Ee
        }

        function Ci(M, K) {
            for (var j = -1, se = K.length, Ee = M.length; ++j < se;) M[Ee + j] = K[j];
            return M
        }

        function bd(M, K, j, se) {
            var Ee = -1,
                je = M == null ? 0 : M.length;
            for (se && je && (j = M[++Ee]); ++Ee < je;) j = K(j, M[Ee], Ee, M);
            return j
        }

        function oO(M, K, j, se) {
            var Ee = M == null ? 0 : M.length;
            for (se && Ee && (j = M[--Ee]); Ee--;) j = K(j, M[Ee], Ee, M);
            return j
        }

        function _d(M, K) {
            for (var j = -1, se = M == null ? 0 : M.length; ++j < se;)
                if (K(M[j], j, M)) return !0;
            return !1
        }
        var lO = Od("length");

        function uO(M) {
            return M.split("")
        }

        function sO(M) {
            return M.match(m_) || []
        }

        function by(M, K, j) {
            var se;
            return j(M, function(Ee, je, Ot) {
                if (K(Ee, je, Ot)) return se = je, !1
            }), se
        }

        function Ws(M, K, j, se) {
            for (var Ee = M.length, je = j + (se ? 1 : -1); se ? je-- : ++je < Ee;)
                if (K(M[je], je, M)) return je;
            return -1
        }

        function Zo(M, K, j) {
            return K === K ? xO(M, K, j) : Ws(M, _y, j)
        }

        function aO(M, K, j, se) {
            for (var Ee = j - 1, je = M.length; ++Ee < je;)
                if (se(M[Ee], K)) return Ee;
            return -1
        }

        function _y(M) {
            return M !== M
        }

        function Oy(M, K) {
            var j = M == null ? 0 : M.length;
            return j ? Td(M, K) / j : _
        }

        function Od(M) {
            return function(K) {
                return K == null ? n : K[M]
            }
        }

        function Id(M) {
            return function(K) {
                return M == null ? n : M[K]
            }
        }

        function Iy(M, K, j, se, Ee) {
            return Ee(M, function(je, Ot, et) {
                j = se ? (se = !1, je) : K(j, je, Ot, et)
            }), j
        }

        function cO(M, K) {
            var j = M.length;
            for (M.sort(K); j--;) M[j] = M[j].value;
            return M
        }

        function Td(M, K) {
            for (var j, se = -1, Ee = M.length; ++se < Ee;) {
                var je = K(M[se]);
                je !== n && (j = j === n ? je : j + je)
            }
            return j
        }

        function Rd(M, K) {
            for (var j = -1, se = Array(M); ++j < M;) se[j] = K(j);
            return se
        }

        function fO(M, K) {
            return ft(K, function(j) {
                return [j, M[j]]
            })
        }

        function Ty(M) {
            return M && M.slice(0, Dy(M) + 1).replace(md, "")
        }

        function On(M) {
            return function(K) {
                return M(K)
            }
        }

        function Pd(M, K) {
            return ft(K, function(j) {
                return M[j]
            })
        }

        function fu(M, K) {
            return M.has(K)
        }

        function Ry(M, K) {
            for (var j = -1, se = M.length; ++j < se && Zo(K, M[j], 0) > -1;);
            return j
        }

        function Py(M, K) {
            for (var j = M.length; j-- && Zo(K, M[j], 0) > -1;);
            return j
        }

        function dO(M, K) {
            for (var j = M.length, se = 0; j--;) M[j] === K && ++se;
            return se
        }
        var pO = Id(Y_),
            hO = Id(X_);

        function gO(M) {
            return "\\" + J_[M]
        }

        function mO(M, K) {
            return M == null ? n : M[K]
        }

        function Jo(M) {
            return G_.test(M)
        }

        function vO(M) {
            return q_.test(M)
        }

        function yO(M) {
            for (var K, j = []; !(K = M.next()).done;) j.push(K.value);
            return j
        }

        function Ad(M) {
            var K = -1,
                j = Array(M.size);
            return M.forEach(function(se, Ee) {
                j[++K] = [Ee, se]
            }), j
        }

        function Ay(M, K) {
            return function(j) {
                return M(K(j))
            }
        }

        function ki(M, K) {
            for (var j = -1, se = M.length, Ee = 0, je = []; ++j < se;) {
                var Ot = M[j];
                (Ot === K || Ot === p) && (M[j] = p, je[Ee++] = j)
            }
            return je
        }

        function Vs(M) {
            var K = -1,
                j = Array(M.size);
            return M.forEach(function(se) {
                j[++K] = se
            }), j
        }

        function wO(M) {
            var K = -1,
                j = Array(M.size);
            return M.forEach(function(se) {
                j[++K] = [se, se]
            }), j
        }

        function xO(M, K, j) {
            for (var se = j - 1, Ee = M.length; ++se < Ee;)
                if (M[se] === K) return se;
            return -1
        }

        function SO(M, K, j) {
            for (var se = j + 1; se--;)
                if (M[se] === K) return se;
            return se
        }

        function el(M) {
            return Jo(M) ? CO(M) : lO(M)
        }

        function mr(M) {
            return Jo(M) ? kO(M) : uO(M)
        }

        function Dy(M) {
            for (var K = M.length; K-- && d_.test(M.charAt(K)););
            return K
        }
        var EO = Id(Z_);

        function CO(M) {
            for (var K = Sd.lastIndex = 0; Sd.test(M);) ++K;
            return K
        }

        function kO(M) {
            return M.match(Sd) || []
        }

        function bO(M) {
            return M.match(V_) || []
        }
        var _O = function M(K) {
                K = K == null ? Ft : tl.defaults(Ft.Object(), K, tl.pick(Ft, K_));
                var j = K.Array,
                    se = K.Date,
                    Ee = K.Error,
                    je = K.Function,
                    Ot = K.Math,
                    et = K.Object,
                    Dd = K.RegExp,
                    OO = K.String,
                    Xn = K.TypeError,
                    Gs = j.prototype,
                    IO = je.prototype,
                    nl = et.prototype,
                    qs = K["__core-js_shared__"],
                    Ks = IO.toString,
                    Ke = nl.hasOwnProperty,
                    TO = 0,
                    Ny = function() {
                        var o = /[^.]+$/.exec(qs && qs.keys && qs.keys.IE_PROTO || "");
                        return o ? "Symbol(src)_1." + o : ""
                    }(),
                    Qs = nl.toString,
                    RO = Ks.call(et),
                    PO = Ft._,
                    AO = Dd("^" + Ks.call(Ke).replace(gd, "\\$&").replace(/hasOwnProperty|(function).*?(?=\\\()| for .+?(?=\\\])/g, "$1.*?") + "$"),
                    Ys = vy ? K.Buffer : n,
                    bi = K.Symbol,
                    Xs = K.Uint8Array,
                    Ly = Ys ? Ys.allocUnsafe : n,
                    Zs = Ay(et.getPrototypeOf, et),
                    My = et.create,
                    Fy = nl.propertyIsEnumerable,
                    Js = Gs.splice,
                    zy = bi ? bi.isConcatSpreadable : n,
                    du = bi ? bi.iterator : n,
                    mo = bi ? bi.toStringTag : n,
                    ea = function() {
                        try {
                            var o = So(et, "defineProperty");
                            return o({}, "", {}), o
                        } catch {}
                    }(),
                    DO = K.clearTimeout !== Ft.clearTimeout && K.clearTimeout,
                    NO = se && se.now !== Ft.Date.now && se.now,
                    LO = K.setTimeout !== Ft.setTimeout && K.setTimeout,
                    ta = Ot.ceil,
                    na = Ot.floor,
                    Nd = et.getOwnPropertySymbols,
                    MO = Ys ? Ys.isBuffer : n,
                    $y = K.isFinite,
                    FO = Gs.join,
                    zO = Ay(et.keys, et),
                    It = Ot.max,
                    Wt = Ot.min,
                    $O = se.now,
                    BO = K.parseInt,
                    By = Ot.random,
                    UO = Gs.reverse,
                    Ld = So(K, "DataView"),
                    pu = So(K, "Map"),
                    Md = So(K, "Promise"),
                    rl = So(K, "Set"),
                    hu = So(K, "WeakMap"),
                    gu = So(et, "create"),
                    ra = hu && new hu,
                    il = {},
                    HO = Eo(Ld),
                    jO = Eo(pu),
                    WO = Eo(Md),
                    VO = Eo(rl),
                    GO = Eo(hu),
                    ia = bi ? bi.prototype : n,
                    mu = ia ? ia.valueOf : n,
                    Uy = ia ? ia.toString : n;

                function C(o) {
                    if (wt(o) && !ke(o) && !(o instanceof Le)) {
                        if (o instanceof Zn) return o;
                        if (Ke.call(o, "__wrapped__")) return H0(o)
                    }
                    return new Zn(o)
                }
                var ol = function() {
                    function o() {}
                    return function(u) {
                        if (!ht(u)) return {};
                        if (My) return My(u);
                        o.prototype = u;
                        var c = new o;
                        return o.prototype = n, c
                    }
                }();

                function oa() {}

                function Zn(o, u) {
                    this.__wrapped__ = o, this.__actions__ = [], this.__chain__ = !!u, this.__index__ = 0, this.__values__ = n
                }
                C.templateSettings = {
                    escape: l_,
                    evaluate: u_,
                    interpolate: Yv,
                    variable: "",
                    imports: {
                        _: C
                    }
                }, C.prototype = oa.prototype, C.prototype.constructor = C, Zn.prototype = ol(oa.prototype), Zn.prototype.constructor = Zn;

                function Le(o) {
                    this.__wrapped__ = o, this.__actions__ = [], this.__dir__ = 1, this.__filtered__ = !1, this.__iteratees__ = [], this.__takeCount__ = ne, this.__views__ = []
                }

                function qO() {
                    var o = new Le(this.__wrapped__);
                    return o.__actions__ = cn(this.__actions__), o.__dir__ = this.__dir__, o.__filtered__ = this.__filtered__, o.__iteratees__ = cn(this.__iteratees__), o.__takeCount__ = this.__takeCount__, o.__views__ = cn(this.__views__), o
                }

                function KO() {
                    if (this.__filtered__) {
                        var o = new Le(this);
                        o.__dir__ = -1, o.__filtered__ = !0
                    } else o = this.clone(), o.__dir__ *= -1;
                    return o
                }

                function QO() {
                    var o = this.__wrapped__.value(),
                        u = this.__dir__,
                        c = ke(o),
                        g = u < 0,
                        w = c ? o.length : 0,
                        b = uT(0, w, this.__views__),
                        P = b.start,
                        N = b.end,
                        F = N - P,
                        Y = g ? N : P - 1,
                        X = this.__iteratees__,
                        J = X.length,
                        ue = 0,
                        fe = Wt(F, this.__takeCount__);
                    if (!c || !g && w == F && fe == F) return f0(o, this.__actions__);
                    var ve = [];
                    e: for (; F-- && ue < fe;) {
                        Y += u;
                        for (var Te = -1, ye = o[Y]; ++Te < J;) {
                            var De = X[Te],
                                ze = De.iteratee,
                                Rn = De.type,
                                nn = ze(ye);
                            if (Rn == ee) ye = nn;
                            else if (!nn) {
                                if (Rn == H) continue e;
                                break e
                            }
                        }
                        ve[ue++] = ye
                    }
                    return ve
                }
                Le.prototype = ol(oa.prototype), Le.prototype.constructor = Le;

                function vo(o) {
                    var u = -1,
                        c = o == null ? 0 : o.length;
                    for (this.clear(); ++u < c;) {
                        var g = o[u];
                        this.set(g[0], g[1])
                    }
                }

                function YO() {
                    this.__data__ = gu ? gu(null) : {}, this.size = 0
                }

                function XO(o) {
                    var u = this.has(o) && delete this.__data__[o];
                    return this.size -= u ? 1 : 0, u
                }

                function ZO(o) {
                    var u = this.__data__;
                    if (gu) {
                        var c = u[o];
                        return c === f ? n : c
                    }
                    return Ke.call(u, o) ? u[o] : n
                }

                function JO(o) {
                    var u = this.__data__;
                    return gu ? u[o] !== n : Ke.call(u, o)
                }

                function eI(o, u) {
                    var c = this.__data__;
                    return this.size += this.has(o) ? 0 : 1, c[o] = gu && u === n ? f : u, this
                }
                vo.prototype.clear = YO, vo.prototype.delete = XO, vo.prototype.get = ZO, vo.prototype.has = JO, vo.prototype.set = eI;

                function Jr(o) {
                    var u = -1,
                        c = o == null ? 0 : o.length;
                    for (this.clear(); ++u < c;) {
                        var g = o[u];
                        this.set(g[0], g[1])
                    }
                }

                function tI() {
                    this.__data__ = [], this.size = 0
                }

                function nI(o) {
                    var u = this.__data__,
                        c = la(u, o);
                    if (c < 0) return !1;
                    var g = u.length - 1;
                    return c == g ? u.pop() : Js.call(u, c, 1), --this.size, !0
                }

                function rI(o) {
                    var u = this.__data__,
                        c = la(u, o);
                    return c < 0 ? n : u[c][1]
                }

                function iI(o) {
                    return la(this.__data__, o) > -1
                }

                function oI(o, u) {
                    var c = this.__data__,
                        g = la(c, o);
                    return g < 0 ? (++this.size, c.push([o, u])) : c[g][1] = u, this
                }
                Jr.prototype.clear = tI, Jr.prototype.delete = nI, Jr.prototype.get = rI, Jr.prototype.has = iI, Jr.prototype.set = oI;

                function ei(o) {
                    var u = -1,
                        c = o == null ? 0 : o.length;
                    for (this.clear(); ++u < c;) {
                        var g = o[u];
                        this.set(g[0], g[1])
                    }
                }

                function lI() {
                    this.size = 0, this.__data__ = {
                        hash: new vo,
                        map: new(pu || Jr),
                        string: new vo
                    }
                }

                function uI(o) {
                    var u = ya(this, o).delete(o);
                    return this.size -= u ? 1 : 0, u
                }

                function sI(o) {
                    return ya(this, o).get(o)
                }

                function aI(o) {
                    return ya(this, o).has(o)
                }

                function cI(o, u) {
                    var c = ya(this, o),
                        g = c.size;
                    return c.set(o, u), this.size += c.size == g ? 0 : 1, this
                }
                ei.prototype.clear = lI, ei.prototype.delete = uI, ei.prototype.get = sI, ei.prototype.has = aI, ei.prototype.set = cI;

                function yo(o) {
                    var u = -1,
                        c = o == null ? 0 : o.length;
                    for (this.__data__ = new ei; ++u < c;) this.add(o[u])
                }

                function fI(o) {
                    return this.__data__.set(o, f), this
                }

                function dI(o) {
                    return this.__data__.has(o)
                }
                yo.prototype.add = yo.prototype.push = fI, yo.prototype.has = dI;

                function vr(o) {
                    var u = this.__data__ = new Jr(o);
                    this.size = u.size
                }

                function pI() {
                    this.__data__ = new Jr, this.size = 0
                }

                function hI(o) {
                    var u = this.__data__,
                        c = u.delete(o);
                    return this.size = u.size, c
                }

                function gI(o) {
                    return this.__data__.get(o)
                }

                function mI(o) {
                    return this.__data__.has(o)
                }

                function vI(o, u) {
                    var c = this.__data__;
                    if (c instanceof Jr) {
                        var g = c.__data__;
                        if (!pu || g.length < i - 1) return g.push([o, u]), this.size = ++c.size, this;
                        c = this.__data__ = new ei(g)
                    }
                    return c.set(o, u), this.size = c.size, this
                }
                vr.prototype.clear = pI, vr.prototype.delete = hI, vr.prototype.get = gI, vr.prototype.has = mI, vr.prototype.set = vI;

                function Hy(o, u) {
                    var c = ke(o),
                        g = !c && Co(o),
                        w = !c && !g && Ri(o),
                        b = !c && !g && !w && al(o),
                        P = c || g || w || b,
                        N = P ? Rd(o.length, OO) : [],
                        F = N.length;
                    for (var Y in o)(u || Ke.call(o, Y)) && !(P && (Y == "length" || w && (Y == "offset" || Y == "parent") || b && (Y == "buffer" || Y == "byteLength" || Y == "byteOffset") || ii(Y, F))) && N.push(Y);
                    return N
                }

                function jy(o) {
                    var u = o.length;
                    return u ? o[qd(0, u - 1)] : n
                }

                function yI(o, u) {
                    return wa(cn(o), wo(u, 0, o.length))
                }

                function wI(o) {
                    return wa(cn(o))
                }

                function Fd(o, u, c) {
                    (c !== n && !yr(o[u], c) || c === n && !(u in o)) && ti(o, u, c)
                }

                function vu(o, u, c) {
                    var g = o[u];
                    (!(Ke.call(o, u) && yr(g, c)) || c === n && !(u in o)) && ti(o, u, c)
                }

                function la(o, u) {
                    for (var c = o.length; c--;)
                        if (yr(o[c][0], u)) return c;
                    return -1
                }

                function xI(o, u, c, g) {
                    return _i(o, function(w, b, P) {
                        u(g, w, c(w), P)
                    }), g
                }

                function Wy(o, u) {
                    return o && Dr(u, Pt(u), o)
                }

                function SI(o, u) {
                    return o && Dr(u, dn(u), o)
                }

                function ti(o, u, c) {
                    u == "__proto__" && ea ? ea(o, u, {
                        configurable: !0,
                        enumerable: !0,
                        value: c,
                        writable: !0
                    }) : o[u] = c
                }

                function zd(o, u) {
                    for (var c = -1, g = u.length, w = j(g), b = o == null; ++c < g;) w[c] = b ? n : yp(o, u[c]);
                    return w
                }

                function wo(o, u, c) {
                    return o === o && (c !== n && (o = o <= c ? o : c), u !== n && (o = o >= u ? o : u)), o
                }

                function Jn(o, u, c, g, w, b) {
                    var P, N = u & h,
                        F = u & v,
                        Y = u & m;
                    if (c && (P = w ? c(o, g, w, b) : c(o)), P !== n) return P;
                    if (!ht(o)) return o;
                    var X = ke(o);
                    if (X) {
                        if (P = aT(o), !N) return cn(o, P)
                    } else {
                        var J = Vt(o),
                            ue = J == Fe || J == qe;
                        if (Ri(o)) return h0(o, N);
                        if (J == ct || J == Re || ue && !w) {
                            if (P = F || ue ? {} : D0(o), !N) return F ? ZI(o, SI(P, o)) : XI(o, Wy(P, o))
                        } else {
                            if (!nt[J]) return w ? o : {};
                            P = cT(o, J, N)
                        }
                    }
                    b || (b = new vr);
                    var fe = b.get(o);
                    if (fe) return fe;
                    b.set(o, P), s1(o) ? o.forEach(function(ye) {
                        P.add(Jn(ye, u, c, ye, o, b))
                    }) : l1(o) && o.forEach(function(ye, De) {
                        P.set(De, Jn(ye, u, c, De, o, b))
                    });
                    var ve = Y ? F ? ip : rp : F ? dn : Pt,
                        Te = X ? n : ve(o);
                    return Yn(Te || o, function(ye, De) {
                        Te && (De = ye, ye = o[De]), vu(P, De, Jn(ye, u, c, De, o, b))
                    }), P
                }

                function EI(o) {
                    var u = Pt(o);
                    return function(c) {
                        return Vy(c, o, u)
                    }
                }

                function Vy(o, u, c) {
                    var g = c.length;
                    if (o == null) return !g;
                    for (o = et(o); g--;) {
                        var w = c[g],
                            b = u[w],
                            P = o[w];
                        if (P === n && !(w in o) || !b(P)) return !1
                    }
                    return !0
                }

                function Gy(o, u, c) {
                    if (typeof o != "function") throw new Xn(s);
                    return ku(function() {
                        o.apply(n, c)
                    }, u)
                }

                function yu(o, u, c, g) {
                    var w = -1,
                        b = js,
                        P = !0,
                        N = o.length,
                        F = [],
                        Y = u.length;
                    if (!N) return F;
                    c && (u = ft(u, On(c))), g ? (b = kd, P = !1) : u.length >= i && (b = fu, P = !1, u = new yo(u));
                    e: for (; ++w < N;) {
                        var X = o[w],
                            J = c == null ? X : c(X);
                        if (X = g || X !== 0 ? X : 0, P && J === J) {
                            for (var ue = Y; ue--;)
                                if (u[ue] === J) continue e;
                            F.push(X)
                        } else b(u, J, g) || F.push(X)
                    }
                    return F
                }
                var _i = w0(Ar),
                    qy = w0(Bd, !0);

                function CI(o, u) {
                    var c = !0;
                    return _i(o, function(g, w, b) {
                        return c = !!u(g, w, b), c
                    }), c
                }

                function ua(o, u, c) {
                    for (var g = -1, w = o.length; ++g < w;) {
                        var b = o[g],
                            P = u(b);
                        if (P != null && (N === n ? P === P && !Tn(P) : c(P, N))) var N = P,
                            F = b
                    }
                    return F
                }

                function kI(o, u, c, g) {
                    var w = o.length;
                    for (c = Oe(c), c < 0 && (c = -c > w ? 0 : w + c), g = g === n || g > w ? w : Oe(g), g < 0 && (g += w), g = c > g ? 0 : c1(g); c < g;) o[c++] = u;
                    return o
                }

                function Ky(o, u) {
                    var c = [];
                    return _i(o, function(g, w, b) {
                        u(g, w, b) && c.push(g)
                    }), c
                }

                function zt(o, u, c, g, w) {
                    var b = -1,
                        P = o.length;
                    for (c || (c = dT), w || (w = []); ++b < P;) {
                        var N = o[b];
                        u > 0 && c(N) ? u > 1 ? zt(N, u - 1, c, g, w) : Ci(w, N) : g || (w[w.length] = N)
                    }
                    return w
                }
                var $d = x0(),
                    Qy = x0(!0);

                function Ar(o, u) {
                    return o && $d(o, u, Pt)
                }

                function Bd(o, u) {
                    return o && Qy(o, u, Pt)
                }

                function sa(o, u) {
                    return Ei(u, function(c) {
                        return oi(o[c])
                    })
                }

                function xo(o, u) {
                    u = Ii(u, o);
                    for (var c = 0, g = u.length; o != null && c < g;) o = o[Nr(u[c++])];
                    return c && c == g ? o : n
                }

                function Yy(o, u, c) {
                    var g = u(o);
                    return ke(o) ? g : Ci(g, c(o))
                }

                function en(o) {
                    return o == null ? o === n ? Yo : he : mo && mo in et(o) ? lT(o) : wT(o)
                }

                function Ud(o, u) {
                    return o > u
                }

                function bI(o, u) {
                    return o != null && Ke.call(o, u)
                }

                function _I(o, u) {
                    return o != null && u in et(o)
                }

                function OI(o, u, c) {
                    return o >= Wt(u, c) && o < It(u, c)
                }

                function Hd(o, u, c) {
                    for (var g = c ? kd : js, w = o[0].length, b = o.length, P = b, N = j(b), F = 1 / 0, Y = []; P--;) {
                        var X = o[P];
                        P && u && (X = ft(X, On(u))), F = Wt(X.length, F), N[P] = !c && (u || w >= 120 && X.length >= 120) ? new yo(P && X) : n
                    }
                    X = o[0];
                    var J = -1,
                        ue = N[0];
                    e: for (; ++J < w && Y.length < F;) {
                        var fe = X[J],
                            ve = u ? u(fe) : fe;
                        if (fe = c || fe !== 0 ? fe : 0, !(ue ? fu(ue, ve) : g(Y, ve, c))) {
                            for (P = b; --P;) {
                                var Te = N[P];
                                if (!(Te ? fu(Te, ve) : g(o[P], ve, c))) continue e
                            }
                            ue && ue.push(ve), Y.push(fe)
                        }
                    }
                    return Y
                }

                function II(o, u, c, g) {
                    return Ar(o, function(w, b, P) {
                        u(g, c(w), b, P)
                    }), g
                }

                function wu(o, u, c) {
                    u = Ii(u, o), o = F0(o, u);
                    var g = o == null ? o : o[Nr(tr(u))];
                    return g == null ? n : _n(g, o, c)
                }

                function Xy(o) {
                    return wt(o) && en(o) == Re
                }

                function TI(o) {
                    return wt(o) && en(o) == V
                }

                function RI(o) {
                    return wt(o) && en(o) == Me
                }

                function xu(o, u, c, g, w) {
                    return o === u ? !0 : o == null || u == null || !wt(o) && !wt(u) ? o !== o && u !== u : PI(o, u, c, g, xu, w)
                }

                function PI(o, u, c, g, w, b) {
                    var P = ke(o),
                        N = ke(u),
                        F = P ? me : Vt(o),
                        Y = N ? me : Vt(u);
                    F = F == Re ? ct : F, Y = Y == Re ? ct : Y;
                    var X = F == ct,
                        J = Y == ct,
                        ue = F == Y;
                    if (ue && Ri(o)) {
                        if (!Ri(u)) return !1;
                        P = !0, X = !1
                    }
                    if (ue && !X) return b || (b = new vr), P || al(o) ? R0(o, u, c, g, w, b) : iT(o, u, F, c, g, w, b);
                    if (!(c & E)) {
                        var fe = X && Ke.call(o, "__wrapped__"),
                            ve = J && Ke.call(u, "__wrapped__");
                        if (fe || ve) {
                            var Te = fe ? o.value() : o,
                                ye = ve ? u.value() : u;
                            return b || (b = new vr), w(Te, ye, c, g, b)
                        }
                    }
                    return ue ? (b || (b = new vr), oT(o, u, c, g, w, b)) : !1
                }

                function AI(o) {
                    return wt(o) && Vt(o) == yt
                }

                function jd(o, u, c, g) {
                    var w = c.length,
                        b = w,
                        P = !g;
                    if (o == null) return !b;
                    for (o = et(o); w--;) {
                        var N = c[w];
                        if (P && N[2] ? N[1] !== o[N[0]] : !(N[0] in o)) return !1
                    }
                    for (; ++w < b;) {
                        N = c[w];
                        var F = N[0],
                            Y = o[F],
                            X = N[1];
                        if (P && N[2]) {
                            if (Y === n && !(F in o)) return !1
                        } else {
                            var J = new vr;
                            if (g) var ue = g(Y, X, F, o, u, J);
                            if (!(ue === n ? xu(X, Y, E | S, g, J) : ue)) return !1
                        }
                    }
                    return !0
                }

                function Zy(o) {
                    if (!ht(o) || hT(o)) return !1;
                    var u = oi(o) ? AO : E_;
                    return u.test(Eo(o))
                }

                function DI(o) {
                    return wt(o) && en(o) == kn
                }

                function NI(o) {
                    return wt(o) && Vt(o) == jt
                }

                function LI(o) {
                    return wt(o) && ba(o.length) && !!ut[en(o)]
                }

                function Jy(o) {
                    return typeof o == "function" ? o : o == null ? pn : typeof o == "object" ? ke(o) ? n0(o[0], o[1]) : t0(o) : S1(o)
                }

                function Wd(o) {
                    if (!Cu(o)) return zO(o);
                    var u = [];
                    for (var c in et(o)) Ke.call(o, c) && c != "constructor" && u.push(c);
                    return u
                }

                function MI(o) {
                    if (!ht(o)) return yT(o);
                    var u = Cu(o),
                        c = [];
                    for (var g in o) g == "constructor" && (u || !Ke.call(o, g)) || c.push(g);
                    return c
                }

                function Vd(o, u) {
                    return o < u
                }

                function e0(o, u) {
                    var c = -1,
                        g = fn(o) ? j(o.length) : [];
                    return _i(o, function(w, b, P) {
                        g[++c] = u(w, b, P)
                    }), g
                }

                function t0(o) {
                    var u = lp(o);
                    return u.length == 1 && u[0][2] ? L0(u[0][0], u[0][1]) : function(c) {
                        return c === o || jd(c, o, u)
                    }
                }

                function n0(o, u) {
                    return sp(o) && N0(u) ? L0(Nr(o), u) : function(c) {
                        var g = yp(c, o);
                        return g === n && g === u ? wp(c, o) : xu(u, g, E | S)
                    }
                }

                function aa(o, u, c, g, w) {
                    o !== u && $d(u, function(b, P) {
                        if (w || (w = new vr), ht(b)) FI(o, u, P, c, aa, g, w);
                        else {
                            var N = g ? g(cp(o, P), b, P + "", o, u, w) : n;
                            N === n && (N = b), Fd(o, P, N)
                        }
                    }, dn)
                }

                function FI(o, u, c, g, w, b, P) {
                    var N = cp(o, c),
                        F = cp(u, c),
                        Y = P.get(F);
                    if (Y) {
                        Fd(o, c, Y);
                        return
                    }
                    var X = b ? b(N, F, c + "", o, u, P) : n,
                        J = X === n;
                    if (J) {
                        var ue = ke(F),
                            fe = !ue && Ri(F),
                            ve = !ue && !fe && al(F);
                        X = F, ue || fe || ve ? ke(N) ? X = N : St(N) ? X = cn(N) : fe ? (J = !1, X = h0(F, !0)) : ve ? (J = !1, X = g0(F, !0)) : X = [] : bu(F) || Co(F) ? (X = N, Co(N) ? X = f1(N) : (!ht(N) || oi(N)) && (X = D0(F))) : J = !1
                    }
                    J && (P.set(F, X), w(X, F, g, b, P), P.delete(F)), Fd(o, c, X)
                }

                function r0(o, u) {
                    var c = o.length;
                    if (c) return u += u < 0 ? c : 0, ii(u, c) ? o[u] : n
                }

                function i0(o, u, c) {
                    u.length ? u = ft(u, function(b) {
                        return ke(b) ? function(P) {
                            return xo(P, b.length === 1 ? b[0] : b)
                        } : b
                    }) : u = [pn];
                    var g = -1;
                    u = ft(u, On(ge()));
                    var w = e0(o, function(b, P, N) {
                        var F = ft(u, function(Y) {
                            return Y(b)
                        });
                        return {
                            criteria: F,
                            index: ++g,
                            value: b
                        }
                    });
                    return cO(w, function(b, P) {
                        return YI(b, P, c)
                    })
                }

                function zI(o, u) {
                    return o0(o, u, function(c, g) {
                        return wp(o, g)
                    })
                }

                function o0(o, u, c) {
                    for (var g = -1, w = u.length, b = {}; ++g < w;) {
                        var P = u[g],
                            N = xo(o, P);
                        c(N, P) && Su(b, Ii(P, o), N)
                    }
                    return b
                }

                function $I(o) {
                    return function(u) {
                        return xo(u, o)
                    }
                }

                function Gd(o, u, c, g) {
                    var w = g ? aO : Zo,
                        b = -1,
                        P = u.length,
                        N = o;
                    for (o === u && (u = cn(u)), c && (N = ft(o, On(c))); ++b < P;)
                        for (var F = 0, Y = u[b], X = c ? c(Y) : Y;
                            (F = w(N, X, F, g)) > -1;) N !== o && Js.call(N, F, 1), Js.call(o, F, 1);
                    return o
                }

                function l0(o, u) {
                    for (var c = o ? u.length : 0, g = c - 1; c--;) {
                        var w = u[c];
                        if (c == g || w !== b) {
                            var b = w;
                            ii(w) ? Js.call(o, w, 1) : Yd(o, w)
                        }
                    }
                    return o
                }

                function qd(o, u) {
                    return o + na(By() * (u - o + 1))
                }

                function BI(o, u, c, g) {
                    for (var w = -1, b = It(ta((u - o) / (c || 1)), 0), P = j(b); b--;) P[g ? b : ++w] = o, o += c;
                    return P
                }

                function Kd(o, u) {
                    var c = "";
                    if (!o || u < 1 || u > $) return c;
                    do u % 2 && (c += o), u = na(u / 2), u && (o += o); while (u);
                    return c
                }

                function Pe(o, u) {
                    return fp(M0(o, u, pn), o + "")
                }

                function UI(o) {
                    return jy(cl(o))
                }

                function HI(o, u) {
                    var c = cl(o);
                    return wa(c, wo(u, 0, c.length))
                }

                function Su(o, u, c, g) {
                    if (!ht(o)) return o;
                    u = Ii(u, o);
                    for (var w = -1, b = u.length, P = b - 1, N = o; N != null && ++w < b;) {
                        var F = Nr(u[w]),
                            Y = c;
                        if (F === "__proto__" || F === "constructor" || F === "prototype") return o;
                        if (w != P) {
                            var X = N[F];
                            Y = g ? g(X, F, N) : n, Y === n && (Y = ht(X) ? X : ii(u[w + 1]) ? [] : {})
                        }
                        vu(N, F, Y), N = N[F]
                    }
                    return o
                }
                var u0 = ra ? function(o, u) {
                        return ra.set(o, u), o
                    } : pn,
                    jI = ea ? function(o, u) {
                        return ea(o, "toString", {
                            configurable: !0,
                            enumerable: !1,
                            value: Sp(u),
                            writable: !0
                        })
                    } : pn;

                function WI(o) {
                    return wa(cl(o))
                }

                function er(o, u, c) {
                    var g = -1,
                        w = o.length;
                    u < 0 && (u = -u > w ? 0 : w + u), c = c > w ? w : c, c < 0 && (c += w), w = u > c ? 0 : c - u >>> 0, u >>>= 0;
                    for (var b = j(w); ++g < w;) b[g] = o[g + u];
                    return b
                }

                function VI(o, u) {
                    var c;
                    return _i(o, function(g, w, b) {
                        return c = u(g, w, b), !c
                    }), !!c
                }

                function ca(o, u, c) {
                    var g = 0,
                        w = o == null ? g : o.length;
                    if (typeof u == "number" && u === u && w <= T) {
                        for (; g < w;) {
                            var b = g + w >>> 1,
                                P = o[b];
                            P !== null && !Tn(P) && (c ? P <= u : P < u) ? g = b + 1 : w = b
                        }
                        return w
                    }
                    return Qd(o, u, pn, c)
                }

                function Qd(o, u, c, g) {
                    var w = 0,
                        b = o == null ? 0 : o.length;
                    if (b === 0) return 0;
                    u = c(u);
                    for (var P = u !== u, N = u === null, F = Tn(u), Y = u === n; w < b;) {
                        var X = na((w + b) / 2),
                            J = c(o[X]),
                            ue = J !== n,
                            fe = J === null,
                            ve = J === J,
                            Te = Tn(J);
                        if (P) var ye = g || ve;
                        else Y ? ye = ve && (g || ue) : N ? ye = ve && ue && (g || !fe) : F ? ye = ve && ue && !fe && (g || !Te) : fe || Te ? ye = !1 : ye = g ? J <= u : J < u;
                        ye ? w = X + 1 : b = X
                    }
                    return Wt(b, ae)
                }

                function s0(o, u) {
                    for (var c = -1, g = o.length, w = 0, b = []; ++c < g;) {
                        var P = o[c],
                            N = u ? u(P) : P;
                        if (!c || !yr(N, F)) {
                            var F = N;
                            b[w++] = P === 0 ? 0 : P
                        }
                    }
                    return b
                }

                function a0(o) {
                    return typeof o == "number" ? o : Tn(o) ? _ : +o
                }

                function In(o) {
                    if (typeof o == "string") return o;
                    if (ke(o)) return ft(o, In) + "";
                    if (Tn(o)) return Uy ? Uy.call(o) : "";
                    var u = o + "";
                    return u == "0" && 1 / o == -oe ? "-0" : u
                }

                function Oi(o, u, c) {
                    var g = -1,
                        w = js,
                        b = o.length,
                        P = !0,
                        N = [],
                        F = N;
                    if (c) P = !1, w = kd;
                    else if (b >= i) {
                        var Y = u ? null : nT(o);
                        if (Y) return Vs(Y);
                        P = !1, w = fu, F = new yo
                    } else F = u ? [] : N;
                    e: for (; ++g < b;) {
                        var X = o[g],
                            J = u ? u(X) : X;
                        if (X = c || X !== 0 ? X : 0, P && J === J) {
                            for (var ue = F.length; ue--;)
                                if (F[ue] === J) continue e;
                            u && F.push(J), N.push(X)
                        } else w(F, J, c) || (F !== N && F.push(J), N.push(X))
                    }
                    return N
                }

                function Yd(o, u) {
                    return u = Ii(u, o), o = F0(o, u), o == null || delete o[Nr(tr(u))]
                }

                function c0(o, u, c, g) {
                    return Su(o, u, c(xo(o, u)), g)
                }

                function fa(o, u, c, g) {
                    for (var w = o.length, b = g ? w : -1;
                        (g ? b-- : ++b < w) && u(o[b], b, o););
                    return c ? er(o, g ? 0 : b, g ? b + 1 : w) : er(o, g ? b + 1 : 0, g ? w : b)
                }

                function f0(o, u) {
                    var c = o;
                    return c instanceof Le && (c = c.value()), bd(u, function(g, w) {
                        return w.func.apply(w.thisArg, Ci([g], w.args))
                    }, c)
                }

                function Xd(o, u, c) {
                    var g = o.length;
                    if (g < 2) return g ? Oi(o[0]) : [];
                    for (var w = -1, b = j(g); ++w < g;)
                        for (var P = o[w], N = -1; ++N < g;) N != w && (b[w] = yu(b[w] || P, o[N], u, c));
                    return Oi(zt(b, 1), u, c)
                }

                function d0(o, u, c) {
                    for (var g = -1, w = o.length, b = u.length, P = {}; ++g < w;) {
                        var N = g < b ? u[g] : n;
                        c(P, o[g], N)
                    }
                    return P
                }

                function Zd(o) {
                    return St(o) ? o : []
                }

                function Jd(o) {
                    return typeof o == "function" ? o : pn
                }

                function Ii(o, u) {
                    return ke(o) ? o : sp(o, u) ? [o] : U0(Ge(o))
                }
                var GI = Pe;

                function Ti(o, u, c) {
                    var g = o.length;
                    return c = c === n ? g : c, !u && c >= g ? o : er(o, u, c)
                }
                var p0 = DO || function(o) {
                    return Ft.clearTimeout(o)
                };

                function h0(o, u) {
                    if (u) return o.slice();
                    var c = o.length,
                        g = Ly ? Ly(c) : new o.constructor(c);
                    return o.copy(g), g
                }

                function ep(o) {
                    var u = new o.constructor(o.byteLength);
                    return new Xs(u).set(new Xs(o)), u
                }

                function qI(o, u) {
                    var c = u ? ep(o.buffer) : o.buffer;
                    return new o.constructor(c, o.byteOffset, o.byteLength)
                }

                function KI(o) {
                    var u = new o.constructor(o.source, Xv.exec(o));
                    return u.lastIndex = o.lastIndex, u
                }

                function QI(o) {
                    return mu ? et(mu.call(o)) : {}
                }

                function g0(o, u) {
                    var c = u ? ep(o.buffer) : o.buffer;
                    return new o.constructor(c, o.byteOffset, o.length)
                }

                function m0(o, u) {
                    if (o !== u) {
                        var c = o !== n,
                            g = o === null,
                            w = o === o,
                            b = Tn(o),
                            P = u !== n,
                            N = u === null,
                            F = u === u,
                            Y = Tn(u);
                        if (!N && !Y && !b && o > u || b && P && F && !N && !Y || g && P && F || !c && F || !w) return 1;
                        if (!g && !b && !Y && o < u || Y && c && w && !g && !b || N && c && w || !P && w || !F) return -1
                    }
                    return 0
                }

                function YI(o, u, c) {
                    for (var g = -1, w = o.criteria, b = u.criteria, P = w.length, N = c.length; ++g < P;) {
                        var F = m0(w[g], b[g]);
                        if (F) {
                            if (g >= N) return F;
                            var Y = c[g];
                            return F * (Y == "desc" ? -1 : 1)
                        }
                    }
                    return o.index - u.index
                }

                function v0(o, u, c, g) {
                    for (var w = -1, b = o.length, P = c.length, N = -1, F = u.length, Y = It(b - P, 0), X = j(F + Y), J = !g; ++N < F;) X[N] = u[N];
                    for (; ++w < P;)(J || w < b) && (X[c[w]] = o[w]);
                    for (; Y--;) X[N++] = o[w++];
                    return X
                }

                function y0(o, u, c, g) {
                    for (var w = -1, b = o.length, P = -1, N = c.length, F = -1, Y = u.length, X = It(b - N, 0), J = j(X + Y), ue = !g; ++w < X;) J[w] = o[w];
                    for (var fe = w; ++F < Y;) J[fe + F] = u[F];
                    for (; ++P < N;)(ue || w < b) && (J[fe + c[P]] = o[w++]);
                    return J
                }

                function cn(o, u) {
                    var c = -1,
                        g = o.length;
                    for (u || (u = j(g)); ++c < g;) u[c] = o[c];
                    return u
                }

                function Dr(o, u, c, g) {
                    var w = !c;
                    c || (c = {});
                    for (var b = -1, P = u.length; ++b < P;) {
                        var N = u[b],
                            F = g ? g(c[N], o[N], N, c, o) : n;
                        F === n && (F = o[N]), w ? ti(c, N, F) : vu(c, N, F)
                    }
                    return c
                }

                function XI(o, u) {
                    return Dr(o, up(o), u)
                }

                function ZI(o, u) {
                    return Dr(o, P0(o), u)
                }

                function da(o, u) {
                    return function(c, g) {
                        var w = ke(c) ? rO : xI,
                            b = u ? u() : {};
                        return w(c, o, ge(g, 2), b)
                    }
                }

                function ll(o) {
                    return Pe(function(u, c) {
                        var g = -1,
                            w = c.length,
                            b = w > 1 ? c[w - 1] : n,
                            P = w > 2 ? c[2] : n;
                        for (b = o.length > 3 && typeof b == "function" ? (w--, b) : n, P && tn(c[0], c[1], P) && (b = w < 3 ? n : b, w = 1), u = et(u); ++g < w;) {
                            var N = c[g];
                            N && o(u, N, g, b)
                        }
                        return u
                    })
                }

                function w0(o, u) {
                    return function(c, g) {
                        if (c == null) return c;
                        if (!fn(c)) return o(c, g);
                        for (var w = c.length, b = u ? w : -1, P = et(c);
                            (u ? b-- : ++b < w) && g(P[b], b, P) !== !1;);
                        return c
                    }
                }

                function x0(o) {
                    return function(u, c, g) {
                        for (var w = -1, b = et(u), P = g(u), N = P.length; N--;) {
                            var F = P[o ? N : ++w];
                            if (c(b[F], F, b) === !1) break
                        }
                        return u
                    }
                }

                function JI(o, u, c) {
                    var g = u & A,
                        w = Eu(o);

                    function b() {
                        var P = this && this !== Ft && this instanceof b ? w : o;
                        return P.apply(g ? c : this, arguments)
                    }
                    return b
                }

                function S0(o) {
                    return function(u) {
                        u = Ge(u);
                        var c = Jo(u) ? mr(u) : n,
                            g = c ? c[0] : u.charAt(0),
                            w = c ? Ti(c, 1).join("") : u.slice(1);
                        return g[o]() + w
                    }
                }

                function ul(o) {
                    return function(u) {
                        return bd(w1(y1(u).replace(j_, "")), o, "")
                    }
                }

                function Eu(o) {
                    return function() {
                        var u = arguments;
                        switch (u.length) {
                            case 0:
                                return new o;
                            case 1:
                                return new o(u[0]);
                            case 2:
                                return new o(u[0], u[1]);
                            case 3:
                                return new o(u[0], u[1], u[2]);
                            case 4:
                                return new o(u[0], u[1], u[2], u[3]);
                            case 5:
                                return new o(u[0], u[1], u[2], u[3], u[4]);
                            case 6:
                                return new o(u[0], u[1], u[2], u[3], u[4], u[5]);
                            case 7:
                                return new o(u[0], u[1], u[2], u[3], u[4], u[5], u[6])
                        }
                        var c = ol(o.prototype),
                            g = o.apply(c, u);
                        return ht(g) ? g : c
                    }
                }

                function eT(o, u, c) {
                    var g = Eu(o);

                    function w() {
                        for (var b = arguments.length, P = j(b), N = b, F = sl(w); N--;) P[N] = arguments[N];
                        var Y = b < 3 && P[0] !== F && P[b - 1] !== F ? [] : ki(P, F);
                        if (b -= Y.length, b < c) return _0(o, u, pa, w.placeholder, n, P, Y, n, n, c - b);
                        var X = this && this !== Ft && this instanceof w ? g : o;
                        return _n(X, this, P)
                    }
                    return w
                }

                function E0(o) {
                    return function(u, c, g) {
                        var w = et(u);
                        if (!fn(u)) {
                            var b = ge(c, 3);
                            u = Pt(u), c = function(N) {
                                return b(w[N], N, w)
                            }
                        }
                        var P = o(u, c, g);
                        return P > -1 ? w[b ? u[P] : P] : n
                    }
                }

                function C0(o) {
                    return ri(function(u) {
                        var c = u.length,
                            g = c,
                            w = Zn.prototype.thru;
                        for (o && u.reverse(); g--;) {
                            var b = u[g];
                            if (typeof b != "function") throw new Xn(s);
                            if (w && !P && va(b) == "wrapper") var P = new Zn([], !0)
                        }
                        for (g = P ? g : c; ++g < c;) {
                            b = u[g];
                            var N = va(b),
                                F = N == "wrapper" ? op(b) : n;
                            F && ap(F[0]) && F[1] == (L | k | D | z) && !F[4].length && F[9] == 1 ? P = P[va(F[0])].apply(P, F[3]) : P = b.length == 1 && ap(b) ? P[N]() : P.thru(b)
                        }
                        return function() {
                            var Y = arguments,
                                X = Y[0];
                            if (P && Y.length == 1 && ke(X)) return P.plant(X).value();
                            for (var J = 0, ue = c ? u[J].apply(this, Y) : X; ++J < c;) ue = u[J].call(this, ue);
                            return ue
                        }
                    })
                }

                function pa(o, u, c, g, w, b, P, N, F, Y) {
                    var X = u & L,
                        J = u & A,
                        ue = u & y,
                        fe = u & (k | I),
                        ve = u & G,
                        Te = ue ? n : Eu(o);

                    function ye() {
                        for (var De = arguments.length, ze = j(De), Rn = De; Rn--;) ze[Rn] = arguments[Rn];
                        if (fe) var nn = sl(ye),
                            Pn = dO(ze, nn);
                        if (g && (ze = v0(ze, g, w, fe)), b && (ze = y0(ze, b, P, fe)), De -= Pn, fe && De < Y) {
                            var Et = ki(ze, nn);
                            return _0(o, u, pa, ye.placeholder, c, ze, Et, N, F, Y - De)
                        }
                        var wr = J ? c : this,
                            ui = ue ? wr[o] : o;
                        return De = ze.length, N ? ze = xT(ze, N) : ve && De > 1 && ze.reverse(), X && F < De && (ze.length = F), this && this !== Ft && this instanceof ye && (ui = Te || Eu(ui)), ui.apply(wr, ze)
                    }
                    return ye
                }

                function k0(o, u) {
                    return function(c, g) {
                        return II(c, o, u(g), {})
                    }
                }

                function ha(o, u) {
                    return function(c, g) {
                        var w;
                        if (c === n && g === n) return u;
                        if (c !== n && (w = c), g !== n) {
                            if (w === n) return g;
                            typeof c == "string" || typeof g == "string" ? (c = In(c), g = In(g)) : (c = a0(c), g = a0(g)), w = o(c, g)
                        }
                        return w
                    }
                }

                function tp(o) {
                    return ri(function(u) {
                        return u = ft(u, On(ge())), Pe(function(c) {
                            var g = this;
                            return o(u, function(w) {
                                return _n(w, g, c)
                            })
                        })
                    })
                }

                function ga(o, u) {
                    u = u === n ? " " : In(u);
                    var c = u.length;
                    if (c < 2) return c ? Kd(u, o) : u;
                    var g = Kd(u, ta(o / el(u)));
                    return Jo(u) ? Ti(mr(g), 0, o).join("") : g.slice(0, o)
                }

                function tT(o, u, c, g) {
                    var w = u & A,
                        b = Eu(o);

                    function P() {
                        for (var N = -1, F = arguments.length, Y = -1, X = g.length, J = j(X + F), ue = this && this !== Ft && this instanceof P ? b : o; ++Y < X;) J[Y] = g[Y];
                        for (; F--;) J[Y++] = arguments[++N];
                        return _n(ue, w ? c : this, J)
                    }
                    return P
                }

                function b0(o) {
                    return function(u, c, g) {
                        return g && typeof g != "number" && tn(u, c, g) && (c = g = n), u = li(u), c === n ? (c = u, u = 0) : c = li(c), g = g === n ? u < c ? 1 : -1 : li(g), BI(u, c, g, o)
                    }
                }

                function ma(o) {
                    return function(u, c) {
                        return typeof u == "string" && typeof c == "string" || (u = nr(u), c = nr(c)), o(u, c)
                    }
                }

                function _0(o, u, c, g, w, b, P, N, F, Y) {
                    var X = u & k,
                        J = X ? P : n,
                        ue = X ? n : P,
                        fe = X ? b : n,
                        ve = X ? n : b;
                    u |= X ? D : O, u &= ~(X ? O : D), u & x || (u &= ~(A | y));
                    var Te = [o, u, w, fe, J, ve, ue, N, F, Y],
                        ye = c.apply(n, Te);
                    return ap(o) && z0(ye, Te), ye.placeholder = g, $0(ye, o, u)
                }

                function np(o) {
                    var u = Ot[o];
                    return function(c, g) {
                        if (c = nr(c), g = g == null ? 0 : Wt(Oe(g), 292), g && $y(c)) {
                            var w = (Ge(c) + "e").split("e"),
                                b = u(w[0] + "e" + (+w[1] + g));
                            return w = (Ge(b) + "e").split("e"), +(w[0] + "e" + (+w[1] - g))
                        }
                        return u(c)
                    }
                }
                var nT = rl && 1 / Vs(new rl([, -0]))[1] == oe ? function(o) {
                    return new rl(o)
                } : kp;

                function O0(o) {
                    return function(u) {
                        var c = Vt(u);
                        return c == yt ? Ad(u) : c == jt ? wO(u) : fO(u, o(u))
                    }
                }

                function ni(o, u, c, g, w, b, P, N) {
                    var F = u & y;
                    if (!F && typeof o != "function") throw new Xn(s);
                    var Y = g ? g.length : 0;
                    if (Y || (u &= ~(D | O), g = w = n), P = P === n ? P : It(Oe(P), 0), N = N === n ? N : Oe(N), Y -= w ? w.length : 0, u & O) {
                        var X = g,
                            J = w;
                        g = w = n
                    }
                    var ue = F ? n : op(o),
                        fe = [o, u, c, g, w, X, J, b, P, N];
                    if (ue && vT(fe, ue), o = fe[0], u = fe[1], c = fe[2], g = fe[3], w = fe[4], N = fe[9] = fe[9] === n ? F ? 0 : o.length : It(fe[9] - Y, 0), !N && u & (k | I) && (u &= ~(k | I)), !u || u == A) var ve = JI(o, u, c);
                    else u == k || u == I ? ve = eT(o, u, N) : (u == D || u == (A | D)) && !w.length ? ve = tT(o, u, c, g) : ve = pa.apply(n, fe);
                    var Te = ue ? u0 : z0;
                    return $0(Te(ve, fe), o, u)
                }

                function I0(o, u, c, g) {
                    return o === n || yr(o, nl[c]) && !Ke.call(g, c) ? u : o
                }

                function T0(o, u, c, g, w, b) {
                    return ht(o) && ht(u) && (b.set(u, o), aa(o, u, n, T0, b), b.delete(u)), o
                }

                function rT(o) {
                    return bu(o) ? n : o
                }

                function R0(o, u, c, g, w, b) {
                    var P = c & E,
                        N = o.length,
                        F = u.length;
                    if (N != F && !(P && F > N)) return !1;
                    var Y = b.get(o),
                        X = b.get(u);
                    if (Y && X) return Y == u && X == o;
                    var J = -1,
                        ue = !0,
                        fe = c & S ? new yo : n;
                    for (b.set(o, u), b.set(u, o); ++J < N;) {
                        var ve = o[J],
                            Te = u[J];
                        if (g) var ye = P ? g(Te, ve, J, u, o, b) : g(ve, Te, J, o, u, b);
                        if (ye !== n) {
                            if (ye) continue;
                            ue = !1;
                            break
                        }
                        if (fe) {
                            if (!_d(u, function(De, ze) {
                                    if (!fu(fe, ze) && (ve === De || w(ve, De, c, g, b))) return fe.push(ze)
                                })) {
                                ue = !1;
                                break
                            }
                        } else if (!(ve === Te || w(ve, Te, c, g, b))) {
                            ue = !1;
                            break
                        }
                    }
                    return b.delete(o), b.delete(u), ue
                }

                function iT(o, u, c, g, w, b, P) {
                    switch (c) {
                        case re:
                            if (o.byteLength != u.byteLength || o.byteOffset != u.byteOffset) return !1;
                            o = o.buffer, u = u.buffer;
                        case V:
                            return !(o.byteLength != u.byteLength || !b(new Xs(o), new Xs(u)));
                        case Se:
                        case Me:
                        case Gn:
                            return yr(+o, +u);
                        case Be:
                            return o.name == u.name && o.message == u.message;
                        case kn:
                        case Rr:
                            return o == u + "";
                        case yt:
                            var N = Ad;
                        case jt:
                            var F = g & E;
                            if (N || (N = Vs), o.size != u.size && !F) return !1;
                            var Y = P.get(o);
                            if (Y) return Y == u;
                            g |= S, P.set(o, u);
                            var X = R0(N(o), N(u), g, w, b, P);
                            return P.delete(o), X;
                        case Yr:
                            if (mu) return mu.call(o) == mu.call(u)
                    }
                    return !1
                }

                function oT(o, u, c, g, w, b) {
                    var P = c & E,
                        N = rp(o),
                        F = N.length,
                        Y = rp(u),
                        X = Y.length;
                    if (F != X && !P) return !1;
                    for (var J = F; J--;) {
                        var ue = N[J];
                        if (!(P ? ue in u : Ke.call(u, ue))) return !1
                    }
                    var fe = b.get(o),
                        ve = b.get(u);
                    if (fe && ve) return fe == u && ve == o;
                    var Te = !0;
                    b.set(o, u), b.set(u, o);
                    for (var ye = P; ++J < F;) {
                        ue = N[J];
                        var De = o[ue],
                            ze = u[ue];
                        if (g) var Rn = P ? g(ze, De, ue, u, o, b) : g(De, ze, ue, o, u, b);
                        if (!(Rn === n ? De === ze || w(De, ze, c, g, b) : Rn)) {
                            Te = !1;
                            break
                        }
                        ye || (ye = ue == "constructor")
                    }
                    if (Te && !ye) {
                        var nn = o.constructor,
                            Pn = u.constructor;
                        nn != Pn && "constructor" in o && "constructor" in u && !(typeof nn == "function" && nn instanceof nn && typeof Pn == "function" && Pn instanceof Pn) && (Te = !1)
                    }
                    return b.delete(o), b.delete(u), Te
                }

                function ri(o) {
                    return fp(M0(o, n, V0), o + "")
                }

                function rp(o) {
                    return Yy(o, Pt, up)
                }

                function ip(o) {
                    return Yy(o, dn, P0)
                }
                var op = ra ? function(o) {
                    return ra.get(o)
                } : kp;

                function va(o) {
                    for (var u = o.name + "", c = il[u], g = Ke.call(il, u) ? c.length : 0; g--;) {
                        var w = c[g],
                            b = w.func;
                        if (b == null || b == o) return w.name
                    }
                    return u
                }

                function sl(o) {
                    var u = Ke.call(C, "placeholder") ? C : o;
                    return u.placeholder
                }

                function ge() {
                    var o = C.iteratee || Ep;
                    return o = o === Ep ? Jy : o, arguments.length ? o(arguments[0], arguments[1]) : o
                }

                function ya(o, u) {
                    var c = o.__data__;
                    return pT(u) ? c[typeof u == "string" ? "string" : "hash"] : c.map
                }

                function lp(o) {
                    for (var u = Pt(o), c = u.length; c--;) {
                        var g = u[c],
                            w = o[g];
                        u[c] = [g, w, N0(w)]
                    }
                    return u
                }

                function So(o, u) {
                    var c = mO(o, u);
                    return Zy(c) ? c : n
                }

                function lT(o) {
                    var u = Ke.call(o, mo),
                        c = o[mo];
                    try {
                        o[mo] = n;
                        var g = !0
                    } catch {}
                    var w = Qs.call(o);
                    return g && (u ? o[mo] = c : delete o[mo]), w
                }
                var up = Nd ? function(o) {
                        return o == null ? [] : (o = et(o), Ei(Nd(o), function(u) {
                            return Fy.call(o, u)
                        }))
                    } : bp,
                    P0 = Nd ? function(o) {
                        for (var u = []; o;) Ci(u, up(o)), o = Zs(o);
                        return u
                    } : bp,
                    Vt = en;
                (Ld && Vt(new Ld(new ArrayBuffer(1))) != re || pu && Vt(new pu) != yt || Md && Vt(Md.resolve()) != Mt || rl && Vt(new rl) != jt || hu && Vt(new hu) != Pr) && (Vt = function(o) {
                    var u = en(o),
                        c = u == ct ? o.constructor : n,
                        g = c ? Eo(c) : "";
                    if (g) switch (g) {
                        case HO:
                            return re;
                        case jO:
                            return yt;
                        case WO:
                            return Mt;
                        case VO:
                            return jt;
                        case GO:
                            return Pr
                    }
                    return u
                });

                function uT(o, u, c) {
                    for (var g = -1, w = c.length; ++g < w;) {
                        var b = c[g],
                            P = b.size;
                        switch (b.type) {
                            case "drop":
                                o += P;
                                break;
                            case "dropRight":
                                u -= P;
                                break;
                            case "take":
                                u = Wt(u, o + P);
                                break;
                            case "takeRight":
                                o = It(o, u - P);
                                break
                        }
                    }
                    return {
                        start: o,
                        end: u
                    }
                }

                function sT(o) {
                    var u = o.match(h_);
                    return u ? u[1].split(g_) : []
                }

                function A0(o, u, c) {
                    u = Ii(u, o);
                    for (var g = -1, w = u.length, b = !1; ++g < w;) {
                        var P = Nr(u[g]);
                        if (!(b = o != null && c(o, P))) break;
                        o = o[P]
                    }
                    return b || ++g != w ? b : (w = o == null ? 0 : o.length, !!w && ba(w) && ii(P, w) && (ke(o) || Co(o)))
                }

                function aT(o) {
                    var u = o.length,
                        c = new o.constructor(u);
                    return u && typeof o[0] == "string" && Ke.call(o, "index") && (c.index = o.index, c.input = o.input), c
                }

                function D0(o) {
                    return typeof o.constructor == "function" && !Cu(o) ? ol(Zs(o)) : {}
                }

                function cT(o, u, c) {
                    var g = o.constructor;
                    switch (u) {
                        case V:
                            return ep(o);
                        case Se:
                        case Me:
                            return new g(+o);
                        case re:
                            return qI(o, c);
                        case pe:
                        case Ue:
                        case He:
                        case Jt:
                        case Kn:
                        case bn:
                        case Xr:
                        case Zr:
                        case lt:
                            return g0(o, c);
                        case yt:
                            return new g;
                        case Gn:
                        case Rr:
                            return new g(o);
                        case kn:
                            return KI(o);
                        case jt:
                            return new g;
                        case Yr:
                            return QI(o)
                    }
                }

                function fT(o, u) {
                    var c = u.length;
                    if (!c) return o;
                    var g = c - 1;
                    return u[g] = (c > 1 ? "& " : "") + u[g], u = u.join(c > 2 ? ", " : " "), o.replace(p_, `{
/* [wrapped with ` + u + `] */
`)
                }

                function dT(o) {
                    return ke(o) || Co(o) || !!(zy && o && o[zy])
                }

                function ii(o, u) {
                    var c = typeof o;
                    return u = u ?? $, !!u && (c == "number" || c != "symbol" && k_.test(o)) && o > -1 && o % 1 == 0 && o < u
                }

                function tn(o, u, c) {
                    if (!ht(c)) return !1;
                    var g = typeof u;
                    return (g == "number" ? fn(c) && ii(u, c.length) : g == "string" && u in c) ? yr(c[u], o) : !1
                }

                function sp(o, u) {
                    if (ke(o)) return !1;
                    var c = typeof o;
                    return c == "number" || c == "symbol" || c == "boolean" || o == null || Tn(o) ? !0 : a_.test(o) || !s_.test(o) || u != null && o in et(u)
                }

                function pT(o) {
                    var u = typeof o;
                    return u == "string" || u == "number" || u == "symbol" || u == "boolean" ? o !== "__proto__" : o === null
                }

                function ap(o) {
                    var u = va(o),
                        c = C[u];
                    if (typeof c != "function" || !(u in Le.prototype)) return !1;
                    if (o === c) return !0;
                    var g = op(c);
                    return !!g && o === g[0]
                }

                function hT(o) {
                    return !!Ny && Ny in o
                }
                var gT = qs ? oi : _p;

                function Cu(o) {
                    var u = o && o.constructor,
                        c = typeof u == "function" && u.prototype || nl;
                    return o === c
                }

                function N0(o) {
                    return o === o && !ht(o)
                }

                function L0(o, u) {
                    return function(c) {
                        return c == null ? !1 : c[o] === u && (u !== n || o in et(c))
                    }
                }

                function mT(o) {
                    var u = Ca(o, function(g) {
                            return c.size === d && c.clear(), g
                        }),
                        c = u.cache;
                    return u
                }

                function vT(o, u) {
                    var c = o[1],
                        g = u[1],
                        w = c | g,
                        b = w < (A | y | L),
                        P = g == L && c == k || g == L && c == z && o[7].length <= u[8] || g == (L | z) && u[7].length <= u[8] && c == k;
                    if (!(b || P)) return o;
                    g & A && (o[2] = u[2], w |= c & A ? 0 : x);
                    var N = u[3];
                    if (N) {
                        var F = o[3];
                        o[3] = F ? v0(F, N, u[4]) : N, o[4] = F ? ki(o[3], p) : u[4]
                    }
                    return N = u[5], N && (F = o[5], o[5] = F ? y0(F, N, u[6]) : N, o[6] = F ? ki(o[5], p) : u[6]), N = u[7], N && (o[7] = N), g & L && (o[8] = o[8] == null ? u[8] : Wt(o[8], u[8])), o[9] == null && (o[9] = u[9]), o[0] = u[0], o[1] = w, o
                }

                function yT(o) {
                    var u = [];
                    if (o != null)
                        for (var c in et(o)) u.push(c);
                    return u
                }

                function wT(o) {
                    return Qs.call(o)
                }

                function M0(o, u, c) {
                    return u = It(u === n ? o.length - 1 : u, 0),
                        function() {
                            for (var g = arguments, w = -1, b = It(g.length - u, 0), P = j(b); ++w < b;) P[w] = g[u + w];
                            w = -1;
                            for (var N = j(u + 1); ++w < u;) N[w] = g[w];
                            return N[u] = c(P), _n(o, this, N)
                        }
                }

                function F0(o, u) {
                    return u.length < 2 ? o : xo(o, er(u, 0, -1))
                }

                function xT(o, u) {
                    for (var c = o.length, g = Wt(u.length, c), w = cn(o); g--;) {
                        var b = u[g];
                        o[g] = ii(b, c) ? w[b] : n
                    }
                    return o
                }

                function cp(o, u) {
                    if (!(u === "constructor" && typeof o[u] == "function") && u != "__proto__") return o[u]
                }
                var z0 = B0(u0),
                    ku = LO || function(o, u) {
                        return Ft.setTimeout(o, u)
                    },
                    fp = B0(jI);

                function $0(o, u, c) {
                    var g = u + "";
                    return fp(o, fT(g, ST(sT(g), c)))
                }

                function B0(o) {
                    var u = 0,
                        c = 0;
                    return function() {
                        var g = $O(),
                            w = U - (g - c);
                        if (c = g, w > 0) {
                            if (++u >= Q) return arguments[0]
                        } else u = 0;
                        return o.apply(n, arguments)
                    }
                }

                function wa(o, u) {
                    var c = -1,
                        g = o.length,
                        w = g - 1;
                    for (u = u === n ? g : u; ++c < u;) {
                        var b = qd(c, w),
                            P = o[b];
                        o[b] = o[c], o[c] = P
                    }
                    return o.length = u, o
                }
                var U0 = mT(function(o) {
                    var u = [];
                    return o.charCodeAt(0) === 46 && u.push(""), o.replace(c_, function(c, g, w, b) {
                        u.push(w ? b.replace(y_, "$1") : g || c)
                    }), u
                });

                function Nr(o) {
                    if (typeof o == "string" || Tn(o)) return o;
                    var u = o + "";
                    return u == "0" && 1 / o == -oe ? "-0" : u
                }

                function Eo(o) {
                    if (o != null) {
                        try {
                            return Ks.call(o)
                        } catch {}
                        try {
                            return o + ""
                        } catch {}
                    }
                    return ""
                }

                function ST(o, u) {
                    return Yn(de, function(c) {
                        var g = "_." + c[0];
                        u & c[1] && !js(o, g) && o.push(g)
                    }), o.sort()
                }

                function H0(o) {
                    if (o instanceof Le) return o.clone();
                    var u = new Zn(o.__wrapped__, o.__chain__);
                    return u.__actions__ = cn(o.__actions__), u.__index__ = o.__index__, u.__values__ = o.__values__, u
                }

                function ET(o, u, c) {
                    (c ? tn(o, u, c) : u === n) ? u = 1: u = It(Oe(u), 0);
                    var g = o == null ? 0 : o.length;
                    if (!g || u < 1) return [];
                    for (var w = 0, b = 0, P = j(ta(g / u)); w < g;) P[b++] = er(o, w, w += u);
                    return P
                }

                function CT(o) {
                    for (var u = -1, c = o == null ? 0 : o.length, g = 0, w = []; ++u < c;) {
                        var b = o[u];
                        b && (w[g++] = b)
                    }
                    return w
                }

                function kT() {
                    var o = arguments.length;
                    if (!o) return [];
                    for (var u = j(o - 1), c = arguments[0], g = o; g--;) u[g - 1] = arguments[g];
                    return Ci(ke(c) ? cn(c) : [c], zt(u, 1))
                }
                var bT = Pe(function(o, u) {
                        return St(o) ? yu(o, zt(u, 1, St, !0)) : []
                    }),
                    _T = Pe(function(o, u) {
                        var c = tr(u);
                        return St(c) && (c = n), St(o) ? yu(o, zt(u, 1, St, !0), ge(c, 2)) : []
                    }),
                    OT = Pe(function(o, u) {
                        var c = tr(u);
                        return St(c) && (c = n), St(o) ? yu(o, zt(u, 1, St, !0), n, c) : []
                    });

                function IT(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    return g ? (u = c || u === n ? 1 : Oe(u), er(o, u < 0 ? 0 : u, g)) : []
                }

                function TT(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    return g ? (u = c || u === n ? 1 : Oe(u), u = g - u, er(o, 0, u < 0 ? 0 : u)) : []
                }

                function RT(o, u) {
                    return o && o.length ? fa(o, ge(u, 3), !0, !0) : []
                }

                function PT(o, u) {
                    return o && o.length ? fa(o, ge(u, 3), !0) : []
                }

                function AT(o, u, c, g) {
                    var w = o == null ? 0 : o.length;
                    return w ? (c && typeof c != "number" && tn(o, u, c) && (c = 0, g = w), kI(o, u, c, g)) : []
                }

                function j0(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    if (!g) return -1;
                    var w = c == null ? 0 : Oe(c);
                    return w < 0 && (w = It(g + w, 0)), Ws(o, ge(u, 3), w)
                }

                function W0(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    if (!g) return -1;
                    var w = g - 1;
                    return c !== n && (w = Oe(c), w = c < 0 ? It(g + w, 0) : Wt(w, g - 1)), Ws(o, ge(u, 3), w, !0)
                }

                function V0(o) {
                    var u = o == null ? 0 : o.length;
                    return u ? zt(o, 1) : []
                }

                function DT(o) {
                    var u = o == null ? 0 : o.length;
                    return u ? zt(o, oe) : []
                }

                function NT(o, u) {
                    var c = o == null ? 0 : o.length;
                    return c ? (u = u === n ? 1 : Oe(u), zt(o, u)) : []
                }

                function LT(o) {
                    for (var u = -1, c = o == null ? 0 : o.length, g = {}; ++u < c;) {
                        var w = o[u];
                        g[w[0]] = w[1]
                    }
                    return g
                }

                function G0(o) {
                    return o && o.length ? o[0] : n
                }

                function MT(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    if (!g) return -1;
                    var w = c == null ? 0 : Oe(c);
                    return w < 0 && (w = It(g + w, 0)), Zo(o, u, w)
                }

                function FT(o) {
                    var u = o == null ? 0 : o.length;
                    return u ? er(o, 0, -1) : []
                }
                var zT = Pe(function(o) {
                        var u = ft(o, Zd);
                        return u.length && u[0] === o[0] ? Hd(u) : []
                    }),
                    $T = Pe(function(o) {
                        var u = tr(o),
                            c = ft(o, Zd);
                        return u === tr(c) ? u = n : c.pop(), c.length && c[0] === o[0] ? Hd(c, ge(u, 2)) : []
                    }),
                    BT = Pe(function(o) {
                        var u = tr(o),
                            c = ft(o, Zd);
                        return u = typeof u == "function" ? u : n, u && c.pop(), c.length && c[0] === o[0] ? Hd(c, n, u) : []
                    });

                function UT(o, u) {
                    return o == null ? "" : FO.call(o, u)
                }

                function tr(o) {
                    var u = o == null ? 0 : o.length;
                    return u ? o[u - 1] : n
                }

                function HT(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    if (!g) return -1;
                    var w = g;
                    return c !== n && (w = Oe(c), w = w < 0 ? It(g + w, 0) : Wt(w, g - 1)), u === u ? SO(o, u, w) : Ws(o, _y, w, !0)
                }

                function jT(o, u) {
                    return o && o.length ? r0(o, Oe(u)) : n
                }
                var WT = Pe(q0);

                function q0(o, u) {
                    return o && o.length && u && u.length ? Gd(o, u) : o
                }

                function VT(o, u, c) {
                    return o && o.length && u && u.length ? Gd(o, u, ge(c, 2)) : o
                }

                function GT(o, u, c) {
                    return o && o.length && u && u.length ? Gd(o, u, n, c) : o
                }
                var qT = ri(function(o, u) {
                    var c = o == null ? 0 : o.length,
                        g = zd(o, u);
                    return l0(o, ft(u, function(w) {
                        return ii(w, c) ? +w : w
                    }).sort(m0)), g
                });

                function KT(o, u) {
                    var c = [];
                    if (!(o && o.length)) return c;
                    var g = -1,
                        w = [],
                        b = o.length;
                    for (u = ge(u, 3); ++g < b;) {
                        var P = o[g];
                        u(P, g, o) && (c.push(P), w.push(g))
                    }
                    return l0(o, w), c
                }

                function dp(o) {
                    return o == null ? o : UO.call(o)
                }

                function QT(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    return g ? (c && typeof c != "number" && tn(o, u, c) ? (u = 0, c = g) : (u = u == null ? 0 : Oe(u), c = c === n ? g : Oe(c)), er(o, u, c)) : []
                }

                function YT(o, u) {
                    return ca(o, u)
                }

                function XT(o, u, c) {
                    return Qd(o, u, ge(c, 2))
                }

                function ZT(o, u) {
                    var c = o == null ? 0 : o.length;
                    if (c) {
                        var g = ca(o, u);
                        if (g < c && yr(o[g], u)) return g
                    }
                    return -1
                }

                function JT(o, u) {
                    return ca(o, u, !0)
                }

                function eR(o, u, c) {
                    return Qd(o, u, ge(c, 2), !0)
                }

                function tR(o, u) {
                    var c = o == null ? 0 : o.length;
                    if (c) {
                        var g = ca(o, u, !0) - 1;
                        if (yr(o[g], u)) return g
                    }
                    return -1
                }

                function nR(o) {
                    return o && o.length ? s0(o) : []
                }

                function rR(o, u) {
                    return o && o.length ? s0(o, ge(u, 2)) : []
                }

                function iR(o) {
                    var u = o == null ? 0 : o.length;
                    return u ? er(o, 1, u) : []
                }

                function oR(o, u, c) {
                    return o && o.length ? (u = c || u === n ? 1 : Oe(u), er(o, 0, u < 0 ? 0 : u)) : []
                }

                function lR(o, u, c) {
                    var g = o == null ? 0 : o.length;
                    return g ? (u = c || u === n ? 1 : Oe(u), u = g - u, er(o, u < 0 ? 0 : u, g)) : []
                }

                function uR(o, u) {
                    return o && o.length ? fa(o, ge(u, 3), !1, !0) : []
                }

                function sR(o, u) {
                    return o && o.length ? fa(o, ge(u, 3)) : []
                }
                var aR = Pe(function(o) {
                        return Oi(zt(o, 1, St, !0))
                    }),
                    cR = Pe(function(o) {
                        var u = tr(o);
                        return St(u) && (u = n), Oi(zt(o, 1, St, !0), ge(u, 2))
                    }),
                    fR = Pe(function(o) {
                        var u = tr(o);
                        return u = typeof u == "function" ? u : n, Oi(zt(o, 1, St, !0), n, u)
                    });

                function dR(o) {
                    return o && o.length ? Oi(o) : []
                }

                function pR(o, u) {
                    return o && o.length ? Oi(o, ge(u, 2)) : []
                }

                function hR(o, u) {
                    return u = typeof u == "function" ? u : n, o && o.length ? Oi(o, n, u) : []
                }

                function pp(o) {
                    if (!(o && o.length)) return [];
                    var u = 0;
                    return o = Ei(o, function(c) {
                        if (St(c)) return u = It(c.length, u), !0
                    }), Rd(u, function(c) {
                        return ft(o, Od(c))
                    })
                }

                function K0(o, u) {
                    if (!(o && o.length)) return [];
                    var c = pp(o);
                    return u == null ? c : ft(c, function(g) {
                        return _n(u, n, g)
                    })
                }
                var gR = Pe(function(o, u) {
                        return St(o) ? yu(o, u) : []
                    }),
                    mR = Pe(function(o) {
                        return Xd(Ei(o, St))
                    }),
                    vR = Pe(function(o) {
                        var u = tr(o);
                        return St(u) && (u = n), Xd(Ei(o, St), ge(u, 2))
                    }),
                    yR = Pe(function(o) {
                        var u = tr(o);
                        return u = typeof u == "function" ? u : n, Xd(Ei(o, St), n, u)
                    }),
                    wR = Pe(pp);

                function xR(o, u) {
                    return d0(o || [], u || [], vu)
                }

                function SR(o, u) {
                    return d0(o || [], u || [], Su)
                }
                var ER = Pe(function(o) {
                    var u = o.length,
                        c = u > 1 ? o[u - 1] : n;
                    return c = typeof c == "function" ? (o.pop(), c) : n, K0(o, c)
                });

                function Q0(o) {
                    var u = C(o);
                    return u.__chain__ = !0, u
                }

                function CR(o, u) {
                    return u(o), o
                }

                function xa(o, u) {
                    return u(o)
                }
                var kR = ri(function(o) {
                    var u = o.length,
                        c = u ? o[0] : 0,
                        g = this.__wrapped__,
                        w = function(b) {
                            return zd(b, o)
                        };
                    return u > 1 || this.__actions__.length || !(g instanceof Le) || !ii(c) ? this.thru(w) : (g = g.slice(c, +c + (u ? 1 : 0)), g.__actions__.push({
                        func: xa,
                        args: [w],
                        thisArg: n
                    }), new Zn(g, this.__chain__).thru(function(b) {
                        return u && !b.length && b.push(n), b
                    }))
                });

                function bR() {
                    return Q0(this)
                }

                function _R() {
                    return new Zn(this.value(), this.__chain__)
                }

                function OR() {
                    this.__values__ === n && (this.__values__ = a1(this.value()));
                    var o = this.__index__ >= this.__values__.length,
                        u = o ? n : this.__values__[this.__index__++];
                    return {
                        done: o,
                        value: u
                    }
                }

                function IR() {
                    return this
                }

                function TR(o) {
                    for (var u, c = this; c instanceof oa;) {
                        var g = H0(c);
                        g.__index__ = 0, g.__values__ = n, u ? w.__wrapped__ = g : u = g;
                        var w = g;
                        c = c.__wrapped__
                    }
                    return w.__wrapped__ = o, u
                }

                function RR() {
                    var o = this.__wrapped__;
                    if (o instanceof Le) {
                        var u = o;
                        return this.__actions__.length && (u = new Le(this)), u = u.reverse(), u.__actions__.push({
                            func: xa,
                            args: [dp],
                            thisArg: n
                        }), new Zn(u, this.__chain__)
                    }
                    return this.thru(dp)
                }

                function PR() {
                    return f0(this.__wrapped__, this.__actions__)
                }
                var AR = da(function(o, u, c) {
                    Ke.call(o, c) ? ++o[c] : ti(o, c, 1)
                });

                function DR(o, u, c) {
                    var g = ke(o) ? ky : CI;
                    return c && tn(o, u, c) && (u = n), g(o, ge(u, 3))
                }

                function NR(o, u) {
                    var c = ke(o) ? Ei : Ky;
                    return c(o, ge(u, 3))
                }
                var LR = E0(j0),
                    MR = E0(W0);

                function FR(o, u) {
                    return zt(Sa(o, u), 1)
                }

                function zR(o, u) {
                    return zt(Sa(o, u), oe)
                }

                function $R(o, u, c) {
                    return c = c === n ? 1 : Oe(c), zt(Sa(o, u), c)
                }

                function Y0(o, u) {
                    var c = ke(o) ? Yn : _i;
                    return c(o, ge(u, 3))
                }

                function X0(o, u) {
                    var c = ke(o) ? iO : qy;
                    return c(o, ge(u, 3))
                }
                var BR = da(function(o, u, c) {
                    Ke.call(o, c) ? o[c].push(u) : ti(o, c, [u])
                });

                function UR(o, u, c, g) {
                    o = fn(o) ? o : cl(o), c = c && !g ? Oe(c) : 0;
                    var w = o.length;
                    return c < 0 && (c = It(w + c, 0)), _a(o) ? c <= w && o.indexOf(u, c) > -1 : !!w && Zo(o, u, c) > -1
                }
                var HR = Pe(function(o, u, c) {
                        var g = -1,
                            w = typeof u == "function",
                            b = fn(o) ? j(o.length) : [];
                        return _i(o, function(P) {
                            b[++g] = w ? _n(u, P, c) : wu(P, u, c)
                        }), b
                    }),
                    jR = da(function(o, u, c) {
                        ti(o, c, u)
                    });

                function Sa(o, u) {
                    var c = ke(o) ? ft : e0;
                    return c(o, ge(u, 3))
                }

                function WR(o, u, c, g) {
                    return o == null ? [] : (ke(u) || (u = u == null ? [] : [u]), c = g ? n : c, ke(c) || (c = c == null ? [] : [c]), i0(o, u, c))
                }
                var VR = da(function(o, u, c) {
                    o[c ? 0 : 1].push(u)
                }, function() {
                    return [
                        [],
                        []
                    ]
                });

                function GR(o, u, c) {
                    var g = ke(o) ? bd : Iy,
                        w = arguments.length < 3;
                    return g(o, ge(u, 4), c, w, _i)
                }

                function qR(o, u, c) {
                    var g = ke(o) ? oO : Iy,
                        w = arguments.length < 3;
                    return g(o, ge(u, 4), c, w, qy)
                }

                function KR(o, u) {
                    var c = ke(o) ? Ei : Ky;
                    return c(o, ka(ge(u, 3)))
                }

                function QR(o) {
                    var u = ke(o) ? jy : UI;
                    return u(o)
                }

                function YR(o, u, c) {
                    (c ? tn(o, u, c) : u === n) ? u = 1: u = Oe(u);
                    var g = ke(o) ? yI : HI;
                    return g(o, u)
                }

                function XR(o) {
                    var u = ke(o) ? wI : WI;
                    return u(o)
                }

                function ZR(o) {
                    if (o == null) return 0;
                    if (fn(o)) return _a(o) ? el(o) : o.length;
                    var u = Vt(o);
                    return u == yt || u == jt ? o.size : Wd(o).length
                }

                function JR(o, u, c) {
                    var g = ke(o) ? _d : VI;
                    return c && tn(o, u, c) && (u = n), g(o, ge(u, 3))
                }
                var eP = Pe(function(o, u) {
                        if (o == null) return [];
                        var c = u.length;
                        return c > 1 && tn(o, u[0], u[1]) ? u = [] : c > 2 && tn(u[0], u[1], u[2]) && (u = [u[0]]), i0(o, zt(u, 1), [])
                    }),
                    Ea = NO || function() {
                        return Ft.Date.now()
                    };

                function tP(o, u) {
                    if (typeof u != "function") throw new Xn(s);
                    return o = Oe(o),
                        function() {
                            if (--o < 1) return u.apply(this, arguments)
                        }
                }

                function Z0(o, u, c) {
                    return u = c ? n : u, u = o && u == null ? o.length : u, ni(o, L, n, n, n, n, u)
                }

                function J0(o, u) {
                    var c;
                    if (typeof u != "function") throw new Xn(s);
                    return o = Oe(o),
                        function() {
                            return --o > 0 && (c = u.apply(this, arguments)), o <= 1 && (u = n), c
                        }
                }
                var hp = Pe(function(o, u, c) {
                        var g = A;
                        if (c.length) {
                            var w = ki(c, sl(hp));
                            g |= D
                        }
                        return ni(o, g, u, c, w)
                    }),
                    e1 = Pe(function(o, u, c) {
                        var g = A | y;
                        if (c.length) {
                            var w = ki(c, sl(e1));
                            g |= D
                        }
                        return ni(u, g, o, c, w)
                    });

                function t1(o, u, c) {
                    u = c ? n : u;
                    var g = ni(o, k, n, n, n, n, n, u);
                    return g.placeholder = t1.placeholder, g
                }

                function n1(o, u, c) {
                    u = c ? n : u;
                    var g = ni(o, I, n, n, n, n, n, u);
                    return g.placeholder = n1.placeholder, g
                }

                function r1(o, u, c) {
                    var g, w, b, P, N, F, Y = 0,
                        X = !1,
                        J = !1,
                        ue = !0;
                    if (typeof o != "function") throw new Xn(s);
                    u = nr(u) || 0, ht(c) && (X = !!c.leading, J = "maxWait" in c, b = J ? It(nr(c.maxWait) || 0, u) : b, ue = "trailing" in c ? !!c.trailing : ue);

                    function fe(Et) {
                        var wr = g,
                            ui = w;
                        return g = w = n, Y = Et, P = o.apply(ui, wr), P
                    }

                    function ve(Et) {
                        return Y = Et, N = ku(De, u), X ? fe(Et) : P
                    }

                    function Te(Et) {
                        var wr = Et - F,
                            ui = Et - Y,
                            E1 = u - wr;
                        return J ? Wt(E1, b - ui) : E1
                    }

                    function ye(Et) {
                        var wr = Et - F,
                            ui = Et - Y;
                        return F === n || wr >= u || wr < 0 || J && ui >= b
                    }

                    function De() {
                        var Et = Ea();
                        if (ye(Et)) return ze(Et);
                        N = ku(De, Te(Et))
                    }

                    function ze(Et) {
                        return N = n, ue && g ? fe(Et) : (g = w = n, P)
                    }

                    function Rn() {
                        N !== n && p0(N), Y = 0, g = F = w = N = n
                    }

                    function nn() {
                        return N === n ? P : ze(Ea())
                    }

                    function Pn() {
                        var Et = Ea(),
                            wr = ye(Et);
                        if (g = arguments, w = this, F = Et, wr) {
                            if (N === n) return ve(F);
                            if (J) return p0(N), N = ku(De, u), fe(F)
                        }
                        return N === n && (N = ku(De, u)), P
                    }
                    return Pn.cancel = Rn, Pn.flush = nn, Pn
                }
                var nP = Pe(function(o, u) {
                        return Gy(o, 1, u)
                    }),
                    rP = Pe(function(o, u, c) {
                        return Gy(o, nr(u) || 0, c)
                    });

                function iP(o) {
                    return ni(o, G)
                }

                function Ca(o, u) {
                    if (typeof o != "function" || u != null && typeof u != "function") throw new Xn(s);
                    var c = function() {
                        var g = arguments,
                            w = u ? u.apply(this, g) : g[0],
                            b = c.cache;
                        if (b.has(w)) return b.get(w);
                        var P = o.apply(this, g);
                        return c.cache = b.set(w, P) || b, P
                    };
                    return c.cache = new(Ca.Cache || ei), c
                }
                Ca.Cache = ei;

                function ka(o) {
                    if (typeof o != "function") throw new Xn(s);
                    return function() {
                        var u = arguments;
                        switch (u.length) {
                            case 0:
                                return !o.call(this);
                            case 1:
                                return !o.call(this, u[0]);
                            case 2:
                                return !o.call(this, u[0], u[1]);
                            case 3:
                                return !o.call(this, u[0], u[1], u[2])
                        }
                        return !o.apply(this, u)
                    }
                }

                function oP(o) {
                    return J0(2, o)
                }
                var lP = GI(function(o, u) {
                        u = u.length == 1 && ke(u[0]) ? ft(u[0], On(ge())) : ft(zt(u, 1), On(ge()));
                        var c = u.length;
                        return Pe(function(g) {
                            for (var w = -1, b = Wt(g.length, c); ++w < b;) g[w] = u[w].call(this, g[w]);
                            return _n(o, this, g)
                        })
                    }),
                    gp = Pe(function(o, u) {
                        var c = ki(u, sl(gp));
                        return ni(o, D, n, u, c)
                    }),
                    i1 = Pe(function(o, u) {
                        var c = ki(u, sl(i1));
                        return ni(o, O, n, u, c)
                    }),
                    uP = ri(function(o, u) {
                        return ni(o, z, n, n, n, u)
                    });

                function sP(o, u) {
                    if (typeof o != "function") throw new Xn(s);
                    return u = u === n ? u : Oe(u), Pe(o, u)
                }

                function aP(o, u) {
                    if (typeof o != "function") throw new Xn(s);
                    return u = u == null ? 0 : It(Oe(u), 0), Pe(function(c) {
                        var g = c[u],
                            w = Ti(c, 0, u);
                        return g && Ci(w, g), _n(o, this, w)
                    })
                }

                function cP(o, u, c) {
                    var g = !0,
                        w = !0;
                    if (typeof o != "function") throw new Xn(s);
                    return ht(c) && (g = "leading" in c ? !!c.leading : g, w = "trailing" in c ? !!c.trailing : w), r1(o, u, {
                        leading: g,
                        maxWait: u,
                        trailing: w
                    })
                }

                function fP(o) {
                    return Z0(o, 1)
                }

                function dP(o, u) {
                    return gp(Jd(u), o)
                }

                function pP() {
                    if (!arguments.length) return [];
                    var o = arguments[0];
                    return ke(o) ? o : [o]
                }

                function hP(o) {
                    return Jn(o, m)
                }

                function gP(o, u) {
                    return u = typeof u == "function" ? u : n, Jn(o, m, u)
                }

                function mP(o) {
                    return Jn(o, h | m)
                }

                function vP(o, u) {
                    return u = typeof u == "function" ? u : n, Jn(o, h | m, u)
                }

                function yP(o, u) {
                    return u == null || Vy(o, u, Pt(u))
                }

                function yr(o, u) {
                    return o === u || o !== o && u !== u
                }
                var wP = ma(Ud),
                    xP = ma(function(o, u) {
                        return o >= u
                    }),
                    Co = Xy(function() {
                        return arguments
                    }()) ? Xy : function(o) {
                        return wt(o) && Ke.call(o, "callee") && !Fy.call(o, "callee")
                    },
                    ke = j.isArray,
                    SP = yy ? On(yy) : TI;

                function fn(o) {
                    return o != null && ba(o.length) && !oi(o)
                }

                function St(o) {
                    return wt(o) && fn(o)
                }

                function EP(o) {
                    return o === !0 || o === !1 || wt(o) && en(o) == Se
                }
                var Ri = MO || _p,
                    CP = wy ? On(wy) : RI;

                function kP(o) {
                    return wt(o) && o.nodeType === 1 && !bu(o)
                }

                function bP(o) {
                    if (o == null) return !0;
                    if (fn(o) && (ke(o) || typeof o == "string" || typeof o.splice == "function" || Ri(o) || al(o) || Co(o))) return !o.length;
                    var u = Vt(o);
                    if (u == yt || u == jt) return !o.size;
                    if (Cu(o)) return !Wd(o).length;
                    for (var c in o)
                        if (Ke.call(o, c)) return !1;
                    return !0
                }

                function _P(o, u) {
                    return xu(o, u)
                }

                function OP(o, u, c) {
                    c = typeof c == "function" ? c : n;
                    var g = c ? c(o, u) : n;
                    return g === n ? xu(o, u, n, c) : !!g
                }

                function mp(o) {
                    if (!wt(o)) return !1;
                    var u = en(o);
                    return u == Be || u == Ie || typeof o.message == "string" && typeof o.name == "string" && !bu(o)
                }

                function IP(o) {
                    return typeof o == "number" && $y(o)
                }

                function oi(o) {
                    if (!ht(o)) return !1;
                    var u = en(o);
                    return u == Fe || u == qe || u == Ae || u == Cn
                }

                function o1(o) {
                    return typeof o == "number" && o == Oe(o)
                }

                function ba(o) {
                    return typeof o == "number" && o > -1 && o % 1 == 0 && o <= $
                }

                function ht(o) {
                    var u = typeof o;
                    return o != null && (u == "object" || u == "function")
                }

                function wt(o) {
                    return o != null && typeof o == "object"
                }
                var l1 = xy ? On(xy) : AI;

                function TP(o, u) {
                    return o === u || jd(o, u, lp(u))
                }

                function RP(o, u, c) {
                    return c = typeof c == "function" ? c : n, jd(o, u, lp(u), c)
                }

                function PP(o) {
                    return u1(o) && o != +o
                }

                function AP(o) {
                    if (gT(o)) throw new Ee(l);
                    return Zy(o)
                }

                function DP(o) {
                    return o === null
                }

                function NP(o) {
                    return o == null
                }

                function u1(o) {
                    return typeof o == "number" || wt(o) && en(o) == Gn
                }

                function bu(o) {
                    if (!wt(o) || en(o) != ct) return !1;
                    var u = Zs(o);
                    if (u === null) return !0;
                    var c = Ke.call(u, "constructor") && u.constructor;
                    return typeof c == "function" && c instanceof c && Ks.call(c) == RO
                }
                var vp = Sy ? On(Sy) : DI;

                function LP(o) {
                    return o1(o) && o >= -$ && o <= $
                }
                var s1 = Ey ? On(Ey) : NI;

                function _a(o) {
                    return typeof o == "string" || !ke(o) && wt(o) && en(o) == Rr
                }

                function Tn(o) {
                    return typeof o == "symbol" || wt(o) && en(o) == Yr
                }
                var al = Cy ? On(Cy) : LI;

                function MP(o) {
                    return o === n
                }

                function FP(o) {
                    return wt(o) && Vt(o) == Pr
                }

                function zP(o) {
                    return wt(o) && en(o) == qn
                }
                var $P = ma(Vd),
                    BP = ma(function(o, u) {
                        return o <= u
                    });

                function a1(o) {
                    if (!o) return [];
                    if (fn(o)) return _a(o) ? mr(o) : cn(o);
                    if (du && o[du]) return yO(o[du]());
                    var u = Vt(o),
                        c = u == yt ? Ad : u == jt ? Vs : cl;
                    return c(o)
                }

                function li(o) {
                    if (!o) return o === 0 ? o : 0;
                    if (o = nr(o), o === oe || o === -oe) {
                        var u = o < 0 ? -1 : 1;
                        return u * Z
                    }
                    return o === o ? o : 0
                }

                function Oe(o) {
                    var u = li(o),
                        c = u % 1;
                    return u === u ? c ? u - c : u : 0
                }

                function c1(o) {
                    return o ? wo(Oe(o), 0, ne) : 0
                }

                function nr(o) {
                    if (typeof o == "number") return o;
                    if (Tn(o)) return _;
                    if (ht(o)) {
                        var u = typeof o.valueOf == "function" ? o.valueOf() : o;
                        o = ht(u) ? u + "" : u
                    }
                    if (typeof o != "string") return o === 0 ? o : +o;
                    o = Ty(o);
                    var c = S_.test(o);
                    return c || C_.test(o) ? tO(o.slice(2), c ? 2 : 8) : x_.test(o) ? _ : +o
                }

                function f1(o) {
                    return Dr(o, dn(o))
                }

                function UP(o) {
                    return o ? wo(Oe(o), -$, $) : o === 0 ? o : 0
                }

                function Ge(o) {
                    return o == null ? "" : In(o)
                }
                var HP = ll(function(o, u) {
                        if (Cu(u) || fn(u)) {
                            Dr(u, Pt(u), o);
                            return
                        }
                        for (var c in u) Ke.call(u, c) && vu(o, c, u[c])
                    }),
                    d1 = ll(function(o, u) {
                        Dr(u, dn(u), o)
                    }),
                    Oa = ll(function(o, u, c, g) {
                        Dr(u, dn(u), o, g)
                    }),
                    jP = ll(function(o, u, c, g) {
                        Dr(u, Pt(u), o, g)
                    }),
                    WP = ri(zd);

                function VP(o, u) {
                    var c = ol(o);
                    return u == null ? c : Wy(c, u)
                }
                var GP = Pe(function(o, u) {
                        o = et(o);
                        var c = -1,
                            g = u.length,
                            w = g > 2 ? u[2] : n;
                        for (w && tn(u[0], u[1], w) && (g = 1); ++c < g;)
                            for (var b = u[c], P = dn(b), N = -1, F = P.length; ++N < F;) {
                                var Y = P[N],
                                    X = o[Y];
                                (X === n || yr(X, nl[Y]) && !Ke.call(o, Y)) && (o[Y] = b[Y])
                            }
                        return o
                    }),
                    qP = Pe(function(o) {
                        return o.push(n, T0), _n(p1, n, o)
                    });

                function KP(o, u) {
                    return by(o, ge(u, 3), Ar)
                }

                function QP(o, u) {
                    return by(o, ge(u, 3), Bd)
                }

                function YP(o, u) {
                    return o == null ? o : $d(o, ge(u, 3), dn)
                }

                function XP(o, u) {
                    return o == null ? o : Qy(o, ge(u, 3), dn)
                }

                function ZP(o, u) {
                    return o && Ar(o, ge(u, 3))
                }

                function JP(o, u) {
                    return o && Bd(o, ge(u, 3))
                }

                function eA(o) {
                    return o == null ? [] : sa(o, Pt(o))
                }

                function tA(o) {
                    return o == null ? [] : sa(o, dn(o))
                }

                function yp(o, u, c) {
                    var g = o == null ? n : xo(o, u);
                    return g === n ? c : g
                }

                function nA(o, u) {
                    return o != null && A0(o, u, bI)
                }

                function wp(o, u) {
                    return o != null && A0(o, u, _I)
                }
                var rA = k0(function(o, u, c) {
                        u != null && typeof u.toString != "function" && (u = Qs.call(u)), o[u] = c
                    }, Sp(pn)),
                    iA = k0(function(o, u, c) {
                        u != null && typeof u.toString != "function" && (u = Qs.call(u)), Ke.call(o, u) ? o[u].push(c) : o[u] = [c]
                    }, ge),
                    oA = Pe(wu);

                function Pt(o) {
                    return fn(o) ? Hy(o) : Wd(o)
                }

                function dn(o) {
                    return fn(o) ? Hy(o, !0) : MI(o)
                }

                function lA(o, u) {
                    var c = {};
                    return u = ge(u, 3), Ar(o, function(g, w, b) {
                        ti(c, u(g, w, b), g)
                    }), c
                }

                function uA(o, u) {
                    var c = {};
                    return u = ge(u, 3), Ar(o, function(g, w, b) {
                        ti(c, w, u(g, w, b))
                    }), c
                }
                var sA = ll(function(o, u, c) {
                        aa(o, u, c)
                    }),
                    p1 = ll(function(o, u, c, g) {
                        aa(o, u, c, g)
                    }),
                    aA = ri(function(o, u) {
                        var c = {};
                        if (o == null) return c;
                        var g = !1;
                        u = ft(u, function(b) {
                            return b = Ii(b, o), g || (g = b.length > 1), b
                        }), Dr(o, ip(o), c), g && (c = Jn(c, h | v | m, rT));
                        for (var w = u.length; w--;) Yd(c, u[w]);
                        return c
                    });

                function cA(o, u) {
                    return h1(o, ka(ge(u)))
                }
                var fA = ri(function(o, u) {
                    return o == null ? {} : zI(o, u)
                });

                function h1(o, u) {
                    if (o == null) return {};
                    var c = ft(ip(o), function(g) {
                        return [g]
                    });
                    return u = ge(u), o0(o, c, function(g, w) {
                        return u(g, w[0])
                    })
                }

                function dA(o, u, c) {
                    u = Ii(u, o);
                    var g = -1,
                        w = u.length;
                    for (w || (w = 1, o = n); ++g < w;) {
                        var b = o == null ? n : o[Nr(u[g])];
                        b === n && (g = w, b = c), o = oi(b) ? b.call(o) : b
                    }
                    return o
                }

                function pA(o, u, c) {
                    return o == null ? o : Su(o, u, c)
                }

                function hA(o, u, c, g) {
                    return g = typeof g == "function" ? g : n, o == null ? o : Su(o, u, c, g)
                }
                var g1 = O0(Pt),
                    m1 = O0(dn);

                function gA(o, u, c) {
                    var g = ke(o),
                        w = g || Ri(o) || al(o);
                    if (u = ge(u, 4), c == null) {
                        var b = o && o.constructor;
                        w ? c = g ? new b : [] : ht(o) ? c = oi(b) ? ol(Zs(o)) : {} : c = {}
                    }
                    return (w ? Yn : Ar)(o, function(P, N, F) {
                        return u(c, P, N, F)
                    }), c
                }

                function mA(o, u) {
                    return o == null ? !0 : Yd(o, u)
                }

                function vA(o, u, c) {
                    return o == null ? o : c0(o, u, Jd(c))
                }

                function yA(o, u, c, g) {
                    return g = typeof g == "function" ? g : n, o == null ? o : c0(o, u, Jd(c), g)
                }

                function cl(o) {
                    return o == null ? [] : Pd(o, Pt(o))
                }

                function wA(o) {
                    return o == null ? [] : Pd(o, dn(o))
                }

                function xA(o, u, c) {
                    return c === n && (c = u, u = n), c !== n && (c = nr(c), c = c === c ? c : 0), u !== n && (u = nr(u), u = u === u ? u : 0), wo(nr(o), u, c)
                }

                function SA(o, u, c) {
                    return u = li(u), c === n ? (c = u, u = 0) : c = li(c), o = nr(o), OI(o, u, c)
                }

                function EA(o, u, c) {
                    if (c && typeof c != "boolean" && tn(o, u, c) && (u = c = n), c === n && (typeof u == "boolean" ? (c = u, u = n) : typeof o == "boolean" && (c = o, o = n)), o === n && u === n ? (o = 0, u = 1) : (o = li(o), u === n ? (u = o, o = 0) : u = li(u)), o > u) {
                        var g = o;
                        o = u, u = g
                    }
                    if (c || o % 1 || u % 1) {
                        var w = By();
                        return Wt(o + w * (u - o + eO("1e-" + ((w + "").length - 1))), u)
                    }
                    return qd(o, u)
                }
                var CA = ul(function(o, u, c) {
                    return u = u.toLowerCase(), o + (c ? v1(u) : u)
                });

                function v1(o) {
                    return xp(Ge(o).toLowerCase())
                }

                function y1(o) {
                    return o = Ge(o), o && o.replace(b_, pO).replace(W_, "")
                }

                function kA(o, u, c) {
                    o = Ge(o), u = In(u);
                    var g = o.length;
                    c = c === n ? g : wo(Oe(c), 0, g);
                    var w = c;
                    return c -= u.length, c >= 0 && o.slice(c, w) == u
                }

                function bA(o) {
                    return o = Ge(o), o && o_.test(o) ? o.replace(Qv, hO) : o
                }

                function _A(o) {
                    return o = Ge(o), o && f_.test(o) ? o.replace(gd, "\\$&") : o
                }
                var OA = ul(function(o, u, c) {
                        return o + (c ? "-" : "") + u.toLowerCase()
                    }),
                    IA = ul(function(o, u, c) {
                        return o + (c ? " " : "") + u.toLowerCase()
                    }),
                    TA = S0("toLowerCase");

                function RA(o, u, c) {
                    o = Ge(o), u = Oe(u);
                    var g = u ? el(o) : 0;
                    if (!u || g >= u) return o;
                    var w = (u - g) / 2;
                    return ga(na(w), c) + o + ga(ta(w), c)
                }

                function PA(o, u, c) {
                    o = Ge(o), u = Oe(u);
                    var g = u ? el(o) : 0;
                    return u && g < u ? o + ga(u - g, c) : o
                }

                function AA(o, u, c) {
                    o = Ge(o), u = Oe(u);
                    var g = u ? el(o) : 0;
                    return u && g < u ? ga(u - g, c) + o : o
                }

                function DA(o, u, c) {
                    return c || u == null ? u = 0 : u && (u = +u), BO(Ge(o).replace(md, ""), u || 0)
                }

                function NA(o, u, c) {
                    return (c ? tn(o, u, c) : u === n) ? u = 1 : u = Oe(u), Kd(Ge(o), u)
                }

                function LA() {
                    var o = arguments,
                        u = Ge(o[0]);
                    return o.length < 3 ? u : u.replace(o[1], o[2])
                }
                var MA = ul(function(o, u, c) {
                    return o + (c ? "_" : "") + u.toLowerCase()
                });

                function FA(o, u, c) {
                    return c && typeof c != "number" && tn(o, u, c) && (u = c = n), c = c === n ? ne : c >>> 0, c ? (o = Ge(o), o && (typeof u == "string" || u != null && !vp(u)) && (u = In(u), !u && Jo(o)) ? Ti(mr(o), 0, c) : o.split(u, c)) : []
                }
                var zA = ul(function(o, u, c) {
                    return o + (c ? " " : "") + xp(u)
                });

                function $A(o, u, c) {
                    return o = Ge(o), c = c == null ? 0 : wo(Oe(c), 0, o.length), u = In(u), o.slice(c, c + u.length) == u
                }

                function BA(o, u, c) {
                    var g = C.templateSettings;
                    c && tn(o, u, c) && (u = n), o = Ge(o), u = Oa({}, u, g, I0);
                    var w = Oa({}, u.imports, g.imports, I0),
                        b = Pt(w),
                        P = Pd(w, b),
                        N, F, Y = 0,
                        X = u.interpolate || Bs,
                        J = "__p += '",
                        ue = Dd((u.escape || Bs).source + "|" + X.source + "|" + (X === Yv ? w_ : Bs).source + "|" + (u.evaluate || Bs).source + "|$", "g"),
                        fe = "//# sourceURL=" + (Ke.call(u, "sourceURL") ? (u.sourceURL + "").replace(/\s/g, " ") : "lodash.templateSources[" + ++Q_ + "]") + `
`;
                    o.replace(ue, function(ye, De, ze, Rn, nn, Pn) {
                        return ze || (ze = Rn), J += o.slice(Y, Pn).replace(__, gO), De && (N = !0, J += `' +
__e(` + De + `) +
'`), nn && (F = !0, J += `';
` + nn + `;
__p += '`), ze && (J += `' +
((__t = (` + ze + `)) == null ? '' : __t) +
'`), Y = Pn + ye.length, ye
                    }), J += `';
`;
                    var ve = Ke.call(u, "variable") && u.variable;
                    if (!ve) J = `with (obj) {
` + J + `
}
`;
                    else if (v_.test(ve)) throw new Ee(a);
                    J = (F ? J.replace(cu, "") : J).replace(gr, "$1").replace(r_, "$1;"), J = "function(" + (ve || "obj") + `) {
` + (ve ? "" : `obj || (obj = {});
`) + "var __t, __p = ''" + (N ? ", __e = _.escape" : "") + (F ? `, __j = Array.prototype.join;
function print() { __p += __j.call(arguments, '') }
` : `;
`) + J + `return __p
}`;
                    var Te = x1(function() {
                        return je(b, fe + "return " + J).apply(n, P)
                    });
                    if (Te.source = J, mp(Te)) throw Te;
                    return Te
                }

                function UA(o) {
                    return Ge(o).toLowerCase()
                }

                function HA(o) {
                    return Ge(o).toUpperCase()
                }

                function jA(o, u, c) {
                    if (o = Ge(o), o && (c || u === n)) return Ty(o);
                    if (!o || !(u = In(u))) return o;
                    var g = mr(o),
                        w = mr(u),
                        b = Ry(g, w),
                        P = Py(g, w) + 1;
                    return Ti(g, b, P).join("")
                }

                function WA(o, u, c) {
                    if (o = Ge(o), o && (c || u === n)) return o.slice(0, Dy(o) + 1);
                    if (!o || !(u = In(u))) return o;
                    var g = mr(o),
                        w = Py(g, mr(u)) + 1;
                    return Ti(g, 0, w).join("")
                }

                function VA(o, u, c) {
                    if (o = Ge(o), o && (c || u === n)) return o.replace(md, "");
                    if (!o || !(u = In(u))) return o;
                    var g = mr(o),
                        w = Ry(g, mr(u));
                    return Ti(g, w).join("")
                }

                function GA(o, u) {
                    var c = q,
                        g = B;
                    if (ht(u)) {
                        var w = "separator" in u ? u.separator : w;
                        c = "length" in u ? Oe(u.length) : c, g = "omission" in u ? In(u.omission) : g
                    }
                    o = Ge(o);
                    var b = o.length;
                    if (Jo(o)) {
                        var P = mr(o);
                        b = P.length
                    }
                    if (c >= b) return o;
                    var N = c - el(g);
                    if (N < 1) return g;
                    var F = P ? Ti(P, 0, N).join("") : o.slice(0, N);
                    if (w === n) return F + g;
                    if (P && (N += F.length - N), vp(w)) {
                        if (o.slice(N).search(w)) {
                            var Y, X = F;
                            for (w.global || (w = Dd(w.source, Ge(Xv.exec(w)) + "g")), w.lastIndex = 0; Y = w.exec(X);) var J = Y.index;
                            F = F.slice(0, J === n ? N : J)
                        }
                    } else if (o.indexOf(In(w), N) != N) {
                        var ue = F.lastIndexOf(w);
                        ue > -1 && (F = F.slice(0, ue))
                    }
                    return F + g
                }

                function qA(o) {
                    return o = Ge(o), o && i_.test(o) ? o.replace(Kv, EO) : o
                }
                var KA = ul(function(o, u, c) {
                        return o + (c ? " " : "") + u.toUpperCase()
                    }),
                    xp = S0("toUpperCase");

                function w1(o, u, c) {
                    return o = Ge(o), u = c ? n : u, u === n ? vO(o) ? bO(o) : sO(o) : o.match(u) || []
                }
                var x1 = Pe(function(o, u) {
                        try {
                            return _n(o, n, u)
                        } catch (c) {
                            return mp(c) ? c : new Ee(c)
                        }
                    }),
                    QA = ri(function(o, u) {
                        return Yn(u, function(c) {
                            c = Nr(c), ti(o, c, hp(o[c], o))
                        }), o
                    });

                function YA(o) {
                    var u = o == null ? 0 : o.length,
                        c = ge();
                    return o = u ? ft(o, function(g) {
                        if (typeof g[1] != "function") throw new Xn(s);
                        return [c(g[0]), g[1]]
                    }) : [], Pe(function(g) {
                        for (var w = -1; ++w < u;) {
                            var b = o[w];
                            if (_n(b[0], this, g)) return _n(b[1], this, g)
                        }
                    })
                }

                function XA(o) {
                    return EI(Jn(o, h))
                }

                function Sp(o) {
                    return function() {
                        return o
                    }
                }

                function ZA(o, u) {
                    return o == null || o !== o ? u : o
                }
                var JA = C0(),
                    eD = C0(!0);

                function pn(o) {
                    return o
                }

                function Ep(o) {
                    return Jy(typeof o == "function" ? o : Jn(o, h))
                }

                function tD(o) {
                    return t0(Jn(o, h))
                }

                function nD(o, u) {
                    return n0(o, Jn(u, h))
                }
                var rD = Pe(function(o, u) {
                        return function(c) {
                            return wu(c, o, u)
                        }
                    }),
                    iD = Pe(function(o, u) {
                        return function(c) {
                            return wu(o, c, u)
                        }
                    });

                function Cp(o, u, c) {
                    var g = Pt(u),
                        w = sa(u, g);
                    c == null && !(ht(u) && (w.length || !g.length)) && (c = u, u = o, o = this, w = sa(u, Pt(u)));
                    var b = !(ht(c) && "chain" in c) || !!c.chain,
                        P = oi(o);
                    return Yn(w, function(N) {
                        var F = u[N];
                        o[N] = F, P && (o.prototype[N] = function() {
                            var Y = this.__chain__;
                            if (b || Y) {
                                var X = o(this.__wrapped__),
                                    J = X.__actions__ = cn(this.__actions__);
                                return J.push({
                                    func: F,
                                    args: arguments,
                                    thisArg: o
                                }), X.__chain__ = Y, X
                            }
                            return F.apply(o, Ci([this.value()], arguments))
                        })
                    }), o
                }

                function oD() {
                    return Ft._ === this && (Ft._ = PO), this
                }

                function kp() {}

                function lD(o) {
                    return o = Oe(o), Pe(function(u) {
                        return r0(u, o)
                    })
                }
                var uD = tp(ft),
                    sD = tp(ky),
                    aD = tp(_d);

                function S1(o) {
                    return sp(o) ? Od(Nr(o)) : $I(o)
                }

                function cD(o) {
                    return function(u) {
                        return o == null ? n : xo(o, u)
                    }
                }
                var fD = b0(),
                    dD = b0(!0);

                function bp() {
                    return []
                }

                function _p() {
                    return !1
                }

                function pD() {
                    return {}
                }

                function hD() {
                    return ""
                }

                function gD() {
                    return !0
                }

                function mD(o, u) {
                    if (o = Oe(o), o < 1 || o > $) return [];
                    var c = ne,
                        g = Wt(o, ne);
                    u = ge(u), o -= ne;
                    for (var w = Rd(g, u); ++c < o;) u(c);
                    return w
                }

                function vD(o) {
                    return ke(o) ? ft(o, Nr) : Tn(o) ? [o] : cn(U0(Ge(o)))
                }

                function yD(o) {
                    var u = ++TO;
                    return Ge(o) + u
                }
                var wD = ha(function(o, u) {
                        return o + u
                    }, 0),
                    xD = np("ceil"),
                    SD = ha(function(o, u) {
                        return o / u
                    }, 1),
                    ED = np("floor");

                function CD(o) {
                    return o && o.length ? ua(o, pn, Ud) : n
                }

                function kD(o, u) {
                    return o && o.length ? ua(o, ge(u, 2), Ud) : n
                }

                function bD(o) {
                    return Oy(o, pn)
                }

                function _D(o, u) {
                    return Oy(o, ge(u, 2))
                }

                function OD(o) {
                    return o && o.length ? ua(o, pn, Vd) : n
                }

                function ID(o, u) {
                    return o && o.length ? ua(o, ge(u, 2), Vd) : n
                }
                var TD = ha(function(o, u) {
                        return o * u
                    }, 1),
                    RD = np("round"),
                    PD = ha(function(o, u) {
                        return o - u
                    }, 0);

                function AD(o) {
                    return o && o.length ? Td(o, pn) : 0
                }

                function DD(o, u) {
                    return o && o.length ? Td(o, ge(u, 2)) : 0
                }
                return C.after = tP, C.ary = Z0, C.assign = HP, C.assignIn = d1, C.assignInWith = Oa, C.assignWith = jP, C.at = WP, C.before = J0, C.bind = hp, C.bindAll = QA, C.bindKey = e1, C.castArray = pP, C.chain = Q0, C.chunk = ET, C.compact = CT, C.concat = kT, C.cond = YA, C.conforms = XA, C.constant = Sp, C.countBy = AR, C.create = VP, C.curry = t1, C.curryRight = n1, C.debounce = r1, C.defaults = GP, C.defaultsDeep = qP, C.defer = nP, C.delay = rP, C.difference = bT, C.differenceBy = _T, C.differenceWith = OT, C.drop = IT, C.dropRight = TT, C.dropRightWhile = RT, C.dropWhile = PT, C.fill = AT, C.filter = NR, C.flatMap = FR, C.flatMapDeep = zR, C.flatMapDepth = $R, C.flatten = V0, C.flattenDeep = DT, C.flattenDepth = NT, C.flip = iP, C.flow = JA, C.flowRight = eD, C.fromPairs = LT, C.functions = eA, C.functionsIn = tA, C.groupBy = BR, C.initial = FT, C.intersection = zT, C.intersectionBy = $T, C.intersectionWith = BT, C.invert = rA, C.invertBy = iA, C.invokeMap = HR, C.iteratee = Ep, C.keyBy = jR, C.keys = Pt, C.keysIn = dn, C.map = Sa, C.mapKeys = lA, C.mapValues = uA, C.matches = tD, C.matchesProperty = nD, C.memoize = Ca, C.merge = sA, C.mergeWith = p1, C.method = rD, C.methodOf = iD, C.mixin = Cp, C.negate = ka, C.nthArg = lD, C.omit = aA, C.omitBy = cA, C.once = oP, C.orderBy = WR, C.over = uD, C.overArgs = lP, C.overEvery = sD, C.overSome = aD, C.partial = gp, C.partialRight = i1, C.partition = VR, C.pick = fA, C.pickBy = h1, C.property = S1, C.propertyOf = cD, C.pull = WT, C.pullAll = q0, C.pullAllBy = VT, C.pullAllWith = GT, C.pullAt = qT, C.range = fD, C.rangeRight = dD, C.rearg = uP, C.reject = KR, C.remove = KT, C.rest = sP, C.reverse = dp, C.sampleSize = YR, C.set = pA, C.setWith = hA, C.shuffle = XR, C.slice = QT, C.sortBy = eP, C.sortedUniq = nR, C.sortedUniqBy = rR, C.split = FA, C.spread = aP, C.tail = iR, C.take = oR, C.takeRight = lR, C.takeRightWhile = uR, C.takeWhile = sR, C.tap = CR, C.throttle = cP, C.thru = xa, C.toArray = a1, C.toPairs = g1, C.toPairsIn = m1, C.toPath = vD, C.toPlainObject = f1, C.transform = gA, C.unary = fP, C.union = aR, C.unionBy = cR, C.unionWith = fR, C.uniq = dR, C.uniqBy = pR, C.uniqWith = hR, C.unset = mA, C.unzip = pp, C.unzipWith = K0, C.update = vA, C.updateWith = yA, C.values = cl, C.valuesIn = wA, C.without = gR, C.words = w1, C.wrap = dP, C.xor = mR, C.xorBy = vR, C.xorWith = yR, C.zip = wR, C.zipObject = xR, C.zipObjectDeep = SR, C.zipWith = ER, C.entries = g1, C.entriesIn = m1, C.extend = d1, C.extendWith = Oa, Cp(C, C), C.add = wD, C.attempt = x1, C.camelCase = CA, C.capitalize = v1, C.ceil = xD, C.clamp = xA, C.clone = hP, C.cloneDeep = mP, C.cloneDeepWith = vP, C.cloneWith = gP, C.conformsTo = yP, C.deburr = y1, C.defaultTo = ZA, C.divide = SD, C.endsWith = kA, C.eq = yr, C.escape = bA, C.escapeRegExp = _A, C.every = DR, C.find = LR, C.findIndex = j0, C.findKey = KP, C.findLast = MR, C.findLastIndex = W0, C.findLastKey = QP, C.floor = ED, C.forEach = Y0, C.forEachRight = X0, C.forIn = YP, C.forInRight = XP, C.forOwn = ZP, C.forOwnRight = JP, C.get = yp, C.gt = wP, C.gte = xP, C.has = nA, C.hasIn = wp, C.head = G0, C.identity = pn, C.includes = UR, C.indexOf = MT, C.inRange = SA, C.invoke = oA, C.isArguments = Co, C.isArray = ke, C.isArrayBuffer = SP, C.isArrayLike = fn, C.isArrayLikeObject = St, C.isBoolean = EP, C.isBuffer = Ri, C.isDate = CP, C.isElement = kP, C.isEmpty = bP, C.isEqual = _P, C.isEqualWith = OP, C.isError = mp, C.isFinite = IP, C.isFunction = oi, C.isInteger = o1, C.isLength = ba, C.isMap = l1, C.isMatch = TP, C.isMatchWith = RP, C.isNaN = PP, C.isNative = AP, C.isNil = NP, C.isNull = DP, C.isNumber = u1, C.isObject = ht, C.isObjectLike = wt, C.isPlainObject = bu, C.isRegExp = vp, C.isSafeInteger = LP, C.isSet = s1, C.isString = _a, C.isSymbol = Tn, C.isTypedArray = al, C.isUndefined = MP, C.isWeakMap = FP, C.isWeakSet = zP, C.join = UT, C.kebabCase = OA, C.last = tr, C.lastIndexOf = HT, C.lowerCase = IA, C.lowerFirst = TA, C.lt = $P, C.lte = BP, C.max = CD, C.maxBy = kD, C.mean = bD, C.meanBy = _D, C.min = OD, C.minBy = ID, C.stubArray = bp, C.stubFalse = _p, C.stubObject = pD, C.stubString = hD, C.stubTrue = gD, C.multiply = TD, C.nth = jT, C.noConflict = oD, C.noop = kp, C.now = Ea, C.pad = RA, C.padEnd = PA, C.padStart = AA, C.parseInt = DA, C.random = EA, C.reduce = GR, C.reduceRight = qR, C.repeat = NA, C.replace = LA, C.result = dA, C.round = RD, C.runInContext = M, C.sample = QR, C.size = ZR, C.snakeCase = MA, C.some = JR, C.sortedIndex = YT, C.sortedIndexBy = XT, C.sortedIndexOf = ZT, C.sortedLastIndex = JT, C.sortedLastIndexBy = eR, C.sortedLastIndexOf = tR, C.startCase = zA, C.startsWith = $A, C.subtract = PD, C.sum = AD, C.sumBy = DD, C.template = BA, C.times = mD, C.toFinite = li, C.toInteger = Oe, C.toLength = c1, C.toLower = UA, C.toNumber = nr, C.toSafeInteger = UP, C.toString = Ge, C.toUpper = HA, C.trim = jA, C.trimEnd = WA, C.trimStart = VA, C.truncate = GA, C.unescape = qA, C.uniqueId = yD, C.upperCase = KA, C.upperFirst = xp, C.each = Y0, C.eachRight = X0, C.first = G0, Cp(C, function() {
                    var o = {};
                    return Ar(C, function(u, c) {
                        Ke.call(C.prototype, c) || (o[c] = u)
                    }), o
                }(), {
                    chain: !1
                }), C.VERSION = r, Yn(["bind", "bindKey", "curry", "curryRight", "partial", "partialRight"], function(o) {
                    C[o].placeholder = C
                }), Yn(["drop", "take"], function(o, u) {
                    Le.prototype[o] = function(c) {
                        c = c === n ? 1 : It(Oe(c), 0);
                        var g = this.__filtered__ && !u ? new Le(this) : this.clone();
                        return g.__filtered__ ? g.__takeCount__ = Wt(c, g.__takeCount__) : g.__views__.push({
                            size: Wt(c, ne),
                            type: o + (g.__dir__ < 0 ? "Right" : "")
                        }), g
                    }, Le.prototype[o + "Right"] = function(c) {
                        return this.reverse()[o](c).reverse()
                    }
                }), Yn(["filter", "map", "takeWhile"], function(o, u) {
                    var c = u + 1,
                        g = c == H || c == le;
                    Le.prototype[o] = function(w) {
                        var b = this.clone();
                        return b.__iteratees__.push({
                            iteratee: ge(w, 3),
                            type: c
                        }), b.__filtered__ = b.__filtered__ || g, b
                    }
                }), Yn(["head", "last"], function(o, u) {
                    var c = "take" + (u ? "Right" : "");
                    Le.prototype[o] = function() {
                        return this[c](1).value()[0]
                    }
                }), Yn(["initial", "tail"], function(o, u) {
                    var c = "drop" + (u ? "" : "Right");
                    Le.prototype[o] = function() {
                        return this.__filtered__ ? new Le(this) : this[c](1)
                    }
                }), Le.prototype.compact = function() {
                    return this.filter(pn)
                }, Le.prototype.find = function(o) {
                    return this.filter(o).head()
                }, Le.prototype.findLast = function(o) {
                    return this.reverse().find(o)
                }, Le.prototype.invokeMap = Pe(function(o, u) {
                    return typeof o == "function" ? new Le(this) : this.map(function(c) {
                        return wu(c, o, u)
                    })
                }), Le.prototype.reject = function(o) {
                    return this.filter(ka(ge(o)))
                }, Le.prototype.slice = function(o, u) {
                    o = Oe(o);
                    var c = this;
                    return c.__filtered__ && (o > 0 || u < 0) ? new Le(c) : (o < 0 ? c = c.takeRight(-o) : o && (c = c.drop(o)), u !== n && (u = Oe(u), c = u < 0 ? c.dropRight(-u) : c.take(u - o)), c)
                }, Le.prototype.takeRightWhile = function(o) {
                    return this.reverse().takeWhile(o).reverse()
                }, Le.prototype.toArray = function() {
                    return this.take(ne)
                }, Ar(Le.prototype, function(o, u) {
                    var c = /^(?:filter|find|map|reject)|While$/.test(u),
                        g = /^(?:head|last)$/.test(u),
                        w = C[g ? "take" + (u == "last" ? "Right" : "") : u],
                        b = g || /^find/.test(u);
                    w && (C.prototype[u] = function() {
                        var P = this.__wrapped__,
                            N = g ? [1] : arguments,
                            F = P instanceof Le,
                            Y = N[0],
                            X = F || ke(P),
                            J = function(De) {
                                var ze = w.apply(C, Ci([De], N));
                                return g && ue ? ze[0] : ze
                            };
                        X && c && typeof Y == "function" && Y.length != 1 && (F = X = !1);
                        var ue = this.__chain__,
                            fe = !!this.__actions__.length,
                            ve = b && !ue,
                            Te = F && !fe;
                        if (!b && X) {
                            P = Te ? P : new Le(this);
                            var ye = o.apply(P, N);
                            return ye.__actions__.push({
                                func: xa,
                                args: [J],
                                thisArg: n
                            }), new Zn(ye, ue)
                        }
                        return ve && Te ? o.apply(this, N) : (ye = this.thru(J), ve ? g ? ye.value()[0] : ye.value() : ye)
                    })
                }), Yn(["pop", "push", "shift", "sort", "splice", "unshift"], function(o) {
                    var u = Gs[o],
                        c = /^(?:push|sort|unshift)$/.test(o) ? "tap" : "thru",
                        g = /^(?:pop|shift)$/.test(o);
                    C.prototype[o] = function() {
                        var w = arguments;
                        if (g && !this.__chain__) {
                            var b = this.value();
                            return u.apply(ke(b) ? b : [], w)
                        }
                        return this[c](function(P) {
                            return u.apply(ke(P) ? P : [], w)
                        })
                    }
                }), Ar(Le.prototype, function(o, u) {
                    var c = C[u];
                    if (c) {
                        var g = c.name + "";
                        Ke.call(il, g) || (il[g] = []), il[g].push({
                            name: u,
                            func: c
                        })
                    }
                }), il[pa(n, y).name] = [{
                    name: "wrapper",
                    func: n
                }], Le.prototype.clone = qO, Le.prototype.reverse = KO, Le.prototype.value = QO, C.prototype.at = kR, C.prototype.chain = bR, C.prototype.commit = _R, C.prototype.next = OR, C.prototype.plant = TR, C.prototype.reverse = RR, C.prototype.toJSON = C.prototype.valueOf = C.prototype.value = PR, C.prototype.first = C.prototype.head, du && (C.prototype[du] = IR), C
            },
            tl = _O();
        go ? ((go.exports = tl)._ = tl, Ed._ = tl) : Ft._ = tl
    }).call(_u)
})(Kc, Kc.exports);
var mk = Kc.exports;
const tt = {
    water: {
        name: "water",
        close: !1,
        label: "VODA",
        stack: !0,
        usable: !0,
        count: 0
    },
    burger: {
        name: "burger",
        close: !1,
        label: "BURGR",
        stack: !1,
        usable: !1,
        count: 0
    }
};
let pc = "images";

function V3(e) {
    e && e !== "" && (pc = e)
}
const vk = () => !window.invokeNative,
    yk = () => {},
    G3 = window.GetParentResourceName ? window.GetParentResourceName() : "ox_inventory";
async function zn(e, t) {
    if (!vk()) try {
        return await (await fetch(`https://${G3}/${e}`, {
            method: "post",
            headers: {
                "Content-Type": "application/json; charset=UTF-8"
            },
            body: JSON.stringify(t)
        })).json()
    } catch (n) {
        throw Error(`Failed to fetch NUI callback ${e}! (${n})`)
    }
}
const ix = (e, t) => {
        if (t.type !== "shop" || !on(e)) return !0;
        if (e.count !== void 0 && e.count === 0) return !1;
        if (e.grade === void 0 || !t.groups) return !0;
        const n = Nn.getState().inventory.leftInventory;
        if (!n.groups) return !1;
        const r = Object.keys(t.groups);
        if (Array.isArray(e.grade)) {
            for (let i = 0; i < r.length; i++) {
                const l = r[i];
                if (n.groups[l] !== void 0) {
                    const s = n.groups[l];
                    for (let a = 0; a < e.grade.length; a++) {
                        const f = e.grade[a];
                        if (s === f) return !0
                    }
                }
            }
            return !1
        } else {
            for (let i = 0; i < r.length; i++) {
                const l = r[i];
                if (n.groups[l] !== void 0 && n.groups[l] >= e.grade) return !0
            }
            return !1
        }
    },
    ox = (e, t) => {
        if (!on(e) || t !== "crafting" || !e.ingredients) return !0;
        const n = Nn.getState().inventory.leftInventory;
        return Object.entries(e.ingredients).filter(l => {
            const [s, a] = [l[0], l[1]], f = tt[s];
            return a >= 1 && f && f.count >= a ? !1 : !n.items.find(p => {
                if (on(p) && p.name === s && a < 1) return p.metadata?.durability >= a * 100
            })
        }).length === 0
    },
    on = (e, t = !1) => e.name !== void 0 && e.weight !== void 0 || t && e.name !== void 0 && e.count !== void 0 && e.weight !== void 0,
    q3 = (e, t) => e.name === t.name && mk.isEqual(e.metadata, t.metadata),
    K3 = (e, t, n) => t.stack ? n.find(i => i.name === e.name && mk.isEqual(i.metadata, e.metadata)) || n.find(i => i.name === void 0) : n.find(i => i.name === void 0),
    Qf = (e, t, n) => ({
        sourceInventory: t === Xt.PLAYER ? e.leftInventory : e.rightInventory,
        targetInventory: n ? n === Xt.PLAYER ? e.leftInventory : e.rightInventory : t === Xt.PLAYER ? e.rightInventory : e.leftInventory
    }),
    Yl = (e, t) => {
        if (e?.durability === void 0) return;
        let n = e.durability;
        return n > 100 && e.degrade && (n = (e.durability - t) / (60 * e.degrade) * 100), n < 0 && (n = 0), n
    },
    Q3 = e => e.reduce((t, n) => on(n) ? t + n.weight : t, 0),
    lx = async e => {
        const t = await zn("getItemData", e);
        if (t?.name) return tt[e] = t, t
    }, Ur = e => {
        const t = typeof e == "object";
        if (t) {
            if (!e.name) return;
            const i = e.metadata;
            if (i?.imageurl) return `${i.imageurl}`;
            if (i?.image) return `${pc}/${i.image}.png`
        }
        const n = t ? e.name : e,
            r = tt[n];
        return r ? (r.image || (r.image = `${pc}/${n}.png`), r.image) : `${pc}/${n}.png`
    }, Y3 = (e, t) => {
        const {
            leftInventory: n,
            rightInventory: r
        } = t.payload, i = Math.floor(Date.now() / 1e3);
        n && (e.leftInventory = {
            ...n,
            items: Array.from(Array(n.slots), (l, s) => {
                const a = Object.values(n.items).find(f => f?.slot === s + 1) || {
                    slot: s + 1
                };
                return a.name && (typeof tt[a.name] > "u" && lx(a.name), a.durability = Yl(a.metadata, i)), a
            })
        }), r && (e.rightInventory = {
            ...r,
            items: Array.from(Array(r.slots), (l, s) => {
                const a = Object.values(r.items).find(f => f?.slot === s + 1) || {
                    slot: s + 1
                };
                return a.name && (typeof tt[a.name] > "u" && lx(a.name), a.durability = Yl(a.metadata, i)), a
            })
        }), e.shiftPressed = !1, e.isBusy = !1
    }, X3 = (e, t) => {
        if (t.payload.items) {
            Array.isArray(t.payload.items) || (t.payload.items = [t.payload.items]);
            const n = Math.floor(Date.now() / 1e3);
            Object.values(t.payload.items).filter(r => !!r).forEach(r => {
                const i = r.inventory && r.inventory !== Xt.PLAYER ? e.rightInventory : e.leftInventory;
                r.item.durability = Yl(r.item.metadata, n), i.items[r.item.slot - 1] = r.item
            }), e.rightInventory.type === Xt.CRAFTING && (e.rightInventory = {
                ...e.rightInventory
            })
        }
        if (t.payload.itemCount) {
            const n = Object.entries(t.payload.itemCount);
            for (let r = 0; r < n.length; r++) {
                const i = n[r][0],
                    l = n[r][1];
                tt[i] ? tt[i].count += l : console.log(`Item data for ${i} is undefined`)
            }
        }
        if (t.payload.weightData) {
            const n = t.payload.weightData.inventoryId,
                r = t.payload.weightData.maxWeight,
                i = n === e.leftInventory.id ? "leftInventory" : n === e.rightInventory.id ? "rightInventory" : null;
            if (!i) return;
            e[i].maxWeight = r
        }
        if (t.payload.slotsData) {
            const {
                inventoryId: n
            } = t.payload.slotsData, {
                slots: r
            } = t.payload.slotsData, i = n === e.leftInventory.id ? "leftInventory" : n === e.rightInventory.id ? "rightInventory" : null;
            if (!i) return;
            e[i].slots = r, Sv.caseReducers.setupInventory(e, {
                type: "setupInventory",
                payload: {
                    leftInventory: i === "leftInventory" ? e[i] : void 0,
                    rightInventory: i === "rightInventory" ? e[i] : void 0
                }
            })
        }
    }, Z3 = (e, t) => {
        const {
            fromSlot: n,
            fromType: r,
            toSlot: i,
            toType: l
        } = t.payload, {
            sourceInventory: s,
            targetInventory: a
        } = Qf(e, r, l), f = Math.floor(Date.now() / 1e3);
        [s.items[n.slot - 1], a.items[i.slot - 1]] = [{
            ...a.items[i.slot - 1],
            slot: n.slot,
            durability: Yl(i.metadata, f)
        }, {
            ...s.items[n.slot - 1],
            slot: i.slot,
            durability: Yl(n.metadata, f)
        }]
    }, J3 = (e, t) => {
        const {
            fromSlot: n,
            fromType: r,
            toSlot: i,
            toType: l,
            count: s
        } = t.payload, {
            sourceInventory: a,
            targetInventory: f
        } = Qf(e, r, l), d = n.weight / n.count;
        f.items[i.slot - 1] = {
            ...f.items[i.slot - 1],
            count: i.count + s,
            weight: d * (i.count + s)
        }, !(r === Xt.SHOP || r === Xt.CRAFTING) && (a.items[n.slot - 1] = n.count - s > 0 ? {
            ...a.items[n.slot - 1],
            count: n.count - s,
            weight: d * (n.count - s)
        } : {
            slot: n.slot
        })
    }, e4 = (e, t) => {
        const {
            fromSlot: n,
            fromType: r,
            toSlot: i,
            toType: l,
            count: s
        } = t.payload, {
            sourceInventory: a,
            targetInventory: f
        } = Qf(e, r, l), d = n.weight / n.count, p = Math.floor(Date.now() / 1e3), h = a.items[n.slot - 1];
        f.items[i.slot - 1] = {
            ...h,
            count: s,
            weight: d * s,
            slot: i.slot,
            durability: Yl(h.metadata, p)
        }, !(r === Xt.SHOP || r === Xt.CRAFTING) && (a.items[n.slot - 1] = n.count - s > 0 ? {
            ...a.items[n.slot - 1],
            count: n.count - s,
            weight: d * (n.count - s)
        } : {
            slot: n.slot
        })
    }, t4 = {
        leftInventory: {
            id: "",
            type: "",
            slots: 0,
            maxWeight: 0,
            items: []
        },
        rightInventory: {
            id: "",
            type: "",
            slots: 0,
            maxWeight: 0,
            items: []
        },
        additionalMetadata: new Array,
        itemAmount: 0,
        shiftPressed: !1,
        isBusy: !1
    }, Sv = Kf({
        name: "inventory",
        initialState: t4,
        reducers: {
            stackSlots: J3,
            swapSlots: Z3,
            setupInventory: Y3,
            moveSlots: e4,
            refreshSlots: X3,
            setAdditionalMetadata: (e, t) => {
                const n = [];
                for (let r = 0; r < t.payload.length; r++) {
                    const i = t.payload[r];
                    e.additionalMetadata.find(l => l.value === i.value) || n.push(i)
                }
                e.additionalMetadata = [...e.additionalMetadata, ...n]
            },
            setItemAmount: (e, t) => {
                e.itemAmount = t.payload
            },
            setShiftPressed: (e, t) => {
                e.shiftPressed = t.payload
            },
            setContainerWeight: (e, t) => {
                const n = e.leftInventory.items.find(r => r.metadata?.container === e.rightInventory.id);
                n && (n.weight = t.payload)
            }
        },
        extraReducers: e => {
            e.addMatcher(pk, t => {
                t.isBusy = !0, t.history = {
                    leftInventory: Dg(t.leftInventory),
                    rightInventory: Dg(t.rightInventory)
                }
            }), e.addMatcher(gk, t => {
                t.isBusy = !1
            }), e.addMatcher(hk, t => {
                t.history && t.history.leftInventory && t.history.rightInventory && (t.leftInventory = t.history.leftInventory, t.rightInventory = t.history.rightInventory), t.isBusy = !1
            })
        }
    }), {
        setAdditionalMetadata: n4,
        setItemAmount: r4,
        setShiftPressed: i4,
        setupInventory: wk,
        swapSlots: o4,
        moveSlots: l4,
        stackSlots: u4,
        refreshSlots: s4,
        setContainerWeight: a4
    } = Sv.actions, xk = e => e.inventory.leftInventory, c4 = e => e.inventory.rightInventory, f4 = e => e.inventory.itemAmount, d4 = Sv.reducer, p4 = {
        open: !1,
        item: null,
        inventoryType: null
    }, Sk = Kf({
        name: "tooltip",
        initialState: p4,
        reducers: {
            openTooltip(e, t) {
                e.open = !0, e.item = t.payload.item, e.inventoryType = t.payload.inventoryType
            },
            closeTooltip(e) {
                e.open = !1
            }
        }
    }), {
        openTooltip: h4,
        closeTooltip: ns
    } = Sk.actions, g4 = Sk.reducer, m4 = {
        coords: null,
        item: null
    }, Ek = Kf({
        name: "contextMenu",
        initialState: m4,
        reducers: {
            openContextMenu(e, t) {
                e.coords = t.payload.coords, e.item = t.payload.item
            },
            closeContextMenu(e) {
                e.coords = null
            }
        }
    }), {
        openContextMenu: v4,
        closeContextMenu: Ck
    } = Ek.actions, y4 = Ek.reducer, w4 = {
        food: ["burger", "water"],
        clothing: ["jacket", "shoes"],
        tilted: !0
    }, kk = Kf({
        name: "sorting",
        initialState: w4,
        reducers: {
            setSortingData: (e, t) => t.payload
        }
    }), {
        setSortingData: x4
    } = kk.actions, S4 = kk.reducer, Nn = N3({
        reducer: {
            inventory: d4,
            tooltip: g4,
            contextMenu: y4,
            sorting: S4
        }
    }), lu = () => XL(), Gr = DL, $r = (e, t) => {
        const n = R.useRef(yk);
        R.useEffect(() => {
            n.current = t
        }, [t]), R.useEffect(() => {
            const r = i => {
                const {
                    action: l,
                    data: s
                } = i.data;
                n.current && l === e && n.current(s)
            };
            return window.addEventListener("message", r), () => window.removeEventListener("message", r)
        }, [e])
    }, fh = (e, t, n) => {
        let r = e * n,
            i = t * (1 - n);
        return r + i
    }, Ga = (e, t, n) => {
        let r = fh(e[0], t[0], n),
            i = fh(e[1], t[1], n),
            l = fh(e[2], t[2], n);
        return `rgb(${r}, ${i}, ${l})`
    }, Ai = {
        primaryColor: [231, 76, 60],
        secondColor: [39, 174, 96],
        accentColor: [211, 84, 0]
    }, E4 = ({
        percent: e,
        durability: t
    }) => {
        const n = R.useMemo(() => t ? e < 50 ? Ga(Ai.accentColor, Ai.primaryColor, e / 100) : Ga(Ai.secondColor, Ai.accentColor, e / 100) : e > 50 ? Ga(Ai.primaryColor, Ai.accentColor, e / 100) : Ga(Ai.accentColor, Ai.secondColor, e / 50), [t, e]);
        return W("div", {
            className: t ? "durability-bar" : "weight-bar",
            children: W("div", {
                style: {
                    visibility: e > 0 ? "visible" : "hidden",
                    height: "100%",
                    width: `${e}%`,
                    backgroundColor: n,
                    transition: `background ${.3}s ease, width ${.3}s ease`
                }
            })
        })
    };

function Mg(e, t) {
    return Mg = Object.setPrototypeOf ? Object.setPrototypeOf.bind() : function(n, r) {
        return n.__proto__ = r, n
    }, Mg(e, t)
}

function Ev(e, t) {
    e.prototype = Object.create(t.prototype), e.prototype.constructor = e, Mg(e, t)
}
var bk = {
        exports: {}
    },
    C4 = "SECRET_DO_NOT_PASS_THIS_OR_YOU_WILL_BE_FIRED",
    k4 = C4,
    b4 = k4;

function _k() {}

function Ok() {}
Ok.resetWarningCache = _k;
var _4 = function() {
    function e(r, i, l, s, a, f) {
        if (f !== b4) {
            var d = new Error("Calling PropTypes validators directly is not supported by the `prop-types` package. Use PropTypes.checkPropTypes() to call them. Read more at http://fb.me/use-check-prop-types");
            throw d.name = "Invariant Violation", d
        }
    }
    e.isRequired = e;

    function t() {
        return e
    }
    var n = {
        array: e,
        bigint: e,
        bool: e,
        func: e,
        number: e,
        object: e,
        string: e,
        symbol: e,
        any: e,
        arrayOf: t,
        element: e,
        elementType: e,
        instanceOf: t,
        node: e,
        objectOf: t,
        oneOf: t,
        oneOfType: t,
        shape: t,
        exact: t,
        checkPropTypes: Ok,
        resetWarningCache: _k
    };
    return n.PropTypes = n, n
};
bk.exports = _4();
var O4 = bk.exports;
const Ce = so(O4);

function I4(e, t) {
    return e.classList ? !!t && e.classList.contains(t) : (" " + (e.className.baseVal || e.className) + " ").indexOf(" " + t + " ") !== -1
}

function T4(e, t) {
    e.classList ? e.classList.add(t) : I4(e, t) || (typeof e.className == "string" ? e.className = e.className + " " + t : e.setAttribute("class", (e.className && e.className.baseVal || "") + " " + t))
}

function ux(e, t) {
    return e.replace(new RegExp("(^|\\s)" + t + "(?:\\s|$)", "g"), "$1").replace(/\s+/g, " ").replace(/^\s*|\s*$/g, "")
}

function R4(e, t) {
    e.classList ? e.classList.remove(t) : typeof e.className == "string" ? e.className = ux(e.className, t) : e.setAttribute("class", ux(e.className && e.className.baseVal || "", t))
}
const sx = {
        disabled: !1
    },
    Qc = Ve.createContext(null);
var Ik = function(t) {
        return t.scrollTop
    },
    ju = "unmounted",
    Oo = "exited",
    Io = "entering",
    ml = "entered",
    Fg = "exiting",
    Si = function(e) {
        Ev(t, e);

        function t(r, i) {
            var l;
            l = e.call(this, r, i) || this;
            var s = i,
                a = s && !s.isMounting ? r.enter : r.appear,
                f;
            return l.appearStatus = null, r.in ? a ? (f = Oo, l.appearStatus = Io) : f = ml : r.unmountOnExit || r.mountOnEnter ? f = ju : f = Oo, l.state = {
                status: f
            }, l.nextCallback = null, l
        }
        t.getDerivedStateFromProps = function(i, l) {
            var s = i.in;
            return s && l.status === ju ? {
                status: Oo
            } : null
        };
        var n = t.prototype;
        return n.componentDidMount = function() {
            this.updateStatus(!0, this.appearStatus)
        }, n.componentDidUpdate = function(i) {
            var l = null;
            if (i !== this.props) {
                var s = this.state.status;
                this.props.in ? s !== Io && s !== ml && (l = Io) : (s === Io || s === ml) && (l = Fg)
            }
            this.updateStatus(!1, l)
        }, n.componentWillUnmount = function() {
            this.cancelNextCallback()
        }, n.getTimeouts = function() {
            var i = this.props.timeout,
                l, s, a;
            return l = s = a = i, i != null && typeof i != "number" && (l = i.exit, s = i.enter, a = i.appear !== void 0 ? i.appear : s), {
                exit: l,
                enter: s,
                appear: a
            }
        }, n.updateStatus = function(i, l) {
            if (i === void 0 && (i = !1), l !== null)
                if (this.cancelNextCallback(), l === Io) {
                    if (this.props.unmountOnExit || this.props.mountOnEnter) {
                        var s = this.props.nodeRef ? this.props.nodeRef.current : Va.findDOMNode(this);
                        s && Ik(s)
                    }
                    this.performEnter(i)
                } else this.performExit();
            else this.props.unmountOnExit && this.state.status === Oo && this.setState({
                status: ju
            })
        }, n.performEnter = function(i) {
            var l = this,
                s = this.props.enter,
                a = this.context ? this.context.isMounting : i,
                f = this.props.nodeRef ? [a] : [Va.findDOMNode(this), a],
                d = f[0],
                p = f[1],
                h = this.getTimeouts(),
                v = a ? h.appear : h.enter;
            if (!i && !s || sx.disabled) {
                this.safeSetState({
                    status: ml
                }, function() {
                    l.props.onEntered(d)
                });
                return
            }
            this.props.onEnter(d, p), this.safeSetState({
                status: Io
            }, function() {
                l.props.onEntering(d, p), l.onTransitionEnd(v, function() {
                    l.safeSetState({
                        status: ml
                    }, function() {
                        l.props.onEntered(d, p)
                    })
                })
            })
        }, n.performExit = function() {
            var i = this,
                l = this.props.exit,
                s = this.getTimeouts(),
                a = this.props.nodeRef ? void 0 : Va.findDOMNode(this);
            if (!l || sx.disabled) {
                this.safeSetState({
                    status: Oo
                }, function() {
                    i.props.onExited(a)
                });
                return
            }
            this.props.onExit(a), this.safeSetState({
                status: Fg
            }, function() {
                i.props.onExiting(a), i.onTransitionEnd(s.exit, function() {
                    i.safeSetState({
                        status: Oo
                    }, function() {
                        i.props.onExited(a)
                    })
                })
            })
        }, n.cancelNextCallback = function() {
            this.nextCallback !== null && (this.nextCallback.cancel(), this.nextCallback = null)
        }, n.safeSetState = function(i, l) {
            l = this.setNextCallback(l), this.setState(i, l)
        }, n.setNextCallback = function(i) {
            var l = this,
                s = !0;
            return this.nextCallback = function(a) {
                s && (s = !1, l.nextCallback = null, i(a))
            }, this.nextCallback.cancel = function() {
                s = !1
            }, this.nextCallback
        }, n.onTransitionEnd = function(i, l) {
            this.setNextCallback(l);
            var s = this.props.nodeRef ? this.props.nodeRef.current : Va.findDOMNode(this),
                a = i == null && !this.props.addEndListener;
            if (!s || a) {
                setTimeout(this.nextCallback, 0);
                return
            }
            if (this.props.addEndListener) {
                var f = this.props.nodeRef ? [this.nextCallback] : [s, this.nextCallback],
                    d = f[0],
                    p = f[1];
                this.props.addEndListener(d, p)
            }
            i != null && setTimeout(this.nextCallback, i)
        }, n.render = function() {
            var i = this.state.status;
            if (i === ju) return null;
            var l = this.props,
                s = l.children;
            l.in, l.mountOnEnter, l.unmountOnExit, l.appear, l.enter, l.exit, l.timeout, l.addEndListener, l.onEnter, l.onEntering, l.onEntered, l.onExit, l.onExiting, l.onExited, l.nodeRef;
            var a = Xm(l, ["children", "in", "mountOnEnter", "unmountOnExit", "appear", "enter", "exit", "timeout", "addEndListener", "onEnter", "onEntering", "onEntered", "onExit", "onExiting", "onExited", "nodeRef"]);
            return Ve.createElement(Qc.Provider, {
                value: null
            }, typeof s == "function" ? s(i, a) : Ve.cloneElement(Ve.Children.only(s), a))
        }, t
    }(Ve.Component);
Si.contextType = Qc;
Si.propTypes = {};

function pl() {}
Si.defaultProps = {
    in: !1,
    mountOnEnter: !1,
    unmountOnExit: !1,
    appear: !1,
    enter: !0,
    exit: !0,
    onEnter: pl,
    onEntering: pl,
    onEntered: pl,
    onExit: pl,
    onExiting: pl,
    onExited: pl
};
Si.UNMOUNTED = ju;
Si.EXITED = Oo;
Si.ENTERING = Io;
Si.ENTERED = ml;
Si.EXITING = Fg;
const P4 = Si;
var A4 = function(t, n) {
        return t && n && n.split(" ").forEach(function(r) {
            return T4(t, r)
        })
    },
    dh = function(t, n) {
        return t && n && n.split(" ").forEach(function(r) {
            return R4(t, r)
        })
    },
    Cv = function(e) {
        Ev(t, e);

        function t() {
            for (var r, i = arguments.length, l = new Array(i), s = 0; s < i; s++) l[s] = arguments[s];
            return r = e.call.apply(e, [this].concat(l)) || this, r.appliedClasses = {
                appear: {},
                enter: {},
                exit: {}
            }, r.onEnter = function(a, f) {
                var d = r.resolveArguments(a, f),
                    p = d[0],
                    h = d[1];
                r.removeClasses(p, "exit"), r.addClass(p, h ? "appear" : "enter", "base"), r.props.onEnter && r.props.onEnter(a, f)
            }, r.onEntering = function(a, f) {
                var d = r.resolveArguments(a, f),
                    p = d[0],
                    h = d[1],
                    v = h ? "appear" : "enter";
                r.addClass(p, v, "active"), r.props.onEntering && r.props.onEntering(a, f)
            }, r.onEntered = function(a, f) {
                var d = r.resolveArguments(a, f),
                    p = d[0],
                    h = d[1],
                    v = h ? "appear" : "enter";
                r.removeClasses(p, v), r.addClass(p, v, "done"), r.props.onEntered && r.props.onEntered(a, f)
            }, r.onExit = function(a) {
                var f = r.resolveArguments(a),
                    d = f[0];
                r.removeClasses(d, "appear"), r.removeClasses(d, "enter"), r.addClass(d, "exit", "base"), r.props.onExit && r.props.onExit(a)
            }, r.onExiting = function(a) {
                var f = r.resolveArguments(a),
                    d = f[0];
                r.addClass(d, "exit", "active"), r.props.onExiting && r.props.onExiting(a)
            }, r.onExited = function(a) {
                var f = r.resolveArguments(a),
                    d = f[0];
                r.removeClasses(d, "exit"), r.addClass(d, "exit", "done"), r.props.onExited && r.props.onExited(a)
            }, r.resolveArguments = function(a, f) {
                return r.props.nodeRef ? [r.props.nodeRef.current, a] : [a, f]
            }, r.getClassNames = function(a) {
                var f = r.props.classNames,
                    d = typeof f == "string",
                    p = d && f ? f + "-" : "",
                    h = d ? "" + p + a : f[a],
                    v = d ? h + "-active" : f[a + "Active"],
                    m = d ? h + "-done" : f[a + "Done"];
                return {
                    baseClassName: h,
                    activeClassName: v,
                    doneClassName: m
                }
            }, r
        }
        var n = t.prototype;
        return n.addClass = function(i, l, s) {
            var a = this.getClassNames(l)[s + "ClassName"],
                f = this.getClassNames("enter"),
                d = f.doneClassName;
            l === "appear" && s === "done" && d && (a += " " + d), s === "active" && i && Ik(i), a && (this.appliedClasses[l][s] = a, A4(i, a))
        }, n.removeClasses = function(i, l) {
            var s = this.appliedClasses[l],
                a = s.base,
                f = s.active,
                d = s.done;
            this.appliedClasses[l] = {}, a && dh(i, a), f && dh(i, f), d && dh(i, d)
        }, n.render = function() {
            var i = this.props;
            i.classNames;
            var l = Xm(i, ["classNames"]);
            return Ve.createElement(P4, Uc({}, l, {
                onEnter: this.onEnter,
                onEntered: this.onEntered,
                onEntering: this.onEntering,
                onExit: this.onExit,
                onExiting: this.onExiting,
                onExited: this.onExited
            }))
        }, t
    }(Ve.Component);
Cv.defaultProps = {
    classNames: ""
};
Cv.propTypes = {};
const Tk = Cv;

function D4(e) {
    if (e === void 0) throw new ReferenceError("this hasn't been initialised - super() hasn't been called");
    return e
}

function kv(e, t) {
    var n = function(l) {
            return t && R.isValidElement(l) ? t(l) : l
        },
        r = Object.create(null);
    return e && R.Children.map(e, function(i) {
        return i
    }).forEach(function(i) {
        r[i.key] = n(i)
    }), r
}

function N4(e, t) {
    e = e || {}, t = t || {};

    function n(p) {
        return p in t ? t[p] : e[p]
    }
    var r = Object.create(null),
        i = [];
    for (var l in e) l in t ? i.length && (r[l] = i, i = []) : i.push(l);
    var s, a = {};
    for (var f in t) {
        if (r[f])
            for (s = 0; s < r[f].length; s++) {
                var d = r[f][s];
                a[r[f][s]] = n(d)
            }
        a[f] = n(f)
    }
    for (s = 0; s < i.length; s++) a[i[s]] = n(i[s]);
    return a
}

function Do(e, t, n) {
    return n[t] != null ? n[t] : e.props[t]
}

function L4(e, t) {
    return kv(e.children, function(n) {
        return R.cloneElement(n, {
            onExited: t.bind(null, n),
            in: !0,
            appear: Do(n, "appear", e),
            enter: Do(n, "enter", e),
            exit: Do(n, "exit", e)
        })
    })
}

function M4(e, t, n) {
    var r = kv(e.children),
        i = N4(t, r);
    return Object.keys(i).forEach(function(l) {
        var s = i[l];
        if (R.isValidElement(s)) {
            var a = l in t,
                f = l in r,
                d = t[l],
                p = R.isValidElement(d) && !d.props.in;
            f && (!a || p) ? i[l] = R.cloneElement(s, {
                onExited: n.bind(null, s),
                in: !0,
                exit: Do(s, "exit", e),
                enter: Do(s, "enter", e)
            }) : !f && a && !p ? i[l] = R.cloneElement(s, {
                in: !1
            }) : f && a && R.isValidElement(d) && (i[l] = R.cloneElement(s, {
                onExited: n.bind(null, s),
                in: d.props.in,
                exit: Do(s, "exit", e),
                enter: Do(s, "enter", e)
            }))
        }
    }), i
}
var F4 = Object.values || function(e) {
        return Object.keys(e).map(function(t) {
            return e[t]
        })
    },
    z4 = {
        component: "div",
        childFactory: function(t) {
            return t
        }
    },
    bv = function(e) {
        Ev(t, e);

        function t(r, i) {
            var l;
            l = e.call(this, r, i) || this;
            var s = l.handleExited.bind(D4(l));
            return l.state = {
                contextValue: {
                    isMounting: !0
                },
                handleExited: s,
                firstRender: !0
            }, l
        }
        var n = t.prototype;
        return n.componentDidMount = function() {
            this.mounted = !0, this.setState({
                contextValue: {
                    isMounting: !1
                }
            })
        }, n.componentWillUnmount = function() {
            this.mounted = !1
        }, t.getDerivedStateFromProps = function(i, l) {
            var s = l.children,
                a = l.handleExited,
                f = l.firstRender;
            return {
                children: f ? L4(i, a) : M4(i, s, a),
                firstRender: !1
            }
        }, n.handleExited = function(i, l) {
            var s = kv(this.props.children);
            i.key in s || (i.props.onExited && i.props.onExited(l), this.mounted && this.setState(function(a) {
                var f = Uc({}, a.children);
                return delete f[i.key], {
                    children: f
                }
            }))
        }, n.render = function() {
            var i = this.props,
                l = i.component,
                s = i.childFactory,
                a = Xm(i, ["component", "childFactory"]),
                f = this.state.contextValue,
                d = F4(this.state.children).map(s);
            return delete a.appear, delete a.enter, delete a.exit, l === null ? Ve.createElement(Qc.Provider, {
                value: f
            }, d) : Ve.createElement(Qc.Provider, {
                value: f
            }, Ve.createElement(l, a, d))
        }, t
    }(Ve.Component);
bv.propTypes = {};
bv.defaultProps = z4;
const $4 = bv,
    B4 = e => {
        const t = R.useRef(null);
        return W(Tk, {
            nodeRef: t,
            in: e.in,
            timeout: 200,
            classNames: "transition-slide-up",
            unmountOnExit: !0,
            children: Ve.cloneElement(e.children, {
                ref: t
            })
        })
    },
    U4 = () => {
        const [e, t] = R.useState(!1), n = Gr(xk).items.slice(0, 5), [r, i] = R.useState();
        return $r("toggleHotbar", () => {
            e ? t(!1) : (r && clearTimeout(r), t(!0), i(setTimeout(() => t(!1), 3e3)))
        }), W(B4, {
            in: e,
            children: W("div", {
                className: "hotbar-container",
                children: n.map(l => W("div", {
                    className: "hotbar-item-slot",
                    style: {
                        backgroundImage: `url(${l?.name?Ur(l):"none"}`
                    },
                    children: on(l) && we("div", {
                        className: "item-slot-wrapper",
                        children: [we("div", {
                            className: "hotbar-slot-header-wrapper",
                            children: [W("div", {
                                className: "inventory-slot-number",
                                children: l.slot
                            }), we("div", {
                                className: "item-slot-info-wrapper",
                                children: [W("p", {
                                    children: l.weight > 0 ? l.weight >= 1e3 ? `${(l.weight/1e3).toLocaleString("en-us",{minimumFractionDigits:2})}kg ` : `${l.weight.toLocaleString("en-us",{minimumFractionDigits:0})}g ` : ""
                                }), W("p", {
                                    children: l.count ? l.count.toLocaleString("en-us") + "x" : ""
                                })]
                            })]
                        }), we("div", {
                            children: [l?.durability !== void 0 && W(E4, {
                                percent: l.durability,
                                durability: !0
                            }), W("div", {
                                className: "inventory-slot-label-box",
                                children: W("div", {
                                    className: "inventory-slot-label-text",
                                    children: l.metadata?.label ? l.metadata.label : tt[l.name]?.label || l.name
                                })
                            })]
                        })]
                    })
                }, `hotbar-${l.slot}`))
            })
        })
    },
    H4 = ["Escape"],
    j4 = e => {
        const t = R.useRef(yk),
            n = lu();
        R.useEffect(() => {
            t.current = e
        }, [e]), R.useEffect(() => {
            const r = i => {
                H4.includes(i.code) && (t.current(!1), n(ns()), n(Ck()), zn("exit"))
            };
            return window.addEventListener("keyup", r), () => window.removeEventListener("keyup", r)
        }, [])
    },
    W4 = mv("inventory/validateMove", async (e, {
        rejectWithValue: t,
        dispatch: n
    }) => {
        try {
            const r = await zn("swapItems", e);
            if (r === !1) return t(r);
            typeof r == "number" && n(a4(r))
        } catch {
            return t(!1)
        }
    }),
    zg = (e, t) => {
        const {
            inventory: n
        } = Nn.getState(), {
            sourceInventory: r,
            targetInventory: i
        } = Qf(n, e.inventory, t?.inventory), l = r.items[e.item.slot - 1], s = tt[l.name];
        if (s === void 0) return console.error(`${l.name} item data undefined!`);
        if (l.metadata?.container !== void 0) {
            if (i.type === Xt.CONTAINER) return console.log(`Cannot store container ${l.name} inside another container`);
            if (n.rightInventory.id === l.metadata.container) return console.log(`Cannot move container ${l.name} when opened`)
        }
        const a = t ? i.items[t.item.slot - 1] : K3(l, s, i.items);
        if (a === void 0) return console.error("Target slot undefined!");
        if (a.metadata?.container !== void 0 && n.rightInventory.id === a.metadata.container) return console.log(`Cannot swap item ${l.name} with container ${a.name} when opened`);
        const f = n.shiftPressed && l.count > 1 && r.type !== "shop" ? Math.floor(l.count / 2) : n.itemAmount === 0 || n.itemAmount > l.count ? l.count : n.itemAmount,
            d = {
                fromSlot: l,
                toSlot: a,
                fromType: r.type,
                toType: i.type,
                count: f
            };
        Nn.dispatch(W4({
            ...d,
            fromSlot: l.slot,
            toSlot: a.slot
        })), on(a, !0) ? s.stack && q3(l, a) ? Nn.dispatch(u4({
            ...d,
            toSlot: a
        })) : Nn.dispatch(o4({
            ...d,
            toSlot: a
        })) : Nn.dispatch(l4(d))
    },
    V4 = mv("inventory/buyItem", async (e, {
        rejectWithValue: t
    }) => {
        try {
            const n = await zn("buyItem", e);
            if (n === !1) return t(n)
        } catch {
            return t(!1)
        }
    }),
    G4 = (e, t) => {
        const {
            inventory: n
        } = Nn.getState(), r = n.rightInventory, i = n.leftInventory, l = r.items[e.item.slot - 1];
        if (!on(l)) throw new Error(`Item ${l.slot} name === undefined`);
        if (l.count === 0) return;
        if (tt[l.name] === void 0) return console.error(`Item ${l.name} data undefined!`);
        const a = i.items[t.item.slot - 1];
        if (a === void 0) return console.error("Target slot undefined");
        const f = n.itemAmount !== 0 ? l.count && n.itemAmount > l.count ? l.count : n.itemAmount : 1,
            d = {
                fromSlot: l,
                toSlot: a,
                fromType: r.type,
                toType: i.type,
                count: f
            };
        Nn.dispatch(V4({
            ...d,
            fromSlot: l.slot,
            toSlot: a.slot
        }))
    },
    Rk = e => {
        zn("useItem", e.slot)
    },
    bt = {},
    q4 = mv("inventory/craftItem", async (e, {
        rejectWithValue: t
    }) => {
        try {
            const n = await zn("craftItem", e);
            if (n === !1) return t(n)
        } catch {
            return t(!1)
        }
    }),
    K4 = (e, t) => {
        const {
            inventory: n
        } = Nn.getState(), r = n.rightInventory, i = n.leftInventory, l = r.items[e.item.slot - 1];
        if (!on(l)) throw new Error(`Item ${l.slot} name === undefined`);
        if (l.count === 0) return;
        if (tt[l.name] === void 0) return console.error(`Item ${l.name} data undefined!`);
        const a = i.items[t.item.slot - 1];
        if (a === void 0) return console.error("Target slot undefined");
        const f = n.itemAmount === 0 ? 1 : n.itemAmount,
            d = {
                fromSlot: l,
                toSlot: a,
                fromType: r.type,
                toType: i.type,
                count: f
            };
        Nn.dispatch(q4({
            ...d,
            fromSlot: l.slot,
            toSlot: a.slot
        }))
    },
    ax = Math.floor;

function Pk(e) {
    return Ak(e) ? (e.nodeName || "").toLowerCase() : "#document"
}

function Ns(e) {
    var t;
    return (e == null || (t = e.ownerDocument) == null ? void 0 : t.defaultView) || window
}

function Q4(e) {
    var t;
    return (t = (Ak(e) ? e.ownerDocument : e.document) || window.document) == null ? void 0 : t.documentElement
}

function Ak(e) {
    return e instanceof Node || e instanceof Ns(e).Node
}

function mn(e) {
    return e instanceof Element || e instanceof Ns(e).Element
}

function Xl(e) {
    return e instanceof HTMLElement || e instanceof Ns(e).HTMLElement
}

function $g(e) {
    return typeof ShadowRoot > "u" ? !1 : e instanceof ShadowRoot || e instanceof Ns(e).ShadowRoot
}

function Y4(e) {
    return ["html", "body", "#document"].includes(Pk(e))
}

function X4(e) {
    return Ns(e).getComputedStyle(e)
}

function Z4(e) {
    if (Pk(e) === "html") return e;
    const t = e.assignedSlot || e.parentNode || $g(e) && e.host || Q4(e);
    return $g(t) ? t.host : t
}

function Bi(e) {
    let t = e.activeElement;
    for (;
        ((n = t) == null || (r = n.shadowRoot) == null ? void 0 : r.activeElement) != null;) {
        var n, r;
        t = t.shadowRoot.activeElement
    }
    return t
}

function At(e, t) {
    if (!e || !t) return !1;
    const n = t.getRootNode && t.getRootNode();
    if (e.contains(t)) return !0;
    if (n && $g(n)) {
        let r = t;
        for (; r;) {
            if (e === r) return !0;
            r = r.parentNode || r.host
        }
    }
    return !1
}

function _v() {
    const e = navigator.userAgentData;
    return e != null && e.platform ? e.platform : navigator.platform
}

function J4() {
    const e = navigator.userAgentData;
    return e && Array.isArray(e.brands) ? e.brands.map(t => {
        let {
            brand: n,
            version: r
        } = t;
        return n + "/" + r
    }).join(" ") : navigator.userAgent
}

function Dk(e) {
    if (e.mozInputSource === 0 && e.isTrusted) return !0;
    const t = /Android/i;
    return (t.test(_v()) || t.test(J4())) && e.pointerType ? e.type === "click" && e.buttons === 1 : e.detail === 0 && !e.pointerType
}

function Nk(e) {
    return e.width === 0 && e.height === 0 || e.width === 1 && e.height === 1 && e.pressure === 0 && e.detail === 0 && e.pointerType !== "mouse" || e.width < 1 && e.height < 1 && e.pressure === 0 && e.detail === 0
}

function Lk() {
    return /apple/i.test(navigator.vendor)
}

function ez() {
    return _v().toLowerCase().startsWith("mac") && !navigator.maxTouchPoints
}

function Yc(e, t) {
    const n = ["mouse", "pen"];
    return t || n.push("", void 0), n.includes(e)
}

function tz(e) {
    return "nativeEvent" in e
}

function nz(e) {
    return e.matches("html,body")
}

function ln(e) {
    return e?.ownerDocument || document
}

function ph(e, t) {
    if (t == null) return !1;
    if ("composedPath" in e) return e.composedPath().includes(t);
    const n = e;
    return n.target != null && t.contains(n.target)
}

function Ov(e) {
    return "composedPath" in e ? e.composedPath()[0] : e.target
}
const rz = "input:not([type='hidden']):not([disabled]),[contenteditable]:not([contenteditable='false']),textarea:not([disabled])";

function Mk(e) {
    return Xl(e) && e.matches(rz)
}

function Bt(e) {
    e.preventDefault(), e.stopPropagation()
}
const iz = Math.min,
    oz = Math.max,
    lz = {
        left: "right",
        right: "left",
        bottom: "top",
        top: "bottom"
    },
    uz = {
        start: "end",
        end: "start"
    };

function cx(e, t, n) {
    return oz(e, iz(t, n))
}

function Yf(e, t) {
    return typeof e == "function" ? e(t) : e
}

function Wo(e) {
    return e.split("-")[0]
}

function Xf(e) {
    return e.split("-")[1]
}

function Fk(e) {
    return e === "x" ? "y" : "x"
}

function zk(e) {
    return e === "y" ? "height" : "width"
}

function ji(e) {
    return ["top", "bottom"].includes(Wo(e)) ? "y" : "x"
}

function $k(e) {
    return Fk(ji(e))
}

function sz(e, t, n) {
    n === void 0 && (n = !1);
    const r = Xf(e),
        i = $k(e),
        l = zk(i);
    let s = i === "x" ? r === (n ? "end" : "start") ? "right" : "left" : r === "start" ? "bottom" : "top";
    return t.reference[l] > t.floating[l] && (s = Xc(s)), [s, Xc(s)]
}

function az(e) {
    const t = Xc(e);
    return [Bg(e), t, Bg(t)]
}

function Bg(e) {
    return e.replace(/start|end/g, t => uz[t])
}

function cz(e, t, n) {
    const r = ["left", "right"],
        i = ["right", "left"],
        l = ["top", "bottom"],
        s = ["bottom", "top"];
    switch (e) {
        case "top":
        case "bottom":
            return n ? t ? i : r : t ? r : i;
        case "left":
        case "right":
            return t ? l : s;
        default:
            return []
    }
}

function fz(e, t, n, r) {
    const i = Xf(e);
    let l = cz(Wo(e), n === "start", r);
    return i && (l = l.map(s => s + "-" + i), t && (l = l.concat(l.map(Bg)))), l
}

function Xc(e) {
    return e.replace(/left|right|bottom|top/g, t => lz[t])
}

function dz(e) {
    return {
        top: 0,
        right: 0,
        bottom: 0,
        left: 0,
        ...e
    }
}

function pz(e) {
    return typeof e != "number" ? dz(e) : {
        top: e,
        right: e,
        bottom: e,
        left: e
    }
}

function Zc(e) {
    const {
        x: t,
        y: n,
        width: r,
        height: i
    } = e;
    return {
        width: r,
        height: i,
        top: n,
        left: t,
        right: t + r,
        bottom: n + i,
        x: t,
        y: n
    }
}

function fx(e, t, n) {
    let {
        reference: r,
        floating: i
    } = e;
    const l = ji(t),
        s = $k(t),
        a = zk(s),
        f = Wo(t),
        d = l === "y",
        p = r.x + r.width / 2 - i.width / 2,
        h = r.y + r.height / 2 - i.height / 2,
        v = r[a] / 2 - i[a] / 2;
    let m;
    switch (f) {
        case "top":
            m = {
                x: p,
                y: r.y - i.height
            };
            break;
        case "bottom":
            m = {
                x: p,
                y: r.y + r.height
            };
            break;
        case "right":
            m = {
                x: r.x + r.width,
                y: h
            };
            break;
        case "left":
            m = {
                x: r.x - i.width,
                y: h
            };
            break;
        default:
            m = {
                x: r.x,
                y: r.y
            }
    }
    switch (Xf(t)) {
        case "start":
            m[s] -= v * (n && d ? -1 : 1);
            break;
        case "end":
            m[s] += v * (n && d ? -1 : 1);
            break
    }
    return m
}
const hz = async (e, t, n) => {
    const {
        placement: r = "bottom",
        strategy: i = "absolute",
        middleware: l = [],
        platform: s
    } = n, a = l.filter(Boolean), f = await (s.isRTL == null ? void 0 : s.isRTL(t));
    let d = await s.getElementRects({
            reference: e,
            floating: t,
            strategy: i
        }),
        {
            x: p,
            y: h
        } = fx(d, r, f),
        v = r,
        m = {},
        E = 0;
    for (let S = 0; S < a.length; S++) {
        const {
            name: A,
            fn: y
        } = a[S], {
            x,
            y: k,
            data: I,
            reset: D
        } = await y({
            x: p,
            y: h,
            initialPlacement: r,
            placement: v,
            strategy: i,
            middlewareData: m,
            rects: d,
            platform: s,
            elements: {
                reference: e,
                floating: t
            }
        });
        p = x ?? p, h = k ?? h, m = {
            ...m,
            [A]: {
                ...m[A],
                ...I
            }
        }, D && E <= 50 && (E++, typeof D == "object" && (D.placement && (v = D.placement), D.rects && (d = D.rects === !0 ? await s.getElementRects({
            reference: e,
            floating: t,
            strategy: i
        }) : D.rects), {
            x: p,
            y: h
        } = fx(d, v, f)), S = -1)
    }
    return {
        x: p,
        y: h,
        placement: v,
        strategy: i,
        middlewareData: m
    }
};
async function Bk(e, t) {
    var n;
    t === void 0 && (t = {});
    const {
        x: r,
        y: i,
        platform: l,
        rects: s,
        elements: a,
        strategy: f
    } = e, {
        boundary: d = "clippingAncestors",
        rootBoundary: p = "viewport",
        elementContext: h = "floating",
        altBoundary: v = !1,
        padding: m = 0
    } = Yf(t, e), E = pz(m), A = a[v ? h === "floating" ? "reference" : "floating" : h], y = Zc(await l.getClippingRect({
        element: (n = await (l.isElement == null ? void 0 : l.isElement(A))) == null || n ? A : A.contextElement || await (l.getDocumentElement == null ? void 0 : l.getDocumentElement(a.floating)),
        boundary: d,
        rootBoundary: p,
        strategy: f
    })), x = h === "floating" ? {
        x: r,
        y: i,
        width: s.floating.width,
        height: s.floating.height
    } : s.reference, k = await (l.getOffsetParent == null ? void 0 : l.getOffsetParent(a.floating)), I = await (l.isElement == null ? void 0 : l.isElement(k)) ? await (l.getScale == null ? void 0 : l.getScale(k)) || {
        x: 1,
        y: 1
    } : {
        x: 1,
        y: 1
    }, D = Zc(l.convertOffsetParentRelativeRectToViewportRelativeRect ? await l.convertOffsetParentRelativeRectToViewportRelativeRect({
        elements: a,
        rect: x,
        offsetParent: k,
        strategy: f
    }) : x);
    return {
        top: (y.top - D.top + E.top) / I.y,
        bottom: (D.bottom - y.bottom + E.bottom) / I.y,
        left: (y.left - D.left + E.left) / I.x,
        right: (D.right - y.right + E.right) / I.x
    }
}
const gz = function(e) {
    return e === void 0 && (e = {}), {
        name: "flip",
        options: e,
        async fn(t) {
            var n, r;
            const {
                placement: i,
                middlewareData: l,
                rects: s,
                initialPlacement: a,
                platform: f,
                elements: d
            } = t, {
                mainAxis: p = !0,
                crossAxis: h = !0,
                fallbackPlacements: v,
                fallbackStrategy: m = "bestFit",
                fallbackAxisSideDirection: E = "none",
                flipAlignment: S = !0,
                ...A
            } = Yf(e, t);
            if ((n = l.arrow) != null && n.alignmentOffset) return {};
            const y = Wo(i),
                x = ji(a),
                k = Wo(a) === a,
                I = await (f.isRTL == null ? void 0 : f.isRTL(d.floating)),
                D = v || (k || !S ? [Xc(a)] : az(a)),
                O = E !== "none";
            !v && O && D.push(...fz(a, S, E, I));
            const L = [a, ...D],
                z = await Bk(t, A),
                G = [];
            let q = ((r = l.flip) == null ? void 0 : r.overflows) || [];
            if (p && G.push(z[y]), h) {
                const H = sz(i, s, I);
                G.push(z[H[0]], z[H[1]])
            }
            if (q = [...q, {
                    placement: i,
                    overflows: G
                }], !G.every(H => H <= 0)) {
                var B, Q;
                const H = (((B = l.flip) == null ? void 0 : B.index) || 0) + 1,
                    ee = L[H];
                if (ee && (!(h === "alignment" ? x !== ji(ee) : !1) || q.every($ => $.overflows[0] > 0 && ji($.placement) === x))) return {
                    data: {
                        index: H,
                        overflows: q
                    },
                    reset: {
                        placement: ee
                    }
                };
                let le = (Q = q.filter(oe => oe.overflows[0] <= 0).sort((oe, $) => oe.overflows[1] - $.overflows[1])[0]) == null ? void 0 : Q.placement;
                if (!le) switch (m) {
                    case "bestFit": {
                        var U;
                        const oe = (U = q.filter($ => {
                            if (O) {
                                const Z = ji($.placement);
                                return Z === x || Z === "y"
                            }
                            return !0
                        }).map($ => [$.placement, $.overflows.filter(Z => Z > 0).reduce((Z, _) => Z + _, 0)]).sort(($, Z) => $[1] - Z[1])[0]) == null ? void 0 : U[0];
                        oe && (le = oe);
                        break
                    }
                    case "initialPlacement":
                        le = a;
                        break
                }
                if (i !== le) return {
                    reset: {
                        placement: le
                    }
                }
            }
            return {}
        }
    }
};
async function mz(e, t) {
    const {
        placement: n,
        platform: r,
        elements: i
    } = e, l = await (r.isRTL == null ? void 0 : r.isRTL(i.floating)), s = Wo(n), a = Xf(n), f = ji(n) === "y", d = ["left", "top"].includes(s) ? -1 : 1, p = l && f ? -1 : 1, h = Yf(t, e);
    let {
        mainAxis: v,
        crossAxis: m,
        alignmentAxis: E
    } = typeof h == "number" ? {
        mainAxis: h,
        crossAxis: 0,
        alignmentAxis: null
    } : {
        mainAxis: h.mainAxis || 0,
        crossAxis: h.crossAxis || 0,
        alignmentAxis: h.alignmentAxis
    };
    return a && typeof E == "number" && (m = a === "end" ? E * -1 : E), f ? {
        x: m * p,
        y: v * d
    } : {
        x: v * d,
        y: m * p
    }
}
const vz = function(e) {
        return e === void 0 && (e = 0), {
            name: "offset",
            options: e,
            async fn(t) {
                var n, r;
                const {
                    x: i,
                    y: l,
                    placement: s,
                    middlewareData: a
                } = t, f = await mz(t, e);
                return s === ((n = a.offset) == null ? void 0 : n.placement) && (r = a.arrow) != null && r.alignmentOffset ? {} : {
                    x: i + f.x,
                    y: l + f.y,
                    data: {
                        ...f,
                        placement: s
                    }
                }
            }
        }
    },
    yz = function(e) {
        return e === void 0 && (e = {}), {
            name: "shift",
            options: e,
            async fn(t) {
                const {
                    x: n,
                    y: r,
                    placement: i
                } = t, {
                    mainAxis: l = !0,
                    crossAxis: s = !1,
                    limiter: a = {
                        fn: A => {
                            let {
                                x: y,
                                y: x
                            } = A;
                            return {
                                x: y,
                                y: x
                            }
                        }
                    },
                    ...f
                } = Yf(e, t), d = {
                    x: n,
                    y: r
                }, p = await Bk(t, f), h = ji(Wo(i)), v = Fk(h);
                let m = d[v],
                    E = d[h];
                if (l) {
                    const A = v === "y" ? "top" : "left",
                        y = v === "y" ? "bottom" : "right",
                        x = m + p[A],
                        k = m - p[y];
                    m = cx(x, m, k)
                }
                if (s) {
                    const A = h === "y" ? "top" : "left",
                        y = h === "y" ? "bottom" : "right",
                        x = E + p[A],
                        k = E - p[y];
                    E = cx(x, E, k)
                }
                const S = a.fn({
                    ...t,
                    [v]: m,
                    [h]: E
                });
                return {
                    ...S,
                    data: {
                        x: S.x - n,
                        y: S.y - r,
                        enabled: {
                            [v]: l,
                            [h]: s
                        }
                    }
                }
            }
        }
    },
    Ug = Math.min,
    Fl = Math.max,
    Jc = Math.round,
    qa = Math.floor,
    Vr = e => ({
        x: e,
        y: e
    });

function Zf() {
    return typeof window < "u"
}

function uu(e) {
    return Uk(e) ? (e.nodeName || "").toLowerCase() : "#document"
}

function $n(e) {
    var t;
    return (e == null || (t = e.ownerDocument) == null ? void 0 : t.defaultView) || window
}

function Qr(e) {
    var t;
    return (t = (Uk(e) ? e.ownerDocument : e.document) || window.document) == null ? void 0 : t.documentElement
}

function Uk(e) {
    return Zf() ? e instanceof Node || e instanceof $n(e).Node : !1
}

function Ir(e) {
    return Zf() ? e instanceof Element || e instanceof $n(e).Element : !1
}

function qr(e) {
    return Zf() ? e instanceof HTMLElement || e instanceof $n(e).HTMLElement : !1
}

function dx(e) {
    return !Zf() || typeof ShadowRoot > "u" ? !1 : e instanceof ShadowRoot || e instanceof $n(e).ShadowRoot
}

function Ls(e) {
    const {
        overflow: t,
        overflowX: n,
        overflowY: r,
        display: i
    } = Tr(e);
    return /auto|scroll|overlay|hidden|clip/.test(t + r + n) && !["inline", "contents"].includes(i)
}

function wz(e) {
    return ["table", "td", "th"].includes(uu(e))
}

function Jf(e) {
    return [":popover-open", ":modal"].some(t => {
        try {
            return e.matches(t)
        } catch {
            return !1
        }
    })
}

function Iv(e) {
    const t = Tv(),
        n = Ir(e) ? Tr(e) : e;
    return ["transform", "translate", "scale", "rotate", "perspective"].some(r => n[r] ? n[r] !== "none" : !1) || (n.containerType ? n.containerType !== "normal" : !1) || !t && (n.backdropFilter ? n.backdropFilter !== "none" : !1) || !t && (n.filter ? n.filter !== "none" : !1) || ["transform", "translate", "scale", "rotate", "perspective", "filter"].some(r => (n.willChange || "").includes(r)) || ["paint", "layout", "strict", "content"].some(r => (n.contain || "").includes(r))
}

function xz(e) {
    let t = uo(e);
    for (; qr(t) && !Zl(t);) {
        if (Iv(t)) return t;
        if (Jf(t)) return null;
        t = uo(t)
    }
    return null
}

function Tv() {
    return typeof CSS > "u" || !CSS.supports ? !1 : CSS.supports("-webkit-backdrop-filter", "none")
}

function Zl(e) {
    return ["html", "body", "#document"].includes(uu(e))
}

function Tr(e) {
    return $n(e).getComputedStyle(e)
}

function ed(e) {
    return Ir(e) ? {
        scrollLeft: e.scrollLeft,
        scrollTop: e.scrollTop
    } : {
        scrollLeft: e.scrollX,
        scrollTop: e.scrollY
    }
}

function uo(e) {
    if (uu(e) === "html") return e;
    const t = e.assignedSlot || e.parentNode || dx(e) && e.host || Qr(e);
    return dx(t) ? t.host : t
}

function Hk(e) {
    const t = uo(e);
    return Zl(t) ? e.ownerDocument ? e.ownerDocument.body : e.body : qr(t) && Ls(t) ? t : Hk(t)
}

function to(e, t, n) {
    var r;
    t === void 0 && (t = []), n === void 0 && (n = !0);
    const i = Hk(e),
        l = i === ((r = e.ownerDocument) == null ? void 0 : r.body),
        s = $n(i);
    if (l) {
        const a = Hg(s);
        return t.concat(s, s.visualViewport || [], Ls(i) ? i : [], a && n ? to(a) : [])
    }
    return t.concat(i, to(i, [], n))
}

function Hg(e) {
    return e.parent && Object.getPrototypeOf(e.parent) ? e.frameElement : null
}

function jk(e) {
    const t = Tr(e);
    let n = parseFloat(t.width) || 0,
        r = parseFloat(t.height) || 0;
    const i = qr(e),
        l = i ? e.offsetWidth : n,
        s = i ? e.offsetHeight : r,
        a = Jc(n) !== l || Jc(r) !== s;
    return a && (n = l, r = s), {
        width: n,
        height: r,
        $: a
    }
}

function Rv(e) {
    return Ir(e) ? e : e.contextElement
}

function zl(e) {
    const t = Rv(e);
    if (!qr(t)) return Vr(1);
    const n = t.getBoundingClientRect(),
        {
            width: r,
            height: i,
            $: l
        } = jk(t);
    let s = (l ? Jc(n.width) : n.width) / r,
        a = (l ? Jc(n.height) : n.height) / i;
    return (!s || !Number.isFinite(s)) && (s = 1), (!a || !Number.isFinite(a)) && (a = 1), {
        x: s,
        y: a
    }
}
const Sz = Vr(0);

function Wk(e) {
    const t = $n(e);
    return !Tv() || !t.visualViewport ? Sz : {
        x: t.visualViewport.offsetLeft,
        y: t.visualViewport.offsetTop
    }
}

function Ez(e, t, n) {
    return t === void 0 && (t = !1), !n || t && n !== $n(e) ? !1 : t
}

function Vo(e, t, n, r) {
    t === void 0 && (t = !1), n === void 0 && (n = !1);
    const i = e.getBoundingClientRect(),
        l = Rv(e);
    let s = Vr(1);
    t && (r ? Ir(r) && (s = zl(r)) : s = zl(e));
    const a = Ez(l, n, r) ? Wk(l) : Vr(0);
    let f = (i.left + a.x) / s.x,
        d = (i.top + a.y) / s.y,
        p = i.width / s.x,
        h = i.height / s.y;
    if (l) {
        const v = $n(l),
            m = r && Ir(r) ? $n(r) : r;
        let E = v,
            S = Hg(E);
        for (; S && r && m !== E;) {
            const A = zl(S),
                y = S.getBoundingClientRect(),
                x = Tr(S),
                k = y.left + (S.clientLeft + parseFloat(x.paddingLeft)) * A.x,
                I = y.top + (S.clientTop + parseFloat(x.paddingTop)) * A.y;
            f *= A.x, d *= A.y, p *= A.x, h *= A.y, f += k, d += I, E = $n(S), S = Hg(E)
        }
    }
    return Zc({
        width: p,
        height: h,
        x: f,
        y: d
    })
}

function Pv(e, t) {
    const n = ed(e).scrollLeft;
    return t ? t.left + n : Vo(Qr(e)).left + n
}

function Vk(e, t, n) {
    n === void 0 && (n = !1);
    const r = e.getBoundingClientRect(),
        i = r.left + t.scrollLeft - (n ? 0 : Pv(e, r)),
        l = r.top + t.scrollTop;
    return {
        x: i,
        y: l
    }
}

function Cz(e) {
    let {
        elements: t,
        rect: n,
        offsetParent: r,
        strategy: i
    } = e;
    const l = i === "fixed",
        s = Qr(r),
        a = t ? Jf(t.floating) : !1;
    if (r === s || a && l) return n;
    let f = {
            scrollLeft: 0,
            scrollTop: 0
        },
        d = Vr(1);
    const p = Vr(0),
        h = qr(r);
    if ((h || !h && !l) && ((uu(r) !== "body" || Ls(s)) && (f = ed(r)), qr(r))) {
        const m = Vo(r);
        d = zl(r), p.x = m.x + r.clientLeft, p.y = m.y + r.clientTop
    }
    const v = s && !h && !l ? Vk(s, f, !0) : Vr(0);
    return {
        width: n.width * d.x,
        height: n.height * d.y,
        x: n.x * d.x - f.scrollLeft * d.x + p.x + v.x,
        y: n.y * d.y - f.scrollTop * d.y + p.y + v.y
    }
}

function kz(e) {
    return Array.from(e.getClientRects())
}

function bz(e) {
    const t = Qr(e),
        n = ed(e),
        r = e.ownerDocument.body,
        i = Fl(t.scrollWidth, t.clientWidth, r.scrollWidth, r.clientWidth),
        l = Fl(t.scrollHeight, t.clientHeight, r.scrollHeight, r.clientHeight);
    let s = -n.scrollLeft + Pv(e);
    const a = -n.scrollTop;
    return Tr(r).direction === "rtl" && (s += Fl(t.clientWidth, r.clientWidth) - i), {
        width: i,
        height: l,
        x: s,
        y: a
    }
}

function _z(e, t) {
    const n = $n(e),
        r = Qr(e),
        i = n.visualViewport;
    let l = r.clientWidth,
        s = r.clientHeight,
        a = 0,
        f = 0;
    if (i) {
        l = i.width, s = i.height;
        const d = Tv();
        (!d || d && t === "fixed") && (a = i.offsetLeft, f = i.offsetTop)
    }
    return {
        width: l,
        height: s,
        x: a,
        y: f
    }
}

function Oz(e, t) {
    const n = Vo(e, !0, t === "fixed"),
        r = n.top + e.clientTop,
        i = n.left + e.clientLeft,
        l = qr(e) ? zl(e) : Vr(1),
        s = e.clientWidth * l.x,
        a = e.clientHeight * l.y,
        f = i * l.x,
        d = r * l.y;
    return {
        width: s,
        height: a,
        x: f,
        y: d
    }
}

function px(e, t, n) {
    let r;
    if (t === "viewport") r = _z(e, n);
    else if (t === "document") r = bz(Qr(e));
    else if (Ir(t)) r = Oz(t, n);
    else {
        const i = Wk(e);
        r = {
            x: t.x - i.x,
            y: t.y - i.y,
            width: t.width,
            height: t.height
        }
    }
    return Zc(r)
}

function Gk(e, t) {
    const n = uo(e);
    return n === t || !Ir(n) || Zl(n) ? !1 : Tr(n).position === "fixed" || Gk(n, t)
}

function Iz(e, t) {
    const n = t.get(e);
    if (n) return n;
    let r = to(e, [], !1).filter(a => Ir(a) && uu(a) !== "body"),
        i = null;
    const l = Tr(e).position === "fixed";
    let s = l ? uo(e) : e;
    for (; Ir(s) && !Zl(s);) {
        const a = Tr(s),
            f = Iv(s);
        !f && a.position === "fixed" && (i = null), (l ? !f && !i : !f && a.position === "static" && !!i && ["absolute", "fixed"].includes(i.position) || Ls(s) && !f && Gk(e, s)) ? r = r.filter(p => p !== s) : i = a, s = uo(s)
    }
    return t.set(e, r), r
}

function Tz(e) {
    let {
        element: t,
        boundary: n,
        rootBoundary: r,
        strategy: i
    } = e;
    const s = [...n === "clippingAncestors" ? Jf(t) ? [] : Iz(t, this._c) : [].concat(n), r],
        a = s[0],
        f = s.reduce((d, p) => {
            const h = px(t, p, i);
            return d.top = Fl(h.top, d.top), d.right = Ug(h.right, d.right), d.bottom = Ug(h.bottom, d.bottom), d.left = Fl(h.left, d.left), d
        }, px(t, a, i));
    return {
        width: f.right - f.left,
        height: f.bottom - f.top,
        x: f.left,
        y: f.top
    }
}

function Rz(e) {
    const {
        width: t,
        height: n
    } = jk(e);
    return {
        width: t,
        height: n
    }
}

function Pz(e, t, n) {
    const r = qr(t),
        i = Qr(t),
        l = n === "fixed",
        s = Vo(e, !0, l, t);
    let a = {
        scrollLeft: 0,
        scrollTop: 0
    };
    const f = Vr(0);

    function d() {
        f.x = Pv(i)
    }
    if (r || !r && !l)
        if ((uu(t) !== "body" || Ls(i)) && (a = ed(t)), r) {
            const m = Vo(t, !0, l, t);
            f.x = m.x + t.clientLeft, f.y = m.y + t.clientTop
        } else i && d();
    l && !r && i && d();
    const p = i && !r && !l ? Vk(i, a) : Vr(0),
        h = s.left + a.scrollLeft - f.x - p.x,
        v = s.top + a.scrollTop - f.y - p.y;
    return {
        x: h,
        y: v,
        width: s.width,
        height: s.height
    }
}

function hh(e) {
    return Tr(e).position === "static"
}

function hx(e, t) {
    if (!qr(e) || Tr(e).position === "fixed") return null;
    if (t) return t(e);
    let n = e.offsetParent;
    return Qr(e) === n && (n = n.ownerDocument.body), n
}

function qk(e, t) {
    const n = $n(e);
    if (Jf(e)) return n;
    if (!qr(e)) {
        let i = uo(e);
        for (; i && !Zl(i);) {
            if (Ir(i) && !hh(i)) return i;
            i = uo(i)
        }
        return n
    }
    let r = hx(e, t);
    for (; r && wz(r) && hh(r);) r = hx(r, t);
    return r && Zl(r) && hh(r) && !Iv(r) ? n : r || xz(e) || n
}
const Az = async function(e) {
    const t = this.getOffsetParent || qk,
        n = this.getDimensions,
        r = await n(e.floating);
    return {
        reference: Pz(e.reference, await t(e.floating), e.strategy),
        floating: {
            x: 0,
            y: 0,
            width: r.width,
            height: r.height
        }
    }
};

function Dz(e) {
    return Tr(e).direction === "rtl"
}
const Nz = {
    convertOffsetParentRelativeRectToViewportRelativeRect: Cz,
    getDocumentElement: Qr,
    getClippingRect: Tz,
    getOffsetParent: qk,
    getElementRects: Az,
    getClientRects: kz,
    getDimensions: Rz,
    getScale: zl,
    isElement: Ir,
    isRTL: Dz
};

function Kk(e, t) {
    return e.x === t.x && e.y === t.y && e.width === t.width && e.height === t.height
}

function Lz(e, t) {
    let n = null,
        r;
    const i = Qr(e);

    function l() {
        var a;
        clearTimeout(r), (a = n) == null || a.disconnect(), n = null
    }

    function s(a, f) {
        a === void 0 && (a = !1), f === void 0 && (f = 1), l();
        const d = e.getBoundingClientRect(),
            {
                left: p,
                top: h,
                width: v,
                height: m
            } = d;
        if (a || t(), !v || !m) return;
        const E = qa(h),
            S = qa(i.clientWidth - (p + v)),
            A = qa(i.clientHeight - (h + m)),
            y = qa(p),
            k = {
                rootMargin: -E + "px " + -S + "px " + -A + "px " + -y + "px",
                threshold: Fl(0, Ug(1, f)) || 1
            };
        let I = !0;

        function D(O) {
            const L = O[0].intersectionRatio;
            if (L !== f) {
                if (!I) return s();
                L ? s(!1, L) : r = setTimeout(() => {
                    s(!1, 1e-7)
                }, 1e3)
            }
            L === 1 && !Kk(d, e.getBoundingClientRect()) && s(), I = !1
        }
        try {
            n = new IntersectionObserver(D, {
                ...k,
                root: i.ownerDocument
            })
        } catch {
            n = new IntersectionObserver(D, k)
        }
        n.observe(e)
    }
    return s(!0), l
}

function Mz(e, t, n, r) {
    r === void 0 && (r = {});
    const {
        ancestorScroll: i = !0,
        ancestorResize: l = !0,
        elementResize: s = typeof ResizeObserver == "function",
        layoutShift: a = typeof IntersectionObserver == "function",
        animationFrame: f = !1
    } = r, d = Rv(e), p = i || l ? [...d ? to(d) : [], ...to(t)] : [];
    p.forEach(y => {
        i && y.addEventListener("scroll", n, {
            passive: !0
        }), l && y.addEventListener("resize", n)
    });
    const h = d && a ? Lz(d, n) : null;
    let v = -1,
        m = null;
    s && (m = new ResizeObserver(y => {
        let [x] = y;
        x && x.target === d && m && (m.unobserve(t), cancelAnimationFrame(v), v = requestAnimationFrame(() => {
            var k;
            (k = m) == null || k.observe(t)
        })), n()
    }), d && !f && m.observe(d), m.observe(t));
    let E, S = f ? Vo(e) : null;
    f && A();

    function A() {
        const y = Vo(e);
        S && !Kk(S, y) && n(), S = y, E = requestAnimationFrame(A)
    }
    return n(), () => {
        var y;
        p.forEach(x => {
            i && x.removeEventListener("scroll", n), l && x.removeEventListener("resize", n)
        }), h?.(), (y = m) == null || y.disconnect(), m = null, f && cancelAnimationFrame(E)
    }
}
const Fz = vz,
    zz = yz,
    $z = gz,
    Bz = (e, t, n) => {
        const r = new Map,
            i = {
                platform: Nz,
                ...n
            },
            l = {
                ...i.platform,
                _c: r
            };
        return hz(e, t, {
            ...i,
            platform: l
        })
    };
var Uz = typeof document < "u",
    Hz = function() {},
    hc = Uz ? R.useLayoutEffect : Hz;

function ef(e, t) {
    if (e === t) return !0;
    if (typeof e != typeof t) return !1;
    if (typeof e == "function" && e.toString() === t.toString()) return !0;
    let n, r, i;
    if (e && t && typeof e == "object") {
        if (Array.isArray(e)) {
            if (n = e.length, n !== t.length) return !1;
            for (r = n; r-- !== 0;)
                if (!ef(e[r], t[r])) return !1;
            return !0
        }
        if (i = Object.keys(e), n = i.length, n !== Object.keys(t).length) return !1;
        for (r = n; r-- !== 0;)
            if (!{}.hasOwnProperty.call(t, i[r])) return !1;
        for (r = n; r-- !== 0;) {
            const l = i[r];
            if (!(l === "_owner" && e.$$typeof) && !ef(e[l], t[l])) return !1
        }
        return !0
    }
    return e !== e && t !== t
}

function Qk(e) {
    return typeof window > "u" ? 1 : (e.ownerDocument.defaultView || window).devicePixelRatio || 1
}

function gx(e, t) {
    const n = Qk(e);
    return Math.round(t * n) / n
}

function gh(e) {
    const t = R.useRef(e);
    return hc(() => {
        t.current = e
    }), t
}

function jz(e) {
    e === void 0 && (e = {});
    const {
        placement: t = "bottom",
        strategy: n = "absolute",
        middleware: r = [],
        platform: i,
        elements: {
            reference: l,
            floating: s
        } = {},
        transform: a = !0,
        whileElementsMounted: f,
        open: d
    } = e, [p, h] = R.useState({
        x: 0,
        y: 0,
        strategy: n,
        placement: t,
        middlewareData: {},
        isPositioned: !1
    }), [v, m] = R.useState(r);
    ef(v, r) || m(r);
    const [E, S] = R.useState(null), [A, y] = R.useState(null), x = R.useCallback($ => {
        $ !== O.current && (O.current = $, S($))
    }, []), k = R.useCallback($ => {
        $ !== L.current && (L.current = $, y($))
    }, []), I = l || E, D = s || A, O = R.useRef(null), L = R.useRef(null), z = R.useRef(p), G = f != null, q = gh(f), B = gh(i), Q = gh(d), U = R.useCallback(() => {
        if (!O.current || !L.current) return;
        const $ = {
            placement: t,
            strategy: n,
            middleware: v
        };
        B.current && ($.platform = B.current), Bz(O.current, L.current, $).then(Z => {
            const _ = {
                ...Z,
                isPositioned: Q.current !== !1
            };
            H.current && !ef(z.current, _) && (z.current = _, iu.flushSync(() => {
                h(_)
            }))
        })
    }, [v, t, n, B, Q]);
    hc(() => {
        d === !1 && z.current.isPositioned && (z.current.isPositioned = !1, h($ => ({
            ...$,
            isPositioned: !1
        })))
    }, [d]);
    const H = R.useRef(!1);
    hc(() => (H.current = !0, () => {
        H.current = !1
    }), []), hc(() => {
        if (I && (O.current = I), D && (L.current = D), I && D) {
            if (q.current) return q.current(I, D, U);
            U()
        }
    }, [I, D, U, q, G]);
    const ee = R.useMemo(() => ({
            reference: O,
            floating: L,
            setReference: x,
            setFloating: k
        }), [x, k]),
        le = R.useMemo(() => ({
            reference: I,
            floating: D
        }), [I, D]),
        oe = R.useMemo(() => {
            const $ = {
                position: n,
                left: 0,
                top: 0
            };
            if (!le.floating) return $;
            const Z = gx(le.floating, p.x),
                _ = gx(le.floating, p.y);
            return a ? {
                ...$,
                transform: "translate(" + Z + "px, " + _ + "px)",
                ...Qk(le.floating) >= 1.5 && {
                    willChange: "transform"
                }
            } : {
                position: n,
                left: Z,
                top: _
            }
        }, [n, a, le.floating, p.x, p.y]);
    return R.useMemo(() => ({
        ...p,
        update: U,
        refs: ee,
        elements: le,
        floatingStyles: oe
    }), [p, U, ee, le, oe])
}
const Yk = (e, t) => ({
        ...Fz(e),
        options: [e, t]
    }),
    Xk = (e, t) => ({
        ...zz(e),
        options: [e, t]
    }),
    Zk = (e, t) => ({
        ...$z(e),
        options: [e, t]
    });
/*!
 * tabbable 6.2.0
 * @license MIT, https://github.com/focus-trap/tabbable/blob/master/LICENSE
 */
var Wz = ["input:not([inert])", "select:not([inert])", "textarea:not([inert])", "a[href]:not([inert])", "button:not([inert])", "[tabindex]:not(slot):not([inert])", "audio[controls]:not([inert])", "video[controls]:not([inert])", '[contenteditable]:not([contenteditable="false"]):not([inert])', "details>summary:first-of-type:not([inert])", "details:not([inert])"],
    jg = Wz.join(","),
    Jk = typeof Element > "u",
    Os = Jk ? function() {} : Element.prototype.matches || Element.prototype.msMatchesSelector || Element.prototype.webkitMatchesSelector,
    tf = !Jk && Element.prototype.getRootNode ? function(e) {
        var t;
        return e == null || (t = e.getRootNode) === null || t === void 0 ? void 0 : t.call(e)
    } : function(e) {
        return e?.ownerDocument
    },
    nf = function e(t, n) {
        var r;
        n === void 0 && (n = !0);
        var i = t == null || (r = t.getAttribute) === null || r === void 0 ? void 0 : r.call(t, "inert"),
            l = i === "" || i === "true",
            s = l || n && t && e(t.parentNode);
        return s
    },
    Vz = function(t) {
        var n, r = t == null || (n = t.getAttribute) === null || n === void 0 ? void 0 : n.call(t, "contenteditable");
        return r === "" || r === "true"
    },
    Gz = function(t, n, r) {
        if (nf(t)) return [];
        var i = Array.prototype.slice.apply(t.querySelectorAll(jg));
        return n && Os.call(t, jg) && i.unshift(t), i = i.filter(r), i
    },
    qz = function e(t, n, r) {
        for (var i = [], l = Array.from(t); l.length;) {
            var s = l.shift();
            if (!nf(s, !1))
                if (s.tagName === "SLOT") {
                    var a = s.assignedElements(),
                        f = a.length ? a : s.children,
                        d = e(f, !0, r);
                    r.flatten ? i.push.apply(i, d) : i.push({
                        scopeParent: s,
                        candidates: d
                    })
                } else {
                    var p = Os.call(s, jg);
                    p && r.filter(s) && (n || !t.includes(s)) && i.push(s);
                    var h = s.shadowRoot || typeof r.getShadowRoot == "function" && r.getShadowRoot(s),
                        v = !nf(h, !1) && (!r.shadowRootFilter || r.shadowRootFilter(s));
                    if (h && v) {
                        var m = e(h === !0 ? s.children : h.children, !0, r);
                        r.flatten ? i.push.apply(i, m) : i.push({
                            scopeParent: s,
                            candidates: m
                        })
                    } else l.unshift.apply(l, s.children)
                }
        }
        return i
    },
    eb = function(t) {
        return !isNaN(parseInt(t.getAttribute("tabindex"), 10))
    },
    tb = function(t) {
        if (!t) throw new Error("No node provided");
        return t.tabIndex < 0 && (/^(AUDIO|VIDEO|DETAILS)$/.test(t.tagName) || Vz(t)) && !eb(t) ? 0 : t.tabIndex
    },
    Kz = function(t, n) {
        var r = tb(t);
        return r < 0 && n && !eb(t) ? 0 : r
    },
    Qz = function(t, n) {
        return t.tabIndex === n.tabIndex ? t.documentOrder - n.documentOrder : t.tabIndex - n.tabIndex
    },
    nb = function(t) {
        return t.tagName === "INPUT"
    },
    Yz = function(t) {
        return nb(t) && t.type === "hidden"
    },
    Xz = function(t) {
        var n = t.tagName === "DETAILS" && Array.prototype.slice.apply(t.children).some(function(r) {
            return r.tagName === "SUMMARY"
        });
        return n
    },
    Zz = function(t, n) {
        for (var r = 0; r < t.length; r++)
            if (t[r].checked && t[r].form === n) return t[r]
    },
    Jz = function(t) {
        if (!t.name) return !0;
        var n = t.form || tf(t),
            r = function(a) {
                return n.querySelectorAll('input[type="radio"][name="' + a + '"]')
            },
            i;
        if (typeof window < "u" && typeof window.CSS < "u" && typeof window.CSS.escape == "function") i = r(window.CSS.escape(t.name));
        else try {
            i = r(t.name)
        } catch (s) {
            return console.error("Looks like you have a radio button with a name attribute containing invalid CSS selector characters and need the CSS.escape polyfill: %s", s.message), !1
        }
        var l = Zz(i, t.form);
        return !l || l === t
    },
    e$ = function(t) {
        return nb(t) && t.type === "radio"
    },
    t$ = function(t) {
        return e$(t) && !Jz(t)
    },
    n$ = function(t) {
        var n, r = t && tf(t),
            i = (n = r) === null || n === void 0 ? void 0 : n.host,
            l = !1;
        if (r && r !== t) {
            var s, a, f;
            for (l = !!((s = i) !== null && s !== void 0 && (a = s.ownerDocument) !== null && a !== void 0 && a.contains(i) || t != null && (f = t.ownerDocument) !== null && f !== void 0 && f.contains(t)); !l && i;) {
                var d, p, h;
                r = tf(i), i = (d = r) === null || d === void 0 ? void 0 : d.host, l = !!((p = i) !== null && p !== void 0 && (h = p.ownerDocument) !== null && h !== void 0 && h.contains(i))
            }
        }
        return l
    },
    mx = function(t) {
        var n = t.getBoundingClientRect(),
            r = n.width,
            i = n.height;
        return r === 0 && i === 0
    },
    r$ = function(t, n) {
        var r = n.displayCheck,
            i = n.getShadowRoot;
        if (getComputedStyle(t).visibility === "hidden") return !0;
        var l = Os.call(t, "details>summary:first-of-type"),
            s = l ? t.parentElement : t;
        if (Os.call(s, "details:not([open]) *")) return !0;
        if (!r || r === "full" || r === "legacy-full") {
            if (typeof i == "function") {
                for (var a = t; t;) {
                    var f = t.parentElement,
                        d = tf(t);
                    if (f && !f.shadowRoot && i(f) === !0) return mx(t);
                    t.assignedSlot ? t = t.assignedSlot : !f && d !== t.ownerDocument ? t = d.host : t = f
                }
                t = a
            }
            if (n$(t)) return !t.getClientRects().length;
            if (r !== "legacy-full") return !0
        } else if (r === "non-zero-area") return mx(t);
        return !1
    },
    i$ = function(t) {
        if (/^(INPUT|BUTTON|SELECT|TEXTAREA)$/.test(t.tagName))
            for (var n = t.parentElement; n;) {
                if (n.tagName === "FIELDSET" && n.disabled) {
                    for (var r = 0; r < n.children.length; r++) {
                        var i = n.children.item(r);
                        if (i.tagName === "LEGEND") return Os.call(n, "fieldset[disabled] *") ? !0 : !i.contains(t)
                    }
                    return !0
                }
                n = n.parentElement
            }
        return !1
    },
    o$ = function(t, n) {
        return !(n.disabled || nf(n) || Yz(n) || r$(n, t) || Xz(n) || i$(n))
    },
    vx = function(t, n) {
        return !(t$(n) || tb(n) < 0 || !o$(t, n))
    },
    l$ = function(t) {
        var n = parseInt(t.getAttribute("tabindex"), 10);
        return !!(isNaN(n) || n >= 0)
    },
    u$ = function e(t) {
        var n = [],
            r = [];
        return t.forEach(function(i, l) {
            var s = !!i.scopeParent,
                a = s ? i.scopeParent : i,
                f = Kz(a, s),
                d = s ? e(i.candidates) : a;
            f === 0 ? s ? n.push.apply(n, d) : n.push(a) : r.push({
                documentOrder: l,
                tabIndex: f,
                item: i,
                isScope: s,
                content: d
            })
        }), r.sort(Qz).reduce(function(i, l) {
            return l.isScope ? i.push.apply(i, l.content) : i.push(l.content), i
        }, []).concat(n)
    },
    Av = function(t, n) {
        n = n || {};
        var r;
        return n.getShadowRoot ? r = qz([t], n.includeContainer, {
            filter: vx.bind(null, n),
            flatten: !1,
            getShadowRoot: n.getShadowRoot,
            shadowRootFilter: l$
        }) : r = Gz(t, n.includeContainer, vx.bind(null, n)), u$(r)
    };

function Dv(e) {
    return R.useMemo(() => e.every(t => t == null) ? null : t => {
        e.forEach(n => {
            typeof n == "function" ? n(t) : n != null && (n.current = t)
        })
    }, e)
}
const Nv = "ArrowUp",
    td = "ArrowDown",
    Jl = "ArrowLeft",
    Ms = "ArrowRight";

function Ka(e, t, n) {
    return Math.floor(e / t) !== n
}

function rs(e, t) {
    return t < 0 || t >= e.current.length
}

function mh(e, t) {
    return Qt(e, {
        disabledIndices: t
    })
}

function yx(e, t) {
    return Qt(e, {
        decrement: !0,
        startingIndex: e.current.length,
        disabledIndices: t
    })
}

function Qt(e, t) {
    let {
        startingIndex: n = -1,
        decrement: r = !1,
        disabledIndices: i,
        amount: l = 1
    } = t === void 0 ? {} : t;
    const s = e.current;
    let a = n;
    do {
        var f, d;
        a = a + (r ? -l : l)
    } while (a >= 0 && a <= s.length - 1 && (i ? i.includes(a) : s[a] == null || (f = s[a]) != null && f.hasAttribute("disabled") || ((d = s[a]) == null ? void 0 : d.getAttribute("aria-disabled")) === "true"));
    return a
}

function s$(e, t) {
    let {
        event: n,
        orientation: r,
        loop: i,
        cols: l,
        disabledIndices: s,
        minIndex: a,
        maxIndex: f,
        prevIndex: d,
        stopEvent: p = !1
    } = t, h = d;
    if (n.key === Nv) {
        if (p && Bt(n), d === -1) h = f;
        else if (h = Qt(e, {
                startingIndex: h,
                amount: l,
                decrement: !0,
                disabledIndices: s
            }), i && (d - l < a || h < 0)) {
            const v = d % l,
                m = f % l,
                E = f - (m - v);
            m === v ? h = f : h = m > v ? E : E - l
        }
        rs(e, h) && (h = d)
    }
    if (n.key === td && (p && Bt(n), d === -1 ? h = a : (h = Qt(e, {
            startingIndex: d,
            amount: l,
            disabledIndices: s
        }), i && d + l > f && (h = Qt(e, {
            startingIndex: d % l - l,
            amount: l,
            disabledIndices: s
        }))), rs(e, h) && (h = d)), r === "both") {
        const v = ax(d / l);
        n.key === Ms && (p && Bt(n), d % l !== l - 1 ? (h = Qt(e, {
            startingIndex: d,
            disabledIndices: s
        }), i && Ka(h, l, v) && (h = Qt(e, {
            startingIndex: d - d % l - 1,
            disabledIndices: s
        }))) : i && (h = Qt(e, {
            startingIndex: d - d % l - 1,
            disabledIndices: s
        })), Ka(h, l, v) && (h = d)), n.key === Jl && (p && Bt(n), d % l !== 0 ? (h = Qt(e, {
            startingIndex: d,
            disabledIndices: s,
            decrement: !0
        }), i && Ka(h, l, v) && (h = Qt(e, {
            startingIndex: d + (l - d % l),
            decrement: !0,
            disabledIndices: s
        }))) : i && (h = Qt(e, {
            startingIndex: d + (l - d % l),
            decrement: !0,
            disabledIndices: s
        })), Ka(h, l, v) && (h = d));
        const m = ax(f / l) === v;
        rs(e, h) && (i && m ? h = n.key === Jl ? f : Qt(e, {
            startingIndex: d - d % l - 1,
            disabledIndices: s
        }) : h = d)
    }
    return h
}
let wx = 0;

function ai(e, t) {
    t === void 0 && (t = {});
    const {
        preventScroll: n = !1,
        cancelPrevious: r = !0,
        sync: i = !1
    } = t;
    r && cancelAnimationFrame(wx);
    const l = () => e?.focus({
        preventScroll: n
    });
    i ? l() : wx = requestAnimationFrame(l)
}
var Qe = typeof document < "u" ? R.useLayoutEffect : R.useEffect;

function a$(e, t) {
    const n = e.compareDocumentPosition(t);
    return n & Node.DOCUMENT_POSITION_FOLLOWING || n & Node.DOCUMENT_POSITION_CONTAINED_BY ? -1 : n & Node.DOCUMENT_POSITION_PRECEDING || n & Node.DOCUMENT_POSITION_CONTAINS ? 1 : 0
}

function c$(e, t) {
    if (e.size !== t.size) return !1;
    for (const [n, r] of e.entries())
        if (r !== t.get(n)) return !1;
    return !0
}
const rb = R.createContext({
    register: () => {},
    unregister: () => {},
    map: new Map,
    elementsRef: {
        current: []
    }
});

function f$(e) {
    let {
        children: t,
        elementsRef: n,
        labelsRef: r
    } = e;
    const [i, l] = R.useState(() => new Map), s = R.useCallback(f => {
        l(d => new Map(d).set(f, null))
    }, []), a = R.useCallback(f => {
        l(d => {
            const p = new Map(d);
            return p.delete(f), p
        })
    }, []);
    return Qe(() => {
        const f = new Map(i);
        Array.from(f.keys()).sort(a$).forEach((p, h) => {
            f.set(p, h)
        }), c$(i, f) || l(f)
    }, [i]), R.createElement(rb.Provider, {
        value: R.useMemo(() => ({
            register: s,
            unregister: a,
            map: i,
            elementsRef: n,
            labelsRef: r
        }), [s, a, i, n, r])
    }, t)
}

function ib(e) {
    let {
        label: t
    } = e === void 0 ? {} : e;
    const [n, r] = R.useState(null), i = R.useRef(null), {
        register: l,
        unregister: s,
        map: a,
        elementsRef: f,
        labelsRef: d
    } = R.useContext(rb), p = R.useCallback(h => {
        if (i.current = h, n !== null && (f.current[n] = h, d)) {
            var v;
            const m = t !== void 0;
            d.current[n] = m ? t : (v = h?.textContent) != null ? v : null
        }
    }, [n, f, d, t]);
    return Qe(() => {
        const h = i.current;
        if (h) return l(h), () => {
            s(h)
        }
    }, [l, s]), Qe(() => {
        const h = i.current ? a.get(i.current) : null;
        h != null && r(h)
    }, [a]), R.useMemo(() => ({
        ref: p,
        index: n ?? -1
    }), [n, p])
}

function Is() {
    return Is = Object.assign ? Object.assign.bind() : function(e) {
        for (var t = 1; t < arguments.length; t++) {
            var n = arguments[t];
            for (var r in n) Object.prototype.hasOwnProperty.call(n, r) && (e[r] = n[r])
        }
        return e
    }, Is.apply(this, arguments)
}
let vh = !1,
    d$ = 0;
const xx = () => "floating-ui-" + d$++;

function p$() {
    const [e, t] = R.useState(() => vh ? xx() : void 0);
    return Qe(() => {
        e == null && t(xx())
    }, []), R.useEffect(() => {
        vh || (vh = !0)
    }, []), e
}
const h$ = TS["useId".toString()],
    Fs = h$ || p$;

function ob() {
    const e = new Map;
    return {
        emit(t, n) {
            var r;
            (r = e.get(t)) == null || r.forEach(i => i(n))
        },
        on(t, n) {
            e.set(t, [...e.get(t) || [], n])
        },
        off(t, n) {
            var r;
            e.set(t, ((r = e.get(t)) == null ? void 0 : r.filter(i => i !== n)) || [])
        }
    }
}
const lb = R.createContext(null),
    ub = R.createContext(null),
    Ko = () => {
        var e;
        return ((e = R.useContext(lb)) == null ? void 0 : e.id) || null
    },
    po = () => R.useContext(ub);

function g$(e) {
    const t = Fs(),
        n = po(),
        r = Ko(),
        i = e || r;
    return Qe(() => {
        const l = {
            id: t,
            parentId: i
        };
        return n?.addNode(l), () => {
            n?.removeNode(l)
        }
    }, [n, t, i]), t
}

function m$(e) {
    let {
        children: t,
        id: n
    } = e;
    const r = Ko();
    return R.createElement(lb.Provider, {
        value: R.useMemo(() => ({
            id: n,
            parentId: r
        }), [n, r])
    }, t)
}

function v$(e) {
    let {
        children: t
    } = e;
    const n = R.useRef([]),
        r = R.useCallback(s => {
            n.current = [...n.current, s]
        }, []),
        i = R.useCallback(s => {
            n.current = n.current.filter(a => a !== s)
        }, []),
        l = R.useState(() => ob())[0];
    return R.createElement(ub.Provider, {
        value: R.useMemo(() => ({
            nodesRef: n,
            addNode: r,
            removeNode: i,
            events: l
        }), [n, r, i, l])
    }, t)
}

function eu(e) {
    return "data-floating-ui-" + e
}

function yn(e) {
    const t = R.useRef(e);
    return Qe(() => {
        t.current = e
    }), t
}
const Sx = eu("safe-polygon");

function yh(e, t, n) {
    return n && !Yc(n) ? 0 : typeof e == "number" ? e : e?.[t]
}

function y$(e, t) {
    t === void 0 && (t = {});
    const {
        open: n,
        onOpenChange: r,
        dataRef: i,
        events: l,
        elements: {
            domReference: s,
            floating: a
        },
        refs: f
    } = e, {
        enabled: d = !0,
        delay: p = 0,
        handleClose: h = null,
        mouseOnly: v = !1,
        restMs: m = 0,
        move: E = !0
    } = t, S = po(), A = Ko(), y = yn(h), x = yn(p), k = R.useRef(), I = R.useRef(), D = R.useRef(), O = R.useRef(), L = R.useRef(!0), z = R.useRef(!1), G = R.useRef(() => {}), q = R.useCallback(() => {
        var H;
        const ee = (H = i.current.openEvent) == null ? void 0 : H.type;
        return ee?.includes("mouse") && ee !== "mousedown"
    }, [i]);
    R.useEffect(() => {
        if (!d) return;

        function H() {
            clearTimeout(I.current), clearTimeout(O.current), L.current = !0
        }
        return l.on("dismiss", H), () => {
            l.off("dismiss", H)
        }
    }, [d, l]), R.useEffect(() => {
        if (!d || !y.current || !n) return;

        function H(le) {
            q() && r(!1, le)
        }
        const ee = ln(a).documentElement;
        return ee.addEventListener("mouseleave", H), () => {
            ee.removeEventListener("mouseleave", H)
        }
    }, [a, n, r, d, y, i, q]);
    const B = R.useCallback(function(H, ee) {
            ee === void 0 && (ee = !0);
            const le = yh(x.current, "close", k.current);
            le && !D.current ? (clearTimeout(I.current), I.current = setTimeout(() => r(!1, H), le)) : ee && (clearTimeout(I.current), r(!1, H))
        }, [x, r]),
        Q = R.useCallback(() => {
            G.current(), D.current = void 0
        }, []),
        U = R.useCallback(() => {
            if (z.current) {
                const H = ln(f.floating.current).body;
                H.style.pointerEvents = "", H.removeAttribute(Sx), z.current = !1
            }
        }, [f]);
    return R.useEffect(() => {
        if (!d) return;

        function H() {
            return i.current.openEvent ? ["click", "mousedown"].includes(i.current.openEvent.type) : !1
        }

        function ee($) {
            if (clearTimeout(I.current), L.current = !1, v && !Yc(k.current) || m > 0 && yh(x.current, "open") === 0) return;
            const Z = yh(x.current, "open", k.current);
            Z ? I.current = setTimeout(() => {
                r(!0, $)
            }, Z) : r(!0, $)
        }

        function le($) {
            if (H()) return;
            G.current();
            const Z = ln(a);
            if (clearTimeout(O.current), y.current) {
                n || clearTimeout(I.current), D.current = y.current({
                    ...e,
                    tree: S,
                    x: $.clientX,
                    y: $.clientY,
                    onClose() {
                        U(), Q(), B($)
                    }
                });
                const ne = D.current;
                Z.addEventListener("mousemove", ne), G.current = () => {
                    Z.removeEventListener("mousemove", ne)
                };
                return
            }(k.current === "touch" ? !At(a, $.relatedTarget) : !0) && B($)
        }

        function oe($) {
            H() || y.current == null || y.current({
                ...e,
                tree: S,
                x: $.clientX,
                y: $.clientY,
                onClose() {
                    U(), Q(), B($)
                }
            })($)
        }
        if (mn(s)) {
            const $ = s;
            return n && $.addEventListener("mouseleave", oe), a?.addEventListener("mouseleave", oe), E && $.addEventListener("mousemove", ee, {
                once: !0
            }), $.addEventListener("mouseenter", ee), $.addEventListener("mouseleave", le), () => {
                n && $.removeEventListener("mouseleave", oe), a?.removeEventListener("mouseleave", oe), E && $.removeEventListener("mousemove", ee), $.removeEventListener("mouseenter", ee), $.removeEventListener("mouseleave", le)
            }
        }
    }, [s, a, d, e, v, m, E, B, Q, U, r, n, S, x, y, i]), Qe(() => {
        var H;
        if (d && n && (H = y.current) != null && H.__options.blockPointerEvents && q()) {
            const oe = ln(a).body;
            if (oe.setAttribute(Sx, ""), oe.style.pointerEvents = "none", z.current = !0, mn(s) && a) {
                var ee, le;
                const $ = s,
                    Z = S == null || (ee = S.nodesRef.current.find(_ => _.id === A)) == null || (le = ee.context) == null ? void 0 : le.elements.floating;
                return Z && (Z.style.pointerEvents = ""), $.style.pointerEvents = "auto", a.style.pointerEvents = "auto", () => {
                    $.style.pointerEvents = "", a.style.pointerEvents = ""
                }
            }
        }
    }, [d, n, A, a, s, S, y, i, q]), Qe(() => {
        n || (k.current = void 0, Q(), U())
    }, [n, Q, U]), R.useEffect(() => () => {
        Q(), clearTimeout(I.current), clearTimeout(O.current), U()
    }, [d, s, Q, U]), R.useMemo(() => {
        if (!d) return {};

        function H(ee) {
            k.current = ee.pointerType
        }
        return {
            reference: {
                onPointerDown: H,
                onPointerEnter: H,
                onMouseMove(ee) {
                    n || m === 0 || (clearTimeout(O.current), O.current = setTimeout(() => {
                        L.current || r(!0, ee.nativeEvent)
                    }, m))
                }
            },
            floating: {
                onMouseEnter() {
                    clearTimeout(I.current)
                },
                onMouseLeave(ee) {
                    l.emit("dismiss", {
                        type: "mouseLeave",
                        data: {
                            returnFocus: !1
                        }
                    }), B(ee.nativeEvent, !1)
                }
            }
        }
    }, [l, d, m, n, r, B])
}

function w$(e, t) {
    var n;
    let r = [],
        i = (n = e.find(l => l.id === t)) == null ? void 0 : n.parentId;
    for (; i;) {
        const l = e.find(s => s.id === i);
        i = l?.parentId, l && (r = r.concat(l))
    }
    return r
}

function Mo(e, t) {
    let n = e.filter(i => {
            var l;
            return i.parentId === t && ((l = i.context) == null ? void 0 : l.open)
        }),
        r = n;
    for (; r.length;) r = e.filter(i => {
        var l;
        return (l = r) == null ? void 0 : l.some(s => {
            var a;
            return i.parentId === s.id && ((a = i.context) == null ? void 0 : a.open)
        })
    }), n = n.concat(r);
    return n
}

function x$(e, t) {
    let n, r = -1;

    function i(l, s) {
        s > r && (n = l, r = s), Mo(e, l).forEach(f => {
            i(f.id, s + 1)
        })
    }
    return i(t, 0), e.find(l => l.id === n)
}
let hl = new WeakMap,
    Qa = new WeakSet,
    Ya = {},
    wh = 0;
const S$ = () => typeof HTMLElement < "u" && "inert" in HTMLElement.prototype,
    sb = e => e && (e.host || sb(e.parentNode)),
    E$ = (e, t) => t.map(n => {
        if (e.contains(n)) return n;
        const r = sb(n);
        return e.contains(r) ? r : null
    }).filter(n => n != null);

function C$(e, t, n, r) {
    const i = "data-floating-ui-inert",
        l = r ? "inert" : n ? "aria-hidden" : null,
        s = E$(t, e),
        a = new Set,
        f = new Set(s),
        d = [];
    Ya[i] || (Ya[i] = new WeakMap);
    const p = Ya[i];
    s.forEach(h), v(t), a.clear();

    function h(m) {
        !m || a.has(m) || (a.add(m), m.parentNode && h(m.parentNode))
    }

    function v(m) {
        !m || f.has(m) || Array.prototype.forEach.call(m.children, E => {
            if (a.has(E)) v(E);
            else {
                const S = l ? E.getAttribute(l) : null,
                    A = S !== null && S !== "false",
                    y = (hl.get(E) || 0) + 1,
                    x = (p.get(E) || 0) + 1;
                hl.set(E, y), p.set(E, x), d.push(E), y === 1 && A && Qa.add(E), x === 1 && E.setAttribute(i, ""), !A && l && E.setAttribute(l, "true")
            }
        })
    }
    return wh++, () => {
        d.forEach(m => {
            const E = (hl.get(m) || 0) - 1,
                S = (p.get(m) || 0) - 1;
            hl.set(m, E), p.set(m, S), E || (!Qa.has(m) && l && m.removeAttribute(l), Qa.delete(m)), S || m.removeAttribute(i)
        }), wh--, wh || (hl = new WeakMap, hl = new WeakMap, Qa = new WeakSet, Ya = {})
    }
}

function Ex(e, t, n) {
    t === void 0 && (t = !1), n === void 0 && (n = !1);
    const r = ln(e[0]).body;
    return C$(e.concat(Array.from(r.querySelectorAll("[aria-live]"))), r, t, n)
}
const Lv = () => ({
    getShadowRoot: !0,
    displayCheck: typeof ResizeObserver == "function" && ResizeObserver.toString().includes("[native code]") ? "full" : "none"
});

function ab(e, t) {
    const n = Av(e, Lv());
    t === "prev" && n.reverse();
    const r = n.indexOf(Bi(ln(e)));
    return n.slice(r + 1)[0]
}

function cb() {
    return ab(document.body, "next")
}

function fb() {
    return ab(document.body, "prev")
}

function is(e, t) {
    const n = t || e.currentTarget,
        r = e.relatedTarget;
    return !r || !At(n, r)
}

function k$(e) {
    Av(e, Lv()).forEach(n => {
        n.dataset.tabindex = n.getAttribute("tabindex") || "", n.setAttribute("tabindex", "-1")
    })
}

function b$(e) {
    e.querySelectorAll("[data-tabindex]").forEach(n => {
        const r = n.dataset.tabindex;
        delete n.dataset.tabindex, r ? n.setAttribute("tabindex", r) : n.removeAttribute("tabindex")
    })
}
const Mv = {
    border: 0,
    clip: "rect(0 0 0 0)",
    height: "1px",
    margin: "-1px",
    overflow: "hidden",
    padding: 0,
    position: "fixed",
    whiteSpace: "nowrap",
    width: "1px",
    top: 0,
    left: 0
};
let _$;

function Cx(e) {
    e.key === "Tab" && (e.target, clearTimeout(_$))
}
const rf = R.forwardRef(function(t, n) {
        const [r, i] = R.useState();
        Qe(() => (Lk() && i("button"), document.addEventListener("keydown", Cx), () => {
            document.removeEventListener("keydown", Cx)
        }), []);
        const l = {
            ref: n,
            tabIndex: 0,
            role: r,
            "aria-hidden": r ? void 0 : !0,
            [eu("focus-guard")]: "",
            style: Mv
        };
        return R.createElement("span", Is({}, t, l))
    }),
    db = R.createContext(null);

function O$(e) {
    let {
        id: t,
        root: n
    } = e === void 0 ? {} : e;
    const [r, i] = R.useState(null), l = Fs(), s = hb(), a = R.useMemo(() => ({
        id: t,
        root: n,
        portalContext: s,
        uniqueId: l
    }), [t, n, s, l]), f = R.useRef();
    return Qe(() => () => {
        r?.remove()
    }, [r, a]), Qe(() => {
        if (f.current === a) return;
        f.current = a;
        const {
            id: d,
            root: p,
            portalContext: h,
            uniqueId: v
        } = a, m = d ? document.getElementById(d) : null, E = eu("portal");
        if (m) {
            const S = document.createElement("div");
            S.id = v, S.setAttribute(E, ""), m.appendChild(S), i(S)
        } else {
            let S = p || h?.portalNode;
            S && !mn(S) && (S = S.current), S = S || document.body;
            let A = null;
            d && (A = document.createElement("div"), A.id = d, S.appendChild(A));
            const y = document.createElement("div");
            y.id = v, y.setAttribute(E, ""), S = A || S, S.appendChild(y), i(y)
        }
    }, [a]), r
}

function pb(e) {
    let {
        children: t,
        id: n,
        root: r = null,
        preserveTabOrder: i = !0
    } = e;
    const l = O$({
            id: n,
            root: r
        }),
        [s, a] = R.useState(null),
        f = R.useRef(null),
        d = R.useRef(null),
        p = R.useRef(null),
        h = R.useRef(null),
        v = !!s && !s.modal && s.open && i && !!(r || l);
    return R.useEffect(() => {
        if (!l || !i || s != null && s.modal) return;

        function m(E) {
            l && is(E) && (E.type === "focusin" ? b$ : k$)(l)
        }
        return l.addEventListener("focusin", m, !0), l.addEventListener("focusout", m, !0), () => {
            l.removeEventListener("focusin", m, !0), l.removeEventListener("focusout", m, !0)
        }
    }, [l, i, s?.modal]), R.createElement(db.Provider, {
        value: R.useMemo(() => ({
            preserveTabOrder: i,
            beforeOutsideRef: f,
            afterOutsideRef: d,
            beforeInsideRef: p,
            afterInsideRef: h,
            portalNode: l,
            setFocusManagerState: a
        }), [i, l])
    }, v && l && R.createElement(rf, {
        "data-type": "outside",
        ref: f,
        onFocus: m => {
            if (is(m, l)) {
                var E;
                (E = p.current) == null || E.focus()
            } else {
                const S = fb() || s?.refs.domReference.current;
                S?.focus()
            }
        }
    }), v && l && R.createElement("span", {
        "aria-owns": l.id,
        style: Mv
    }), l && iu.createPortal(t, l), v && l && R.createElement(rf, {
        "data-type": "outside",
        ref: d,
        onFocus: m => {
            if (is(m, l)) {
                var E;
                (E = h.current) == null || E.focus()
            } else {
                const S = cb() || s?.refs.domReference.current;
                S?.focus(), s?.closeOnFocusOut && s?.onOpenChange(!1, m.nativeEvent)
            }
        }
    }))
}
const hb = () => R.useContext(db),
    I$ = R.forwardRef(function(t, n) {
        return R.createElement("button", Is({}, t, {
            type: "button",
            ref: n,
            tabIndex: -1,
            style: Mv
        }))
    });

function T$(e) {
    const {
        context: t,
        children: n,
        disabled: r = !1,
        order: i = ["content"],
        guards: l = !0,
        initialFocus: s = 0,
        returnFocus: a = !0,
        modal: f = !0,
        visuallyHiddenDismiss: d = !1,
        closeOnFocusOut: p = !0
    } = e, {
        open: h,
        refs: v,
        nodeId: m,
        onOpenChange: E,
        events: S,
        dataRef: A,
        elements: {
            domReference: y,
            floating: x
        }
    } = t, k = S$() ? l : !0, I = yn(i), D = yn(s), O = yn(a), L = po(), z = hb(), G = typeof s == "number" && s < 0, q = R.useRef(null), B = R.useRef(null), Q = R.useRef(!1), U = R.useRef(null), H = R.useRef(!1), ee = z != null, le = y && y.getAttribute("role") === "combobox" && Mk(y) && G, oe = R.useCallback(function(ne) {
        return ne === void 0 && (ne = x), ne ? Av(ne, Lv()) : []
    }, [x]), $ = R.useCallback(ne => {
        const ae = oe(ne);
        return I.current.map(T => y && T === "reference" ? y : x && T === "floating" ? x : ae).filter(Boolean).flat()
    }, [y, x, I, oe]);
    R.useEffect(() => {
        if (r || !f) return;

        function ne(T) {
            if (T.key === "Tab") {
                At(x, Bi(ln(x))) && oe().length === 0 && !le && Bt(T);
                const de = $(),
                    Re = Ov(T);
                I.current[0] === "reference" && Re === y && (Bt(T), T.shiftKey ? ai(de[de.length - 1]) : ai(de[1])), I.current[1] === "floating" && Re === x && T.shiftKey && (Bt(T), ai(de[0]))
            }
        }
        const ae = ln(x);
        return ae.addEventListener("keydown", ne), () => {
            ae.removeEventListener("keydown", ne)
        }
    }, [r, y, x, f, I, v, le, oe, $]), R.useEffect(() => {
        if (r || !p) return;

        function ne() {
            H.current = !0, setTimeout(() => {
                H.current = !1
            })
        }

        function ae(T) {
            const de = T.relatedTarget;
            queueMicrotask(() => {
                const Re = !(At(y, de) || At(x, de) || At(de, x) || At(z?.portalNode, de) || de != null && de.hasAttribute(eu("focus-guard")) || L && (Mo(L.nodesRef.current, m).find(me => {
                    var Ae, Se;
                    return At((Ae = me.context) == null ? void 0 : Ae.elements.floating, de) || At((Se = me.context) == null ? void 0 : Se.elements.domReference, de)
                }) || w$(L.nodesRef.current, m).find(me => {
                    var Ae, Se;
                    return ((Ae = me.context) == null ? void 0 : Ae.elements.floating) === de || ((Se = me.context) == null ? void 0 : Se.elements.domReference) === de
                })));
                de && Re && !H.current && de !== U.current && (Q.current = !0, E(!1, T))
            })
        }
        if (x && Xl(y)) return y.addEventListener("focusout", ae), y.addEventListener("pointerdown", ne), !f && x.addEventListener("focusout", ae), () => {
            y.removeEventListener("focusout", ae), y.removeEventListener("pointerdown", ne), !f && x.removeEventListener("focusout", ae)
        }
    }, [r, y, x, f, m, L, z, E, p]), R.useEffect(() => {
        var ne;
        if (r) return;
        const ae = Array.from((z == null || (ne = z.portalNode) == null ? void 0 : ne.querySelectorAll("[" + eu("portal") + "]")) || []);
        if (x) {
            const T = [x, ...ae, q.current, B.current, I.current.includes("reference") || le ? y : null].filter(Re => Re != null),
                de = f ? Ex(T, k, !k) : Ex(T);
            return () => {
                de()
            }
        }
    }, [r, y, x, f, I, z, le, k]), Qe(() => {
        if (r || !x) return;
        const ne = ln(x),
            ae = Bi(ne);
        queueMicrotask(() => {
            const T = $(x),
                de = D.current,
                Re = (typeof de == "number" ? T[de] : de.current) || x,
                me = At(x, ae);
            !G && !me && h && ai(Re, {
                preventScroll: Re === x
            })
        })
    }, [r, h, x, G, $, D]), Qe(() => {
        if (r || !x) return;
        let ne = !1;
        const ae = ln(x),
            T = Bi(ae),
            de = A.current;
        U.current = T;

        function Re(me) {
            if (me.type === "escapeKey" && v.domReference.current && (U.current = v.domReference.current), ["referencePress", "escapeKey"].includes(me.type)) return;
            const Ae = me.data.returnFocus;
            typeof Ae == "object" ? (Q.current = !1, ne = Ae.preventScroll) : Q.current = !Ae
        }
        return S.on("dismiss", Re), () => {
            S.off("dismiss", Re);
            const me = Bi(ae);
            (At(x, me) || L && Mo(L.nodesRef.current, m).some(Se => {
                var Me;
                return At((Me = Se.context) == null ? void 0 : Me.elements.floating, me)
            }) || de.openEvent && ["click", "mousedown"].includes(de.openEvent.type)) && v.domReference.current && (U.current = v.domReference.current), O.current && Xl(U.current) && !Q.current && ai(U.current, {
                cancelPrevious: !1,
                preventScroll: ne
            })
        }
    }, [r, x, O, A, v, S, L, m]), Qe(() => {
        if (!(r || !z)) return z.setFocusManagerState({
            modal: f,
            closeOnFocusOut: p,
            open: h,
            onOpenChange: E,
            refs: v
        }), () => {
            z.setFocusManagerState(null)
        }
    }, [r, z, f, h, E, v, p]), Qe(() => {
        if (!r && x && typeof MutationObserver == "function" && !G) {
            const ne = () => {
                const T = x.getAttribute("tabindex");
                I.current.includes("floating") || Bi(ln(x)) !== v.domReference.current && oe().length === 0 ? T !== "0" && x.setAttribute("tabindex", "0") : T !== "-1" && x.setAttribute("tabindex", "-1")
            };
            ne();
            const ae = new MutationObserver(ne);
            return ae.observe(x, {
                childList: !0,
                subtree: !0,
                attributes: !0
            }), () => {
                ae.disconnect()
            }
        }
    }, [r, x, v, I, oe, G]);

    function Z(ne) {
        return r || !d || !f ? null : R.createElement(I$, {
            ref: ne === "start" ? q : B,
            onClick: ae => E(!1, ae.nativeEvent)
        }, typeof d == "string" ? d : "Dismiss")
    }
    const _ = !r && k && !le && (ee || f);
    return R.createElement(R.Fragment, null, _ && R.createElement(rf, {
        "data-type": "inside",
        ref: z?.beforeInsideRef,
        onFocus: ne => {
            if (f) {
                const T = $();
                ai(i[0] === "reference" ? T[0] : T[T.length - 1])
            } else if (z != null && z.preserveTabOrder && z.portalNode)
                if (Q.current = !1, is(ne, z.portalNode)) {
                    const T = cb() || y;
                    T?.focus()
                } else {
                    var ae;
                    (ae = z.beforeOutsideRef.current) == null || ae.focus()
                }
        }
    }), !le && Z("start"), n, Z("end"), _ && R.createElement(rf, {
        "data-type": "inside",
        ref: z?.afterInsideRef,
        onFocus: ne => {
            if (f) ai($()[0]);
            else if (z != null && z.preserveTabOrder && z.portalNode)
                if (p && (Q.current = !0), is(ne, z.portalNode)) {
                    const T = fb() || y;
                    T?.focus()
                } else {
                    var ae;
                    (ae = z.afterOutsideRef.current) == null || ae.focus()
                }
        }
    }))
}
const xh = new Set,
    R$ = R.forwardRef(function(t, n) {
        let {
            lockScroll: r = !1,
            ...i
        } = t;
        const l = Fs();
        return Qe(() => {
            if (!r) return;
            xh.add(l);
            const s = /iP(hone|ad|od)|iOS/.test(_v()),
                a = document.body.style,
                d = Math.round(document.documentElement.getBoundingClientRect().left) + document.documentElement.scrollLeft ? "paddingLeft" : "paddingRight",
                p = window.innerWidth - document.documentElement.clientWidth,
                h = a.left ? parseFloat(a.left) : window.pageXOffset,
                v = a.top ? parseFloat(a.top) : window.pageYOffset;
            if (a.overflow = "hidden", p && (a[d] = p + "px"), s) {
                var m, E;
                const S = ((m = window.visualViewport) == null ? void 0 : m.offsetLeft) || 0,
                    A = ((E = window.visualViewport) == null ? void 0 : E.offsetTop) || 0;
                Object.assign(a, {
                    position: "fixed",
                    top: -(v - Math.floor(A)) + "px",
                    left: -(h - Math.floor(S)) + "px",
                    right: "0"
                })
            }
            return () => {
                xh.delete(l), xh.size === 0 && (Object.assign(a, {
                    overflow: "",
                    [d]: ""
                }), s && (Object.assign(a, {
                    position: "",
                    top: "",
                    left: "",
                    right: ""
                }), window.scrollTo(h, v)))
            }
        }, [l, r]), R.createElement("div", Is({
            ref: n
        }, i, {
            style: {
                position: "fixed",
                overflow: "auto",
                top: 0,
                right: 0,
                bottom: 0,
                left: 0,
                ...i.style
            }
        }))
    });

function kx(e) {
    return Xl(e.target) && e.target.tagName === "BUTTON"
}

function bx(e) {
    return Mk(e)
}

function P$(e, t) {
    t === void 0 && (t = {});
    const {
        open: n,
        onOpenChange: r,
        dataRef: i,
        elements: {
            domReference: l
        }
    } = e, {
        enabled: s = !0,
        event: a = "click",
        toggle: f = !0,
        ignoreMouse: d = !1,
        keyboardHandlers: p = !0
    } = t, h = R.useRef(), v = R.useRef(!1);
    return R.useMemo(() => s ? {
        reference: {
            onPointerDown(m) {
                h.current = m.pointerType
            },
            onMouseDown(m) {
                m.button === 0 && (Yc(h.current, !0) && d || a !== "click" && (n && f && (!i.current.openEvent || i.current.openEvent.type === "mousedown") ? r(!1, m.nativeEvent) : (m.preventDefault(), r(!0, m.nativeEvent))))
            },
            onClick(m) {
                if (a === "mousedown" && h.current) {
                    h.current = void 0;
                    return
                }
                Yc(h.current, !0) && d || (n && f && (!i.current.openEvent || i.current.openEvent.type === "click") ? r(!1, m.nativeEvent) : r(!0, m.nativeEvent))
            },
            onKeyDown(m) {
                h.current = void 0, !(m.defaultPrevented || !p || kx(m)) && (m.key === " " && !bx(l) && (m.preventDefault(), v.current = !0), m.key === "Enter" && r(!(n && f), m.nativeEvent))
            },
            onKeyUp(m) {
                m.defaultPrevented || !p || kx(m) || bx(l) || m.key === " " && v.current && (v.current = !1, r(!(n && f), m.nativeEvent))
            }
        }
    } : {}, [s, i, a, d, p, l, f, n, r])
}
const A$ = TS["useInsertionEffect".toString()],
    D$ = A$ || (e => e());

function no(e) {
    const t = R.useRef(() => {});
    return D$(() => {
        t.current = e
    }), R.useCallback(function() {
        for (var n = arguments.length, r = new Array(n), i = 0; i < n; i++) r[i] = arguments[i];
        return t.current == null ? void 0 : t.current(...r)
    }, [])
}
const N$ = {
        pointerdown: "onPointerDown",
        mousedown: "onMouseDown",
        click: "onClick"
    },
    L$ = {
        pointerdown: "onPointerDownCapture",
        mousedown: "onMouseDownCapture",
        click: "onClickCapture"
    },
    M$ = e => {
        var t, n;
        return {
            escapeKeyBubbles: typeof e == "boolean" ? e : (t = e?.escapeKey) != null ? t : !1,
            outsidePressBubbles: typeof e == "boolean" ? e : (n = e?.outsidePress) != null ? n : !0
        }
    };

function F$(e, t) {
    t === void 0 && (t = {});
    const {
        open: n,
        onOpenChange: r,
        events: i,
        nodeId: l,
        elements: {
            reference: s,
            domReference: a,
            floating: f
        },
        dataRef: d
    } = e, {
        enabled: p = !0,
        escapeKey: h = !0,
        outsidePress: v = !0,
        outsidePressEvent: m = "pointerdown",
        referencePress: E = !1,
        referencePressEvent: S = "pointerdown",
        ancestorScroll: A = !1,
        bubbles: y
    } = t, x = po(), k = Ko() != null, I = no(typeof v == "function" ? v : () => !1), D = typeof v == "function" ? I : v, O = R.useRef(!1), {
        escapeKeyBubbles: L,
        outsidePressBubbles: z
    } = M$(y), G = no(B => {
        if (!n || !p || !h || B.key !== "Escape") return;
        const Q = x ? Mo(x.nodesRef.current, l) : [];
        if (!L && (B.stopPropagation(), Q.length > 0)) {
            let U = !0;
            if (Q.forEach(H => {
                    var ee;
                    if ((ee = H.context) != null && ee.open && !H.context.dataRef.current.__escapeKeyBubbles) {
                        U = !1;
                        return
                    }
                }), !U) return
        }
        i.emit("dismiss", {
            type: "escapeKey",
            data: {
                returnFocus: {
                    preventScroll: !1
                }
            }
        }), r(!1, tz(B) ? B.nativeEvent : B)
    }), q = no(B => {
        const Q = O.current;
        if (O.current = !1, Q || typeof D == "function" && !D(B)) return;
        const U = Ov(B),
            H = "[" + eu("inert") + "]",
            ee = ln(f).querySelectorAll(H);
        let le = mn(U) ? U : null;
        for (; le && !Y4(le);) {
            const Z = Z4(le);
            if (Z === ln(f).body || !mn(Z)) break;
            le = Z
        }
        if (ee.length && mn(U) && !nz(U) && !At(U, f) && Array.from(ee).every(Z => !At(le, Z))) return;
        if (Xl(U) && f) {
            const Z = U.clientWidth > 0 && U.scrollWidth > U.clientWidth,
                _ = U.clientHeight > 0 && U.scrollHeight > U.clientHeight;
            let ne = _ && B.offsetX > U.clientWidth;
            if (_ && X4(U).direction === "rtl" && (ne = B.offsetX <= U.offsetWidth - U.clientWidth), ne || Z && B.offsetY > U.clientHeight) return
        }
        const oe = x && Mo(x.nodesRef.current, l).some(Z => {
            var _;
            return ph(B, (_ = Z.context) == null ? void 0 : _.elements.floating)
        });
        if (ph(B, f) || ph(B, a) || oe) return;
        const $ = x ? Mo(x.nodesRef.current, l) : [];
        if ($.length > 0) {
            let Z = !0;
            if ($.forEach(_ => {
                    var ne;
                    if ((ne = _.context) != null && ne.open && !_.context.dataRef.current.__outsidePressBubbles) {
                        Z = !1;
                        return
                    }
                }), !Z) return
        }
        i.emit("dismiss", {
            type: "outsidePress",
            data: {
                returnFocus: k ? {
                    preventScroll: !0
                } : Dk(B) || Nk(B)
            }
        }), r(!1, B)
    });
    return R.useEffect(() => {
        if (!n || !p) return;
        d.current.__escapeKeyBubbles = L, d.current.__outsidePressBubbles = z;

        function B(H) {
            r(!1, H)
        }
        const Q = ln(f);
        h && Q.addEventListener("keydown", G), D && Q.addEventListener(m, q);
        let U = [];
        return A && (mn(a) && (U = to(a)), mn(f) && (U = U.concat(to(f))), !mn(s) && s && s.contextElement && (U = U.concat(to(s.contextElement)))), U = U.filter(H => {
            var ee;
            return H !== ((ee = Q.defaultView) == null ? void 0 : ee.visualViewport)
        }), U.forEach(H => {
            H.addEventListener("scroll", B, {
                passive: !0
            })
        }), () => {
            h && Q.removeEventListener("keydown", G), D && Q.removeEventListener(m, q), U.forEach(H => {
                H.removeEventListener("scroll", B)
            })
        }
    }, [d, f, a, s, h, D, m, n, r, A, p, L, z, G, q]), R.useEffect(() => {
        O.current = !1
    }, [D, m]), R.useMemo(() => p ? {
        reference: {
            onKeyDown: G,
            [N$[S]]: B => {
                E && (i.emit("dismiss", {
                    type: "referencePress",
                    data: {
                        returnFocus: !1
                    }
                }), r(!1, B.nativeEvent))
            }
        },
        floating: {
            onKeyDown: G,
            [L$[m]]: () => {
                O.current = !0
            }
        }
    } : {}, [p, i, E, m, S, r, G])
}

function gb(e) {
    var t;
    e === void 0 && (e = {});
    const {
        open: n = !1,
        onOpenChange: r,
        nodeId: i
    } = e, [l, s] = R.useState(null), a = ((t = e.elements) == null ? void 0 : t.reference) || l, f = jz(e), d = po(), p = no((I, D) => {
        I && (v.current.openEvent = D), r?.(I, D)
    }), h = R.useRef(null), v = R.useRef({}), m = R.useState(() => ob())[0], E = Fs(), S = R.useCallback(I => {
        const D = mn(I) ? {
            getBoundingClientRect: () => I.getBoundingClientRect(),
            contextElement: I
        } : I;
        f.refs.setReference(D)
    }, [f.refs]), A = R.useCallback(I => {
        (mn(I) || I === null) && (h.current = I, s(I)), (mn(f.refs.reference.current) || f.refs.reference.current === null || I !== null && !mn(I)) && f.refs.setReference(I)
    }, [f.refs]), y = R.useMemo(() => ({
        ...f.refs,
        setReference: A,
        setPositionReference: S,
        domReference: h
    }), [f.refs, A, S]), x = R.useMemo(() => ({
        ...f.elements,
        domReference: a
    }), [f.elements, a]), k = R.useMemo(() => ({
        ...f,
        refs: y,
        elements: x,
        dataRef: v,
        nodeId: i,
        floatingId: E,
        events: m,
        open: n,
        onOpenChange: p
    }), [f, i, E, m, n, p, y, x]);
    return Qe(() => {
        const I = d?.nodesRef.current.find(D => D.id === i);
        I && (I.context = k)
    }), R.useMemo(() => ({
        ...f,
        context: k,
        refs: y,
        elements: x
    }), [f, y, x, k])
}

function Sh(e, t, n) {
    const r = new Map;
    return {
        ...n === "floating" && {
            tabIndex: -1
        },
        ...e,
        ...t.map(i => i ? i[n] : null).concat(e).reduce((i, l) => (l && Object.entries(l).forEach(s => {
            let [a, f] = s;
            if (a.indexOf("on") === 0) {
                if (r.has(a) || r.set(a, []), typeof f == "function") {
                    var d;
                    (d = r.get(a)) == null || d.push(f), i[a] = function() {
                        for (var p, h = arguments.length, v = new Array(h), m = 0; m < h; m++) v[m] = arguments[m];
                        return (p = r.get(a)) == null ? void 0 : p.map(E => E(...v)).find(E => E !== void 0)
                    }
                }
            } else i[a] = f
        }), i), {})
    }
}

function z$(e) {
    e === void 0 && (e = []);
    const t = e,
        n = R.useCallback(l => Sh(l, e, "reference"), t),
        r = R.useCallback(l => Sh(l, e, "floating"), t),
        i = R.useCallback(l => Sh(l, e, "item"), e.map(l => l?.item));
    return R.useMemo(() => ({
        getReferenceProps: n,
        getFloatingProps: r,
        getItemProps: i
    }), [n, r, i])
}
let _x = !1;

function nd(e, t, n) {
    switch (e) {
        case "vertical":
            return t;
        case "horizontal":
            return n;
        default:
            return t || n
    }
}

function Ox(e, t) {
    return nd(t, e === Nv || e === td, e === Jl || e === Ms)
}

function Eh(e, t, n) {
    return nd(t, e === td, n ? e === Jl : e === Ms) || e === "Enter" || e == " " || e === ""
}

function $$(e, t, n) {
    return nd(t, n ? e === Jl : e === Ms, e === td)
}

function Ix(e, t, n) {
    return nd(t, n ? e === Ms : e === Jl, e === Nv)
}

function B$(e, t) {
    const {
        open: n,
        onOpenChange: r,
        refs: i,
        elements: {
            domReference: l,
            floating: s
        }
    } = e, {
        listRef: a,
        activeIndex: f,
        onNavigate: d = () => {},
        enabled: p = !0,
        selectedIndex: h = null,
        allowEscape: v = !1,
        loop: m = !1,
        nested: E = !1,
        rtl: S = !1,
        virtual: A = !1,
        focusItemOnOpen: y = "auto",
        focusItemOnHover: x = !0,
        openOnArrowKeyDown: k = !0,
        disabledIndices: I = void 0,
        orientation: D = "vertical",
        cols: O = 1,
        scrollItemIntoView: L = !0,
        virtualItemRef: z
    } = t, G = Ko(), q = po(), B = no(d), Q = R.useRef(y), U = R.useRef(h ?? -1), H = R.useRef(null), ee = R.useRef(!0), le = R.useRef(B), oe = R.useRef(!!s), $ = R.useRef(!1), Z = R.useRef(!1), _ = yn(I), ne = yn(n), ae = yn(L), [T, de] = R.useState(), [Re, me] = R.useState(), Ae = no(function(Ie, Be, Fe) {
        Fe === void 0 && (Fe = !1);
        const qe = Ie.current[Be.current];
        qe && (A ? (de(qe.id), q?.events.emit("virtualfocus", qe), z && (z.current = qe)) : ai(qe, {
            preventScroll: !0,
            sync: ez() && Lk() ? _x || $.current : !1
        }), requestAnimationFrame(() => {
            const yt = ae.current;
            yt && qe && (Fe || !ee.current) && (qe.scrollIntoView == null || qe.scrollIntoView(typeof yt == "boolean" ? {
                block: "nearest",
                inline: "nearest"
            } : yt))
        }))
    });
    Qe(() => {
        document.createElement("div").focus({
            get preventScroll() {
                return _x = !0, !1
            }
        })
    }, []), Qe(() => {
        p && (n && s ? Q.current && h != null && (Z.current = !0, B(h)) : oe.current && (U.current = -1, le.current(null)))
    }, [p, n, s, h, B]), Qe(() => {
        if (p && n && s)
            if (f == null) {
                if ($.current = !1, h != null) return;
                if (oe.current && (U.current = -1, Ae(a, U)), !oe.current && Q.current && (H.current != null || Q.current === !0 && H.current == null)) {
                    let Ie = 0;
                    const Be = () => {
                        a.current[0] == null ? (Ie < 2 && (Ie ? requestAnimationFrame : queueMicrotask)(Be), Ie++) : (U.current = H.current == null || Eh(H.current, D, S) || E ? mh(a, _.current) : yx(a, _.current), H.current = null, B(U.current))
                    };
                    Be()
                }
            } else rs(a, f) || (U.current = f, Ae(a, U, Z.current), Z.current = !1)
    }, [p, n, s, f, h, E, a, D, S, B, Ae, _]), Qe(() => {
        var Ie, Be;
        if (!p || s || !q || A || !oe.current) return;
        const Fe = q.nodesRef.current,
            qe = (Ie = Fe.find(he => he.id === G)) == null || (Be = Ie.context) == null ? void 0 : Be.elements.floating,
            yt = Bi(ln(s)),
            Gn = Fe.some(he => he.context && At(he.context.elements.floating, yt));
        qe && !Gn && ee.current && qe.focus({
            preventScroll: !0
        })
    }, [p, s, q, G, A]), Qe(() => {
        if (!p || !q || !A || G) return;

        function Ie(Be) {
            me(Be.id), z && (z.current = Be)
        }
        return q.events.on("virtualfocus", Ie), () => {
            q.events.off("virtualfocus", Ie)
        }
    }, [p, q, A, G, z]), Qe(() => {
        le.current = B, oe.current = !!s
    }), Qe(() => {
        n || (H.current = null)
    }, [n]);
    const Se = f != null,
        Me = R.useMemo(() => {
            function Ie(Fe) {
                if (!n) return;
                const qe = a.current.indexOf(Fe);
                qe !== -1 && B(qe)
            }
            return {
                onFocus(Fe) {
                    let {
                        currentTarget: qe
                    } = Fe;
                    Ie(qe)
                },
                onClick: Fe => {
                    let {
                        currentTarget: qe
                    } = Fe;
                    return qe.focus({
                        preventScroll: !0
                    })
                },
                ...x && {
                    onMouseMove(Fe) {
                        let {
                            currentTarget: qe
                        } = Fe;
                        Ie(qe)
                    },
                    onPointerLeave(Fe) {
                        let {
                            pointerType: qe
                        } = Fe;
                        !ee.current || qe === "touch" || (U.current = -1, Ae(a, U), B(null), A || ai(i.floating.current, {
                            preventScroll: !0
                        }))
                    }
                }
            }
        }, [n, i, Ae, x, a, B, A]);
    return R.useMemo(() => {
        if (!p) return {};
        const Ie = _.current;

        function Be(he) {
            if (ee.current = !1, $.current = !0, !ne.current && he.currentTarget === i.floating.current) return;
            if (E && Ix(he.key, D, S)) {
                Bt(he), r(!1, he.nativeEvent), Xl(l) && !A && l.focus();
                return
            }
            const ct = U.current,
                Mt = mh(a, Ie),
                Cn = yx(a, Ie);
            if (he.key === "Home" && (Bt(he), U.current = Mt, B(U.current)), he.key === "End" && (Bt(he), U.current = Cn, B(U.current)), !(O > 1 && (U.current = s$(a, {
                    event: he,
                    orientation: D,
                    loop: m,
                    cols: O,
                    disabledIndices: Ie,
                    minIndex: Mt,
                    maxIndex: Cn,
                    prevIndex: U.current,
                    stopEvent: !0
                }), B(U.current), D === "both")) && Ox(he.key, D)) {
                if (Bt(he), n && !A && Bi(he.currentTarget.ownerDocument) === he.currentTarget) {
                    U.current = Eh(he.key, D, S) ? Mt : Cn, B(U.current);
                    return
                }
                Eh(he.key, D, S) ? m ? U.current = ct >= Cn ? v && ct !== a.current.length ? -1 : Mt : Qt(a, {
                    startingIndex: ct,
                    disabledIndices: Ie
                }) : U.current = Math.min(Cn, Qt(a, {
                    startingIndex: ct,
                    disabledIndices: Ie
                })) : m ? U.current = ct <= Mt ? v && ct !== -1 ? a.current.length : Cn : Qt(a, {
                    startingIndex: ct,
                    decrement: !0,
                    disabledIndices: Ie
                }) : U.current = Math.max(Mt, Qt(a, {
                    startingIndex: ct,
                    decrement: !0,
                    disabledIndices: Ie
                })), rs(a, U.current) ? B(null) : B(U.current)
            }
        }

        function Fe(he) {
            y === "auto" && Dk(he.nativeEvent) && (Q.current = !0)
        }

        function qe(he) {
            Q.current = y, y === "auto" && Nk(he.nativeEvent) && (Q.current = !0)
        }
        const yt = A && n && Se && {
                "aria-activedescendant": Re || T
            },
            Gn = a.current.find(he => he?.id === T);
        return {
            reference: {
                ...yt,
                onKeyDown(he) {
                    ee.current = !1;
                    const ct = he.key.indexOf("Arrow") === 0,
                        Mt = $$(he.key, D, S),
                        Cn = Ix(he.key, D, S),
                        kn = Ox(he.key, D),
                        jt = (E ? Mt : kn) || he.key === "Enter" || he.key.trim() === "";
                    if (A && n) {
                        const Pr = q?.nodesRef.current.find(V => V.parentId == null),
                            qn = q && Pr ? x$(q.nodesRef.current, Pr.id) : null;
                        if (ct && qn && z) {
                            const V = new KeyboardEvent("keydown", {
                                key: he.key,
                                bubbles: !0
                            });
                            if (Mt || Cn) {
                                var Rr, Yr;
                                const re = ((Rr = qn.context) == null ? void 0 : Rr.elements.domReference) === he.currentTarget,
                                    pe = Cn && !re ? (Yr = qn.context) == null ? void 0 : Yr.elements.domReference : Mt ? Gn : null;
                                pe && (Bt(he), pe.dispatchEvent(V), me(void 0))
                            }
                            if (kn && qn.context && qn.context.open && qn.parentId && he.currentTarget !== qn.context.elements.domReference) {
                                var Yo;
                                Bt(he), (Yo = qn.context.elements.domReference) == null || Yo.dispatchEvent(V);
                                return
                            }
                        }
                        return Be(he)
                    }
                    if (!(!n && !k && ct)) {
                        if (jt && (H.current = E && kn ? null : he.key), E) {
                            Mt && (Bt(he), n ? (U.current = mh(a, Ie), B(U.current)) : r(!0, he.nativeEvent));
                            return
                        }
                        kn && (h != null && (U.current = h), Bt(he), !n && k ? r(!0, he.nativeEvent) : Be(he), n && B(U.current))
                    }
                },
                onFocus() {
                    n && B(null)
                },
                onPointerDown: qe,
                onMouseDown: Fe,
                onClick: Fe
            },
            floating: {
                "aria-orientation": D === "both" ? void 0 : D,
                ...yt,
                onKeyDown: Be,
                onPointerMove() {
                    ee.current = !0
                }
            },
            item: Me
        }
    }, [l, i, T, Re, _, ne, a, p, D, S, A, n, Se, E, h, k, v, O, m, y, B, r, Me, q, z])
}

function U$(e, t) {
    t === void 0 && (t = {});
    const {
        open: n,
        floatingId: r
    } = e, {
        enabled: i = !0,
        role: l = "dialog"
    } = t, s = Fs();
    return R.useMemo(() => {
        const a = {
            id: r,
            role: l
        };
        return i ? l === "tooltip" ? {
            reference: {
                "aria-describedby": n ? r : void 0
            },
            floating: a
        } : {
            reference: {
                "aria-expanded": n ? "true" : "false",
                "aria-haspopup": l === "alertdialog" ? "dialog" : l,
                "aria-controls": n ? r : void 0,
                ...l === "listbox" && {
                    role: "combobox"
                },
                ...l === "menu" && {
                    id: s
                }
            },
            floating: {
                ...a,
                ...l === "menu" && {
                    "aria-labelledby": s
                }
            }
        } : {}
    }, [i, l, n, r, s])
}
const Tx = e => e.replace(/[A-Z]+(?![a-z])|[A-Z]/g, (t, n) => (n ? "-" : "") + t.toLowerCase());

function gl(e, t) {
    return typeof e == "function" ? e(t) : e
}

function H$(e, t) {
    const [n, r] = R.useState(e);
    return e && !n && r(!0), R.useEffect(() => {
        if (!e) {
            const i = setTimeout(() => r(!1), t);
            return () => clearTimeout(i)
        }
    }, [e, t]), n
}

function j$(e, t) {
    t === void 0 && (t = {});
    const {
        open: n,
        elements: {
            floating: r
        }
    } = e, {
        duration: i = 250
    } = t, s = (typeof i == "number" ? i : i.close) || 0, [a, f] = R.useState(!1), [d, p] = R.useState("unmounted"), h = H$(n, s);
    return Qe(() => {
        a && !h && p("unmounted")
    }, [a, h]), Qe(() => {
        if (r)
            if (n) {
                p("initial");
                const v = requestAnimationFrame(() => {
                    p("open")
                });
                return () => {
                    cancelAnimationFrame(v)
                }
            } else f(!0), p("close")
    }, [n, r]), {
        isMounted: h,
        status: d
    }
}

function mb(e, t) {
    t === void 0 && (t = {});
    const {
        initial: n = {
            opacity: 0
        },
        open: r,
        close: i,
        common: l,
        duration: s = 250
    } = t, a = e.placement, f = a.split("-")[0], d = R.useMemo(() => ({
        side: f,
        placement: a
    }), [f, a]), p = typeof s == "number", h = (p ? s : s.open) || 0, v = (p ? s : s.close) || 0, [m, E] = R.useState(() => ({
        ...gl(l, d),
        ...gl(n, d)
    })), {
        isMounted: S,
        status: A
    } = j$(e, {
        duration: s
    }), y = yn(n), x = yn(r), k = yn(i), I = yn(l);
    return Qe(() => {
        const D = gl(y.current, d),
            O = gl(k.current, d),
            L = gl(I.current, d),
            z = gl(x.current, d) || Object.keys(D).reduce((G, q) => (G[q] = "", G), {});
        if (A === "initial" && E(G => ({
                transitionProperty: G.transitionProperty,
                ...L,
                ...D
            })), A === "open" && E({
                transitionProperty: Object.keys(z).map(Tx).join(","),
                transitionDuration: h + "ms",
                ...L,
                ...z
            }), A === "close") {
            const G = O || D;
            E({
                transitionProperty: Object.keys(G).map(Tx).join(","),
                transitionDuration: v + "ms",
                ...L,
                ...G
            })
        }
    }, [v, k, y, x, I, h, A, d]), {
        isMounted: S,
        styles: m
    }
}

function W$(e, t) {
    var n;
    const {
        open: r,
        dataRef: i
    } = e, {
        listRef: l,
        activeIndex: s,
        onMatch: a,
        onTypingChange: f,
        enabled: d = !0,
        findMatch: p = null,
        resetMs: h = 750,
        ignoreKeys: v = [],
        selectedIndex: m = null
    } = t, E = R.useRef(), S = R.useRef(""), A = R.useRef((n = m ?? s) != null ? n : -1), y = R.useRef(null), x = no(a), k = no(f), I = yn(p), D = yn(v);
    return Qe(() => {
        r && (clearTimeout(E.current), y.current = null, S.current = "")
    }, [r]), Qe(() => {
        if (r && S.current === "") {
            var O;
            A.current = (O = m ?? s) != null ? O : -1
        }
    }, [r, m, s]), R.useMemo(() => {
        if (!d) return {};

        function O(G) {
            G ? i.current.typing || (i.current.typing = G, k(G)) : i.current.typing && (i.current.typing = G, k(G))
        }

        function L(G, q, B) {
            const Q = I.current ? I.current(q, B) : q.find(U => U?.toLocaleLowerCase().indexOf(B.toLocaleLowerCase()) === 0);
            return Q ? G.indexOf(Q) : -1
        }

        function z(G) {
            const q = l.current;
            if (S.current.length > 0 && S.current[0] !== " " && (L(q, q, S.current) === -1 ? O(!1) : G.key === " " && Bt(G)), q == null || D.current.includes(G.key) || G.key.length !== 1 || G.ctrlKey || G.metaKey || G.altKey) return;
            r && G.key !== " " && (Bt(G), O(!0)), q.every(H => {
                var ee, le;
                return H ? ((ee = H[0]) == null ? void 0 : ee.toLocaleLowerCase()) !== ((le = H[1]) == null ? void 0 : le.toLocaleLowerCase()) : !0
            }) && S.current === G.key && (S.current = "", A.current = y.current), S.current += G.key, clearTimeout(E.current), E.current = setTimeout(() => {
                S.current = "", A.current = y.current, O(!1)
            }, h);
            const Q = A.current,
                U = L(q, [...q.slice((Q || 0) + 1), ...q.slice(0, (Q || 0) + 1)], S.current);
            U !== -1 ? (x(U), y.current = U) : G.key !== " " && (S.current = "", O(!1))
        }
        return {
            reference: {
                onKeyDown: z
            },
            floating: {
                onKeyDown: z,
                onKeyUp(G) {
                    G.key === " " && O(!1)
                }
            }
        }
    }, [d, r, i, l, h, D, I, x, k])
}

function Rx(e, t) {
    const [n, r] = e;
    let i = !1;
    const l = t.length;
    for (let s = 0, a = l - 1; s < l; a = s++) {
        const [f, d] = t[s] || [0, 0], [p, h] = t[a] || [0, 0];
        d >= r != h >= r && n <= (p - f) * (r - d) / (h - d) + f && (i = !i)
    }
    return i
}

function V$(e, t) {
    return e[0] >= t.x && e[0] <= t.x + t.width && e[1] >= t.y && e[1] <= t.y + t.height
}

function G$(e) {
    e === void 0 && (e = {});
    const {
        buffer: t = .5,
        blockPointerEvents: n = !1,
        requireIntent: r = !0
    } = e;
    let i, l = !1,
        s = null,
        a = null,
        f = performance.now();

    function d(h, v) {
        const m = performance.now(),
            E = m - f;
        if (s === null || a === null || E === 0) return s = h, a = v, f = m, null;
        const S = h - s,
            A = v - a,
            x = Math.sqrt(S * S + A * A) / E;
        return s = h, a = v, f = m, x
    }
    const p = h => {
        let {
            x: v,
            y: m,
            placement: E,
            elements: S,
            onClose: A,
            nodeId: y,
            tree: x
        } = h;
        return function(I) {
            function D() {
                clearTimeout(i), A()
            }
            if (clearTimeout(i), !S.domReference || !S.floating || E == null || v == null || m == null) return;
            const {
                clientX: O,
                clientY: L
            } = I, z = [O, L], G = Ov(I), q = I.type === "mouseleave", B = At(S.floating, G), Q = At(S.domReference, G), U = S.domReference.getBoundingClientRect(), H = S.floating.getBoundingClientRect(), ee = E.split("-")[0], le = v > H.right - H.width / 2, oe = m > H.bottom - H.height / 2, $ = V$(z, U), Z = H.width > U.width, _ = H.height > U.height, ne = (Z ? U : H).left, ae = (Z ? U : H).right, T = (_ ? U : H).top, de = (_ ? U : H).bottom;
            if (B && (l = !0, !q)) return;
            if (Q && (l = !1), Q && !q) {
                l = !0;
                return
            }
            if (q && mn(I.relatedTarget) && At(S.floating, I.relatedTarget) || x && Mo(x.nodesRef.current, y).some(Ae => {
                    let {
                        context: Se
                    } = Ae;
                    return Se?.open
                })) return;
            if (ee === "top" && m >= U.bottom - 1 || ee === "bottom" && m <= U.top + 1 || ee === "left" && v >= U.right - 1 || ee === "right" && v <= U.left + 1) return D();
            let Re = [];
            switch (ee) {
                case "top":
                    Re = [
                        [ne, U.top + 1],
                        [ne, H.bottom - 1],
                        [ae, H.bottom - 1],
                        [ae, U.top + 1]
                    ];
                    break;
                case "bottom":
                    Re = [
                        [ne, H.top + 1],
                        [ne, U.bottom - 1],
                        [ae, U.bottom - 1],
                        [ae, H.top + 1]
                    ];
                    break;
                case "left":
                    Re = [
                        [H.right - 1, de],
                        [H.right - 1, T],
                        [U.left + 1, T],
                        [U.left + 1, de]
                    ];
                    break;
                case "right":
                    Re = [
                        [U.right - 1, de],
                        [U.right - 1, T],
                        [H.left + 1, T],
                        [H.left + 1, de]
                    ];
                    break
            }

            function me(Ae) {
                let [Se, Me] = Ae;
                switch (ee) {
                    case "top": {
                        const Ie = [Z ? Se + t / 2 : le ? Se + t * 4 : Se - t * 4, Me + t + 1],
                            Be = [Z ? Se - t / 2 : le ? Se + t * 4 : Se - t * 4, Me + t + 1],
                            Fe = [
                                [H.left, le || Z ? H.bottom - t : H.top],
                                [H.right, le ? Z ? H.bottom - t : H.top : H.bottom - t]
                            ];
                        return [Ie, Be, ...Fe]
                    }
                    case "bottom": {
                        const Ie = [Z ? Se + t / 2 : le ? Se + t * 4 : Se - t * 4, Me - t],
                            Be = [Z ? Se - t / 2 : le ? Se + t * 4 : Se - t * 4, Me - t],
                            Fe = [
                                [H.left, le || Z ? H.top + t : H.bottom],
                                [H.right, le ? Z ? H.top + t : H.bottom : H.top + t]
                            ];
                        return [Ie, Be, ...Fe]
                    }
                    case "left": {
                        const Ie = [Se + t + 1, _ ? Me + t / 2 : oe ? Me + t * 4 : Me - t * 4],
                            Be = [Se + t + 1, _ ? Me - t / 2 : oe ? Me + t * 4 : Me - t * 4];
                        return [...[
                            [oe || _ ? H.right - t : H.left, H.top],
                            [oe ? _ ? H.right - t : H.left : H.right - t, H.bottom]
                        ], Ie, Be]
                    }
                    case "right": {
                        const Ie = [Se - t, _ ? Me + t / 2 : oe ? Me + t * 4 : Me - t * 4],
                            Be = [Se - t, _ ? Me - t / 2 : oe ? Me + t * 4 : Me - t * 4],
                            Fe = [
                                [oe || _ ? H.left + t : H.right, H.top],
                                [oe ? _ ? H.left + t : H.right : H.left + t, H.bottom]
                            ];
                        return [Ie, Be, ...Fe]
                    }
                }
            }
            if (!Rx([O, L], Re)) {
                if (l && !$) return D();
                if (!q && r) {
                    const Ae = d(I.clientX, I.clientY);
                    if (Ae !== null && Ae < .1) return D()
                }
                Rx([O, L], me([v, m])) ? !l && r && (i = window.setTimeout(D, 40)) : D()
            }
        }
    };
    return p.__options = {
        blockPointerEvents: n
    }, p
}
const q$ = "" + new URL("lock-c26cec5d.png", import.meta.url).href,
    K$ = ({
        item: e,
        inventoryId: t,
        inventoryType: n,
        inventoryGroups: r,
        clothingItemIndex: i,
        isLockedSlot: l
    }, s) => {
        const a = xi(),
            f = lu(),
            d = R.useRef(null),
            p = R.useCallback(() => ix(e, {
                type: n,
                groups: r
            }) && ox(e, n), [e, n, r]),
            [{
                isDragging: h
            }, v] = jF(() => ({
                type: "SLOT",
                collect: I => ({
                    isDragging: I.isDragging()
                }),
                item: () => on(e, n !== Xt.SHOP) ? {
                    inventory: n,
                    item: {
                        name: e.name,
                        slot: e.slot
                    },
                    image: e?.name && `url(${Ur(e)||"none"}`
                } : null,
                canDrag: p
            }), [n, e]),
            [{
                isOver: m
            }, E] = ZF(() => ({
                accept: "SLOT",
                collect: I => ({
                    isOver: I.isOver()
                }),
                drop: I => {
                    switch (f(ns()), I.inventory) {
                        case Xt.SHOP:
                            G4(I, {
                                inventory: n,
                                item: {
                                    slot: e.slot
                                }
                            });
                            break;
                        case Xt.CRAFTING:
                            K4(I, {
                                inventory: n,
                                item: {
                                    slot: e.slot
                                }
                            });
                            break;
                        default:
                            zg(I, {
                                inventory: n,
                                item: {
                                    slot: e.slot
                                }
                            });
                            break
                    }
                },
                canDrop: I => (I.item.slot !== e.slot || I.inventory !== n) && n !== Xt.SHOP && n !== Xt.CRAFTING
            }), [n, e]);
        $r("refreshSlots", I => {
            !h && !I.items || !Array.isArray(I.items) || !I.items.find(O => O.item.slot === e.slot && O.inventory === t) || a.dispatch({
                type: "dnd-core/END_DRAG"
            })
        });
        const S = I => v(E(I)),
            A = I => {
                I.preventDefault(), !(n !== "player" || !on(e)) && f(v4({
                    item: e,
                    coords: {
                        x: I.clientX,
                        y: I.clientY
                    }
                }))
            },
            y = I => {
                f(ns()), d.current && clearTimeout(d.current), I.ctrlKey && on(e) && n !== "shop" && n !== "crafting" ? zg({
                    item: e,
                    inventory: n
                }) : I.altKey && on(e) && n === "player" && Rk(e)
            },
            x = Dv([S, s]),
            k = i !== null && l === !0;
        return we("div", {
            ref: x,
            onContextMenu: A,
            onClick: y,
            className: k ? "locked-inventory-slot" : "inventory-slot " + e.slot,
            style: {
                filter: !ix(e, {
                    type: n,
                    groups: r
                }) || !ox(e, n) ? "brightness(80%) grayscale(100%)" : void 0,
                opacity: h ? .8 : 1,
                backgroundImage: `
        url(${e?.name?Ur(e):i!==null?Ur("clothing_slot_placeholder_"+i):"none"}),
        radial-gradient(circle, rgba(255, 255, 255, 0.1) 0%, rgba(129, 129, 129, 0.1) 100%)
      `,
                backgroundSize: i !== null ? "5vh, auto" : "7vh, auto",
                boxShadow: m ? "0px 0px 8px 0px rgba(255, 255, 255, 0.2)" : ""
            },
            children: [k && W("div", {
                className: "locked-slot-wrapper",
                children: W("img", {
                    src: q$,
                    className: "locked-slot"
                })
            }), e.slot <= 5 && !e?.name && n === "player" && W("div", {
                className: "hotslot-placeholder-wrapper",
                children: W("div", {
                    className: "hotslot-placeholder",
                    children: e.slot
                })
            }), on(e) && we("div", {
                className: "item-slot-wrapper",
                onMouseEnter: () => {
                    d.current = window.setTimeout(() => {
                        f(h4({
                            item: e,
                            inventoryType: n
                        }))
                    }, 500)
                },
                onMouseLeave: () => {
                    f(ns()), d.current && (clearTimeout(d.current), d.current = null)
                },
                children: [we("div", {
                    className: n === "player" && e.slot <= 5 ? "item-hotslot-header-wrapper" : "item-slot-header-wrapper",
                    children: [n === "player" && e.slot <= 5 && W("div", {
                        className: "inventory-slot-number",
                        children: e.slot
                    }), we("div", {
                        className: n === "player" && e.slot <= 5 ? "item-slot-info-wrapper-smaller" : "item-slot-info-wrapper",
                        children: [e.weight > 0 && W("p", {
                            children: e.weight > 0 ? e.weight >= 1e3 ? `${(e.weight/1e3).toLocaleString("en-us",{minimumFractionDigits:2})}kg ` : `${e.weight.toLocaleString("en-us",{minimumFractionDigits:0})}g ` : ""
                        }), e.count > 0 && W("p", {
                            children: e.count ? e.count.toLocaleString("en-us") + "x" : ""
                        })]
                    })]
                }), we("div", {
                    children: [n === "shop" && e?.price !== void 0 && W(Bn, {
                        children: e?.currency !== "money" && e.currency !== "black_money" && e.price > 0 && e.currency ? we("div", {
                            className: "item-slot-currency-wrapper",
                            children: [W("img", {
                                src: e.currency ? Ur(e.currency) : "none",
                                alt: "item-image",
                                style: {
                                    imageRendering: "-webkit-optimize-contrast",
                                    height: "auto",
                                    width: "2vh",
                                    backfaceVisibility: "hidden",
                                    transform: "translateZ(0)"
                                }
                            }), W("p", {
                                children: e.price.toLocaleString("en-us")
                            })]
                        }) : W(Bn, {
                            children: e.price > 0 && W("div", {
                                className: "item-slot-price-wrapper",
                                style: {
                                    color: e.currency === "money" || !e.currency ? "#2ECC71" : "#E74C3C"
                                },
                                children: we("p", {
                                    children: [bt.$ || "$", e.price.toLocaleString("en-us")]
                                })
                            })
                        })
                    }), W("div", {
                        className: "inventory-slot-label-box",
                        style: {
                            background: e.durability !== void 0 ? `linear-gradient(to right,rgb(74, 222, 128, 0.5) ${e.durability}%, rgba(129, 129, 129, 0.1) ${e.durability}%)` : void 0
                        },
                        children: W("div", {
                            className: "inventory-slot-label-text",
                            children: e.metadata?.label ? e.metadata.label : tt[e.name]?.label || e.name
                        })
                    })]
                })]
            })]
        })
    },
    Xa = Ve.memo(Ve.forwardRef(K$));

function Q$(e) {
    const [t, n] = R.useState(null), r = R.useRef(null);
    return {
        ref: R.useCallback(l => {
            if (r.current && (r.current.disconnect(), r.current = null), l === null) {
                n(null);
                return
            }
            r.current = new IntersectionObserver(([s]) => {
                n(s)
            }, e), r.current.observe(l)
        }, [e?.rootMargin, e?.root, e?.threshold]),
        entry: t
    }
}
const Y$ = "" + new URL("kg_icon-12475a0b.svg", import.meta.url).href,
    X$ = () => {
        const e = Gr(f4),
            t = lu();
        return W(Bn, {
            children: W("div", {
                className: "inventory-control",
                children: W("input", {
                    className: "inventory-control-input",
                    type: "number",
                    defaultValue: e,
                    onChange: r => {
                        r.target.valueAsNumber = isNaN(r.target.valueAsNumber) || r.target.valueAsNumber < 0 ? 0 : Math.floor(r.target.valueAsNumber), t(r4(r.target.valueAsNumber))
                    },
                    min: 0
                })
            })
        })
    },
    Mu = 30,
    vb = ({
        inventory: e
    }) => {
        const t = R.useMemo(() => e.maxWeight !== void 0 ? Math.floor(Q3(e.items) * 1e3) / 1e3 : 0, [e.maxWeight, e.items]),
            [n, r] = R.useState(0),
            i = R.useRef(null),
            {
                ref: l,
                entry: s
            } = Q$({
                threshold: .5
            }),
            a = Gr(O => O.inventory.isBusy),
            [f, d] = R.useState("all"),
            p = Gr(O => O.sorting),
            h = p.tilted,
            [v, m] = R.useState(null);
        R.useEffect(() => {
            (async () => {
                try {
                    const L = await zn("getIsClothSlotLocked");
                    if (L.success) {
                        const z = typeof L.data == "string" ? JSON.parse(L.data) : L.data;
                        m(z)
                    } else console.error("Error loading locked clothing:", L.error)
                } catch (L) {
                    console.error("FetchNUI error:", L)
                }
            })()
        }, []), R.useEffect(() => {
            s && s.isIntersecting && r(O => ++O)
        }, [s]);
        const E = e.type === "player",
            S = E ? e.items.slice(0, e.items.length - 14) : e.items,
            A = R.useMemo(() => S.map(O => f === "weapon" ? O.name?.toUpperCase().startsWith("WEAPON") ? O : {
                slot: O.slot
            } : f === "all" || p?.[f]?.includes(O.name?.toLowerCase() ?? "") ? O : {
                slot: O.slot
            }), [f, S, p]),
            y = E ? e.items.slice(e.items.length - 14) : [];

            function k({ main: O }) {
              return we("div", {
                  className: "inventory-grid-header-wrapper",
                  children: [
                      W("div", {
                          className: "header-title",
                          children: O
                              ? bt.ui_title_main_inventory || "Lommer"
                              : e.type === "newdrop"
                                  ? bt.ui_title_secondary_inventory || "Bakken"
                                  : e.label
                      }),
                      // Fjernet: O && W(x, {})
                      e.maxWeight && we("div", {
                          className: "inventory-weight-header-wrapper",
                          children: [
                              W("img", {
                                  style: { width: "25px" },
                                  src: Y$
                              }),
                              we("div", {
                                  className: "weight-texts",
                                  children: [
                                      W("p", {
                                          className: "wt-curWeight",
                                          children: t / 1e3
                                      }),
                                      W("p", {
                                          className: "wt-divider",
                                          children: "/"
                                      }),
                                      W("p", {
                                          className: "wt-maxWeight",
                                          children: e.maxWeight / 1e3
                                      })
                                  ]
                              })
                          ]
                      })
                  ]
              })
          }
          
          function I() {
              return W("div", {
                  className: "player-special-slots-container",
                  children: y.map((O, L) =>
                      W(Xa, {
                          item: O,
                          inventoryType: e.type,
                          inventoryGroups: e.groups,
                          inventoryId: e.id,
                          clothingItemIndex: L,
                          isLockedSlot: v
                      }, `${e.type}-${e.id}-${O.slot}`)
                  )
              })
          }

        function D() {
            return W("div", {
                className: "hotslot-header-wrapper",
                children: we("div", {
                    className: "hotslot-header-texts",
                    children: [W("p", {
                        className: "hsh-title",
                        children: bt.ui_title_hotslots || "Hotslots"
                    }), W("p", {
                        className: "hsh-description",
                        children: bt.ui_description_hotslots || "Trykk på det tilsvarende tallet på tastaturet ditt for å bruke en plass."
                    })]
                })
            })
        }
        return W(Bn, {
            children: W("div", {
                className: "inventory-grid-wrapper " + (h ? "perspective-depth" : ""),
                style: {
                    pointerEvents: a ? "none" : "auto"
                },
                children: E ? we("div", {
                    className: "player-inventory-layout " + (h ? "perspective-depth" : ""),
                    children: [we("div", {
                        className: "clothing-control",
                        children: [W(X$, {}), W(I, {})]
                    }), we("div", {
                        className: "left-side-inventory " + (h ? "perspective-modifier" : ""),
                        children: [W(k, {
                            main: !0
                        }), W("div", {
                            className: "inventory-grid-container2",
                            ref: i,
                            children: A.slice(5, 5 + (n + 1) * Mu).map((O, L) => W(Xa, {
                                item: O,
                                ref: L === (n + 1) * Mu - 1 ? l : null,
                                inventoryType: e.type,
                                inventoryGroups: e.groups,
                                inventoryId: e.id,
                                clothingItemIndex: null,
                                isLockedSlot: null
                            }, `${e.type}-${e.id}-${O.slot}`))
                        }), W(D, {}), W("div", {
                            className: "inventory-grid-hotslots",
                            children: A.slice(0, 5).map((O, L) => W(Xa, {
                                item: O,
                                ref: L === (n + 1) * Mu - 1 ? l : null,
                                inventoryType: e.type,
                                inventoryGroups: e.groups,
                                inventoryId: e.id,
                                clothingItemIndex: null,
                                isLockedSlot: null
                            }, `${e.type}-${e.id}-${O.slot}`))
                        })]
                    })]
                }) : W(Bn, {
                    children: we("div", {
                        className: "right-side-inventory " + (h ? "perspective-modifier-reverse" : ""),
                        children: [W(k, {
                            main: !1
                        }), W("div", {
                            className: "inventory-grid-container",
                            ref: i,
                            children: S.slice(0, (n + 1) * Mu).map((O, L) => W(Xa, {
                                item: O,
                                ref: L === (n + 1) * Mu - 1 ? l : null,
                                inventoryType: e.type,
                                inventoryGroups: e.groups,
                                inventoryId: e.id,
                                clothingItemIndex: null,
                                isLockedSlot: null
                            }, `${e.type}-${e.id}-${O.slot}`))
                        })]
                    })
                })
            })
        })
    },
    Z$ = () => {
        const e = Gr(c4);
        return W(vb, {
            inventory: e
        })
    },
    J$ = () => {
        const e = Gr(xk);
        return W(vb, {
            inventory: e
        })
    },
    Px = ["http", "https", "mailto", "tel"];

function e6(e) {
    const t = (e || "").trim(),
        n = t.charAt(0);
    if (n === "#" || n === "/") return t;
    const r = t.indexOf(":");
    if (r === -1) return t;
    let i = -1;
    for (; ++i < Px.length;) {
        const l = Px[i];
        if (r === l.length && t.slice(0, l.length).toLowerCase() === l) return t
    }
    return i = t.indexOf("?"), i !== -1 && r > i || (i = t.indexOf("#"), i !== -1 && r > i) ? t : "javascript:void(0)"
}
/*!
 * Determine if an object is a Buffer
 *
 * @author   Feross Aboukhadijeh <https://feross.org>
 * @license  MIT
 */
var t6 = function(t) {
    return t != null && t.constructor != null && typeof t.constructor.isBuffer == "function" && t.constructor.isBuffer(t)
};
const yb = so(t6);

function os(e) {
    return !e || typeof e != "object" ? "" : "position" in e || "type" in e ? Ax(e.position) : "start" in e || "end" in e ? Ax(e) : "line" in e || "column" in e ? Wg(e) : ""
}

function Wg(e) {
    return Dx(e && e.line) + ":" + Dx(e && e.column)
}

function Ax(e) {
    return Wg(e && e.start) + "-" + Wg(e && e.end)
}

function Dx(e) {
    return e && typeof e == "number" ? e : 1
}
class dr extends Error {
    constructor(t, n, r) {
        const i = [null, null];
        let l = {
            start: {
                line: null,
                column: null
            },
            end: {
                line: null,
                column: null
            }
        };
        if (super(), typeof n == "string" && (r = n, n = void 0), typeof r == "string") {
            const s = r.indexOf(":");
            s === -1 ? i[1] = r : (i[0] = r.slice(0, s), i[1] = r.slice(s + 1))
        }
        n && ("type" in n || "position" in n ? n.position && (l = n.position) : "start" in n || "end" in n ? l = n : ("line" in n || "column" in n) && (l.start = n)), this.name = os(n) || "1:1", this.message = typeof t == "object" ? t.message : t, this.stack = "", typeof t == "object" && t.stack && (this.stack = t.stack), this.reason = this.message, this.fatal, this.line = l.start.line, this.column = l.start.column, this.position = l, this.source = i[0], this.ruleId = i[1], this.file, this.actual, this.expected, this.url, this.note
    }
}
dr.prototype.file = "";
dr.prototype.name = "";
dr.prototype.reason = "";
dr.prototype.message = "";
dr.prototype.stack = "";
dr.prototype.fatal = null;
dr.prototype.column = null;
dr.prototype.line = null;
dr.prototype.source = null;
dr.prototype.ruleId = null;
dr.prototype.position = null;
const Fr = {
    basename: n6,
    dirname: r6,
    extname: i6,
    join: o6,
    sep: "/"
};

function n6(e, t) {
    if (t !== void 0 && typeof t != "string") throw new TypeError('"ext" argument must be a string');
    zs(e);
    let n = 0,
        r = -1,
        i = e.length,
        l;
    if (t === void 0 || t.length === 0 || t.length > e.length) {
        for (; i--;)
            if (e.charCodeAt(i) === 47) {
                if (l) {
                    n = i + 1;
                    break
                }
            } else r < 0 && (l = !0, r = i + 1);
        return r < 0 ? "" : e.slice(n, r)
    }
    if (t === e) return "";
    let s = -1,
        a = t.length - 1;
    for (; i--;)
        if (e.charCodeAt(i) === 47) {
            if (l) {
                n = i + 1;
                break
            }
        } else s < 0 && (l = !0, s = i + 1), a > -1 && (e.charCodeAt(i) === t.charCodeAt(a--) ? a < 0 && (r = i) : (a = -1, r = s));
    return n === r ? r = s : r < 0 && (r = e.length), e.slice(n, r)
}

function r6(e) {
    if (zs(e), e.length === 0) return ".";
    let t = -1,
        n = e.length,
        r;
    for (; --n;)
        if (e.charCodeAt(n) === 47) {
            if (r) {
                t = n;
                break
            }
        } else r || (r = !0);
    return t < 0 ? e.charCodeAt(0) === 47 ? "/" : "." : t === 1 && e.charCodeAt(0) === 47 ? "//" : e.slice(0, t)
}

function i6(e) {
    zs(e);
    let t = e.length,
        n = -1,
        r = 0,
        i = -1,
        l = 0,
        s;
    for (; t--;) {
        const a = e.charCodeAt(t);
        if (a === 47) {
            if (s) {
                r = t + 1;
                break
            }
            continue
        }
        n < 0 && (s = !0, n = t + 1), a === 46 ? i < 0 ? i = t : l !== 1 && (l = 1) : i > -1 && (l = -1)
    }
    return i < 0 || n < 0 || l === 0 || l === 1 && i === n - 1 && i === r + 1 ? "" : e.slice(i, n)
}

function o6(...e) {
    let t = -1,
        n;
    for (; ++t < e.length;) zs(e[t]), e[t] && (n = n === void 0 ? e[t] : n + "/" + e[t]);
    return n === void 0 ? "." : l6(n)
}

function l6(e) {
    zs(e);
    const t = e.charCodeAt(0) === 47;
    let n = u6(e, !t);
    return n.length === 0 && !t && (n = "."), n.length > 0 && e.charCodeAt(e.length - 1) === 47 && (n += "/"), t ? "/" + n : n
}

function u6(e, t) {
    let n = "",
        r = 0,
        i = -1,
        l = 0,
        s = -1,
        a, f;
    for (; ++s <= e.length;) {
        if (s < e.length) a = e.charCodeAt(s);
        else {
            if (a === 47) break;
            a = 47
        }
        if (a === 47) {
            if (!(i === s - 1 || l === 1))
                if (i !== s - 1 && l === 2) {
                    if (n.length < 2 || r !== 2 || n.charCodeAt(n.length - 1) !== 46 || n.charCodeAt(n.length - 2) !== 46) {
                        if (n.length > 2) {
                            if (f = n.lastIndexOf("/"), f !== n.length - 1) {
                                f < 0 ? (n = "", r = 0) : (n = n.slice(0, f), r = n.length - 1 - n.lastIndexOf("/")), i = s, l = 0;
                                continue
                            }
                        } else if (n.length > 0) {
                            n = "", r = 0, i = s, l = 0;
                            continue
                        }
                    }
                    t && (n = n.length > 0 ? n + "/.." : "..", r = 2)
                } else n.length > 0 ? n += "/" + e.slice(i + 1, s) : n = e.slice(i + 1, s), r = s - i - 1;
            i = s, l = 0
        } else a === 46 && l > -1 ? l++ : l = -1
    }
    return n
}

function zs(e) {
    if (typeof e != "string") throw new TypeError("Path must be a string. Received " + JSON.stringify(e))
}
const s6 = {
    cwd: a6
};

function a6() {
    return "/"
}

function Vg(e) {
    return e !== null && typeof e == "object" && e.href && e.origin
}

function c6(e) {
    if (typeof e == "string") e = new URL(e);
    else if (!Vg(e)) {
        const t = new TypeError('The "path" argument must be of type string or an instance of URL. Received `' + e + "`");
        throw t.code = "ERR_INVALID_ARG_TYPE", t
    }
    if (e.protocol !== "file:") {
        const t = new TypeError("The URL must be of scheme file");
        throw t.code = "ERR_INVALID_URL_SCHEME", t
    }
    return f6(e)
}

function f6(e) {
    if (e.hostname !== "") {
        const r = new TypeError('File URL host must be "localhost" or empty on darwin');
        throw r.code = "ERR_INVALID_FILE_URL_HOST", r
    }
    const t = e.pathname;
    let n = -1;
    for (; ++n < t.length;)
        if (t.charCodeAt(n) === 37 && t.charCodeAt(n + 1) === 50) {
            const r = t.charCodeAt(n + 2);
            if (r === 70 || r === 102) {
                const i = new TypeError("File URL path must not include encoded / characters");
                throw i.code = "ERR_INVALID_FILE_URL_PATH", i
            }
        } return decodeURIComponent(t)
}
const Ch = ["history", "path", "basename", "stem", "extname", "dirname"];
class wb {
    constructor(t) {
        let n;
        t ? typeof t == "string" || d6(t) ? n = {
            value: t
        } : Vg(t) ? n = {
            path: t
        } : n = t : n = {}, this.data = {}, this.messages = [], this.history = [], this.cwd = s6.cwd(), this.value, this.stored, this.result, this.map;
        let r = -1;
        for (; ++r < Ch.length;) {
            const l = Ch[r];
            l in n && n[l] !== void 0 && n[l] !== null && (this[l] = l === "history" ? [...n[l]] : n[l])
        }
        let i;
        for (i in n) Ch.includes(i) || (this[i] = n[i])
    }
    get path() {
        return this.history[this.history.length - 1]
    }
    set path(t) {
        Vg(t) && (t = c6(t)), bh(t, "path"), this.path !== t && this.history.push(t)
    }
    get dirname() {
        return typeof this.path == "string" ? Fr.dirname(this.path) : void 0
    }
    set dirname(t) {
        Nx(this.basename, "dirname"), this.path = Fr.join(t || "", this.basename)
    }
    get basename() {
        return typeof this.path == "string" ? Fr.basename(this.path) : void 0
    }
    set basename(t) {
        bh(t, "basename"), kh(t, "basename"), this.path = Fr.join(this.dirname || "", t)
    }
    get extname() {
        return typeof this.path == "string" ? Fr.extname(this.path) : void 0
    }
    set extname(t) {
        if (kh(t, "extname"), Nx(this.dirname, "extname"), t) {
            if (t.charCodeAt(0) !== 46) throw new Error("`extname` must start with `.`");
            if (t.includes(".", 1)) throw new Error("`extname` cannot contain multiple dots")
        }
        this.path = Fr.join(this.dirname, this.stem + (t || ""))
    }
    get stem() {
        return typeof this.path == "string" ? Fr.basename(this.path, this.extname) : void 0
    }
    set stem(t) {
        bh(t, "stem"), kh(t, "stem"), this.path = Fr.join(this.dirname || "", t + (this.extname || ""))
    }
    toString(t) {
        return (this.value || "").toString(t || void 0)
    }
    message(t, n, r) {
        const i = new dr(t, n, r);
        return this.path && (i.name = this.path + ":" + i.name, i.file = this.path), i.fatal = !1, this.messages.push(i), i
    }
    info(t, n, r) {
        const i = this.message(t, n, r);
        return i.fatal = null, i
    }
    fail(t, n, r) {
        const i = this.message(t, n, r);
        throw i.fatal = !0, i
    }
}

function kh(e, t) {
    if (e && e.includes(Fr.sep)) throw new Error("`" + t + "` cannot be a path: did not expect `" + Fr.sep + "`")
}

function bh(e, t) {
    if (!e) throw new Error("`" + t + "` cannot be empty")
}

function Nx(e, t) {
    if (!e) throw new Error("Setting `" + t + "` requires `path` to be set too")
}

function d6(e) {
    return yb(e)
}

function Lx(e) {
    if (e) throw e
}
var gc = Object.prototype.hasOwnProperty,
    xb = Object.prototype.toString,
    Mx = Object.defineProperty,
    Fx = Object.getOwnPropertyDescriptor,
    zx = function(t) {
        return typeof Array.isArray == "function" ? Array.isArray(t) : xb.call(t) === "[object Array]"
    },
    $x = function(t) {
        if (!t || xb.call(t) !== "[object Object]") return !1;
        var n = gc.call(t, "constructor"),
            r = t.constructor && t.constructor.prototype && gc.call(t.constructor.prototype, "isPrototypeOf");
        if (t.constructor && !n && !r) return !1;
        var i;
        for (i in t);
        return typeof i > "u" || gc.call(t, i)
    },
    Bx = function(t, n) {
        Mx && n.name === "__proto__" ? Mx(t, n.name, {
            enumerable: !0,
            configurable: !0,
            value: n.newValue,
            writable: !0
        }) : t[n.name] = n.newValue
    },
    Ux = function(t, n) {
        if (n === "__proto__")
            if (gc.call(t, n)) {
                if (Fx) return Fx(t, n).value
            } else return;
        return t[n]
    },
    p6 = function e() {
        var t, n, r, i, l, s, a = arguments[0],
            f = 1,
            d = arguments.length,
            p = !1;
        for (typeof a == "boolean" && (p = a, a = arguments[1] || {}, f = 2), (a == null || typeof a != "object" && typeof a != "function") && (a = {}); f < d; ++f)
            if (t = arguments[f], t != null)
                for (n in t) r = Ux(a, n), i = Ux(t, n), a !== i && (p && i && ($x(i) || (l = zx(i))) ? (l ? (l = !1, s = r && zx(r) ? r : []) : s = r && $x(r) ? r : {}, Bx(a, {
                    name: n,
                    newValue: e(p, s, i)
                })) : typeof i < "u" && Bx(a, {
                    name: n,
                    newValue: i
                }));
        return a
    };
const Hx = so(p6);

function Gg(e) {
    if (typeof e != "object" || e === null) return !1;
    const t = Object.getPrototypeOf(e);
    return (t === null || t === Object.prototype || Object.getPrototypeOf(t) === null) && !(Symbol.toStringTag in e) && !(Symbol.iterator in e)
}

function h6() {
    const e = [],
        t = {
            run: n,
            use: r
        };
    return t;

    function n(...i) {
        let l = -1;
        const s = i.pop();
        if (typeof s != "function") throw new TypeError("Expected function as last argument, not " + s);
        a(null, ...i);

        function a(f, ...d) {
            const p = e[++l];
            let h = -1;
            if (f) {
                s(f);
                return
            }
            for (; ++h < i.length;)(d[h] === null || d[h] === void 0) && (d[h] = i[h]);
            i = d, p ? g6(p, a)(...d) : s(null, ...d)
        }
    }

    function r(i) {
        if (typeof i != "function") throw new TypeError("Expected `middelware` to be a function, not " + i);
        return e.push(i), t
    }
}

function g6(e, t) {
    let n;
    return r;

    function r(...s) {
        const a = e.length > s.length;
        let f;
        a && s.push(i);
        try {
            f = e.apply(this, s)
        } catch (d) {
            const p = d;
            if (a && n) throw p;
            return i(p)
        }
        a || (f && f.then && typeof f.then == "function" ? f.then(l, i) : f instanceof Error ? i(f) : l(f))
    }

    function i(s, ...a) {
        n || (n = !0, t(s, ...a))
    }

    function l(s) {
        i(null, s)
    }
}
const m6 = Eb().freeze(),
    Sb = {}.hasOwnProperty;

function Eb() {
    const e = h6(),
        t = [];
    let n = {},
        r, i = -1;
    return l.data = s, l.Parser = void 0, l.Compiler = void 0, l.freeze = a, l.attachers = t, l.use = f, l.parse = d, l.stringify = p, l.run = h, l.runSync = v, l.process = m, l.processSync = E, l;

    function l() {
        const S = Eb();
        let A = -1;
        for (; ++A < t.length;) S.use(...t[A]);
        return S.data(Hx(!0, {}, n)), S
    }

    function s(S, A) {
        return typeof S == "string" ? arguments.length === 2 ? (Ih("data", r), n[S] = A, l) : Sb.call(n, S) && n[S] || null : S ? (Ih("data", r), n = S, l) : n
    }

    function a() {
        if (r) return l;
        for (; ++i < t.length;) {
            const [S, ...A] = t[i];
            if (A[0] === !1) continue;
            A[0] === !0 && (A[0] = void 0);
            const y = S.call(l, ...A);
            typeof y == "function" && e.use(y)
        }
        return r = !0, i = Number.POSITIVE_INFINITY, l
    }

    function f(S, ...A) {
        let y;
        if (Ih("use", r), S != null)
            if (typeof S == "function") D(S, ...A);
            else if (typeof S == "object") Array.isArray(S) ? I(S) : k(S);
        else throw new TypeError("Expected usable value, not `" + S + "`");
        return y && (n.settings = Object.assign(n.settings || {}, y)), l;

        function x(O) {
            if (typeof O == "function") D(O);
            else if (typeof O == "object")
                if (Array.isArray(O)) {
                    const [L, ...z] = O;
                    D(L, ...z)
                } else k(O);
            else throw new TypeError("Expected usable value, not `" + O + "`")
        }

        function k(O) {
            I(O.plugins), O.settings && (y = Object.assign(y || {}, O.settings))
        }

        function I(O) {
            let L = -1;
            if (O != null)
                if (Array.isArray(O))
                    for (; ++L < O.length;) {
                        const z = O[L];
                        x(z)
                    } else throw new TypeError("Expected a list of plugins, not `" + O + "`")
        }

        function D(O, L) {
            let z = -1,
                G;
            for (; ++z < t.length;)
                if (t[z][0] === O) {
                    G = t[z];
                    break
                } G ? (Gg(G[1]) && Gg(L) && (L = Hx(!0, G[1], L)), G[1] = L) : t.push([...arguments])
        }
    }

    function d(S) {
        l.freeze();
        const A = Fu(S),
            y = l.Parser;
        return _h("parse", y), jx(y, "parse") ? new y(String(A), A).parse() : y(String(A), A)
    }

    function p(S, A) {
        l.freeze();
        const y = Fu(A),
            x = l.Compiler;
        return Oh("stringify", x), Wx(S), jx(x, "compile") ? new x(S, y).compile() : x(S, y)
    }

    function h(S, A, y) {
        if (Wx(S), l.freeze(), !y && typeof A == "function" && (y = A, A = void 0), !y) return new Promise(x);
        x(null, y);

        function x(k, I) {
            e.run(S, Fu(A), D);

            function D(O, L, z) {
                L = L || S, O ? I(O) : k ? k(L) : y(null, L, z)
            }
        }
    }

    function v(S, A) {
        let y, x;
        return l.run(S, A, k), Vx("runSync", "run", x), y;

        function k(I, D) {
            Lx(I), y = D, x = !0
        }
    }

    function m(S, A) {
        if (l.freeze(), _h("process", l.Parser), Oh("process", l.Compiler), !A) return new Promise(y);
        y(null, A);

        function y(x, k) {
            const I = Fu(S);
            l.run(l.parse(I), I, (O, L, z) => {
                if (O || !L || !z) D(O);
                else {
                    const G = l.stringify(L, z);
                    G == null || (w6(G) ? z.value = G : z.result = G), D(O, z)
                }
            });

            function D(O, L) {
                O || !L ? k(O) : x ? x(L) : A(null, L)
            }
        }
    }

    function E(S) {
        let A;
        l.freeze(), _h("processSync", l.Parser), Oh("processSync", l.Compiler);
        const y = Fu(S);
        return l.process(y, x), Vx("processSync", "process", A), y;

        function x(k) {
            A = !0, Lx(k)
        }
    }
}

function jx(e, t) {
    return typeof e == "function" && e.prototype && (v6(e.prototype) || t in e.prototype)
}

function v6(e) {
    let t;
    for (t in e)
        if (Sb.call(e, t)) return !0;
    return !1
}

function _h(e, t) {
    if (typeof t != "function") throw new TypeError("Cannot `" + e + "` without `Parser`")
}

function Oh(e, t) {
    if (typeof t != "function") throw new TypeError("Cannot `" + e + "` without `Compiler`")
}

function Ih(e, t) {
    if (t) throw new Error("Cannot call `" + e + "` on a frozen processor.\nCreate a new processor first, by calling it: use `processor()` instead of `processor`.")
}

function Wx(e) {
    if (!Gg(e) || typeof e.type != "string") throw new TypeError("Expected node, got `" + e + "`")
}

function Vx(e, t, n) {
    if (!n) throw new Error("`" + e + "` finished async. Use `" + t + "` instead")
}

function Fu(e) {
    return y6(e) ? e : new wb(e)
}

function y6(e) {
    return !!(e && typeof e == "object" && "message" in e && "messages" in e)
}

function w6(e) {
    return typeof e == "string" || yb(e)
}
const x6 = {};

function S6(e, t) {
    const n = t || x6,
        r = typeof n.includeImageAlt == "boolean" ? n.includeImageAlt : !0,
        i = typeof n.includeHtml == "boolean" ? n.includeHtml : !0;
    return Cb(e, r, i)
}

function Cb(e, t, n) {
    if (E6(e)) {
        if ("value" in e) return e.type === "html" && !n ? "" : e.value;
        if (t && "alt" in e && e.alt) return e.alt;
        if ("children" in e) return Gx(e.children, t, n)
    }
    return Array.isArray(e) ? Gx(e, t, n) : ""
}

function Gx(e, t, n) {
    const r = [];
    let i = -1;
    for (; ++i < e.length;) r[i] = Cb(e[i], t, n);
    return r.join("")
}

function E6(e) {
    return !!(e && typeof e == "object")
}

function Kr(e, t, n, r) {
    const i = e.length;
    let l = 0,
        s;
    if (t < 0 ? t = -t > i ? 0 : i + t : t = t > i ? i : t, n = n > 0 ? n : 0, r.length < 1e4) s = Array.from(r), s.unshift(t, n), e.splice(...s);
    else
        for (n && e.splice(t, n); l < r.length;) s = r.slice(l, l + 1e4), s.unshift(t, 0), e.splice(...s), l += 1e4, t += 1e4
}

function lr(e, t) {
    return e.length > 0 ? (Kr(e, e.length, 0, t), e) : t
}
const qx = {}.hasOwnProperty;

function C6(e) {
    const t = {};
    let n = -1;
    for (; ++n < e.length;) k6(t, e[n]);
    return t
}

function k6(e, t) {
    let n;
    for (n in t) {
        const i = (qx.call(e, n) ? e[n] : void 0) || (e[n] = {}),
            l = t[n];
        let s;
        if (l)
            for (s in l) {
                qx.call(i, s) || (i[s] = []);
                const a = l[s];
                b6(i[s], Array.isArray(a) ? a : a ? [a] : [])
            }
    }
}

function b6(e, t) {
    let n = -1;
    const r = [];
    for (; ++n < t.length;)(t[n].add === "after" ? e : r).push(t[n]);
    Kr(e, 0, 0, r)
}
const _6 = /[!-\/:-@\[-`\{-~\xA1\xA7\xAB\xB6\xB7\xBB\xBF\u037E\u0387\u055A-\u055F\u0589\u058A\u05BE\u05C0\u05C3\u05C6\u05F3\u05F4\u0609\u060A\u060C\u060D\u061B\u061D-\u061F\u066A-\u066D\u06D4\u0700-\u070D\u07F7-\u07F9\u0830-\u083E\u085E\u0964\u0965\u0970\u09FD\u0A76\u0AF0\u0C77\u0C84\u0DF4\u0E4F\u0E5A\u0E5B\u0F04-\u0F12\u0F14\u0F3A-\u0F3D\u0F85\u0FD0-\u0FD4\u0FD9\u0FDA\u104A-\u104F\u10FB\u1360-\u1368\u1400\u166E\u169B\u169C\u16EB-\u16ED\u1735\u1736\u17D4-\u17D6\u17D8-\u17DA\u1800-\u180A\u1944\u1945\u1A1E\u1A1F\u1AA0-\u1AA6\u1AA8-\u1AAD\u1B5A-\u1B60\u1B7D\u1B7E\u1BFC-\u1BFF\u1C3B-\u1C3F\u1C7E\u1C7F\u1CC0-\u1CC7\u1CD3\u2010-\u2027\u2030-\u2043\u2045-\u2051\u2053-\u205E\u207D\u207E\u208D\u208E\u2308-\u230B\u2329\u232A\u2768-\u2775\u27C5\u27C6\u27E6-\u27EF\u2983-\u2998\u29D8-\u29DB\u29FC\u29FD\u2CF9-\u2CFC\u2CFE\u2CFF\u2D70\u2E00-\u2E2E\u2E30-\u2E4F\u2E52-\u2E5D\u3001-\u3003\u3008-\u3011\u3014-\u301F\u3030\u303D\u30A0\u30FB\uA4FE\uA4FF\uA60D-\uA60F\uA673\uA67E\uA6F2-\uA6F7\uA874-\uA877\uA8CE\uA8CF\uA8F8-\uA8FA\uA8FC\uA92E\uA92F\uA95F\uA9C1-\uA9CD\uA9DE\uA9DF\uAA5C-\uAA5F\uAADE\uAADF\uAAF0\uAAF1\uABEB\uFD3E\uFD3F\uFE10-\uFE19\uFE30-\uFE52\uFE54-\uFE61\uFE63\uFE68\uFE6A\uFE6B\uFF01-\uFF03\uFF05-\uFF0A\uFF0C-\uFF0F\uFF1A\uFF1B\uFF1F\uFF20\uFF3B-\uFF3D\uFF3F\uFF5B\uFF5D\uFF5F-\uFF65]/,
    Br = ho(/[A-Za-z]/),
    Mn = ho(/[\dA-Za-z]/),
    O6 = ho(/[#-'*+\--9=?A-Z^-~]/);

function qg(e) {
    return e !== null && (e < 32 || e === 127)
}
const Kg = ho(/\d/),
    I6 = ho(/[\dA-Fa-f]/),
    T6 = ho(/[!-/:-@[-`{-~]/);

function xe(e) {
    return e !== null && e < -2
}

function En(e) {
    return e !== null && (e < 0 || e === 32)
}

function We(e) {
    return e === -2 || e === -1 || e === 32
}
const R6 = ho(_6),
    P6 = ho(/\s/);

function ho(e) {
    return t;

    function t(n) {
        return n !== null && e.test(String.fromCharCode(n))
    }
}

function ot(e, t, n, r) {
    const i = r ? r - 1 : Number.POSITIVE_INFINITY;
    let l = 0;
    return s;

    function s(f) {
        return We(f) ? (e.enter(n), a(f)) : t(f)
    }

    function a(f) {
        return We(f) && l++ < i ? (e.consume(f), a) : (e.exit(n), t(f))
    }
}
const A6 = {
    tokenize: D6
};

function D6(e) {
    const t = e.attempt(this.parser.constructs.contentInitial, r, i);
    let n;
    return t;

    function r(a) {
        if (a === null) {
            e.consume(a);
            return
        }
        return e.enter("lineEnding"), e.consume(a), e.exit("lineEnding"), ot(e, t, "linePrefix")
    }

    function i(a) {
        return e.enter("paragraph"), l(a)
    }

    function l(a) {
        const f = e.enter("chunkText", {
            contentType: "text",
            previous: n
        });
        return n && (n.next = f), n = f, s(a)
    }

    function s(a) {
        if (a === null) {
            e.exit("chunkText"), e.exit("paragraph"), e.consume(a);
            return
        }
        return xe(a) ? (e.consume(a), e.exit("chunkText"), l) : (e.consume(a), s)
    }
}
const N6 = {
        tokenize: L6
    },
    Kx = {
        tokenize: M6
    };

function L6(e) {
    const t = this,
        n = [];
    let r = 0,
        i, l, s;
    return a;

    function a(k) {
        if (r < n.length) {
            const I = n[r];
            return t.containerState = I[1], e.attempt(I[0].continuation, f, d)(k)
        }
        return d(k)
    }

    function f(k) {
        if (r++, t.containerState._closeFlow) {
            t.containerState._closeFlow = void 0, i && x();
            const I = t.events.length;
            let D = I,
                O;
            for (; D--;)
                if (t.events[D][0] === "exit" && t.events[D][1].type === "chunkFlow") {
                    O = t.events[D][1].end;
                    break
                } y(r);
            let L = I;
            for (; L < t.events.length;) t.events[L][1].end = Object.assign({}, O), L++;
            return Kr(t.events, D + 1, 0, t.events.slice(I)), t.events.length = L, d(k)
        }
        return a(k)
    }

    function d(k) {
        if (r === n.length) {
            if (!i) return v(k);
            if (i.currentConstruct && i.currentConstruct.concrete) return E(k);
            t.interrupt = !!(i.currentConstruct && !i._gfmTableDynamicInterruptHack)
        }
        return t.containerState = {}, e.check(Kx, p, h)(k)
    }

    function p(k) {
        return i && x(), y(r), v(k)
    }

    function h(k) {
        return t.parser.lazy[t.now().line] = r !== n.length, s = t.now().offset, E(k)
    }

    function v(k) {
        return t.containerState = {}, e.attempt(Kx, m, E)(k)
    }

    function m(k) {
        return r++, n.push([t.currentConstruct, t.containerState]), v(k)
    }

    function E(k) {
        if (k === null) {
            i && x(), y(0), e.consume(k);
            return
        }
        return i = i || t.parser.flow(t.now()), e.enter("chunkFlow", {
            contentType: "flow",
            previous: l,
            _tokenizer: i
        }), S(k)
    }

    function S(k) {
        if (k === null) {
            A(e.exit("chunkFlow"), !0), y(0), e.consume(k);
            return
        }
        return xe(k) ? (e.consume(k), A(e.exit("chunkFlow")), r = 0, t.interrupt = void 0, a) : (e.consume(k), S)
    }

    function A(k, I) {
        const D = t.sliceStream(k);
        if (I && D.push(null), k.previous = l, l && (l.next = k), l = k, i.defineSkip(k.start), i.write(D), t.parser.lazy[k.start.line]) {
            let O = i.events.length;
            for (; O--;)
                if (i.events[O][1].start.offset < s && (!i.events[O][1].end || i.events[O][1].end.offset > s)) return;
            const L = t.events.length;
            let z = L,
                G, q;
            for (; z--;)
                if (t.events[z][0] === "exit" && t.events[z][1].type === "chunkFlow") {
                    if (G) {
                        q = t.events[z][1].end;
                        break
                    }
                    G = !0
                } for (y(r), O = L; O < t.events.length;) t.events[O][1].end = Object.assign({}, q), O++;
            Kr(t.events, z + 1, 0, t.events.slice(L)), t.events.length = O
        }
    }

    function y(k) {
        let I = n.length;
        for (; I-- > k;) {
            const D = n[I];
            t.containerState = D[1], D[0].exit.call(t, e)
        }
        n.length = k
    }

    function x() {
        i.write([null]), l = void 0, i = void 0, t.containerState._closeFlow = void 0
    }
}

function M6(e, t, n) {
    return ot(e, e.attempt(this.parser.constructs.document, t, n), "linePrefix", this.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4)
}

function Qx(e) {
    if (e === null || En(e) || P6(e)) return 1;
    if (R6(e)) return 2
}

function Fv(e, t, n) {
    const r = [];
    let i = -1;
    for (; ++i < e.length;) {
        const l = e[i].resolveAll;
        l && !r.includes(l) && (t = l(t, n), r.push(l))
    }
    return t
}
const Qg = {
    name: "attention",
    tokenize: z6,
    resolveAll: F6
};

function F6(e, t) {
    let n = -1,
        r, i, l, s, a, f, d, p;
    for (; ++n < e.length;)
        if (e[n][0] === "enter" && e[n][1].type === "attentionSequence" && e[n][1]._close) {
            for (r = n; r--;)
                if (e[r][0] === "exit" && e[r][1].type === "attentionSequence" && e[r][1]._open && t.sliceSerialize(e[r][1]).charCodeAt(0) === t.sliceSerialize(e[n][1]).charCodeAt(0)) {
                    if ((e[r][1]._close || e[n][1]._open) && (e[n][1].end.offset - e[n][1].start.offset) % 3 && !((e[r][1].end.offset - e[r][1].start.offset + e[n][1].end.offset - e[n][1].start.offset) % 3)) continue;
                    f = e[r][1].end.offset - e[r][1].start.offset > 1 && e[n][1].end.offset - e[n][1].start.offset > 1 ? 2 : 1;
                    const h = Object.assign({}, e[r][1].end),
                        v = Object.assign({}, e[n][1].start);
                    Yx(h, -f), Yx(v, f), s = {
                        type: f > 1 ? "strongSequence" : "emphasisSequence",
                        start: h,
                        end: Object.assign({}, e[r][1].end)
                    }, a = {
                        type: f > 1 ? "strongSequence" : "emphasisSequence",
                        start: Object.assign({}, e[n][1].start),
                        end: v
                    }, l = {
                        type: f > 1 ? "strongText" : "emphasisText",
                        start: Object.assign({}, e[r][1].end),
                        end: Object.assign({}, e[n][1].start)
                    }, i = {
                        type: f > 1 ? "strong" : "emphasis",
                        start: Object.assign({}, s.start),
                        end: Object.assign({}, a.end)
                    }, e[r][1].end = Object.assign({}, s.start), e[n][1].start = Object.assign({}, a.end), d = [], e[r][1].end.offset - e[r][1].start.offset && (d = lr(d, [
                        ["enter", e[r][1], t],
                        ["exit", e[r][1], t]
                    ])), d = lr(d, [
                        ["enter", i, t],
                        ["enter", s, t],
                        ["exit", s, t],
                        ["enter", l, t]
                    ]), d = lr(d, Fv(t.parser.constructs.insideSpan.null, e.slice(r + 1, n), t)), d = lr(d, [
                        ["exit", l, t],
                        ["enter", a, t],
                        ["exit", a, t],
                        ["exit", i, t]
                    ]), e[n][1].end.offset - e[n][1].start.offset ? (p = 2, d = lr(d, [
                        ["enter", e[n][1], t],
                        ["exit", e[n][1], t]
                    ])) : p = 0, Kr(e, r - 1, n - r + 3, d), n = r + d.length - p - 2;
                    break
                }
        } for (n = -1; ++n < e.length;) e[n][1].type === "attentionSequence" && (e[n][1].type = "data");
    return e
}

function z6(e, t) {
    const n = this.parser.constructs.attentionMarkers.null,
        r = this.previous,
        i = Qx(r);
    let l;
    return s;

    function s(f) {
        return l = f, e.enter("attentionSequence"), a(f)
    }

    function a(f) {
        if (f === l) return e.consume(f), a;
        const d = e.exit("attentionSequence"),
            p = Qx(f),
            h = !p || p === 2 && i || n.includes(f),
            v = !i || i === 2 && p || n.includes(r);
        return d._open = !!(l === 42 ? h : h && (i || !v)), d._close = !!(l === 42 ? v : v && (p || !h)), t(f)
    }
}

function Yx(e, t) {
    e.column += t, e.offset += t, e._bufferIndex += t
}
const $6 = {
    name: "autolink",
    tokenize: B6
};

function B6(e, t, n) {
    let r = 0;
    return i;

    function i(m) {
        return e.enter("autolink"), e.enter("autolinkMarker"), e.consume(m), e.exit("autolinkMarker"), e.enter("autolinkProtocol"), l
    }

    function l(m) {
        return Br(m) ? (e.consume(m), s) : d(m)
    }

    function s(m) {
        return m === 43 || m === 45 || m === 46 || Mn(m) ? (r = 1, a(m)) : d(m)
    }

    function a(m) {
        return m === 58 ? (e.consume(m), r = 0, f) : (m === 43 || m === 45 || m === 46 || Mn(m)) && r++ < 32 ? (e.consume(m), a) : (r = 0, d(m))
    }

    function f(m) {
        return m === 62 ? (e.exit("autolinkProtocol"), e.enter("autolinkMarker"), e.consume(m), e.exit("autolinkMarker"), e.exit("autolink"), t) : m === null || m === 32 || m === 60 || qg(m) ? n(m) : (e.consume(m), f)
    }

    function d(m) {
        return m === 64 ? (e.consume(m), p) : O6(m) ? (e.consume(m), d) : n(m)
    }

    function p(m) {
        return Mn(m) ? h(m) : n(m)
    }

    function h(m) {
        return m === 46 ? (e.consume(m), r = 0, p) : m === 62 ? (e.exit("autolinkProtocol").type = "autolinkEmail", e.enter("autolinkMarker"), e.consume(m), e.exit("autolinkMarker"), e.exit("autolink"), t) : v(m)
    }

    function v(m) {
        if ((m === 45 || Mn(m)) && r++ < 63) {
            const E = m === 45 ? v : h;
            return e.consume(m), E
        }
        return n(m)
    }
}
const rd = {
    tokenize: U6,
    partial: !0
};

function U6(e, t, n) {
    return r;

    function r(l) {
        return We(l) ? ot(e, i, "linePrefix")(l) : i(l)
    }

    function i(l) {
        return l === null || xe(l) ? t(l) : n(l)
    }
}
const kb = {
    name: "blockQuote",
    tokenize: H6,
    continuation: {
        tokenize: j6
    },
    exit: W6
};

function H6(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        if (s === 62) {
            const a = r.containerState;
            return a.open || (e.enter("blockQuote", {
                _container: !0
            }), a.open = !0), e.enter("blockQuotePrefix"), e.enter("blockQuoteMarker"), e.consume(s), e.exit("blockQuoteMarker"), l
        }
        return n(s)
    }

    function l(s) {
        return We(s) ? (e.enter("blockQuotePrefixWhitespace"), e.consume(s), e.exit("blockQuotePrefixWhitespace"), e.exit("blockQuotePrefix"), t) : (e.exit("blockQuotePrefix"), t(s))
    }
}

function j6(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return We(s) ? ot(e, l, "linePrefix", r.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4)(s) : l(s)
    }

    function l(s) {
        return e.attempt(kb, t, n)(s)
    }
}

function W6(e) {
    e.exit("blockQuote")
}
const bb = {
    name: "characterEscape",
    tokenize: V6
};

function V6(e, t, n) {
    return r;

    function r(l) {
        return e.enter("characterEscape"), e.enter("escapeMarker"), e.consume(l), e.exit("escapeMarker"), i
    }

    function i(l) {
        return T6(l) ? (e.enter("characterEscapeValue"), e.consume(l), e.exit("characterEscapeValue"), e.exit("characterEscape"), t) : n(l)
    }
}
const Xx = document.createElement("i");

function zv(e) {
    const t = "&" + e + ";";
    Xx.innerHTML = t;
    const n = Xx.textContent;
    return n.charCodeAt(n.length - 1) === 59 && e !== "semi" || n === t ? !1 : n
}
const _b = {
    name: "characterReference",
    tokenize: G6
};

function G6(e, t, n) {
    const r = this;
    let i = 0,
        l, s;
    return a;

    function a(h) {
        return e.enter("characterReference"), e.enter("characterReferenceMarker"), e.consume(h), e.exit("characterReferenceMarker"), f
    }

    function f(h) {
        return h === 35 ? (e.enter("characterReferenceMarkerNumeric"), e.consume(h), e.exit("characterReferenceMarkerNumeric"), d) : (e.enter("characterReferenceValue"), l = 31, s = Mn, p(h))
    }

    function d(h) {
        return h === 88 || h === 120 ? (e.enter("characterReferenceMarkerHexadecimal"), e.consume(h), e.exit("characterReferenceMarkerHexadecimal"), e.enter("characterReferenceValue"), l = 6, s = I6, p) : (e.enter("characterReferenceValue"), l = 7, s = Kg, p(h))
    }

    function p(h) {
        if (h === 59 && i) {
            const v = e.exit("characterReferenceValue");
            return s === Mn && !zv(r.sliceSerialize(v)) ? n(h) : (e.enter("characterReferenceMarker"), e.consume(h), e.exit("characterReferenceMarker"), e.exit("characterReference"), t)
        }
        return s(h) && i++ < l ? (e.consume(h), p) : n(h)
    }
}
const Zx = {
        tokenize: K6,
        partial: !0
    },
    Jx = {
        name: "codeFenced",
        tokenize: q6,
        concrete: !0
    };

function q6(e, t, n) {
    const r = this,
        i = {
            tokenize: D,
            partial: !0
        };
    let l = 0,
        s = 0,
        a;
    return f;

    function f(O) {
        return d(O)
    }

    function d(O) {
        const L = r.events[r.events.length - 1];
        return l = L && L[1].type === "linePrefix" ? L[2].sliceSerialize(L[1], !0).length : 0, a = O, e.enter("codeFenced"), e.enter("codeFencedFence"), e.enter("codeFencedFenceSequence"), p(O)
    }

    function p(O) {
        return O === a ? (s++, e.consume(O), p) : s < 3 ? n(O) : (e.exit("codeFencedFenceSequence"), We(O) ? ot(e, h, "whitespace")(O) : h(O))
    }

    function h(O) {
        return O === null || xe(O) ? (e.exit("codeFencedFence"), r.interrupt ? t(O) : e.check(Zx, S, I)(O)) : (e.enter("codeFencedFenceInfo"), e.enter("chunkString", {
            contentType: "string"
        }), v(O))
    }

    function v(O) {
        return O === null || xe(O) ? (e.exit("chunkString"), e.exit("codeFencedFenceInfo"), h(O)) : We(O) ? (e.exit("chunkString"), e.exit("codeFencedFenceInfo"), ot(e, m, "whitespace")(O)) : O === 96 && O === a ? n(O) : (e.consume(O), v)
    }

    function m(O) {
        return O === null || xe(O) ? h(O) : (e.enter("codeFencedFenceMeta"), e.enter("chunkString", {
            contentType: "string"
        }), E(O))
    }

    function E(O) {
        return O === null || xe(O) ? (e.exit("chunkString"), e.exit("codeFencedFenceMeta"), h(O)) : O === 96 && O === a ? n(O) : (e.consume(O), E)
    }

    function S(O) {
        return e.attempt(i, I, A)(O)
    }

    function A(O) {
        return e.enter("lineEnding"), e.consume(O), e.exit("lineEnding"), y
    }

    function y(O) {
        return l > 0 && We(O) ? ot(e, x, "linePrefix", l + 1)(O) : x(O)
    }

    function x(O) {
        return O === null || xe(O) ? e.check(Zx, S, I)(O) : (e.enter("codeFlowValue"), k(O))
    }

    function k(O) {
        return O === null || xe(O) ? (e.exit("codeFlowValue"), x(O)) : (e.consume(O), k)
    }

    function I(O) {
        return e.exit("codeFenced"), t(O)
    }

    function D(O, L, z) {
        let G = 0;
        return q;

        function q(ee) {
            return O.enter("lineEnding"), O.consume(ee), O.exit("lineEnding"), B
        }

        function B(ee) {
            return O.enter("codeFencedFence"), We(ee) ? ot(O, Q, "linePrefix", r.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4)(ee) : Q(ee)
        }

        function Q(ee) {
            return ee === a ? (O.enter("codeFencedFenceSequence"), U(ee)) : z(ee)
        }

        function U(ee) {
            return ee === a ? (G++, O.consume(ee), U) : G >= s ? (O.exit("codeFencedFenceSequence"), We(ee) ? ot(O, H, "whitespace")(ee) : H(ee)) : z(ee)
        }

        function H(ee) {
            return ee === null || xe(ee) ? (O.exit("codeFencedFence"), L(ee)) : z(ee)
        }
    }
}

function K6(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return s === null ? n(s) : (e.enter("lineEnding"), e.consume(s), e.exit("lineEnding"), l)
    }

    function l(s) {
        return r.parser.lazy[r.now().line] ? n(s) : t(s)
    }
}
const Th = {
        name: "codeIndented",
        tokenize: Y6
    },
    Q6 = {
        tokenize: X6,
        partial: !0
    };

function Y6(e, t, n) {
    const r = this;
    return i;

    function i(d) {
        return e.enter("codeIndented"), ot(e, l, "linePrefix", 4 + 1)(d)
    }

    function l(d) {
        const p = r.events[r.events.length - 1];
        return p && p[1].type === "linePrefix" && p[2].sliceSerialize(p[1], !0).length >= 4 ? s(d) : n(d)
    }

    function s(d) {
        return d === null ? f(d) : xe(d) ? e.attempt(Q6, s, f)(d) : (e.enter("codeFlowValue"), a(d))
    }

    function a(d) {
        return d === null || xe(d) ? (e.exit("codeFlowValue"), s(d)) : (e.consume(d), a)
    }

    function f(d) {
        return e.exit("codeIndented"), t(d)
    }
}

function X6(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return r.parser.lazy[r.now().line] ? n(s) : xe(s) ? (e.enter("lineEnding"), e.consume(s), e.exit("lineEnding"), i) : ot(e, l, "linePrefix", 4 + 1)(s)
    }

    function l(s) {
        const a = r.events[r.events.length - 1];
        return a && a[1].type === "linePrefix" && a[2].sliceSerialize(a[1], !0).length >= 4 ? t(s) : xe(s) ? i(s) : n(s)
    }
}
const Z6 = {
    name: "codeText",
    tokenize: t5,
    resolve: J6,
    previous: e5
};

function J6(e) {
    let t = e.length - 4,
        n = 3,
        r, i;
    if ((e[n][1].type === "lineEnding" || e[n][1].type === "space") && (e[t][1].type === "lineEnding" || e[t][1].type === "space")) {
        for (r = n; ++r < t;)
            if (e[r][1].type === "codeTextData") {
                e[n][1].type = "codeTextPadding", e[t][1].type = "codeTextPadding", n += 2, t -= 2;
                break
            }
    }
    for (r = n - 1, t++; ++r <= t;) i === void 0 ? r !== t && e[r][1].type !== "lineEnding" && (i = r) : (r === t || e[r][1].type === "lineEnding") && (e[i][1].type = "codeTextData", r !== i + 2 && (e[i][1].end = e[r - 1][1].end, e.splice(i + 2, r - i - 2), t -= r - i - 2, r = i + 2), i = void 0);
    return e
}

function e5(e) {
    return e !== 96 || this.events[this.events.length - 1][1].type === "characterEscape"
}

function t5(e, t, n) {
    let r = 0,
        i, l;
    return s;

    function s(h) {
        return e.enter("codeText"), e.enter("codeTextSequence"), a(h)
    }

    function a(h) {
        return h === 96 ? (e.consume(h), r++, a) : (e.exit("codeTextSequence"), f(h))
    }

    function f(h) {
        return h === null ? n(h) : h === 32 ? (e.enter("space"), e.consume(h), e.exit("space"), f) : h === 96 ? (l = e.enter("codeTextSequence"), i = 0, p(h)) : xe(h) ? (e.enter("lineEnding"), e.consume(h), e.exit("lineEnding"), f) : (e.enter("codeTextData"), d(h))
    }

    function d(h) {
        return h === null || h === 32 || h === 96 || xe(h) ? (e.exit("codeTextData"), f(h)) : (e.consume(h), d)
    }

    function p(h) {
        return h === 96 ? (e.consume(h), i++, p) : i === r ? (e.exit("codeTextSequence"), e.exit("codeText"), t(h)) : (l.type = "codeTextData", d(h))
    }
}

function Ob(e) {
    const t = {};
    let n = -1,
        r, i, l, s, a, f, d;
    for (; ++n < e.length;) {
        for (; n in t;) n = t[n];
        if (r = e[n], n && r[1].type === "chunkFlow" && e[n - 1][1].type === "listItemPrefix" && (f = r[1]._tokenizer.events, l = 0, l < f.length && f[l][1].type === "lineEndingBlank" && (l += 2), l < f.length && f[l][1].type === "content"))
            for (; ++l < f.length && f[l][1].type !== "content";) f[l][1].type === "chunkText" && (f[l][1]._isInFirstContentOfListItem = !0, l++);
        if (r[0] === "enter") r[1].contentType && (Object.assign(t, n5(e, n)), n = t[n], d = !0);
        else if (r[1]._container) {
            for (l = n, i = void 0; l-- && (s = e[l], s[1].type === "lineEnding" || s[1].type === "lineEndingBlank");) s[0] === "enter" && (i && (e[i][1].type = "lineEndingBlank"), s[1].type = "lineEnding", i = l);
            i && (r[1].end = Object.assign({}, e[i][1].start), a = e.slice(i, n), a.unshift(r), Kr(e, i, n - i + 1, a))
        }
    }
    return !d
}

function n5(e, t) {
    const n = e[t][1],
        r = e[t][2];
    let i = t - 1;
    const l = [],
        s = n._tokenizer || r.parser[n.contentType](n.start),
        a = s.events,
        f = [],
        d = {};
    let p, h, v = -1,
        m = n,
        E = 0,
        S = 0;
    const A = [S];
    for (; m;) {
        for (; e[++i][1] !== m;);
        l.push(i), m._tokenizer || (p = r.sliceStream(m), m.next || p.push(null), h && s.defineSkip(m.start), m._isInFirstContentOfListItem && (s._gfmTasklistFirstContentOfListItem = !0), s.write(p), m._isInFirstContentOfListItem && (s._gfmTasklistFirstContentOfListItem = void 0)), h = m, m = m.next
    }
    for (m = n; ++v < a.length;) a[v][0] === "exit" && a[v - 1][0] === "enter" && a[v][1].type === a[v - 1][1].type && a[v][1].start.line !== a[v][1].end.line && (S = v + 1, A.push(S), m._tokenizer = void 0, m.previous = void 0, m = m.next);
    for (s.events = [], m ? (m._tokenizer = void 0, m.previous = void 0) : A.pop(), v = A.length; v--;) {
        const y = a.slice(A[v], A[v + 1]),
            x = l.pop();
        f.unshift([x, x + y.length - 1]), Kr(e, x, 2, y)
    }
    for (v = -1; ++v < f.length;) d[E + f[v][0]] = E + f[v][1], E += f[v][1] - f[v][0] - 1;
    return d
}
const r5 = {
        tokenize: l5,
        resolve: o5
    },
    i5 = {
        tokenize: u5,
        partial: !0
    };

function o5(e) {
    return Ob(e), e
}

function l5(e, t) {
    let n;
    return r;

    function r(a) {
        return e.enter("content"), n = e.enter("chunkContent", {
            contentType: "content"
        }), i(a)
    }

    function i(a) {
        return a === null ? l(a) : xe(a) ? e.check(i5, s, l)(a) : (e.consume(a), i)
    }

    function l(a) {
        return e.exit("chunkContent"), e.exit("content"), t(a)
    }

    function s(a) {
        return e.consume(a), e.exit("chunkContent"), n.next = e.enter("chunkContent", {
            contentType: "content",
            previous: n
        }), n = n.next, i
    }
}

function u5(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return e.exit("chunkContent"), e.enter("lineEnding"), e.consume(s), e.exit("lineEnding"), ot(e, l, "linePrefix")
    }

    function l(s) {
        if (s === null || xe(s)) return n(s);
        const a = r.events[r.events.length - 1];
        return !r.parser.constructs.disable.null.includes("codeIndented") && a && a[1].type === "linePrefix" && a[2].sliceSerialize(a[1], !0).length >= 4 ? t(s) : e.interrupt(r.parser.constructs.flow, n, t)(s)
    }
}

function Ib(e, t, n, r, i, l, s, a, f) {
    const d = f || Number.POSITIVE_INFINITY;
    let p = 0;
    return h;

    function h(y) {
        return y === 60 ? (e.enter(r), e.enter(i), e.enter(l), e.consume(y), e.exit(l), v) : y === null || y === 32 || y === 41 || qg(y) ? n(y) : (e.enter(r), e.enter(s), e.enter(a), e.enter("chunkString", {
            contentType: "string"
        }), S(y))
    }

    function v(y) {
        return y === 62 ? (e.enter(l), e.consume(y), e.exit(l), e.exit(i), e.exit(r), t) : (e.enter(a), e.enter("chunkString", {
            contentType: "string"
        }), m(y))
    }

    function m(y) {
        return y === 62 ? (e.exit("chunkString"), e.exit(a), v(y)) : y === null || y === 60 || xe(y) ? n(y) : (e.consume(y), y === 92 ? E : m)
    }

    function E(y) {
        return y === 60 || y === 62 || y === 92 ? (e.consume(y), m) : m(y)
    }

    function S(y) {
        return !p && (y === null || y === 41 || En(y)) ? (e.exit("chunkString"), e.exit(a), e.exit(s), e.exit(r), t(y)) : p < d && y === 40 ? (e.consume(y), p++, S) : y === 41 ? (e.consume(y), p--, S) : y === null || y === 32 || y === 40 || qg(y) ? n(y) : (e.consume(y), y === 92 ? A : S)
    }

    function A(y) {
        return y === 40 || y === 41 || y === 92 ? (e.consume(y), S) : S(y)
    }
}

function Tb(e, t, n, r, i, l) {
    const s = this;
    let a = 0,
        f;
    return d;

    function d(m) {
        return e.enter(r), e.enter(i), e.consume(m), e.exit(i), e.enter(l), p
    }

    function p(m) {
        return a > 999 || m === null || m === 91 || m === 93 && !f || m === 94 && !a && "_hiddenFootnoteSupport" in s.parser.constructs ? n(m) : m === 93 ? (e.exit(l), e.enter(i), e.consume(m), e.exit(i), e.exit(r), t) : xe(m) ? (e.enter("lineEnding"), e.consume(m), e.exit("lineEnding"), p) : (e.enter("chunkString", {
            contentType: "string"
        }), h(m))
    }

    function h(m) {
        return m === null || m === 91 || m === 93 || xe(m) || a++ > 999 ? (e.exit("chunkString"), p(m)) : (e.consume(m), f || (f = !We(m)), m === 92 ? v : h)
    }

    function v(m) {
        return m === 91 || m === 92 || m === 93 ? (e.consume(m), a++, h) : h(m)
    }
}

function Rb(e, t, n, r, i, l) {
    let s;
    return a;

    function a(v) {
        return v === 34 || v === 39 || v === 40 ? (e.enter(r), e.enter(i), e.consume(v), e.exit(i), s = v === 40 ? 41 : v, f) : n(v)
    }

    function f(v) {
        return v === s ? (e.enter(i), e.consume(v), e.exit(i), e.exit(r), t) : (e.enter(l), d(v))
    }

    function d(v) {
        return v === s ? (e.exit(l), f(s)) : v === null ? n(v) : xe(v) ? (e.enter("lineEnding"), e.consume(v), e.exit("lineEnding"), ot(e, d, "linePrefix")) : (e.enter("chunkString", {
            contentType: "string"
        }), p(v))
    }

    function p(v) {
        return v === s || v === null || xe(v) ? (e.exit("chunkString"), d(v)) : (e.consume(v), v === 92 ? h : p)
    }

    function h(v) {
        return v === s || v === 92 ? (e.consume(v), p) : p(v)
    }
}

function ls(e, t) {
    let n;
    return r;

    function r(i) {
        return xe(i) ? (e.enter("lineEnding"), e.consume(i), e.exit("lineEnding"), n = !0, r) : We(i) ? ot(e, r, n ? "linePrefix" : "lineSuffix")(i) : t(i)
    }
}

function $l(e) {
    return e.replace(/[\t\n\r ]+/g, " ").replace(/^ | $/g, "").toLowerCase().toUpperCase()
}
const s5 = {
        name: "definition",
        tokenize: c5
    },
    a5 = {
        tokenize: f5,
        partial: !0
    };

function c5(e, t, n) {
    const r = this;
    let i;
    return l;

    function l(m) {
        return e.enter("definition"), s(m)
    }

    function s(m) {
        return Tb.call(r, e, a, n, "definitionLabel", "definitionLabelMarker", "definitionLabelString")(m)
    }

    function a(m) {
        return i = $l(r.sliceSerialize(r.events[r.events.length - 1][1]).slice(1, -1)), m === 58 ? (e.enter("definitionMarker"), e.consume(m), e.exit("definitionMarker"), f) : n(m)
    }

    function f(m) {
        return En(m) ? ls(e, d)(m) : d(m)
    }

    function d(m) {
        return Ib(e, p, n, "definitionDestination", "definitionDestinationLiteral", "definitionDestinationLiteralMarker", "definitionDestinationRaw", "definitionDestinationString")(m)
    }

    function p(m) {
        return e.attempt(a5, h, h)(m)
    }

    function h(m) {
        return We(m) ? ot(e, v, "whitespace")(m) : v(m)
    }

    function v(m) {
        return m === null || xe(m) ? (e.exit("definition"), r.parser.defined.push(i), t(m)) : n(m)
    }
}

function f5(e, t, n) {
    return r;

    function r(a) {
        return En(a) ? ls(e, i)(a) : n(a)
    }

    function i(a) {
        return Rb(e, l, n, "definitionTitle", "definitionTitleMarker", "definitionTitleString")(a)
    }

    function l(a) {
        return We(a) ? ot(e, s, "whitespace")(a) : s(a)
    }

    function s(a) {
        return a === null || xe(a) ? t(a) : n(a)
    }
}
const d5 = {
    name: "hardBreakEscape",
    tokenize: p5
};

function p5(e, t, n) {
    return r;

    function r(l) {
        return e.enter("hardBreakEscape"), e.consume(l), i
    }

    function i(l) {
        return xe(l) ? (e.exit("hardBreakEscape"), t(l)) : n(l)
    }
}
const h5 = {
    name: "headingAtx",
    tokenize: m5,
    resolve: g5
};

function g5(e, t) {
    let n = e.length - 2,
        r = 3,
        i, l;
    return e[r][1].type === "whitespace" && (r += 2), n - 2 > r && e[n][1].type === "whitespace" && (n -= 2), e[n][1].type === "atxHeadingSequence" && (r === n - 1 || n - 4 > r && e[n - 2][1].type === "whitespace") && (n -= r + 1 === n ? 2 : 4), n > r && (i = {
        type: "atxHeadingText",
        start: e[r][1].start,
        end: e[n][1].end
    }, l = {
        type: "chunkText",
        start: e[r][1].start,
        end: e[n][1].end,
        contentType: "text"
    }, Kr(e, r, n - r + 1, [
        ["enter", i, t],
        ["enter", l, t],
        ["exit", l, t],
        ["exit", i, t]
    ])), e
}

function m5(e, t, n) {
    let r = 0;
    return i;

    function i(p) {
        return e.enter("atxHeading"), l(p)
    }

    function l(p) {
        return e.enter("atxHeadingSequence"), s(p)
    }

    function s(p) {
        return p === 35 && r++ < 6 ? (e.consume(p), s) : p === null || En(p) ? (e.exit("atxHeadingSequence"), a(p)) : n(p)
    }

    function a(p) {
        return p === 35 ? (e.enter("atxHeadingSequence"), f(p)) : p === null || xe(p) ? (e.exit("atxHeading"), t(p)) : We(p) ? ot(e, a, "whitespace")(p) : (e.enter("atxHeadingText"), d(p))
    }

    function f(p) {
        return p === 35 ? (e.consume(p), f) : (e.exit("atxHeadingSequence"), a(p))
    }

    function d(p) {
        return p === null || p === 35 || En(p) ? (e.exit("atxHeadingText"), a(p)) : (e.consume(p), d)
    }
}
const v5 = ["address", "article", "aside", "base", "basefont", "blockquote", "body", "caption", "center", "col", "colgroup", "dd", "details", "dialog", "dir", "div", "dl", "dt", "fieldset", "figcaption", "figure", "footer", "form", "frame", "frameset", "h1", "h2", "h3", "h4", "h5", "h6", "head", "header", "hr", "html", "iframe", "legend", "li", "link", "main", "menu", "menuitem", "nav", "noframes", "ol", "optgroup", "option", "p", "param", "search", "section", "summary", "table", "tbody", "td", "tfoot", "th", "thead", "title", "tr", "track", "ul"],
    eS = ["pre", "script", "style", "textarea"],
    y5 = {
        name: "htmlFlow",
        tokenize: E5,
        resolveTo: S5,
        concrete: !0
    },
    w5 = {
        tokenize: k5,
        partial: !0
    },
    x5 = {
        tokenize: C5,
        partial: !0
    };

function S5(e) {
    let t = e.length;
    for (; t-- && !(e[t][0] === "enter" && e[t][1].type === "htmlFlow"););
    return t > 1 && e[t - 2][1].type === "linePrefix" && (e[t][1].start = e[t - 2][1].start, e[t + 1][1].start = e[t - 2][1].start, e.splice(t - 2, 2)), e
}

function E5(e, t, n) {
    const r = this;
    let i, l, s, a, f;
    return d;

    function d(T) {
        return p(T)
    }

    function p(T) {
        return e.enter("htmlFlow"), e.enter("htmlFlowData"), e.consume(T), h
    }

    function h(T) {
        return T === 33 ? (e.consume(T), v) : T === 47 ? (e.consume(T), l = !0, S) : T === 63 ? (e.consume(T), i = 3, r.interrupt ? t : _) : Br(T) ? (e.consume(T), s = String.fromCharCode(T), A) : n(T)
    }

    function v(T) {
        return T === 45 ? (e.consume(T), i = 2, m) : T === 91 ? (e.consume(T), i = 5, a = 0, E) : Br(T) ? (e.consume(T), i = 4, r.interrupt ? t : _) : n(T)
    }

    function m(T) {
        return T === 45 ? (e.consume(T), r.interrupt ? t : _) : n(T)
    }

    function E(T) {
        const de = "CDATA[";
        return T === de.charCodeAt(a++) ? (e.consume(T), a === de.length ? r.interrupt ? t : Q : E) : n(T)
    }

    function S(T) {
        return Br(T) ? (e.consume(T), s = String.fromCharCode(T), A) : n(T)
    }

    function A(T) {
        if (T === null || T === 47 || T === 62 || En(T)) {
            const de = T === 47,
                Re = s.toLowerCase();
            return !de && !l && eS.includes(Re) ? (i = 1, r.interrupt ? t(T) : Q(T)) : v5.includes(s.toLowerCase()) ? (i = 6, de ? (e.consume(T), y) : r.interrupt ? t(T) : Q(T)) : (i = 7, r.interrupt && !r.parser.lazy[r.now().line] ? n(T) : l ? x(T) : k(T))
        }
        return T === 45 || Mn(T) ? (e.consume(T), s += String.fromCharCode(T), A) : n(T)
    }

    function y(T) {
        return T === 62 ? (e.consume(T), r.interrupt ? t : Q) : n(T)
    }

    function x(T) {
        return We(T) ? (e.consume(T), x) : q(T)
    }

    function k(T) {
        return T === 47 ? (e.consume(T), q) : T === 58 || T === 95 || Br(T) ? (e.consume(T), I) : We(T) ? (e.consume(T), k) : q(T)
    }

    function I(T) {
        return T === 45 || T === 46 || T === 58 || T === 95 || Mn(T) ? (e.consume(T), I) : D(T)
    }

    function D(T) {
        return T === 61 ? (e.consume(T), O) : We(T) ? (e.consume(T), D) : k(T)
    }

    function O(T) {
        return T === null || T === 60 || T === 61 || T === 62 || T === 96 ? n(T) : T === 34 || T === 39 ? (e.consume(T), f = T, L) : We(T) ? (e.consume(T), O) : z(T)
    }

    function L(T) {
        return T === f ? (e.consume(T), f = null, G) : T === null || xe(T) ? n(T) : (e.consume(T), L)
    }

    function z(T) {
        return T === null || T === 34 || T === 39 || T === 47 || T === 60 || T === 61 || T === 62 || T === 96 || En(T) ? D(T) : (e.consume(T), z)
    }

    function G(T) {
        return T === 47 || T === 62 || We(T) ? k(T) : n(T)
    }

    function q(T) {
        return T === 62 ? (e.consume(T), B) : n(T)
    }

    function B(T) {
        return T === null || xe(T) ? Q(T) : We(T) ? (e.consume(T), B) : n(T)
    }

    function Q(T) {
        return T === 45 && i === 2 ? (e.consume(T), le) : T === 60 && i === 1 ? (e.consume(T), oe) : T === 62 && i === 4 ? (e.consume(T), ne) : T === 63 && i === 3 ? (e.consume(T), _) : T === 93 && i === 5 ? (e.consume(T), Z) : xe(T) && (i === 6 || i === 7) ? (e.exit("htmlFlowData"), e.check(w5, ae, U)(T)) : T === null || xe(T) ? (e.exit("htmlFlowData"), U(T)) : (e.consume(T), Q)
    }

    function U(T) {
        return e.check(x5, H, ae)(T)
    }

    function H(T) {
        return e.enter("lineEnding"), e.consume(T), e.exit("lineEnding"), ee
    }

    function ee(T) {
        return T === null || xe(T) ? U(T) : (e.enter("htmlFlowData"), Q(T))
    }

    function le(T) {
        return T === 45 ? (e.consume(T), _) : Q(T)
    }

    function oe(T) {
        return T === 47 ? (e.consume(T), s = "", $) : Q(T)
    }

    function $(T) {
        if (T === 62) {
            const de = s.toLowerCase();
            return eS.includes(de) ? (e.consume(T), ne) : Q(T)
        }
        return Br(T) && s.length < 8 ? (e.consume(T), s += String.fromCharCode(T), $) : Q(T)
    }

    function Z(T) {
        return T === 93 ? (e.consume(T), _) : Q(T)
    }

    function _(T) {
        return T === 62 ? (e.consume(T), ne) : T === 45 && i === 2 ? (e.consume(T), _) : Q(T)
    }

    function ne(T) {
        return T === null || xe(T) ? (e.exit("htmlFlowData"), ae(T)) : (e.consume(T), ne)
    }

    function ae(T) {
        return e.exit("htmlFlow"), t(T)
    }
}

function C5(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return xe(s) ? (e.enter("lineEnding"), e.consume(s), e.exit("lineEnding"), l) : n(s)
    }

    function l(s) {
        return r.parser.lazy[r.now().line] ? n(s) : t(s)
    }
}

function k5(e, t, n) {
    return r;

    function r(i) {
        return e.enter("lineEnding"), e.consume(i), e.exit("lineEnding"), e.attempt(rd, t, n)
    }
}
const b5 = {
    name: "htmlText",
    tokenize: _5
};

function _5(e, t, n) {
    const r = this;
    let i, l, s;
    return a;

    function a(_) {
        return e.enter("htmlText"), e.enter("htmlTextData"), e.consume(_), f
    }

    function f(_) {
        return _ === 33 ? (e.consume(_), d) : _ === 47 ? (e.consume(_), D) : _ === 63 ? (e.consume(_), k) : Br(_) ? (e.consume(_), z) : n(_)
    }

    function d(_) {
        return _ === 45 ? (e.consume(_), p) : _ === 91 ? (e.consume(_), l = 0, E) : Br(_) ? (e.consume(_), x) : n(_)
    }

    function p(_) {
        return _ === 45 ? (e.consume(_), m) : n(_)
    }

    function h(_) {
        return _ === null ? n(_) : _ === 45 ? (e.consume(_), v) : xe(_) ? (s = h, oe(_)) : (e.consume(_), h)
    }

    function v(_) {
        return _ === 45 ? (e.consume(_), m) : h(_)
    }

    function m(_) {
        return _ === 62 ? le(_) : _ === 45 ? v(_) : h(_)
    }

    function E(_) {
        const ne = "CDATA[";
        return _ === ne.charCodeAt(l++) ? (e.consume(_), l === ne.length ? S : E) : n(_)
    }

    function S(_) {
        return _ === null ? n(_) : _ === 93 ? (e.consume(_), A) : xe(_) ? (s = S, oe(_)) : (e.consume(_), S)
    }

    function A(_) {
        return _ === 93 ? (e.consume(_), y) : S(_)
    }

    function y(_) {
        return _ === 62 ? le(_) : _ === 93 ? (e.consume(_), y) : S(_)
    }

    function x(_) {
        return _ === null || _ === 62 ? le(_) : xe(_) ? (s = x, oe(_)) : (e.consume(_), x)
    }

    function k(_) {
        return _ === null ? n(_) : _ === 63 ? (e.consume(_), I) : xe(_) ? (s = k, oe(_)) : (e.consume(_), k)
    }

    function I(_) {
        return _ === 62 ? le(_) : k(_)
    }

    function D(_) {
        return Br(_) ? (e.consume(_), O) : n(_)
    }

    function O(_) {
        return _ === 45 || Mn(_) ? (e.consume(_), O) : L(_)
    }

    function L(_) {
        return xe(_) ? (s = L, oe(_)) : We(_) ? (e.consume(_), L) : le(_)
    }

    function z(_) {
        return _ === 45 || Mn(_) ? (e.consume(_), z) : _ === 47 || _ === 62 || En(_) ? G(_) : n(_)
    }

    function G(_) {
        return _ === 47 ? (e.consume(_), le) : _ === 58 || _ === 95 || Br(_) ? (e.consume(_), q) : xe(_) ? (s = G, oe(_)) : We(_) ? (e.consume(_), G) : le(_)
    }

    function q(_) {
        return _ === 45 || _ === 46 || _ === 58 || _ === 95 || Mn(_) ? (e.consume(_), q) : B(_)
    }

    function B(_) {
        return _ === 61 ? (e.consume(_), Q) : xe(_) ? (s = B, oe(_)) : We(_) ? (e.consume(_), B) : G(_)
    }

    function Q(_) {
        return _ === null || _ === 60 || _ === 61 || _ === 62 || _ === 96 ? n(_) : _ === 34 || _ === 39 ? (e.consume(_), i = _, U) : xe(_) ? (s = Q, oe(_)) : We(_) ? (e.consume(_), Q) : (e.consume(_), H)
    }

    function U(_) {
        return _ === i ? (e.consume(_), i = void 0, ee) : _ === null ? n(_) : xe(_) ? (s = U, oe(_)) : (e.consume(_), U)
    }

    function H(_) {
        return _ === null || _ === 34 || _ === 39 || _ === 60 || _ === 61 || _ === 96 ? n(_) : _ === 47 || _ === 62 || En(_) ? G(_) : (e.consume(_), H)
    }

    function ee(_) {
        return _ === 47 || _ === 62 || En(_) ? G(_) : n(_)
    }

    function le(_) {
        return _ === 62 ? (e.consume(_), e.exit("htmlTextData"), e.exit("htmlText"), t) : n(_)
    }

    function oe(_) {
        return e.exit("htmlTextData"), e.enter("lineEnding"), e.consume(_), e.exit("lineEnding"), $
    }

    function $(_) {
        return We(_) ? ot(e, Z, "linePrefix", r.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4)(_) : Z(_)
    }

    function Z(_) {
        return e.enter("htmlTextData"), s(_)
    }
}
const $v = {
        name: "labelEnd",
        tokenize: A5,
        resolveTo: P5,
        resolveAll: R5
    },
    O5 = {
        tokenize: D5
    },
    I5 = {
        tokenize: N5
    },
    T5 = {
        tokenize: L5
    };

function R5(e) {
    let t = -1;
    for (; ++t < e.length;) {
        const n = e[t][1];
        (n.type === "labelImage" || n.type === "labelLink" || n.type === "labelEnd") && (e.splice(t + 1, n.type === "labelImage" ? 4 : 2), n.type = "data", t++)
    }
    return e
}

function P5(e, t) {
    let n = e.length,
        r = 0,
        i, l, s, a;
    for (; n--;)
        if (i = e[n][1], l) {
            if (i.type === "link" || i.type === "labelLink" && i._inactive) break;
            e[n][0] === "enter" && i.type === "labelLink" && (i._inactive = !0)
        } else if (s) {
        if (e[n][0] === "enter" && (i.type === "labelImage" || i.type === "labelLink") && !i._balanced && (l = n, i.type !== "labelLink")) {
            r = 2;
            break
        }
    } else i.type === "labelEnd" && (s = n);
    const f = {
            type: e[l][1].type === "labelLink" ? "link" : "image",
            start: Object.assign({}, e[l][1].start),
            end: Object.assign({}, e[e.length - 1][1].end)
        },
        d = {
            type: "label",
            start: Object.assign({}, e[l][1].start),
            end: Object.assign({}, e[s][1].end)
        },
        p = {
            type: "labelText",
            start: Object.assign({}, e[l + r + 2][1].end),
            end: Object.assign({}, e[s - 2][1].start)
        };
    return a = [
        ["enter", f, t],
        ["enter", d, t]
    ], a = lr(a, e.slice(l + 1, l + r + 3)), a = lr(a, [
        ["enter", p, t]
    ]), a = lr(a, Fv(t.parser.constructs.insideSpan.null, e.slice(l + r + 4, s - 3), t)), a = lr(a, [
        ["exit", p, t], e[s - 2], e[s - 1],
        ["exit", d, t]
    ]), a = lr(a, e.slice(s + 1)), a = lr(a, [
        ["exit", f, t]
    ]), Kr(e, l, e.length, a), e
}

function A5(e, t, n) {
    const r = this;
    let i = r.events.length,
        l, s;
    for (; i--;)
        if ((r.events[i][1].type === "labelImage" || r.events[i][1].type === "labelLink") && !r.events[i][1]._balanced) {
            l = r.events[i][1];
            break
        } return a;

    function a(v) {
        return l ? l._inactive ? h(v) : (s = r.parser.defined.includes($l(r.sliceSerialize({
            start: l.end,
            end: r.now()
        }))), e.enter("labelEnd"), e.enter("labelMarker"), e.consume(v), e.exit("labelMarker"), e.exit("labelEnd"), f) : n(v)
    }

    function f(v) {
        return v === 40 ? e.attempt(O5, p, s ? p : h)(v) : v === 91 ? e.attempt(I5, p, s ? d : h)(v) : s ? p(v) : h(v)
    }

    function d(v) {
        return e.attempt(T5, p, h)(v)
    }

    function p(v) {
        return t(v)
    }

    function h(v) {
        return l._balanced = !0, n(v)
    }
}

function D5(e, t, n) {
    return r;

    function r(h) {
        return e.enter("resource"), e.enter("resourceMarker"), e.consume(h), e.exit("resourceMarker"), i
    }

    function i(h) {
        return En(h) ? ls(e, l)(h) : l(h)
    }

    function l(h) {
        return h === 41 ? p(h) : Ib(e, s, a, "resourceDestination", "resourceDestinationLiteral", "resourceDestinationLiteralMarker", "resourceDestinationRaw", "resourceDestinationString", 32)(h)
    }

    function s(h) {
        return En(h) ? ls(e, f)(h) : p(h)
    }

    function a(h) {
        return n(h)
    }

    function f(h) {
        return h === 34 || h === 39 || h === 40 ? Rb(e, d, n, "resourceTitle", "resourceTitleMarker", "resourceTitleString")(h) : p(h)
    }

    function d(h) {
        return En(h) ? ls(e, p)(h) : p(h)
    }

    function p(h) {
        return h === 41 ? (e.enter("resourceMarker"), e.consume(h), e.exit("resourceMarker"), e.exit("resource"), t) : n(h)
    }
}

function N5(e, t, n) {
    const r = this;
    return i;

    function i(a) {
        return Tb.call(r, e, l, s, "reference", "referenceMarker", "referenceString")(a)
    }

    function l(a) {
        return r.parser.defined.includes($l(r.sliceSerialize(r.events[r.events.length - 1][1]).slice(1, -1))) ? t(a) : n(a)
    }

    function s(a) {
        return n(a)
    }
}

function L5(e, t, n) {
    return r;

    function r(l) {
        return e.enter("reference"), e.enter("referenceMarker"), e.consume(l), e.exit("referenceMarker"), i
    }

    function i(l) {
        return l === 93 ? (e.enter("referenceMarker"), e.consume(l), e.exit("referenceMarker"), e.exit("reference"), t) : n(l)
    }
}
const M5 = {
    name: "labelStartImage",
    tokenize: F5,
    resolveAll: $v.resolveAll
};

function F5(e, t, n) {
    const r = this;
    return i;

    function i(a) {
        return e.enter("labelImage"), e.enter("labelImageMarker"), e.consume(a), e.exit("labelImageMarker"), l
    }

    function l(a) {
        return a === 91 ? (e.enter("labelMarker"), e.consume(a), e.exit("labelMarker"), e.exit("labelImage"), s) : n(a)
    }

    function s(a) {
        return a === 94 && "_hiddenFootnoteSupport" in r.parser.constructs ? n(a) : t(a)
    }
}
const z5 = {
    name: "labelStartLink",
    tokenize: $5,
    resolveAll: $v.resolveAll
};

function $5(e, t, n) {
    const r = this;
    return i;

    function i(s) {
        return e.enter("labelLink"), e.enter("labelMarker"), e.consume(s), e.exit("labelMarker"), e.exit("labelLink"), l
    }

    function l(s) {
        return s === 94 && "_hiddenFootnoteSupport" in r.parser.constructs ? n(s) : t(s)
    }
}
const Rh = {
    name: "lineEnding",
    tokenize: B5
};

function B5(e, t) {
    return n;

    function n(r) {
        return e.enter("lineEnding"), e.consume(r), e.exit("lineEnding"), ot(e, t, "linePrefix")
    }
}
const mc = {
    name: "thematicBreak",
    tokenize: U5
};

function U5(e, t, n) {
    let r = 0,
        i;
    return l;

    function l(d) {
        return e.enter("thematicBreak"), s(d)
    }

    function s(d) {
        return i = d, a(d)
    }

    function a(d) {
        return d === i ? (e.enter("thematicBreakSequence"), f(d)) : r >= 3 && (d === null || xe(d)) ? (e.exit("thematicBreak"), t(d)) : n(d)
    }

    function f(d) {
        return d === i ? (e.consume(d), r++, f) : (e.exit("thematicBreakSequence"), We(d) ? ot(e, a, "whitespace")(d) : a(d))
    }
}
const hn = {
        name: "list",
        tokenize: W5,
        continuation: {
            tokenize: V5
        },
        exit: q5
    },
    H5 = {
        tokenize: K5,
        partial: !0
    },
    j5 = {
        tokenize: G5,
        partial: !0
    };

function W5(e, t, n) {
    const r = this,
        i = r.events[r.events.length - 1];
    let l = i && i[1].type === "linePrefix" ? i[2].sliceSerialize(i[1], !0).length : 0,
        s = 0;
    return a;

    function a(m) {
        const E = r.containerState.type || (m === 42 || m === 43 || m === 45 ? "listUnordered" : "listOrdered");
        if (E === "listUnordered" ? !r.containerState.marker || m === r.containerState.marker : Kg(m)) {
            if (r.containerState.type || (r.containerState.type = E, e.enter(E, {
                    _container: !0
                })), E === "listUnordered") return e.enter("listItemPrefix"), m === 42 || m === 45 ? e.check(mc, n, d)(m) : d(m);
            if (!r.interrupt || m === 49) return e.enter("listItemPrefix"), e.enter("listItemValue"), f(m)
        }
        return n(m)
    }

    function f(m) {
        return Kg(m) && ++s < 10 ? (e.consume(m), f) : (!r.interrupt || s < 2) && (r.containerState.marker ? m === r.containerState.marker : m === 41 || m === 46) ? (e.exit("listItemValue"), d(m)) : n(m)
    }

    function d(m) {
        return e.enter("listItemMarker"), e.consume(m), e.exit("listItemMarker"), r.containerState.marker = r.containerState.marker || m, e.check(rd, r.interrupt ? n : p, e.attempt(H5, v, h))
    }

    function p(m) {
        return r.containerState.initialBlankLine = !0, l++, v(m)
    }

    function h(m) {
        return We(m) ? (e.enter("listItemPrefixWhitespace"), e.consume(m), e.exit("listItemPrefixWhitespace"), v) : n(m)
    }

    function v(m) {
        return r.containerState.size = l + r.sliceSerialize(e.exit("listItemPrefix"), !0).length, t(m)
    }
}

function V5(e, t, n) {
    const r = this;
    return r.containerState._closeFlow = void 0, e.check(rd, i, l);

    function i(a) {
        return r.containerState.furtherBlankLines = r.containerState.furtherBlankLines || r.containerState.initialBlankLine, ot(e, t, "listItemIndent", r.containerState.size + 1)(a)
    }

    function l(a) {
        return r.containerState.furtherBlankLines || !We(a) ? (r.containerState.furtherBlankLines = void 0, r.containerState.initialBlankLine = void 0, s(a)) : (r.containerState.furtherBlankLines = void 0, r.containerState.initialBlankLine = void 0, e.attempt(j5, t, s)(a))
    }

    function s(a) {
        return r.containerState._closeFlow = !0, r.interrupt = void 0, ot(e, e.attempt(hn, t, n), "linePrefix", r.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4)(a)
    }
}

function G5(e, t, n) {
    const r = this;
    return ot(e, i, "listItemIndent", r.containerState.size + 1);

    function i(l) {
        const s = r.events[r.events.length - 1];
        return s && s[1].type === "listItemIndent" && s[2].sliceSerialize(s[1], !0).length === r.containerState.size ? t(l) : n(l)
    }
}

function q5(e) {
    e.exit(this.containerState.type)
}

function K5(e, t, n) {
    const r = this;
    return ot(e, i, "listItemPrefixWhitespace", r.parser.constructs.disable.null.includes("codeIndented") ? void 0 : 4 + 1);

    function i(l) {
        const s = r.events[r.events.length - 1];
        return !We(l) && s && s[1].type === "listItemPrefixWhitespace" ? t(l) : n(l)
    }
}
const tS = {
    name: "setextUnderline",
    tokenize: Y5,
    resolveTo: Q5
};

function Q5(e, t) {
    let n = e.length,
        r, i, l;
    for (; n--;)
        if (e[n][0] === "enter") {
            if (e[n][1].type === "content") {
                r = n;
                break
            }
            e[n][1].type === "paragraph" && (i = n)
        } else e[n][1].type === "content" && e.splice(n, 1), !l && e[n][1].type === "definition" && (l = n);
    const s = {
        type: "setextHeading",
        start: Object.assign({}, e[i][1].start),
        end: Object.assign({}, e[e.length - 1][1].end)
    };
    return e[i][1].type = "setextHeadingText", l ? (e.splice(i, 0, ["enter", s, t]), e.splice(l + 1, 0, ["exit", e[r][1], t]), e[r][1].end = Object.assign({}, e[l][1].end)) : e[r][1] = s, e.push(["exit", s, t]), e
}

function Y5(e, t, n) {
    const r = this;
    let i;
    return l;

    function l(d) {
        let p = r.events.length,
            h;
        for (; p--;)
            if (r.events[p][1].type !== "lineEnding" && r.events[p][1].type !== "linePrefix" && r.events[p][1].type !== "content") {
                h = r.events[p][1].type === "paragraph";
                break
            } return !r.parser.lazy[r.now().line] && (r.interrupt || h) ? (e.enter("setextHeadingLine"), i = d, s(d)) : n(d)
    }

    function s(d) {
        return e.enter("setextHeadingLineSequence"), a(d)
    }

    function a(d) {
        return d === i ? (e.consume(d), a) : (e.exit("setextHeadingLineSequence"), We(d) ? ot(e, f, "lineSuffix")(d) : f(d))
    }

    function f(d) {
        return d === null || xe(d) ? (e.exit("setextHeadingLine"), t(d)) : n(d)
    }
}
const X5 = {
    tokenize: Z5
};

function Z5(e) {
    const t = this,
        n = e.attempt(rd, r, e.attempt(this.parser.constructs.flowInitial, i, ot(e, e.attempt(this.parser.constructs.flow, i, e.attempt(r5, i)), "linePrefix")));
    return n;

    function r(l) {
        if (l === null) {
            e.consume(l);
            return
        }
        return e.enter("lineEndingBlank"), e.consume(l), e.exit("lineEndingBlank"), t.currentConstruct = void 0, n
    }

    function i(l) {
        if (l === null) {
            e.consume(l);
            return
        }
        return e.enter("lineEnding"), e.consume(l), e.exit("lineEnding"), t.currentConstruct = void 0, n
    }
}
const J5 = {
        resolveAll: Ab()
    },
    eB = Pb("string"),
    tB = Pb("text");

function Pb(e) {
    return {
        tokenize: t,
        resolveAll: Ab(e === "text" ? nB : void 0)
    };

    function t(n) {
        const r = this,
            i = this.parser.constructs[e],
            l = n.attempt(i, s, a);
        return s;

        function s(p) {
            return d(p) ? l(p) : a(p)
        }

        function a(p) {
            if (p === null) {
                n.consume(p);
                return
            }
            return n.enter("data"), n.consume(p), f
        }

        function f(p) {
            return d(p) ? (n.exit("data"), l(p)) : (n.consume(p), f)
        }

        function d(p) {
            if (p === null) return !0;
            const h = i[p];
            let v = -1;
            if (h)
                for (; ++v < h.length;) {
                    const m = h[v];
                    if (!m.previous || m.previous.call(r, r.previous)) return !0
                }
            return !1
        }
    }
}

function Ab(e) {
    return t;

    function t(n, r) {
        let i = -1,
            l;
        for (; ++i <= n.length;) l === void 0 ? n[i] && n[i][1].type === "data" && (l = i, i++) : (!n[i] || n[i][1].type !== "data") && (i !== l + 2 && (n[l][1].end = n[i - 1][1].end, n.splice(l + 2, i - l - 2), i = l + 2), l = void 0);
        return e ? e(n, r) : n
    }
}

function nB(e, t) {
    let n = 0;
    for (; ++n <= e.length;)
        if ((n === e.length || e[n][1].type === "lineEnding") && e[n - 1][1].type === "data") {
            const r = e[n - 1][1],
                i = t.sliceStream(r);
            let l = i.length,
                s = -1,
                a = 0,
                f;
            for (; l--;) {
                const d = i[l];
                if (typeof d == "string") {
                    for (s = d.length; d.charCodeAt(s - 1) === 32;) a++, s--;
                    if (s) break;
                    s = -1
                } else if (d === -2) f = !0, a++;
                else if (d !== -1) {
                    l++;
                    break
                }
            }
            if (a) {
                const d = {
                    type: n === e.length || f || a < 2 ? "lineSuffix" : "hardBreakTrailing",
                    start: {
                        line: r.end.line,
                        column: r.end.column - a,
                        offset: r.end.offset - a,
                        _index: r.start._index + l,
                        _bufferIndex: l ? s : r.start._bufferIndex + s
                    },
                    end: Object.assign({}, r.end)
                };
                r.end = Object.assign({}, d.start), r.start.offset === r.end.offset ? Object.assign(r, d) : (e.splice(n, 0, ["enter", d, t], ["exit", d, t]), n += 2)
            }
            n++
        } return e
}

function rB(e, t, n) {
    let r = Object.assign(n ? Object.assign({}, n) : {
        line: 1,
        column: 1,
        offset: 0
    }, {
        _index: 0,
        _bufferIndex: -1
    });
    const i = {},
        l = [];
    let s = [],
        a = [];
    const f = {
            consume: x,
            enter: k,
            exit: I,
            attempt: L(D),
            check: L(O),
            interrupt: L(O, {
                interrupt: !0
            })
        },
        d = {
            previous: null,
            code: null,
            containerState: {},
            events: [],
            parser: e,
            sliceStream: m,
            sliceSerialize: v,
            now: E,
            defineSkip: S,
            write: h
        };
    let p = t.tokenize.call(d, f);
    return t.resolveAll && l.push(t), d;

    function h(B) {
        return s = lr(s, B), A(), s[s.length - 1] !== null ? [] : (z(t, 0), d.events = Fv(l, d.events, d), d.events)
    }

    function v(B, Q) {
        return oB(m(B), Q)
    }

    function m(B) {
        return iB(s, B)
    }

    function E() {
        const {
            line: B,
            column: Q,
            offset: U,
            _index: H,
            _bufferIndex: ee
        } = r;
        return {
            line: B,
            column: Q,
            offset: U,
            _index: H,
            _bufferIndex: ee
        }
    }

    function S(B) {
        i[B.line] = B.column, q()
    }

    function A() {
        let B;
        for (; r._index < s.length;) {
            const Q = s[r._index];
            if (typeof Q == "string")
                for (B = r._index, r._bufferIndex < 0 && (r._bufferIndex = 0); r._index === B && r._bufferIndex < Q.length;) y(Q.charCodeAt(r._bufferIndex));
            else y(Q)
        }
    }

    function y(B) {
        p = p(B)
    }

    function x(B) {
        xe(B) ? (r.line++, r.column = 1, r.offset += B === -3 ? 2 : 1, q()) : B !== -1 && (r.column++, r.offset++), r._bufferIndex < 0 ? r._index++ : (r._bufferIndex++, r._bufferIndex === s[r._index].length && (r._bufferIndex = -1, r._index++)), d.previous = B
    }

    function k(B, Q) {
        const U = Q || {};
        return U.type = B, U.start = E(), d.events.push(["enter", U, d]), a.push(U), U
    }

    function I(B) {
        const Q = a.pop();
        return Q.end = E(), d.events.push(["exit", Q, d]), Q
    }

    function D(B, Q) {
        z(B, Q.from)
    }

    function O(B, Q) {
        Q.restore()
    }

    function L(B, Q) {
        return U;

        function U(H, ee, le) {
            let oe, $, Z, _;
            return Array.isArray(H) ? ae(H) : "tokenize" in H ? ae([H]) : ne(H);

            function ne(me) {
                return Ae;

                function Ae(Se) {
                    const Me = Se !== null && me[Se],
                        Ie = Se !== null && me.null,
                        Be = [...Array.isArray(Me) ? Me : Me ? [Me] : [], ...Array.isArray(Ie) ? Ie : Ie ? [Ie] : []];
                    return ae(Be)(Se)
                }
            }

            function ae(me) {
                return oe = me, $ = 0, me.length === 0 ? le : T(me[$])
            }

            function T(me) {
                return Ae;

                function Ae(Se) {
                    return _ = G(), Z = me, me.partial || (d.currentConstruct = me), me.name && d.parser.constructs.disable.null.includes(me.name) ? Re() : me.tokenize.call(Q ? Object.assign(Object.create(d), Q) : d, f, de, Re)(Se)
                }
            }

            function de(me) {
                return B(Z, _), ee
            }

            function Re(me) {
                return _.restore(), ++$ < oe.length ? T(oe[$]) : le
            }
        }
    }

    function z(B, Q) {
        B.resolveAll && !l.includes(B) && l.push(B), B.resolve && Kr(d.events, Q, d.events.length - Q, B.resolve(d.events.slice(Q), d)), B.resolveTo && (d.events = B.resolveTo(d.events, d))
    }

    function G() {
        const B = E(),
            Q = d.previous,
            U = d.currentConstruct,
            H = d.events.length,
            ee = Array.from(a);
        return {
            restore: le,
            from: H
        };

        function le() {
            r = B, d.previous = Q, d.currentConstruct = U, d.events.length = H, a = ee, q()
        }
    }

    function q() {
        r.line in i && r.column < 2 && (r.column = i[r.line], r.offset += i[r.line] - 1)
    }
}

function iB(e, t) {
    const n = t.start._index,
        r = t.start._bufferIndex,
        i = t.end._index,
        l = t.end._bufferIndex;
    let s;
    if (n === i) s = [e[n].slice(r, l)];
    else {
        if (s = e.slice(n, i), r > -1) {
            const a = s[0];
            typeof a == "string" ? s[0] = a.slice(r) : s.shift()
        }
        l > 0 && s.push(e[i].slice(0, l))
    }
    return s
}

function oB(e, t) {
    let n = -1;
    const r = [];
    let i;
    for (; ++n < e.length;) {
        const l = e[n];
        let s;
        if (typeof l == "string") s = l;
        else switch (l) {
            case -5: {
                s = "\r";
                break
            }
            case -4: {
                s = `
`;
                break
            }
            case -3: {
                s = `\r
`;
                break
            }
            case -2: {
                s = t ? " " : "	";
                break
            }
            case -1: {
                if (!t && i) continue;
                s = " ";
                break
            }
            default:
                s = String.fromCharCode(l)
        }
        i = l === -2, r.push(s)
    }
    return r.join("")
}
const lB = {
        42: hn,
        43: hn,
        45: hn,
        48: hn,
        49: hn,
        50: hn,
        51: hn,
        52: hn,
        53: hn,
        54: hn,
        55: hn,
        56: hn,
        57: hn,
        62: kb
    },
    uB = {
        91: s5
    },
    sB = {
        [-2]: Th,
        [-1]: Th,
        32: Th
    },
    aB = {
        35: h5,
        42: mc,
        45: [tS, mc],
        60: y5,
        61: tS,
        95: mc,
        96: Jx,
        126: Jx
    },
    cB = {
        38: _b,
        92: bb
    },
    fB = {
        [-5]: Rh,
        [-4]: Rh,
        [-3]: Rh,
        33: M5,
        38: _b,
        42: Qg,
        60: [$6, b5],
        91: z5,
        92: [d5, bb],
        93: $v,
        95: Qg,
        96: Z6
    },
    dB = {
        null: [Qg, J5]
    },
    pB = {
        null: [42, 95]
    },
    hB = {
        null: []
    },
    gB = Object.freeze(Object.defineProperty({
        __proto__: null,
        attentionMarkers: pB,
        contentInitial: uB,
        disable: hB,
        document: lB,
        flow: aB,
        flowInitial: sB,
        insideSpan: dB,
        string: cB,
        text: fB
    }, Symbol.toStringTag, {
        value: "Module"
    }));

function mB(e) {
    const n = C6([gB, ...(e || {}).extensions || []]),
        r = {
            defined: [],
            lazy: {},
            constructs: n,
            content: i(A6),
            document: i(N6),
            flow: i(X5),
            string: i(eB),
            text: i(tB)
        };
    return r;

    function i(l) {
        return s;

        function s(a) {
            return rB(r, l, a)
        }
    }
}
const nS = /[\0\t\n\r]/g;

function vB() {
    let e = 1,
        t = "",
        n = !0,
        r;
    return i;

    function i(l, s, a) {
        const f = [];
        let d, p, h, v, m;
        for (l = t + l.toString(s), h = 0, t = "", n && (l.charCodeAt(0) === 65279 && h++, n = void 0); h < l.length;) {
            if (nS.lastIndex = h, d = nS.exec(l), v = d && d.index !== void 0 ? d.index : l.length, m = l.charCodeAt(v), !d) {
                t = l.slice(h);
                break
            }
            if (m === 10 && h === v && r) f.push(-3), r = void 0;
            else switch (r && (f.push(-5), r = void 0), h < v && (f.push(l.slice(h, v)), e += v - h), m) {
                case 0: {
                    f.push(65533), e++;
                    break
                }
                case 9: {
                    for (p = Math.ceil(e / 4) * 4, f.push(-2); e++ < p;) f.push(-1);
                    break
                }
                case 10: {
                    f.push(-4), e = 1;
                    break
                }
                default:
                    r = !0, e = 1
            }
            h = v + 1
        }
        return a && (r && f.push(-5), t && f.push(t), f.push(null)), f
    }
}

function yB(e) {
    for (; !Ob(e););
    return e
}

function Db(e, t) {
    const n = Number.parseInt(e, t);
    return n < 9 || n === 11 || n > 13 && n < 32 || n > 126 && n < 160 || n > 55295 && n < 57344 || n > 64975 && n < 65008 || (n & 65535) === 65535 || (n & 65535) === 65534 || n > 1114111 ? "�" : String.fromCharCode(n)
}
const wB = /\\([!-/:-@[-`{-~])|&(#(?:\d{1,7}|x[\da-f]{1,6})|[\da-z]{1,31});/gi;

function xB(e) {
    return e.replace(wB, SB)
}

function SB(e, t, n) {
    if (t) return t;
    if (n.charCodeAt(0) === 35) {
        const i = n.charCodeAt(1),
            l = i === 120 || i === 88;
        return Db(n.slice(l ? 2 : 1), l ? 16 : 10)
    }
    return zv(n) || e
}
const Nb = {}.hasOwnProperty,
    EB = function(e, t, n) {
        return typeof t != "string" && (n = t, t = void 0), CB(n)(yB(mB(n).document().write(vB()(e, t, !0))))
    };

function CB(e) {
    const t = {
        transforms: [],
        canContainEols: ["emphasis", "fragment", "heading", "paragraph", "strong"],
        enter: {
            autolink: a(kn),
            autolinkProtocol: B,
            autolinkEmail: B,
            atxHeading: a(he),
            blockQuote: a(Be),
            characterEscape: B,
            characterReference: B,
            codeFenced: a(Fe),
            codeFencedFenceInfo: f,
            codeFencedFenceMeta: f,
            codeIndented: a(Fe, f),
            codeText: a(qe, f),
            codeTextData: B,
            data: B,
            codeFlowValue: B,
            definition: a(yt),
            definitionDestinationString: f,
            definitionLabelString: f,
            definitionTitleString: f,
            emphasis: a(Gn),
            hardBreakEscape: a(ct),
            hardBreakTrailing: a(ct),
            htmlFlow: a(Mt, f),
            htmlFlowData: B,
            htmlText: a(Mt, f),
            htmlTextData: B,
            image: a(Cn),
            label: f,
            link: a(kn),
            listItem: a(Rr),
            listItemValue: E,
            listOrdered: a(jt, m),
            listUnordered: a(jt),
            paragraph: a(Yr),
            reference: Re,
            referenceString: f,
            resourceDestinationString: f,
            resourceTitleString: f,
            setextHeading: a(he),
            strong: a(Yo),
            thematicBreak: a(qn)
        },
        exit: {
            atxHeading: p(),
            atxHeadingSequence: L,
            autolink: p(),
            autolinkEmail: Ie,
            autolinkProtocol: Me,
            blockQuote: p(),
            characterEscapeValue: Q,
            characterReferenceMarkerHexadecimal: Ae,
            characterReferenceMarkerNumeric: Ae,
            characterReferenceValue: Se,
            codeFenced: p(x),
            codeFencedFence: y,
            codeFencedFenceInfo: S,
            codeFencedFenceMeta: A,
            codeFlowValue: Q,
            codeIndented: p(k),
            codeText: p(oe),
            codeTextData: Q,
            data: Q,
            definition: p(),
            definitionDestinationString: O,
            definitionLabelString: I,
            definitionTitleString: D,
            emphasis: p(),
            hardBreakEscape: p(H),
            hardBreakTrailing: p(H),
            htmlFlow: p(ee),
            htmlFlowData: Q,
            htmlText: p(le),
            htmlTextData: Q,
            image: p(Z),
            label: ne,
            labelText: _,
            lineEnding: U,
            link: p($),
            listItem: p(),
            listOrdered: p(),
            listUnordered: p(),
            paragraph: p(),
            referenceString: me,
            resourceDestinationString: ae,
            resourceTitleString: T,
            resource: de,
            setextHeading: p(q),
            setextHeadingLineSequence: G,
            setextHeadingText: z,
            strong: p(),
            thematicBreak: p()
        }
    };
    Lb(t, (e || {}).mdastExtensions || []);
    const n = {};
    return r;

    function r(V) {
        let re = {
            type: "root",
            children: []
        };
        const pe = {
                stack: [re],
                tokenStack: [],
                config: t,
                enter: d,
                exit: h,
                buffer: f,
                resume: v,
                setData: l,
                getData: s
            },
            Ue = [];
        let He = -1;
        for (; ++He < V.length;)
            if (V[He][1].type === "listOrdered" || V[He][1].type === "listUnordered")
                if (V[He][0] === "enter") Ue.push(He);
                else {
                    const Jt = Ue.pop();
                    He = i(V, Jt, He)
                } for (He = -1; ++He < V.length;) {
            const Jt = t[V[He][0]];
            Nb.call(Jt, V[He][1].type) && Jt[V[He][1].type].call(Object.assign({
                sliceSerialize: V[He][2].sliceSerialize
            }, pe), V[He][1])
        }
        if (pe.tokenStack.length > 0) {
            const Jt = pe.tokenStack[pe.tokenStack.length - 1];
            (Jt[1] || rS).call(pe, void 0, Jt[0])
        }
        for (re.position = {
                start: Di(V.length > 0 ? V[0][1].start : {
                    line: 1,
                    column: 1,
                    offset: 0
                }),
                end: Di(V.length > 0 ? V[V.length - 2][1].end : {
                    line: 1,
                    column: 1,
                    offset: 0
                })
            }, He = -1; ++He < t.transforms.length;) re = t.transforms[He](re) || re;
        return re
    }

    function i(V, re, pe) {
        let Ue = re - 1,
            He = -1,
            Jt = !1,
            Kn, bn, Xr, Zr;
        for (; ++Ue <= pe;) {
            const lt = V[Ue];
            if (lt[1].type === "listUnordered" || lt[1].type === "listOrdered" || lt[1].type === "blockQuote" ? (lt[0] === "enter" ? He++ : He--, Zr = void 0) : lt[1].type === "lineEndingBlank" ? lt[0] === "enter" && (Kn && !Zr && !He && !Xr && (Xr = Ue), Zr = void 0) : lt[1].type === "linePrefix" || lt[1].type === "listItemValue" || lt[1].type === "listItemMarker" || lt[1].type === "listItemPrefix" || lt[1].type === "listItemPrefixWhitespace" || (Zr = void 0), !He && lt[0] === "enter" && lt[1].type === "listItemPrefix" || He === -1 && lt[0] === "exit" && (lt[1].type === "listUnordered" || lt[1].type === "listOrdered")) {
                if (Kn) {
                    let cu = Ue;
                    for (bn = void 0; cu--;) {
                        const gr = V[cu];
                        if (gr[1].type === "lineEnding" || gr[1].type === "lineEndingBlank") {
                            if (gr[0] === "exit") continue;
                            bn && (V[bn][1].type = "lineEndingBlank", Jt = !0), gr[1].type = "lineEnding", bn = cu
                        } else if (!(gr[1].type === "linePrefix" || gr[1].type === "blockQuotePrefix" || gr[1].type === "blockQuotePrefixWhitespace" || gr[1].type === "blockQuoteMarker" || gr[1].type === "listItemIndent")) break
                    }
                    Xr && (!bn || Xr < bn) && (Kn._spread = !0), Kn.end = Object.assign({}, bn ? V[bn][1].start : lt[1].end), V.splice(bn || Ue, 0, ["exit", Kn, lt[2]]), Ue++, pe++
                }
                lt[1].type === "listItemPrefix" && (Kn = {
                    type: "listItem",
                    _spread: !1,
                    start: Object.assign({}, lt[1].start),
                    end: void 0
                }, V.splice(Ue, 0, ["enter", Kn, lt[2]]), Ue++, pe++, Xr = void 0, Zr = !0)
            }
        }
        return V[re][1]._spread = Jt, pe
    }

    function l(V, re) {
        n[V] = re
    }

    function s(V) {
        return n[V]
    }

    function a(V, re) {
        return pe;

        function pe(Ue) {
            d.call(this, V(Ue), Ue), re && re.call(this, Ue)
        }
    }

    function f() {
        this.stack.push({
            type: "fragment",
            children: []
        })
    }

    function d(V, re, pe) {
        return this.stack[this.stack.length - 1].children.push(V), this.stack.push(V), this.tokenStack.push([re, pe]), V.position = {
            start: Di(re.start)
        }, V
    }

    function p(V) {
        return re;

        function re(pe) {
            V && V.call(this, pe), h.call(this, pe)
        }
    }

    function h(V, re) {
        const pe = this.stack.pop(),
            Ue = this.tokenStack.pop();
        if (Ue) Ue[0].type !== V.type && (re ? re.call(this, V, Ue[0]) : (Ue[1] || rS).call(this, V, Ue[0]));
        else throw new Error("Cannot close `" + V.type + "` (" + os({
            start: V.start,
            end: V.end
        }) + "): it’s not open");
        return pe.position.end = Di(V.end), pe
    }

    function v() {
        return S6(this.stack.pop())
    }

    function m() {
        l("expectingFirstListItemValue", !0)
    }

    function E(V) {
        if (s("expectingFirstListItemValue")) {
            const re = this.stack[this.stack.length - 2];
            re.start = Number.parseInt(this.sliceSerialize(V), 10), l("expectingFirstListItemValue")
        }
    }

    function S() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.lang = V
    }

    function A() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.meta = V
    }

    function y() {
        s("flowCodeInside") || (this.buffer(), l("flowCodeInside", !0))
    }

    function x() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.value = V.replace(/^(\r?\n|\r)|(\r?\n|\r)$/g, ""), l("flowCodeInside")
    }

    function k() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.value = V.replace(/(\r?\n|\r)$/g, "")
    }

    function I(V) {
        const re = this.resume(),
            pe = this.stack[this.stack.length - 1];
        pe.label = re, pe.identifier = $l(this.sliceSerialize(V)).toLowerCase()
    }

    function D() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.title = V
    }

    function O() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.url = V
    }

    function L(V) {
        const re = this.stack[this.stack.length - 1];
        if (!re.depth) {
            const pe = this.sliceSerialize(V).length;
            re.depth = pe
        }
    }

    function z() {
        l("setextHeadingSlurpLineEnding", !0)
    }

    function G(V) {
        const re = this.stack[this.stack.length - 1];
        re.depth = this.sliceSerialize(V).charCodeAt(0) === 61 ? 1 : 2
    }

    function q() {
        l("setextHeadingSlurpLineEnding")
    }

    function B(V) {
        const re = this.stack[this.stack.length - 1];
        let pe = re.children[re.children.length - 1];
        (!pe || pe.type !== "text") && (pe = Pr(), pe.position = {
            start: Di(V.start)
        }, re.children.push(pe)), this.stack.push(pe)
    }

    function Q(V) {
        const re = this.stack.pop();
        re.value += this.sliceSerialize(V), re.position.end = Di(V.end)
    }

    function U(V) {
        const re = this.stack[this.stack.length - 1];
        if (s("atHardBreak")) {
            const pe = re.children[re.children.length - 1];
            pe.position.end = Di(V.end), l("atHardBreak");
            return
        }!s("setextHeadingSlurpLineEnding") && t.canContainEols.includes(re.type) && (B.call(this, V), Q.call(this, V))
    }

    function H() {
        l("atHardBreak", !0)
    }

    function ee() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.value = V
    }

    function le() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.value = V
    }

    function oe() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.value = V
    }

    function $() {
        const V = this.stack[this.stack.length - 1];
        if (s("inReference")) {
            const re = s("referenceType") || "shortcut";
            V.type += "Reference", V.referenceType = re, delete V.url, delete V.title
        } else delete V.identifier, delete V.label;
        l("referenceType")
    }

    function Z() {
        const V = this.stack[this.stack.length - 1];
        if (s("inReference")) {
            const re = s("referenceType") || "shortcut";
            V.type += "Reference", V.referenceType = re, delete V.url, delete V.title
        } else delete V.identifier, delete V.label;
        l("referenceType")
    }

    function _(V) {
        const re = this.sliceSerialize(V),
            pe = this.stack[this.stack.length - 2];
        pe.label = xB(re), pe.identifier = $l(re).toLowerCase()
    }

    function ne() {
        const V = this.stack[this.stack.length - 1],
            re = this.resume(),
            pe = this.stack[this.stack.length - 1];
        if (l("inReference", !0), pe.type === "link") {
            const Ue = V.children;
            pe.children = Ue
        } else pe.alt = re
    }

    function ae() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.url = V
    }

    function T() {
        const V = this.resume(),
            re = this.stack[this.stack.length - 1];
        re.title = V
    }

    function de() {
        l("inReference")
    }

    function Re() {
        l("referenceType", "collapsed")
    }

    function me(V) {
        const re = this.resume(),
            pe = this.stack[this.stack.length - 1];
        pe.label = re, pe.identifier = $l(this.sliceSerialize(V)).toLowerCase(), l("referenceType", "full")
    }

    function Ae(V) {
        l("characterReferenceType", V.type)
    }

    function Se(V) {
        const re = this.sliceSerialize(V),
            pe = s("characterReferenceType");
        let Ue;
        pe ? (Ue = Db(re, pe === "characterReferenceMarkerNumeric" ? 10 : 16), l("characterReferenceType")) : Ue = zv(re);
        const He = this.stack.pop();
        He.value += Ue, He.position.end = Di(V.end)
    }

    function Me(V) {
        Q.call(this, V);
        const re = this.stack[this.stack.length - 1];
        re.url = this.sliceSerialize(V)
    }

    function Ie(V) {
        Q.call(this, V);
        const re = this.stack[this.stack.length - 1];
        re.url = "mailto:" + this.sliceSerialize(V)
    }

    function Be() {
        return {
            type: "blockquote",
            children: []
        }
    }

    function Fe() {
        return {
            type: "code",
            lang: null,
            meta: null,
            value: ""
        }
    }

    function qe() {
        return {
            type: "inlineCode",
            value: ""
        }
    }

    function yt() {
        return {
            type: "definition",
            identifier: "",
            label: null,
            title: null,
            url: ""
        }
    }

    function Gn() {
        return {
            type: "emphasis",
            children: []
        }
    }

    function he() {
        return {
            type: "heading",
            depth: void 0,
            children: []
        }
    }

    function ct() {
        return {
            type: "break"
        }
    }

    function Mt() {
        return {
            type: "html",
            value: ""
        }
    }

    function Cn() {
        return {
            type: "image",
            title: null,
            url: "",
            alt: null
        }
    }

    function kn() {
        return {
            type: "link",
            title: null,
            url: "",
            children: []
        }
    }

    function jt(V) {
        return {
            type: "list",
            ordered: V.type === "listOrdered",
            start: null,
            spread: V._spread,
            children: []
        }
    }

    function Rr(V) {
        return {
            type: "listItem",
            spread: V._spread,
            checked: null,
            children: []
        }
    }

    function Yr() {
        return {
            type: "paragraph",
            children: []
        }
    }

    function Yo() {
        return {
            type: "strong",
            children: []
        }
    }

    function Pr() {
        return {
            type: "text",
            value: ""
        }
    }

    function qn() {
        return {
            type: "thematicBreak"
        }
    }
}

function Di(e) {
    return {
        line: e.line,
        column: e.column,
        offset: e.offset
    }
}

function Lb(e, t) {
    let n = -1;
    for (; ++n < t.length;) {
        const r = t[n];
        Array.isArray(r) ? Lb(e, r) : kB(e, r)
    }
}

function kB(e, t) {
    let n;
    for (n in t)
        if (Nb.call(t, n)) {
            if (n === "canContainEols") {
                const r = t[n];
                r && e[n].push(...r)
            } else if (n === "transforms") {
                const r = t[n];
                r && e[n].push(...r)
            } else if (n === "enter" || n === "exit") {
                const r = t[n];
                r && Object.assign(e[n], r)
            }
        }
}

function rS(e, t) {
    throw e ? new Error("Cannot close `" + e.type + "` (" + os({
        start: e.start,
        end: e.end
    }) + "): a different token (`" + t.type + "`, " + os({
        start: t.start,
        end: t.end
    }) + ") is open") : new Error("Cannot close document, a token (`" + t.type + "`, " + os({
        start: t.start,
        end: t.end
    }) + ") is still open")
}

function bB(e) {
    Object.assign(this, {
        Parser: n => {
            const r = this.data("settings");
            return EB(n, Object.assign({}, r, e, {
                extensions: this.data("micromarkExtensions") || [],
                mdastExtensions: this.data("fromMarkdownExtensions") || []
            }))
        }
    })
}

function _B(e, t) {
    const n = {
        type: "element",
        tagName: "blockquote",
        properties: {},
        children: e.wrap(e.all(t), !0)
    };
    return e.patch(t, n), e.applyData(t, n)
}

function OB(e, t) {
    const n = {
        type: "element",
        tagName: "br",
        properties: {},
        children: []
    };
    return e.patch(t, n), [e.applyData(t, n), {
        type: "text",
        value: `
`
    }]
}

function IB(e, t) {
    const n = t.value ? t.value + `
` : "",
        r = t.lang ? t.lang.match(/^[^ \t]+(?=[ \t]|$)/) : null,
        i = {};
    r && (i.className = ["language-" + r]);
    let l = {
        type: "element",
        tagName: "code",
        properties: i,
        children: [{
            type: "text",
            value: n
        }]
    };
    return t.meta && (l.data = {
        meta: t.meta
    }), e.patch(t, l), l = e.applyData(t, l), l = {
        type: "element",
        tagName: "pre",
        properties: {},
        children: [l]
    }, e.patch(t, l), l
}

function TB(e, t) {
    const n = {
        type: "element",
        tagName: "del",
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}

function RB(e, t) {
    const n = {
        type: "element",
        tagName: "em",
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}

function su(e) {
    const t = [];
    let n = -1,
        r = 0,
        i = 0;
    for (; ++n < e.length;) {
        const l = e.charCodeAt(n);
        let s = "";
        if (l === 37 && Mn(e.charCodeAt(n + 1)) && Mn(e.charCodeAt(n + 2))) i = 2;
        else if (l < 128) /[!#$&-;=?-Z_a-z~]/.test(String.fromCharCode(l)) || (s = String.fromCharCode(l));
        else if (l > 55295 && l < 57344) {
            const a = e.charCodeAt(n + 1);
            l < 56320 && a > 56319 && a < 57344 ? (s = String.fromCharCode(l, a), i = 1) : s = "�"
        } else s = String.fromCharCode(l);
        s && (t.push(e.slice(r, n), encodeURIComponent(s)), r = n + i + 1, s = ""), i && (n += i, i = 0)
    }
    return t.join("") + e.slice(r)
}

function Mb(e, t) {
    const n = String(t.identifier).toUpperCase(),
        r = su(n.toLowerCase()),
        i = e.footnoteOrder.indexOf(n);
    let l;
    i === -1 ? (e.footnoteOrder.push(n), e.footnoteCounts[n] = 1, l = e.footnoteOrder.length) : (e.footnoteCounts[n]++, l = i + 1);
    const s = e.footnoteCounts[n],
        a = {
            type: "element",
            tagName: "a",
            properties: {
                href: "#" + e.clobberPrefix + "fn-" + r,
                id: e.clobberPrefix + "fnref-" + r + (s > 1 ? "-" + s : ""),
                dataFootnoteRef: !0,
                ariaDescribedBy: ["footnote-label"]
            },
            children: [{
                type: "text",
                value: String(l)
            }]
        };
    e.patch(t, a);
    const f = {
        type: "element",
        tagName: "sup",
        properties: {},
        children: [a]
    };
    return e.patch(t, f), e.applyData(t, f)
}

function PB(e, t) {
    const n = e.footnoteById;
    let r = 1;
    for (; r in n;) r++;
    const i = String(r);
    return n[i] = {
        type: "footnoteDefinition",
        identifier: i,
        children: [{
            type: "paragraph",
            children: t.children
        }],
        position: t.position
    }, Mb(e, {
        type: "footnoteReference",
        identifier: i,
        position: t.position
    })
}

function AB(e, t) {
    const n = {
        type: "element",
        tagName: "h" + t.depth,
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}

function DB(e, t) {
    if (e.dangerous) {
        const n = {
            type: "raw",
            value: t.value
        };
        return e.patch(t, n), e.applyData(t, n)
    }
    return null
}

function Fb(e, t) {
    const n = t.referenceType;
    let r = "]";
    if (n === "collapsed" ? r += "[]" : n === "full" && (r += "[" + (t.label || t.identifier) + "]"), t.type === "imageReference") return {
        type: "text",
        value: "![" + t.alt + r
    };
    const i = e.all(t),
        l = i[0];
    l && l.type === "text" ? l.value = "[" + l.value : i.unshift({
        type: "text",
        value: "["
    });
    const s = i[i.length - 1];
    return s && s.type === "text" ? s.value += r : i.push({
        type: "text",
        value: r
    }), i
}

function NB(e, t) {
    const n = e.definition(t.identifier);
    if (!n) return Fb(e, t);
    const r = {
        src: su(n.url || ""),
        alt: t.alt
    };
    n.title !== null && n.title !== void 0 && (r.title = n.title);
    const i = {
        type: "element",
        tagName: "img",
        properties: r,
        children: []
    };
    return e.patch(t, i), e.applyData(t, i)
}

function LB(e, t) {
    const n = {
        src: su(t.url)
    };
    t.alt !== null && t.alt !== void 0 && (n.alt = t.alt), t.title !== null && t.title !== void 0 && (n.title = t.title);
    const r = {
        type: "element",
        tagName: "img",
        properties: n,
        children: []
    };
    return e.patch(t, r), e.applyData(t, r)
}

function MB(e, t) {
    const n = {
        type: "text",
        value: t.value.replace(/\r?\n|\r/g, " ")
    };
    e.patch(t, n);
    const r = {
        type: "element",
        tagName: "code",
        properties: {},
        children: [n]
    };
    return e.patch(t, r), e.applyData(t, r)
}

function FB(e, t) {
    const n = e.definition(t.identifier);
    if (!n) return Fb(e, t);
    const r = {
        href: su(n.url || "")
    };
    n.title !== null && n.title !== void 0 && (r.title = n.title);
    const i = {
        type: "element",
        tagName: "a",
        properties: r,
        children: e.all(t)
    };
    return e.patch(t, i), e.applyData(t, i)
}

function zB(e, t) {
    const n = {
        href: su(t.url)
    };
    t.title !== null && t.title !== void 0 && (n.title = t.title);
    const r = {
        type: "element",
        tagName: "a",
        properties: n,
        children: e.all(t)
    };
    return e.patch(t, r), e.applyData(t, r)
}

function $B(e, t, n) {
    const r = e.all(t),
        i = n ? BB(n) : zb(t),
        l = {},
        s = [];
    if (typeof t.checked == "boolean") {
        const p = r[0];
        let h;
        p && p.type === "element" && p.tagName === "p" ? h = p : (h = {
            type: "element",
            tagName: "p",
            properties: {},
            children: []
        }, r.unshift(h)), h.children.length > 0 && h.children.unshift({
            type: "text",
            value: " "
        }), h.children.unshift({
            type: "element",
            tagName: "input",
            properties: {
                type: "checkbox",
                checked: t.checked,
                disabled: !0
            },
            children: []
        }), l.className = ["task-list-item"]
    }
    let a = -1;
    for (; ++a < r.length;) {
        const p = r[a];
        (i || a !== 0 || p.type !== "element" || p.tagName !== "p") && s.push({
            type: "text",
            value: `
`
        }), p.type === "element" && p.tagName === "p" && !i ? s.push(...p.children) : s.push(p)
    }
    const f = r[r.length - 1];
    f && (i || f.type !== "element" || f.tagName !== "p") && s.push({
        type: "text",
        value: `
`
    });
    const d = {
        type: "element",
        tagName: "li",
        properties: l,
        children: s
    };
    return e.patch(t, d), e.applyData(t, d)
}

function BB(e) {
    let t = !1;
    if (e.type === "list") {
        t = e.spread || !1;
        const n = e.children;
        let r = -1;
        for (; !t && ++r < n.length;) t = zb(n[r])
    }
    return t
}

function zb(e) {
    const t = e.spread;
    return t ?? e.children.length > 1
}

function UB(e, t) {
    const n = {},
        r = e.all(t);
    let i = -1;
    for (typeof t.start == "number" && t.start !== 1 && (n.start = t.start); ++i < r.length;) {
        const s = r[i];
        if (s.type === "element" && s.tagName === "li" && s.properties && Array.isArray(s.properties.className) && s.properties.className.includes("task-list-item")) {
            n.className = ["contains-task-list"];
            break
        }
    }
    const l = {
        type: "element",
        tagName: t.ordered ? "ol" : "ul",
        properties: n,
        children: e.wrap(r, !0)
    };
    return e.patch(t, l), e.applyData(t, l)
}

function HB(e, t) {
    const n = {
        type: "element",
        tagName: "p",
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}

function jB(e, t) {
    const n = {
        type: "root",
        children: e.wrap(e.all(t))
    };
    return e.patch(t, n), e.applyData(t, n)
}

function WB(e, t) {
    const n = {
        type: "element",
        tagName: "strong",
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}
const Bv = $b("start"),
    Uv = $b("end");

function VB(e) {
    return {
        start: Bv(e),
        end: Uv(e)
    }
}

function $b(e) {
    return t;

    function t(n) {
        const r = n && n.position && n.position[e] || {};
        return {
            line: r.line || null,
            column: r.column || null,
            offset: r.offset > -1 ? r.offset : null
        }
    }
}

function GB(e, t) {
    const n = e.all(t),
        r = n.shift(),
        i = [];
    if (r) {
        const s = {
            type: "element",
            tagName: "thead",
            properties: {},
            children: e.wrap([r], !0)
        };
        e.patch(t.children[0], s), i.push(s)
    }
    if (n.length > 0) {
        const s = {
                type: "element",
                tagName: "tbody",
                properties: {},
                children: e.wrap(n, !0)
            },
            a = Bv(t.children[1]),
            f = Uv(t.children[t.children.length - 1]);
        a.line && f.line && (s.position = {
            start: a,
            end: f
        }), i.push(s)
    }
    const l = {
        type: "element",
        tagName: "table",
        properties: {},
        children: e.wrap(i, !0)
    };
    return e.patch(t, l), e.applyData(t, l)
}

function qB(e, t, n) {
    const r = n ? n.children : void 0,
        l = (r ? r.indexOf(t) : 1) === 0 ? "th" : "td",
        s = n && n.type === "table" ? n.align : void 0,
        a = s ? s.length : t.children.length;
    let f = -1;
    const d = [];
    for (; ++f < a;) {
        const h = t.children[f],
            v = {},
            m = s ? s[f] : void 0;
        m && (v.align = m);
        let E = {
            type: "element",
            tagName: l,
            properties: v,
            children: []
        };
        h && (E.children = e.all(h), e.patch(h, E), E = e.applyData(t, E)), d.push(E)
    }
    const p = {
        type: "element",
        tagName: "tr",
        properties: {},
        children: e.wrap(d, !0)
    };
    return e.patch(t, p), e.applyData(t, p)
}

function KB(e, t) {
    const n = {
        type: "element",
        tagName: "td",
        properties: {},
        children: e.all(t)
    };
    return e.patch(t, n), e.applyData(t, n)
}
const iS = 9,
    oS = 32;

function QB(e) {
    const t = String(e),
        n = /\r?\n|\r/g;
    let r = n.exec(t),
        i = 0;
    const l = [];
    for (; r;) l.push(lS(t.slice(i, r.index), i > 0, !0), r[0]), i = r.index + r[0].length, r = n.exec(t);
    return l.push(lS(t.slice(i), i > 0, !1)), l.join("")
}

function lS(e, t, n) {
    let r = 0,
        i = e.length;
    if (t) {
        let l = e.codePointAt(r);
        for (; l === iS || l === oS;) r++, l = e.codePointAt(r)
    }
    if (n) {
        let l = e.codePointAt(i - 1);
        for (; l === iS || l === oS;) i--, l = e.codePointAt(i - 1)
    }
    return i > r ? e.slice(r, i) : ""
}

function YB(e, t) {
    const n = {
        type: "text",
        value: QB(String(t.value))
    };
    return e.patch(t, n), e.applyData(t, n)
}

function XB(e, t) {
    const n = {
        type: "element",
        tagName: "hr",
        properties: {},
        children: []
    };
    return e.patch(t, n), e.applyData(t, n)
}
const ZB = {
    blockquote: _B,
    break: OB,
    code: IB,
    delete: TB,
    emphasis: RB,
    footnoteReference: Mb,
    footnote: PB,
    heading: AB,
    html: DB,
    imageReference: NB,
    image: LB,
    inlineCode: MB,
    linkReference: FB,
    link: zB,
    listItem: $B,
    list: UB,
    paragraph: HB,
    root: jB,
    strong: WB,
    table: GB,
    tableCell: KB,
    tableRow: qB,
    text: YB,
    thematicBreak: XB,
    toml: Za,
    yaml: Za,
    definition: Za,
    footnoteDefinition: Za
};

function Za() {
    return null
}
const Bb = function(e) {
    if (e == null) return nU;
    if (typeof e == "string") return tU(e);
    if (typeof e == "object") return Array.isArray(e) ? JB(e) : eU(e);
    if (typeof e == "function") return id(e);
    throw new Error("Expected function, string, or object as test")
};

function JB(e) {
    const t = [];
    let n = -1;
    for (; ++n < e.length;) t[n] = Bb(e[n]);
    return id(r);

    function r(...i) {
        let l = -1;
        for (; ++l < t.length;)
            if (t[l].call(this, ...i)) return !0;
        return !1
    }
}

function eU(e) {
    return id(t);

    function t(n) {
        let r;
        for (r in e)
            if (n[r] !== e[r]) return !1;
        return !0
    }
}

function tU(e) {
    return id(t);

    function t(n) {
        return n && n.type === e
    }
}

function id(e) {
    return t;

    function t(n, ...r) {
        return !!(n && typeof n == "object" && "type" in n && e.call(this, n, ...r))
    }
}

function nU() {
    return !0
}
const rU = !0,
    uS = !1,
    iU = "skip",
    oU = function(e, t, n, r) {
        typeof t == "function" && typeof n != "function" && (r = n, n = t, t = null);
        const i = Bb(t),
            l = r ? -1 : 1;
        s(e, void 0, [])();

        function s(a, f, d) {
            const p = a && typeof a == "object" ? a : {};
            if (typeof p.type == "string") {
                const v = typeof p.tagName == "string" ? p.tagName : typeof p.name == "string" ? p.name : void 0;
                Object.defineProperty(h, "name", {
                    value: "node (" + (a.type + (v ? "<" + v + ">" : "")) + ")"
                })
            }
            return h;

            function h() {
                let v = [],
                    m, E, S;
                if ((!t || i(a, f, d[d.length - 1] || null)) && (v = lU(n(a, d)), v[0] === uS)) return v;
                if (a.children && v[0] !== iU)
                    for (E = (r ? a.children.length : -1) + l, S = d.concat(a); E > -1 && E < a.children.length;) {
                        if (m = s(a.children[E], E, S)(), m[0] === uS) return m;
                        E = typeof m[1] == "number" ? m[1] : E + l
                    }
                return v
            }
        }
    };

function lU(e) {
    return Array.isArray(e) ? e : typeof e == "number" ? [rU, e] : [e]
}
const Hv = function(e, t, n, r) {
    typeof t == "function" && typeof n != "function" && (r = n, n = t, t = null), oU(e, t, i, r);

    function i(l, s) {
        const a = s[s.length - 1];
        return n(l, a ? a.children.indexOf(l) : null, a)
    }
};

function uU(e) {
    return !e || !e.position || !e.position.start || !e.position.start.line || !e.position.start.column || !e.position.end || !e.position.end.line || !e.position.end.column
}
const sS = {}.hasOwnProperty;

function sU(e) {
    const t = Object.create(null);
    if (!e || !e.type) throw new Error("mdast-util-definitions expected node");
    return Hv(e, "definition", r => {
        const i = aS(r.identifier);
        i && !sS.call(t, i) && (t[i] = r)
    }), n;

    function n(r) {
        const i = aS(r);
        return i && sS.call(t, i) ? t[i] : null
    }
}

function aS(e) {
    return String(e || "").toUpperCase()
}
const of = {}.hasOwnProperty;

function aU(e, t) {
    const n = t || {},
        r = n.allowDangerousHtml || !1,
        i = {};
    return s.dangerous = r, s.clobberPrefix = n.clobberPrefix === void 0 || n.clobberPrefix === null ? "user-content-" : n.clobberPrefix, s.footnoteLabel = n.footnoteLabel || "Footnotes", s.footnoteLabelTagName = n.footnoteLabelTagName || "h2", s.footnoteLabelProperties = n.footnoteLabelProperties || {
        className: ["sr-only"]
    }, s.footnoteBackLabel = n.footnoteBackLabel || "Back to content", s.unknownHandler = n.unknownHandler, s.passThrough = n.passThrough, s.handlers = {
        ...ZB,
        ...n.handlers
    }, s.definition = sU(e), s.footnoteById = i, s.footnoteOrder = [], s.footnoteCounts = {}, s.patch = cU, s.applyData = fU, s.one = a, s.all = f, s.wrap = pU, s.augment = l, Hv(e, "footnoteDefinition", d => {
        const p = String(d.identifier).toUpperCase();
        of.call(i, p) || (i[p] = d)
    }), s;

    function l(d, p) {
        if (d && "data" in d && d.data) {
            const h = d.data;
            h.hName && (p.type !== "element" && (p = {
                type: "element",
                tagName: "",
                properties: {},
                children: []
            }), p.tagName = h.hName), p.type === "element" && h.hProperties && (p.properties = {
                ...p.properties,
                ...h.hProperties
            }), "children" in p && p.children && h.hChildren && (p.children = h.hChildren)
        }
        if (d) {
            const h = "type" in d ? d : {
                position: d
            };
            uU(h) || (p.position = {
                start: Bv(h),
                end: Uv(h)
            })
        }
        return p
    }

    function s(d, p, h, v) {
        return Array.isArray(h) && (v = h, h = {}), l(d, {
            type: "element",
            tagName: p,
            properties: h || {},
            children: v || []
        })
    }

    function a(d, p) {
        return Ub(s, d, p)
    }

    function f(d) {
        return jv(s, d)
    }
}

function cU(e, t) {
    e.position && (t.position = VB(e))
}

function fU(e, t) {
    let n = t;
    if (e && e.data) {
        const r = e.data.hName,
            i = e.data.hChildren,
            l = e.data.hProperties;
        typeof r == "string" && (n.type === "element" ? n.tagName = r : n = {
            type: "element",
            tagName: r,
            properties: {},
            children: []
        }), n.type === "element" && l && (n.properties = {
            ...n.properties,
            ...l
        }), "children" in n && n.children && i !== null && i !== void 0 && (n.children = i)
    }
    return n
}

function Ub(e, t, n) {
    const r = t && t.type;
    if (!r) throw new Error("Expected node, got `" + t + "`");
    return of.call(e.handlers, r) ? e.handlers[r](e, t, n) : e.passThrough && e.passThrough.includes(r) ? "children" in t ? {
        ...t,
        children: jv(e, t)
    } : t : e.unknownHandler ? e.unknownHandler(e, t, n) : dU(e, t)
}

function jv(e, t) {
    const n = [];
    if ("children" in t) {
        const r = t.children;
        let i = -1;
        for (; ++i < r.length;) {
            const l = Ub(e, r[i], t);
            if (l) {
                if (i && r[i - 1].type === "break" && (!Array.isArray(l) && l.type === "text" && (l.value = l.value.replace(/^\s+/, "")), !Array.isArray(l) && l.type === "element")) {
                    const s = l.children[0];
                    s && s.type === "text" && (s.value = s.value.replace(/^\s+/, ""))
                }
                Array.isArray(l) ? n.push(...l) : n.push(l)
            }
        }
    }
    return n
}

function dU(e, t) {
    const n = t.data || {},
        r = "value" in t && !(of.call(n, "hProperties") || of.call(n, "hChildren")) ? {
            type: "text",
            value: t.value
        } : {
            type: "element",
            tagName: "div",
            properties: {},
            children: jv(e, t)
        };
    return e.patch(t, r), e.applyData(t, r)
}

function pU(e, t) {
    const n = [];
    let r = -1;
    for (t && n.push({
            type: "text",
            value: `
`
        }); ++r < e.length;) r && n.push({
        type: "text",
        value: `
`
    }), n.push(e[r]);
    return t && e.length > 0 && n.push({
        type: "text",
        value: `
`
    }), n
}

function hU(e) {
    const t = [];
    let n = -1;
    for (; ++n < e.footnoteOrder.length;) {
        const r = e.footnoteById[e.footnoteOrder[n]];
        if (!r) continue;
        const i = e.all(r),
            l = String(r.identifier).toUpperCase(),
            s = su(l.toLowerCase());
        let a = 0;
        const f = [];
        for (; ++a <= e.footnoteCounts[l];) {
            const h = {
                type: "element",
                tagName: "a",
                properties: {
                    href: "#" + e.clobberPrefix + "fnref-" + s + (a > 1 ? "-" + a : ""),
                    dataFootnoteBackref: !0,
                    className: ["data-footnote-backref"],
                    ariaLabel: e.footnoteBackLabel
                },
                children: [{
                    type: "text",
                    value: "↩"
                }]
            };
            a > 1 && h.children.push({
                type: "element",
                tagName: "sup",
                children: [{
                    type: "text",
                    value: String(a)
                }]
            }), f.length > 0 && f.push({
                type: "text",
                value: " "
            }), f.push(h)
        }
        const d = i[i.length - 1];
        if (d && d.type === "element" && d.tagName === "p") {
            const h = d.children[d.children.length - 1];
            h && h.type === "text" ? h.value += " " : d.children.push({
                type: "text",
                value: " "
            }), d.children.push(...f)
        } else i.push(...f);
        const p = {
            type: "element",
            tagName: "li",
            properties: {
                id: e.clobberPrefix + "fn-" + s
            },
            children: e.wrap(i, !0)
        };
        e.patch(r, p), t.push(p)
    }
    if (t.length !== 0) return {
        type: "element",
        tagName: "section",
        properties: {
            dataFootnotes: !0,
            className: ["footnotes"]
        },
        children: [{
            type: "element",
            tagName: e.footnoteLabelTagName,
            properties: {
                ...JSON.parse(JSON.stringify(e.footnoteLabelProperties)),
                id: "footnote-label"
            },
            children: [{
                type: "text",
                value: e.footnoteLabel
            }]
        }, {
            type: "text",
            value: `
`
        }, {
            type: "element",
            tagName: "ol",
            properties: {},
            children: e.wrap(t, !0)
        }, {
            type: "text",
            value: `
`
        }]
    }
}

function Hb(e, t) {
    const n = aU(e, t),
        r = n.one(e, null),
        i = hU(n);
    return i && r.children.push({
        type: "text",
        value: `
`
    }, i), Array.isArray(r) ? {
        type: "root",
        children: r
    } : r
}
const gU = function(e, t) {
        return e && "run" in e ? vU(e, t) : yU(e || t)
    },
    mU = gU;

function vU(e, t) {
    return (n, r, i) => {
        e.run(Hb(n, t), r, l => {
            i(l)
        })
    }
}

function yU(e) {
    return t => Hb(t, e)
}
class $s {
    constructor(t, n, r) {
        this.property = t, this.normal = n, r && (this.space = r)
    }
}
$s.prototype.property = {};
$s.prototype.normal = {};
$s.prototype.space = null;

function jb(e, t) {
    const n = {},
        r = {};
    let i = -1;
    for (; ++i < e.length;) Object.assign(n, e[i].property), Object.assign(r, e[i].normal);
    return new $s(n, r, t)
}

function Yg(e) {
    return e.toLowerCase()
}
class pr {
    constructor(t, n) {
        this.property = t, this.attribute = n
    }
}
pr.prototype.space = null;
pr.prototype.boolean = !1;
pr.prototype.booleanish = !1;
pr.prototype.overloadedBoolean = !1;
pr.prototype.number = !1;
pr.prototype.commaSeparated = !1;
pr.prototype.spaceSeparated = !1;
pr.prototype.commaOrSpaceSeparated = !1;
pr.prototype.mustUseProperty = !1;
pr.prototype.defined = !1;
let wU = 0;
const _e = Qo(),
    kt = Qo(),
    Wb = Qo(),
    ie = Qo(),
    rt = Qo(),
    Bl = Qo(),
    An = Qo();

function Qo() {
    return 2 ** ++wU
}
const Xg = Object.freeze(Object.defineProperty({
        __proto__: null,
        boolean: _e,
        booleanish: kt,
        commaOrSpaceSeparated: An,
        commaSeparated: Bl,
        number: ie,
        overloadedBoolean: Wb,
        spaceSeparated: rt
    }, Symbol.toStringTag, {
        value: "Module"
    })),
    Ph = Object.keys(Xg);
class Wv extends pr {
    constructor(t, n, r, i) {
        let l = -1;
        if (super(t, n), cS(this, "space", i), typeof r == "number")
            for (; ++l < Ph.length;) {
                const s = Ph[l];
                cS(this, Ph[l], (r & Xg[s]) === Xg[s])
            }
    }
}
Wv.prototype.defined = !0;

function cS(e, t, n) {
    n && (e[t] = n)
}
const xU = {}.hasOwnProperty;

function au(e) {
    const t = {},
        n = {};
    let r;
    for (r in e.properties)
        if (xU.call(e.properties, r)) {
            const i = e.properties[r],
                l = new Wv(r, e.transform(e.attributes || {}, r), i, e.space);
            e.mustUseProperty && e.mustUseProperty.includes(r) && (l.mustUseProperty = !0), t[r] = l, n[Yg(r)] = r, n[Yg(l.attribute)] = r
        } return new $s(t, n, e.space)
}
const Vb = au({
        space: "xlink",
        transform(e, t) {
            return "xlink:" + t.slice(5).toLowerCase()
        },
        properties: {
            xLinkActuate: null,
            xLinkArcRole: null,
            xLinkHref: null,
            xLinkRole: null,
            xLinkShow: null,
            xLinkTitle: null,
            xLinkType: null
        }
    }),
    Gb = au({
        space: "xml",
        transform(e, t) {
            return "xml:" + t.slice(3).toLowerCase()
        },
        properties: {
            xmlLang: null,
            xmlBase: null,
            xmlSpace: null
        }
    });

function qb(e, t) {
    return t in e ? e[t] : t
}

function Kb(e, t) {
    return qb(e, t.toLowerCase())
}
const Qb = au({
        space: "xmlns",
        attributes: {
            xmlnsxlink: "xmlns:xlink"
        },
        transform: Kb,
        properties: {
            xmlns: null,
            xmlnsXLink: null
        }
    }),
    Yb = au({
        transform(e, t) {
            return t === "role" ? t : "aria-" + t.slice(4).toLowerCase()
        },
        properties: {
            ariaActiveDescendant: null,
            ariaAtomic: kt,
            ariaAutoComplete: null,
            ariaBusy: kt,
            ariaChecked: kt,
            ariaColCount: ie,
            ariaColIndex: ie,
            ariaColSpan: ie,
            ariaControls: rt,
            ariaCurrent: null,
            ariaDescribedBy: rt,
            ariaDetails: null,
            ariaDisabled: kt,
            ariaDropEffect: rt,
            ariaErrorMessage: null,
            ariaExpanded: kt,
            ariaFlowTo: rt,
            ariaGrabbed: kt,
            ariaHasPopup: null,
            ariaHidden: kt,
            ariaInvalid: null,
            ariaKeyShortcuts: null,
            ariaLabel: null,
            ariaLabelledBy: rt,
            ariaLevel: ie,
            ariaLive: null,
            ariaModal: kt,
            ariaMultiLine: kt,
            ariaMultiSelectable: kt,
            ariaOrientation: null,
            ariaOwns: rt,
            ariaPlaceholder: null,
            ariaPosInSet: ie,
            ariaPressed: kt,
            ariaReadOnly: kt,
            ariaRelevant: null,
            ariaRequired: kt,
            ariaRoleDescription: rt,
            ariaRowCount: ie,
            ariaRowIndex: ie,
            ariaRowSpan: ie,
            ariaSelected: kt,
            ariaSetSize: ie,
            ariaSort: null,
            ariaValueMax: ie,
            ariaValueMin: ie,
            ariaValueNow: ie,
            ariaValueText: null,
            role: null
        }
    }),
    SU = au({
        space: "html",
        attributes: {
            acceptcharset: "accept-charset",
            classname: "class",
            htmlfor: "for",
            httpequiv: "http-equiv"
        },
        transform: Kb,
        mustUseProperty: ["checked", "multiple", "muted", "selected"],
        properties: {
            abbr: null,
            accept: Bl,
            acceptCharset: rt,
            accessKey: rt,
            action: null,
            allow: null,
            allowFullScreen: _e,
            allowPaymentRequest: _e,
            allowUserMedia: _e,
            alt: null,
            as: null,
            async: _e,
            autoCapitalize: null,
            autoComplete: rt,
            autoFocus: _e,
            autoPlay: _e,
            blocking: rt,
            capture: null,
            charSet: null,
            checked: _e,
            cite: null,
            className: rt,
            cols: ie,
            colSpan: null,
            content: null,
            contentEditable: kt,
            controls: _e,
            controlsList: rt,
            coords: ie | Bl,
            crossOrigin: null,
            data: null,
            dateTime: null,
            decoding: null,
            default: _e,
            defer: _e,
            dir: null,
            dirName: null,
            disabled: _e,
            download: Wb,
            draggable: kt,
            encType: null,
            enterKeyHint: null,
            fetchPriority: null,
            form: null,
            formAction: null,
            formEncType: null,
            formMethod: null,
            formNoValidate: _e,
            formTarget: null,
            headers: rt,
            height: ie,
            hidden: _e,
            high: ie,
            href: null,
            hrefLang: null,
            htmlFor: rt,
            httpEquiv: rt,
            id: null,
            imageSizes: null,
            imageSrcSet: null,
            inert: _e,
            inputMode: null,
            integrity: null,
            is: null,
            isMap: _e,
            itemId: null,
            itemProp: rt,
            itemRef: rt,
            itemScope: _e,
            itemType: rt,
            kind: null,
            label: null,
            lang: null,
            language: null,
            list: null,
            loading: null,
            loop: _e,
            low: ie,
            manifest: null,
            max: null,
            maxLength: ie,
            media: null,
            method: null,
            min: null,
            minLength: ie,
            multiple: _e,
            muted: _e,
            name: null,
            nonce: null,
            noModule: _e,
            noValidate: _e,
            onAbort: null,
            onAfterPrint: null,
            onAuxClick: null,
            onBeforeMatch: null,
            onBeforePrint: null,
            onBeforeToggle: null,
            onBeforeUnload: null,
            onBlur: null,
            onCancel: null,
            onCanPlay: null,
            onCanPlayThrough: null,
            onChange: null,
            onClick: null,
            onClose: null,
            onContextLost: null,
            onContextMenu: null,
            onContextRestored: null,
            onCopy: null,
            onCueChange: null,
            onCut: null,
            onDblClick: null,
            onDrag: null,
            onDragEnd: null,
            onDragEnter: null,
            onDragExit: null,
            onDragLeave: null,
            onDragOver: null,
            onDragStart: null,
            onDrop: null,
            onDurationChange: null,
            onEmptied: null,
            onEnded: null,
            onError: null,
            onFocus: null,
            onFormData: null,
            onHashChange: null,
            onInput: null,
            onInvalid: null,
            onKeyDown: null,
            onKeyPress: null,
            onKeyUp: null,
            onLanguageChange: null,
            onLoad: null,
            onLoadedData: null,
            onLoadedMetadata: null,
            onLoadEnd: null,
            onLoadStart: null,
            onMessage: null,
            onMessageError: null,
            onMouseDown: null,
            onMouseEnter: null,
            onMouseLeave: null,
            onMouseMove: null,
            onMouseOut: null,
            onMouseOver: null,
            onMouseUp: null,
            onOffline: null,
            onOnline: null,
            onPageHide: null,
            onPageShow: null,
            onPaste: null,
            onPause: null,
            onPlay: null,
            onPlaying: null,
            onPopState: null,
            onProgress: null,
            onRateChange: null,
            onRejectionHandled: null,
            onReset: null,
            onResize: null,
            onScroll: null,
            onScrollEnd: null,
            onSecurityPolicyViolation: null,
            onSeeked: null,
            onSeeking: null,
            onSelect: null,
            onSlotChange: null,
            onStalled: null,
            onStorage: null,
            onSubmit: null,
            onSuspend: null,
            onTimeUpdate: null,
            onToggle: null,
            onUnhandledRejection: null,
            onUnload: null,
            onVolumeChange: null,
            onWaiting: null,
            onWheel: null,
            open: _e,
            optimum: ie,
            pattern: null,
            ping: rt,
            placeholder: null,
            playsInline: _e,
            popover: null,
            popoverTarget: null,
            popoverTargetAction: null,
            poster: null,
            preload: null,
            readOnly: _e,
            referrerPolicy: null,
            rel: rt,
            required: _e,
            reversed: _e,
            rows: ie,
            rowSpan: ie,
            sandbox: rt,
            scope: null,
            scoped: _e,
            seamless: _e,
            selected: _e,
            shadowRootClonable: _e,
            shadowRootDelegatesFocus: _e,
            shadowRootMode: null,
            shape: null,
            size: ie,
            sizes: null,
            slot: null,
            span: ie,
            spellCheck: kt,
            src: null,
            srcDoc: null,
            srcLang: null,
            srcSet: null,
            start: ie,
            step: null,
            style: null,
            tabIndex: ie,
            target: null,
            title: null,
            translate: null,
            type: null,
            typeMustMatch: _e,
            useMap: null,
            value: kt,
            width: ie,
            wrap: null,
            writingSuggestions: null,
            align: null,
            aLink: null,
            archive: rt,
            axis: null,
            background: null,
            bgColor: null,
            border: ie,
            borderColor: null,
            bottomMargin: ie,
            cellPadding: null,
            cellSpacing: null,
            char: null,
            charOff: null,
            classId: null,
            clear: null,
            code: null,
            codeBase: null,
            codeType: null,
            color: null,
            compact: _e,
            declare: _e,
            event: null,
            face: null,
            frame: null,
            frameBorder: null,
            hSpace: ie,
            leftMargin: ie,
            link: null,
            longDesc: null,
            lowSrc: null,
            marginHeight: ie,
            marginWidth: ie,
            noResize: _e,
            noHref: _e,
            noShade: _e,
            noWrap: _e,
            object: null,
            profile: null,
            prompt: null,
            rev: null,
            rightMargin: ie,
            rules: null,
            scheme: null,
            scrolling: kt,
            standby: null,
            summary: null,
            text: null,
            topMargin: ie,
            valueType: null,
            version: null,
            vAlign: null,
            vLink: null,
            vSpace: ie,
            allowTransparency: null,
            autoCorrect: null,
            autoSave: null,
            disablePictureInPicture: _e,
            disableRemotePlayback: _e,
            prefix: null,
            property: null,
            results: ie,
            security: null,
            unselectable: null
        }
    }),
    EU = au({
        space: "svg",
        attributes: {
            accentHeight: "accent-height",
            alignmentBaseline: "alignment-baseline",
            arabicForm: "arabic-form",
            baselineShift: "baseline-shift",
            capHeight: "cap-height",
            className: "class",
            clipPath: "clip-path",
            clipRule: "clip-rule",
            colorInterpolation: "color-interpolation",
            colorInterpolationFilters: "color-interpolation-filters",
            colorProfile: "color-profile",
            colorRendering: "color-rendering",
            crossOrigin: "crossorigin",
            dataType: "datatype",
            dominantBaseline: "dominant-baseline",
            enableBackground: "enable-background",
            fillOpacity: "fill-opacity",
            fillRule: "fill-rule",
            floodColor: "flood-color",
            floodOpacity: "flood-opacity",
            fontFamily: "font-family",
            fontSize: "font-size",
            fontSizeAdjust: "font-size-adjust",
            fontStretch: "font-stretch",
            fontStyle: "font-style",
            fontVariant: "font-variant",
            fontWeight: "font-weight",
            glyphName: "glyph-name",
            glyphOrientationHorizontal: "glyph-orientation-horizontal",
            glyphOrientationVertical: "glyph-orientation-vertical",
            hrefLang: "hreflang",
            horizAdvX: "horiz-adv-x",
            horizOriginX: "horiz-origin-x",
            horizOriginY: "horiz-origin-y",
            imageRendering: "image-rendering",
            letterSpacing: "letter-spacing",
            lightingColor: "lighting-color",
            markerEnd: "marker-end",
            markerMid: "marker-mid",
            markerStart: "marker-start",
            navDown: "nav-down",
            navDownLeft: "nav-down-left",
            navDownRight: "nav-down-right",
            navLeft: "nav-left",
            navNext: "nav-next",
            navPrev: "nav-prev",
            navRight: "nav-right",
            navUp: "nav-up",
            navUpLeft: "nav-up-left",
            navUpRight: "nav-up-right",
            onAbort: "onabort",
            onActivate: "onactivate",
            onAfterPrint: "onafterprint",
            onBeforePrint: "onbeforeprint",
            onBegin: "onbegin",
            onCancel: "oncancel",
            onCanPlay: "oncanplay",
            onCanPlayThrough: "oncanplaythrough",
            onChange: "onchange",
            onClick: "onclick",
            onClose: "onclose",
            onCopy: "oncopy",
            onCueChange: "oncuechange",
            onCut: "oncut",
            onDblClick: "ondblclick",
            onDrag: "ondrag",
            onDragEnd: "ondragend",
            onDragEnter: "ondragenter",
            onDragExit: "ondragexit",
            onDragLeave: "ondragleave",
            onDragOver: "ondragover",
            onDragStart: "ondragstart",
            onDrop: "ondrop",
            onDurationChange: "ondurationchange",
            onEmptied: "onemptied",
            onEnd: "onend",
            onEnded: "onended",
            onError: "onerror",
            onFocus: "onfocus",
            onFocusIn: "onfocusin",
            onFocusOut: "onfocusout",
            onHashChange: "onhashchange",
            onInput: "oninput",
            onInvalid: "oninvalid",
            onKeyDown: "onkeydown",
            onKeyPress: "onkeypress",
            onKeyUp: "onkeyup",
            onLoad: "onload",
            onLoadedData: "onloadeddata",
            onLoadedMetadata: "onloadedmetadata",
            onLoadStart: "onloadstart",
            onMessage: "onmessage",
            onMouseDown: "onmousedown",
            onMouseEnter: "onmouseenter",
            onMouseLeave: "onmouseleave",
            onMouseMove: "onmousemove",
            onMouseOut: "onmouseout",
            onMouseOver: "onmouseover",
            onMouseUp: "onmouseup",
            onMouseWheel: "onmousewheel",
            onOffline: "onoffline",
            onOnline: "ononline",
            onPageHide: "onpagehide",
            onPageShow: "onpageshow",
            onPaste: "onpaste",
            onPause: "onpause",
            onPlay: "onplay",
            onPlaying: "onplaying",
            onPopState: "onpopstate",
            onProgress: "onprogress",
            onRateChange: "onratechange",
            onRepeat: "onrepeat",
            onReset: "onreset",
            onResize: "onresize",
            onScroll: "onscroll",
            onSeeked: "onseeked",
            onSeeking: "onseeking",
            onSelect: "onselect",
            onShow: "onshow",
            onStalled: "onstalled",
            onStorage: "onstorage",
            onSubmit: "onsubmit",
            onSuspend: "onsuspend",
            onTimeUpdate: "ontimeupdate",
            onToggle: "ontoggle",
            onUnload: "onunload",
            onVolumeChange: "onvolumechange",
            onWaiting: "onwaiting",
            onZoom: "onzoom",
            overlinePosition: "overline-position",
            overlineThickness: "overline-thickness",
            paintOrder: "paint-order",
            panose1: "panose-1",
            pointerEvents: "pointer-events",
            referrerPolicy: "referrerpolicy",
            renderingIntent: "rendering-intent",
            shapeRendering: "shape-rendering",
            stopColor: "stop-color",
            stopOpacity: "stop-opacity",
            strikethroughPosition: "strikethrough-position",
            strikethroughThickness: "strikethrough-thickness",
            strokeDashArray: "stroke-dasharray",
            strokeDashOffset: "stroke-dashoffset",
            strokeLineCap: "stroke-linecap",
            strokeLineJoin: "stroke-linejoin",
            strokeMiterLimit: "stroke-miterlimit",
            strokeOpacity: "stroke-opacity",
            strokeWidth: "stroke-width",
            tabIndex: "tabindex",
            textAnchor: "text-anchor",
            textDecoration: "text-decoration",
            textRendering: "text-rendering",
            transformOrigin: "transform-origin",
            typeOf: "typeof",
            underlinePosition: "underline-position",
            underlineThickness: "underline-thickness",
            unicodeBidi: "unicode-bidi",
            unicodeRange: "unicode-range",
            unitsPerEm: "units-per-em",
            vAlphabetic: "v-alphabetic",
            vHanging: "v-hanging",
            vIdeographic: "v-ideographic",
            vMathematical: "v-mathematical",
            vectorEffect: "vector-effect",
            vertAdvY: "vert-adv-y",
            vertOriginX: "vert-origin-x",
            vertOriginY: "vert-origin-y",
            wordSpacing: "word-spacing",
            writingMode: "writing-mode",
            xHeight: "x-height",
            playbackOrder: "playbackorder",
            timelineBegin: "timelinebegin"
        },
        transform: qb,
        properties: {
            about: An,
            accentHeight: ie,
            accumulate: null,
            additive: null,
            alignmentBaseline: null,
            alphabetic: ie,
            amplitude: ie,
            arabicForm: null,
            ascent: ie,
            attributeName: null,
            attributeType: null,
            azimuth: ie,
            bandwidth: null,
            baselineShift: null,
            baseFrequency: null,
            baseProfile: null,
            bbox: null,
            begin: null,
            bias: ie,
            by: null,
            calcMode: null,
            capHeight: ie,
            className: rt,
            clip: null,
            clipPath: null,
            clipPathUnits: null,
            clipRule: null,
            color: null,
            colorInterpolation: null,
            colorInterpolationFilters: null,
            colorProfile: null,
            colorRendering: null,
            content: null,
            contentScriptType: null,
            contentStyleType: null,
            crossOrigin: null,
            cursor: null,
            cx: null,
            cy: null,
            d: null,
            dataType: null,
            defaultAction: null,
            descent: ie,
            diffuseConstant: ie,
            direction: null,
            display: null,
            dur: null,
            divisor: ie,
            dominantBaseline: null,
            download: _e,
            dx: null,
            dy: null,
            edgeMode: null,
            editable: null,
            elevation: ie,
            enableBackground: null,
            end: null,
            event: null,
            exponent: ie,
            externalResourcesRequired: null,
            fill: null,
            fillOpacity: ie,
            fillRule: null,
            filter: null,
            filterRes: null,
            filterUnits: null,
            floodColor: null,
            floodOpacity: null,
            focusable: null,
            focusHighlight: null,
            fontFamily: null,
            fontSize: null,
            fontSizeAdjust: null,
            fontStretch: null,
            fontStyle: null,
            fontVariant: null,
            fontWeight: null,
            format: null,
            fr: null,
            from: null,
            fx: null,
            fy: null,
            g1: Bl,
            g2: Bl,
            glyphName: Bl,
            glyphOrientationHorizontal: null,
            glyphOrientationVertical: null,
            glyphRef: null,
            gradientTransform: null,
            gradientUnits: null,
            handler: null,
            hanging: ie,
            hatchContentUnits: null,
            hatchUnits: null,
            height: null,
            href: null,
            hrefLang: null,
            horizAdvX: ie,
            horizOriginX: ie,
            horizOriginY: ie,
            id: null,
            ideographic: ie,
            imageRendering: null,
            initialVisibility: null,
            in: null,
            in2: null,
            intercept: ie,
            k: ie,
            k1: ie,
            k2: ie,
            k3: ie,
            k4: ie,
            kernelMatrix: An,
            kernelUnitLength: null,
            keyPoints: null,
            keySplines: null,
            keyTimes: null,
            kerning: null,
            lang: null,
            lengthAdjust: null,
            letterSpacing: null,
            lightingColor: null,
            limitingConeAngle: ie,
            local: null,
            markerEnd: null,
            markerMid: null,
            markerStart: null,
            markerHeight: null,
            markerUnits: null,
            markerWidth: null,
            mask: null,
            maskContentUnits: null,
            maskUnits: null,
            mathematical: null,
            max: null,
            media: null,
            mediaCharacterEncoding: null,
            mediaContentEncodings: null,
            mediaSize: ie,
            mediaTime: null,
            method: null,
            min: null,
            mode: null,
            name: null,
            navDown: null,
            navDownLeft: null,
            navDownRight: null,
            navLeft: null,
            navNext: null,
            navPrev: null,
            navRight: null,
            navUp: null,
            navUpLeft: null,
            navUpRight: null,
            numOctaves: null,
            observer: null,
            offset: null,
            onAbort: null,
            onActivate: null,
            onAfterPrint: null,
            onBeforePrint: null,
            onBegin: null,
            onCancel: null,
            onCanPlay: null,
            onCanPlayThrough: null,
            onChange: null,
            onClick: null,
            onClose: null,
            onCopy: null,
            onCueChange: null,
            onCut: null,
            onDblClick: null,
            onDrag: null,
            onDragEnd: null,
            onDragEnter: null,
            onDragExit: null,
            onDragLeave: null,
            onDragOver: null,
            onDragStart: null,
            onDrop: null,
            onDurationChange: null,
            onEmptied: null,
            onEnd: null,
            onEnded: null,
            onError: null,
            onFocus: null,
            onFocusIn: null,
            onFocusOut: null,
            onHashChange: null,
            onInput: null,
            onInvalid: null,
            onKeyDown: null,
            onKeyPress: null,
            onKeyUp: null,
            onLoad: null,
            onLoadedData: null,
            onLoadedMetadata: null,
            onLoadStart: null,
            onMessage: null,
            onMouseDown: null,
            onMouseEnter: null,
            onMouseLeave: null,
            onMouseMove: null,
            onMouseOut: null,
            onMouseOver: null,
            onMouseUp: null,
            onMouseWheel: null,
            onOffline: null,
            onOnline: null,
            onPageHide: null,
            onPageShow: null,
            onPaste: null,
            onPause: null,
            onPlay: null,
            onPlaying: null,
            onPopState: null,
            onProgress: null,
            onRateChange: null,
            onRepeat: null,
            onReset: null,
            onResize: null,
            onScroll: null,
            onSeeked: null,
            onSeeking: null,
            onSelect: null,
            onShow: null,
            onStalled: null,
            onStorage: null,
            onSubmit: null,
            onSuspend: null,
            onTimeUpdate: null,
            onToggle: null,
            onUnload: null,
            onVolumeChange: null,
            onWaiting: null,
            onZoom: null,
            opacity: null,
            operator: null,
            order: null,
            orient: null,
            orientation: null,
            origin: null,
            overflow: null,
            overlay: null,
            overlinePosition: ie,
            overlineThickness: ie,
            paintOrder: null,
            panose1: null,
            path: null,
            pathLength: ie,
            patternContentUnits: null,
            patternTransform: null,
            patternUnits: null,
            phase: null,
            ping: rt,
            pitch: null,
            playbackOrder: null,
            pointerEvents: null,
            points: null,
            pointsAtX: ie,
            pointsAtY: ie,
            pointsAtZ: ie,
            preserveAlpha: null,
            preserveAspectRatio: null,
            primitiveUnits: null,
            propagate: null,
            property: An,
            r: null,
            radius: null,
            referrerPolicy: null,
            refX: null,
            refY: null,
            rel: An,
            rev: An,
            renderingIntent: null,
            repeatCount: null,
            repeatDur: null,
            requiredExtensions: An,
            requiredFeatures: An,
            requiredFonts: An,
            requiredFormats: An,
            resource: null,
            restart: null,
            result: null,
            rotate: null,
            rx: null,
            ry: null,
            scale: null,
            seed: null,
            shapeRendering: null,
            side: null,
            slope: null,
            snapshotTime: null,
            specularConstant: ie,
            specularExponent: ie,
            spreadMethod: null,
            spacing: null,
            startOffset: null,
            stdDeviation: null,
            stemh: null,
            stemv: null,
            stitchTiles: null,
            stopColor: null,
            stopOpacity: null,
            strikethroughPosition: ie,
            strikethroughThickness: ie,
            string: null,
            stroke: null,
            strokeDashArray: An,
            strokeDashOffset: null,
            strokeLineCap: null,
            strokeLineJoin: null,
            strokeMiterLimit: ie,
            strokeOpacity: ie,
            strokeWidth: null,
            style: null,
            surfaceScale: ie,
            syncBehavior: null,
            syncBehaviorDefault: null,
            syncMaster: null,
            syncTolerance: null,
            syncToleranceDefault: null,
            systemLanguage: An,
            tabIndex: ie,
            tableValues: null,
            target: null,
            targetX: ie,
            targetY: ie,
            textAnchor: null,
            textDecoration: null,
            textRendering: null,
            textLength: null,
            timelineBegin: null,
            title: null,
            transformBehavior: null,
            type: null,
            typeOf: An,
            to: null,
            transform: null,
            transformOrigin: null,
            u1: null,
            u2: null,
            underlinePosition: ie,
            underlineThickness: ie,
            unicode: null,
            unicodeBidi: null,
            unicodeRange: null,
            unitsPerEm: ie,
            values: null,
            vAlphabetic: ie,
            vMathematical: ie,
            vectorEffect: null,
            vHanging: ie,
            vIdeographic: ie,
            version: null,
            vertAdvY: ie,
            vertOriginX: ie,
            vertOriginY: ie,
            viewBox: null,
            viewTarget: null,
            visibility: null,
            width: null,
            widths: null,
            wordSpacing: null,
            writingMode: null,
            x: null,
            x1: null,
            x2: null,
            xChannelSelector: null,
            xHeight: ie,
            y: null,
            y1: null,
            y2: null,
            yChannelSelector: null,
            z: null,
            zoomAndPan: null
        }
    }),
    CU = /^data[-\w.:]+$/i,
    fS = /-[a-z]/g,
    kU = /[A-Z]/g;

function bU(e, t) {
    const n = Yg(t);
    let r = t,
        i = pr;
    if (n in e.normal) return e.property[e.normal[n]];
    if (n.length > 4 && n.slice(0, 4) === "data" && CU.test(t)) {
        if (t.charAt(4) === "-") {
            const l = t.slice(5).replace(fS, OU);
            r = "data" + l.charAt(0).toUpperCase() + l.slice(1)
        } else {
            const l = t.slice(4);
            if (!fS.test(l)) {
                let s = l.replace(kU, _U);
                s.charAt(0) !== "-" && (s = "-" + s), t = "data" + s
            }
        }
        i = Wv
    }
    return new i(r, t)
}

function _U(e) {
    return "-" + e.toLowerCase()
}

function OU(e) {
    return e.charAt(1).toUpperCase()
}
const dS = {
        classId: "classID",
        dataType: "datatype",
        itemId: "itemID",
        strokeDashArray: "strokeDasharray",
        strokeDashOffset: "strokeDashoffset",
        strokeLineCap: "strokeLinecap",
        strokeLineJoin: "strokeLinejoin",
        strokeMiterLimit: "strokeMiterlimit",
        typeOf: "typeof",
        xLinkActuate: "xlinkActuate",
        xLinkArcRole: "xlinkArcrole",
        xLinkHref: "xlinkHref",
        xLinkRole: "xlinkRole",
        xLinkShow: "xlinkShow",
        xLinkTitle: "xlinkTitle",
        xLinkType: "xlinkType",
        xmlnsXLink: "xmlnsXlink"
    },
    IU = jb([Gb, Vb, Qb, Yb, SU], "html"),
    TU = jb([Gb, Vb, Qb, Yb, EU], "svg");

function RU(e) {
    if (e.allowedElements && e.disallowedElements) throw new TypeError("Only one of `allowedElements` and `disallowedElements` should be defined");
    if (e.allowedElements || e.disallowedElements || e.allowElement) return t => {
        Hv(t, "element", (n, r, i) => {
            const l = i;
            let s;
            if (e.allowedElements ? s = !e.allowedElements.includes(n.tagName) : e.disallowedElements && (s = e.disallowedElements.includes(n.tagName)), !s && e.allowElement && typeof r == "number" && (s = !e.allowElement(n, r, l)), s && typeof r == "number") return e.unwrapDisallowed && n.children ? l.children.splice(r, 1, ...n.children) : l.children.splice(r, 1), r
        })
    }
}
var Xb = {
        exports: {}
    },
    Ze = {};
/**
 * @license React
 * react-is.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var Vv = Symbol.for("react.element"),
    Gv = Symbol.for("react.portal"),
    od = Symbol.for("react.fragment"),
    ld = Symbol.for("react.strict_mode"),
    ud = Symbol.for("react.profiler"),
    sd = Symbol.for("react.provider"),
    ad = Symbol.for("react.context"),
    PU = Symbol.for("react.server_context"),
    cd = Symbol.for("react.forward_ref"),
    fd = Symbol.for("react.suspense"),
    dd = Symbol.for("react.suspense_list"),
    pd = Symbol.for("react.memo"),
    hd = Symbol.for("react.lazy"),
    AU = Symbol.for("react.offscreen"),
    Zb;
Zb = Symbol.for("react.module.reference");

function hr(e) {
    if (typeof e == "object" && e !== null) {
        var t = e.$$typeof;
        switch (t) {
            case Vv:
                switch (e = e.type, e) {
                    case od:
                    case ud:
                    case ld:
                    case fd:
                    case dd:
                        return e;
                    default:
                        switch (e = e && e.$$typeof, e) {
                            case PU:
                            case ad:
                            case cd:
                            case hd:
                            case pd:
                            case sd:
                                return e;
                            default:
                                return t
                        }
                }
            case Gv:
                return t
        }
    }
}
Ze.ContextConsumer = ad;
Ze.ContextProvider = sd;
Ze.Element = Vv;
Ze.ForwardRef = cd;
Ze.Fragment = od;
Ze.Lazy = hd;
Ze.Memo = pd;
Ze.Portal = Gv;
Ze.Profiler = ud;
Ze.StrictMode = ld;
Ze.Suspense = fd;
Ze.SuspenseList = dd;
Ze.isAsyncMode = function() {
    return !1
};
Ze.isConcurrentMode = function() {
    return !1
};
Ze.isContextConsumer = function(e) {
    return hr(e) === ad
};
Ze.isContextProvider = function(e) {
    return hr(e) === sd
};
Ze.isElement = function(e) {
    return typeof e == "object" && e !== null && e.$$typeof === Vv
};
Ze.isForwardRef = function(e) {
    return hr(e) === cd
};
Ze.isFragment = function(e) {
    return hr(e) === od
};
Ze.isLazy = function(e) {
    return hr(e) === hd
};
Ze.isMemo = function(e) {
    return hr(e) === pd
};
Ze.isPortal = function(e) {
    return hr(e) === Gv
};
Ze.isProfiler = function(e) {
    return hr(e) === ud
};
Ze.isStrictMode = function(e) {
    return hr(e) === ld
};
Ze.isSuspense = function(e) {
    return hr(e) === fd
};
Ze.isSuspenseList = function(e) {
    return hr(e) === dd
};
Ze.isValidElementType = function(e) {
    return typeof e == "string" || typeof e == "function" || e === od || e === ud || e === ld || e === fd || e === dd || e === AU || typeof e == "object" && e !== null && (e.$$typeof === hd || e.$$typeof === pd || e.$$typeof === sd || e.$$typeof === ad || e.$$typeof === cd || e.$$typeof === Zb || e.getModuleId !== void 0)
};
Ze.typeOf = hr;
Xb.exports = Ze;
var DU = Xb.exports;
const NU = so(DU);

function LU(e) {
    const t = e && typeof e == "object" && e.type === "text" ? e.value || "" : e;
    return typeof t == "string" && t.replace(/[ \t\n\f\r]/g, "") === ""
}

function MU(e) {
    return e.join(" ").trim()
}

function FU(e, t) {
    const n = t || {};
    return (e[e.length - 1] === "" ? [...e, ""] : e).join((n.padRight ? " " : "") + "," + (n.padLeft === !1 ? "" : " ")).trim()
}
var qv = {
        exports: {}
    },
    pS = /\/\*[^*]*\*+([^/*][^*]*\*+)*\//g,
    zU = /\n/g,
    $U = /^\s*/,
    BU = /^(\*?[-#/*\\\w]+(\[[0-9a-z_-]+\])?)\s*/,
    UU = /^:\s*/,
    HU = /^((?:'(?:\\'|.)*?'|"(?:\\"|.)*?"|\([^)]*?\)|[^};])+)/,
    jU = /^[;\s]*/,
    WU = /^\s+|\s+$/g,
    VU = `
`,
    hS = "/",
    gS = "*",
    To = "",
    GU = "comment",
    qU = "declaration",
    KU = function(e, t) {
        if (typeof e != "string") throw new TypeError("First argument must be a string");
        if (!e) return [];
        t = t || {};
        var n = 1,
            r = 1;

        function i(E) {
            var S = E.match(zU);
            S && (n += S.length);
            var A = E.lastIndexOf(VU);
            r = ~A ? E.length - A : r + E.length
        }

        function l() {
            var E = {
                line: n,
                column: r
            };
            return function(S) {
                return S.position = new s(E), d(), S
            }
        }

        function s(E) {
            this.start = E, this.end = {
                line: n,
                column: r
            }, this.source = t.source
        }
        s.prototype.content = e;

        function a(E) {
            var S = new Error(t.source + ":" + n + ":" + r + ": " + E);
            if (S.reason = E, S.filename = t.source, S.line = n, S.column = r, S.source = e, !t.silent) throw S
        }

        function f(E) {
            var S = E.exec(e);
            if (S) {
                var A = S[0];
                return i(A), e = e.slice(A.length), S
            }
        }

        function d() {
            f($U)
        }

        function p(E) {
            var S;
            for (E = E || []; S = h();) S !== !1 && E.push(S);
            return E
        }

        function h() {
            var E = l();
            if (!(hS != e.charAt(0) || gS != e.charAt(1))) {
                for (var S = 2; To != e.charAt(S) && (gS != e.charAt(S) || hS != e.charAt(S + 1));) ++S;
                if (S += 2, To === e.charAt(S - 1)) return a("End of comment missing");
                var A = e.slice(2, S - 2);
                return r += 2, i(A), e = e.slice(S), r += 2, E({
                    type: GU,
                    comment: A
                })
            }
        }

        function v() {
            var E = l(),
                S = f(BU);
            if (S) {
                if (h(), !f(UU)) return a("property missing ':'");
                var A = f(HU),
                    y = E({
                        type: qU,
                        property: mS(S[0].replace(pS, To)),
                        value: A ? mS(A[0].replace(pS, To)) : To
                    });
                return f(jU), y
            }
        }

        function m() {
            var E = [];
            p(E);
            for (var S; S = v();) S !== !1 && (E.push(S), p(E));
            return E
        }
        return d(), m()
    };

function mS(e) {
    return e ? e.replace(WU, To) : To
}
var QU = KU;

function Jb(e, t) {
    var n = null;
    if (!e || typeof e != "string") return n;
    for (var r, i = QU(e), l = typeof t == "function", s, a, f = 0, d = i.length; f < d; f++) r = i[f], s = r.property, a = r.value, l ? t(s, a, r) : a && (n || (n = {}), n[s] = a);
    return n
}
qv.exports = Jb;
qv.exports.default = Jb;
var YU = qv.exports;
const XU = so(YU),
    Zg = {}.hasOwnProperty,
    ZU = new Set(["table", "thead", "tbody", "tfoot", "tr"]);

function e_(e, t) {
    const n = [];
    let r = -1,
        i;
    for (; ++r < t.children.length;) i = t.children[r], i.type === "element" ? n.push(JU(e, i, r, t)) : i.type === "text" ? (t.type !== "element" || !ZU.has(t.tagName) || !LU(i)) && n.push(i.value) : i.type === "raw" && !e.options.skipHtml && n.push(i.value);
    return n
}

function JU(e, t, n, r) {
    const i = e.options,
        l = i.transformLinkUri === void 0 ? e6 : i.transformLinkUri,
        s = e.schema,
        a = t.tagName,
        f = {};
    let d = s,
        p;
    if (s.space === "html" && a === "svg" && (d = TU, e.schema = d), t.properties)
        for (p in t.properties) Zg.call(t.properties, p) && t8(f, p, t.properties[p], e);
    (a === "ol" || a === "ul") && e.listDepth++;
    const h = e_(e, t);
    (a === "ol" || a === "ul") && e.listDepth--, e.schema = s;
    const v = t.position || {
            start: {
                line: null,
                column: null,
                offset: null
            },
            end: {
                line: null,
                column: null,
                offset: null
            }
        },
        m = i.components && Zg.call(i.components, a) ? i.components[a] : a,
        E = typeof m == "string" || m === Ve.Fragment;
    if (!NU.isValidElementType(m)) throw new TypeError(`Component for name \`${a}\` not defined or is not renderable`);
    if (f.key = n, a === "a" && i.linkTarget && (f.target = typeof i.linkTarget == "function" ? i.linkTarget(String(f.href || ""), t.children, typeof f.title == "string" ? f.title : null) : i.linkTarget), a === "a" && l && (f.href = l(String(f.href || ""), t.children, typeof f.title == "string" ? f.title : null)), !E && a === "code" && r.type === "element" && r.tagName !== "pre" && (f.inline = !0), !E && (a === "h1" || a === "h2" || a === "h3" || a === "h4" || a === "h5" || a === "h6") && (f.level = Number.parseInt(a.charAt(1), 10)), a === "img" && i.transformImageUri && (f.src = i.transformImageUri(String(f.src || ""), String(f.alt || ""), typeof f.title == "string" ? f.title : null)), !E && a === "li" && r.type === "element") {
        const S = e8(t);
        f.checked = S && S.properties ? !!S.properties.checked : null, f.index = Ah(r, t), f.ordered = r.tagName === "ol"
    }
    return !E && (a === "ol" || a === "ul") && (f.ordered = a === "ol", f.depth = e.listDepth), (a === "td" || a === "th") && (f.align && (f.style || (f.style = {}), f.style.textAlign = f.align, delete f.align), E || (f.isHeader = a === "th")), !E && a === "tr" && r.type === "element" && (f.isHeader = r.tagName === "thead"), i.sourcePos && (f["data-sourcepos"] = i8(v)), !E && i.rawSourcePos && (f.sourcePosition = t.position), !E && i.includeElementIndex && (f.index = Ah(r, t), f.siblingCount = Ah(r)), E || (f.node = t), h.length > 0 ? Ve.createElement(m, f, h) : Ve.createElement(m, f)
}

function e8(e) {
    let t = -1;
    for (; ++t < e.children.length;) {
        const n = e.children[t];
        if (n.type === "element" && n.tagName === "input") return n
    }
    return null
}

function Ah(e, t) {
    let n = -1,
        r = 0;
    for (; ++n < e.children.length && e.children[n] !== t;) e.children[n].type === "element" && r++;
    return r
}

function t8(e, t, n, r) {
    const i = bU(r.schema, t);
    let l = n;
    l == null || l !== l || (Array.isArray(l) && (l = i.commaSeparated ? FU(l) : MU(l)), i.property === "style" && typeof l == "string" && (l = n8(l)), i.space && i.property ? e[Zg.call(dS, i.property) ? dS[i.property] : i.property] = l : i.attribute && (e[i.attribute] = l))
}

function n8(e) {
    const t = {};
    try {
        XU(e, n)
    } catch {}
    return t;

    function n(r, i) {
        const l = r.slice(0, 4) === "-ms-" ? `ms-${r.slice(4)}` : r;
        t[l.replace(/-([a-z])/g, r8)] = i
    }
}

function r8(e, t) {
    return t.toUpperCase()
}

function i8(e) {
    return [e.start.line, ":", e.start.column, "-", e.end.line, ":", e.end.column].map(String).join("")
}
const vS = {}.hasOwnProperty,
    o8 = "https://github.com/remarkjs/react-markdown/blob/main/changelog.md",
    Ja = {
        plugins: {
            to: "remarkPlugins",
            id: "change-plugins-to-remarkplugins"
        },
        renderers: {
            to: "components",
            id: "change-renderers-to-components"
        },
        astPlugins: {
            id: "remove-buggy-html-in-markdown-parser"
        },
        allowDangerousHtml: {
            id: "remove-buggy-html-in-markdown-parser"
        },
        escapeHtml: {
            id: "remove-buggy-html-in-markdown-parser"
        },
        source: {
            to: "children",
            id: "change-source-to-children"
        },
        allowNode: {
            to: "allowElement",
            id: "replace-allownode-allowedtypes-and-disallowedtypes"
        },
        allowedTypes: {
            to: "allowedElements",
            id: "replace-allownode-allowedtypes-and-disallowedtypes"
        },
        disallowedTypes: {
            to: "disallowedElements",
            id: "replace-allownode-allowedtypes-and-disallowedtypes"
        },
        includeNodeIndex: {
            to: "includeElementIndex",
            id: "change-includenodeindex-to-includeelementindex"
        }
    };

function t_(e) {
    for (const l in Ja)
        if (vS.call(Ja, l) && vS.call(e, l)) {
            const s = Ja[l];
            console.warn(`[react-markdown] Warning: please ${s.to?`use \`${s.to}\` instead of`:"remove"} \`${l}\` (see <${o8}#${s.id}> for more info)`), delete Ja[l]
        } const t = m6().use(bB).use(e.remarkPlugins || []).use(mU, {
            ...e.remarkRehypeOptions,
            allowDangerousHtml: !0
        }).use(e.rehypePlugins || []).use(RU, e),
        n = new wb;
    typeof e.children == "string" ? n.value = e.children : e.children !== void 0 && e.children !== null && console.warn(`[react-markdown] Warning: please pass a string as \`children\` (not: \`${e.children}\`)`);
    const r = t.runSync(t.parse(n), n);
    if (r.type !== "root") throw new TypeError("Expected a `root` node");
    let i = Ve.createElement(Ve.Fragment, {}, e_({
        options: e,
        schema: IU,
        listDepth: 0
    }, r));
    return e.className && (i = Ve.createElement("div", {
        className: e.className
    }, i)), i
}
t_.propTypes = {
    children: Ce.string,
    className: Ce.string,
    allowElement: Ce.func,
    allowedElements: Ce.arrayOf(Ce.string),
    disallowedElements: Ce.arrayOf(Ce.string),
    unwrapDisallowed: Ce.bool,
    remarkPlugins: Ce.arrayOf(Ce.oneOfType([Ce.object, Ce.func, Ce.arrayOf(Ce.oneOfType([Ce.bool, Ce.string, Ce.object, Ce.func, Ce.arrayOf(Ce.any)]))])),
    rehypePlugins: Ce.arrayOf(Ce.oneOfType([Ce.object, Ce.func, Ce.arrayOf(Ce.oneOfType([Ce.bool, Ce.string, Ce.object, Ce.func, Ce.arrayOf(Ce.any)]))])),
    sourcePos: Ce.bool,
    rawSourcePos: Ce.bool,
    skipHtml: Ce.bool,
    includeElementIndex: Ce.bool,
    transformLinkUri: Ce.oneOfType([Ce.func, Ce.bool]),
    linkTarget: Ce.oneOfType([Ce.func, Ce.string]),
    transformImageUri: Ce.func,
    components: Ce.object
};
const l8 = () => we("svg", {
        xmlns: "http://www.w3.org/2000/svg",
        width: "14",
        height: "14",
        viewBox: "0 0 24 24",
        strokeWidth: "1.5",
        stroke: "#ffffff",
        fill: "none",
        strokeLinecap: "round",
        strokeLinejoin: "round",
        children: [W("path", {
            stroke: "none",
            d: "M0 0h24v24H0z",
            fill: "none"
        }), W("circle", {
            cx: "12",
            cy: "12",
            r: "9"
        }), W("polyline", {
            points: "12 7 12 12 15 15"
        })]
    }),
    u8 = ({
        item: e,
        inventoryType: t,
        style: n
    }, r) => {
        const i = Gr(d => d.inventory.additionalMetadata),
            l = R.useMemo(() => tt[e.name], [e]),
            s = R.useMemo(() => e.ingredients ? Object.entries(e.ingredients).sort((d, p) => d[1] - p[1]) : null, [e]),
            a = e.metadata?.description || l?.description,
            f = l?.ammoName && tt[l?.ammoName]?.label;
        return W(Bn, {
            children: l ? we("div", {
                style: {
                    ...n
                },
                className: "tooltip-wrapper",
                ref: r,
                children: [W("img", {
                    src: Ur(e),
                    style: {
                        width: "90px"
                    }
                }), we("div", {
                    className: "tooltip-text-info",
                    children: [we("div", {
                        className: "tooltip-header-wrapper",
                        children: [W("p", {
                            children: e.metadata?.label ? e.metadata.label : tt[e.name]?.label || l.name || e.name
                        }), t === "crafting" ? we("div", {
                            className: "tooltip-crafting-duration",
                            children: [W(l8, {}), we("p", {
                                children: [(e.duration !== void 0 ? e.duration : 3e3) / 1e3, "s"]
                            })]
                        }) : W("p", {
                            children: e.metadata?.type
                        })]
                    }), a && W("div", {
                        className: "tooltip-description",
                        children: W(t_, {
                            className: "tooltip-markdown",
                            children: a
                        })
                    }), t !== "crafting" ? we(Bn, {
                        children: [e.durability !== void 0 && we("p", {
                            children: [bt.ui_durability, ": ", Math.trunc(e.durability)]
                        }), e.metadata?.ammo !== void 0 && we("p", {
                            children: [bt.ui_ammo, ": ", e.metadata.ammo]
                        }), f && we("p", {
                            children: [bt.ammo_type, ": ", f]
                        }), e.metadata?.serial && we("p", {
                            children: [bt.ui_serial, ": ", e.metadata.serial]
                        }), e.metadata?.components && e.metadata?.components[0] && we("p", {
                            children: [bt.ui_components, ":", " ", (e.metadata?.components).map((d, p, h) => p + 1 === h.length ? tt[d]?.label : tt[d]?.label + ", ")]
                        }), e.metadata?.weapontint && we("p", {
                            children: [bt.ui_tint, ": ", e.metadata.weapontint]
                        }), i.map((d, p) => W(R.Fragment, {
                            children: e.metadata && e.metadata[d.metadata] && we("p", {
                                children: [d.value, ": ", e.metadata[d.metadata]]
                            })
                        }, `metadata-${p}`))]
                    }) : W("div", {
                        className: "tooltip-ingredients",
                        children: s && s.map(d => {
                            const [p, h] = [d[0], d[1]];
                            return we("div", {
                                className: "tooltip-ingredient",
                                children: [W("img", {
                                    src: p ? Ur(p) : "none",
                                    alt: "item-image"
                                }), W("p", {
                                    children: h >= 1 ? `${h}x ${tt[p]?.label||p}` : h === 0 ? `${tt[p]?.label||p}` : h < 1 && `${h*100}% ${tt[p]?.label||p}`
                                })]
                            }, `ingredient-${p}`)
                        })
                    })]
                })]
            }) : we("div", {
                className: "tooltip-wrapper",
                ref: r,
                style: n,
                children: [W("img", {
                    src: Ur(e),
                    style: {
                        width: "90px"
                    }
                }), W("div", {
                    className: "tooltip-header-wrapper",
                    children: W("p", {
                        className: "",
                        children: e.metadata?.label ? e.metadata.label : tt[e.name]?.label || e.name
                    })
                })]
            })
        })
    },
    s8 = Ve.forwardRef(u8),
    a8 = () => {
        const e = Gr(a => a.tooltip),
            {
                refs: t,
                context: n,
                floatingStyles: r
            } = gb({
                middleware: [Zk(), Xk(), Yk({
                    mainAxis: 10,
                    crossAxis: 10
                })],
                open: e.open,
                placement: "right-start"
            }),
            {
                isMounted: i,
                styles: l
            } = mb(n, {
                duration: 200
            }),
            s = ({
                clientX: a,
                clientY: f
            }) => {
                t.setPositionReference({
                    getBoundingClientRect() {
                        return {
                            width: 0,
                            height: 0,
                            x: a,
                            y: f,
                            left: a,
                            top: f,
                            right: a,
                            bottom: f
                        }
                    }
                })
            };
        return R.useEffect(() => (window.addEventListener("mousemove", s), () => {
            window.removeEventListener("mousemove", s)
        }), []), W(Bn, {
            children: i && e.item && e.inventoryType && W(pb, {
                children: W(s8, {
                    ref: t.setFloating,
                    style: {
                        ...r,
                        ...l
                    },
                    item: e.item,
                    inventoryType: e.inventoryType
                })
            })
        })
    },
    c8 = e => {
        const {
            inventory: {
                itemAmount: t
            }
        } = Nn.getState();
        zn("giveItem", {
            slot: e.slot,
            count: t
        })
    },
    f8 = e => {
        const t = document.createElement("input");
        t.value = e, document.body.appendChild(t), t.select(), document.execCommand("copy"), document.body.removeChild(t)
    },
    Jg = Ve.createContext({
        getItemProps: () => ({}),
        activeIndex: null,
        setActiveIndex: () => {},
        setHasFocusInside: () => {},
        isOpen: !1
    }),
    yS = Ve.forwardRef(({
        children: e,
        label: t,
        ...n
    }, r) => {
        const i = Gr(oe => oe.contextMenu),
            [l, s] = R.useState(!1),
            [a, f] = R.useState(!1),
            [d, p] = R.useState(null),
            h = R.useRef([]),
            v = R.useRef([]),
            m = R.useContext(Jg),
            E = po(),
            S = g$(),
            A = Ko(),
            y = ib(),
            x = A != null,
            {
                floatingStyles: k,
                refs: I,
                context: D
            } = gb({
                nodeId: S,
                open: l,
                onOpenChange: s,
                placement: x ? "right-start" : "bottom-start",
                middleware: [Yk({
                    mainAxis: x ? 0 : 4,
                    alignmentAxis: x ? -4 : 0
                }), Zk(), Xk()],
                whileElementsMounted: Mz
            }),
            {
                isMounted: O,
                styles: L
            } = mb(D);
        R.useEffect(() => {
            x || (i.coords && (I.setPositionReference({
                getBoundingClientRect() {
                    return {
                        width: 0,
                        height: 0,
                        x: i.coords.x,
                        y: i.coords.y,
                        top: i.coords.y,
                        right: i.coords.x,
                        bottom: i.coords.y,
                        left: i.coords.x
                    }
                }
            }), s(!0)), i.coords || s(!1))
        }, [i]);
        const z = y$(D, {
                enabled: x,
                delay: {
                    open: 75
                },
                handleClose: G$({
                    blockPointerEvents: !0
                })
            }),
            G = P$(D, {
                event: "mousedown",
                toggle: !x,
                ignoreMouse: x
            }),
            q = U$(D, {
                role: "menu"
            }),
            B = F$(D, {
                bubbles: !0
            }),
            Q = B$(D, {
                listRef: h,
                activeIndex: d,
                nested: x,
                onNavigate: p
            }),
            U = W$(D, {
                listRef: v,
                onMatch: l ? p : void 0,
                activeIndex: d
            }),
            {
                getReferenceProps: H,
                getFloatingProps: ee,
                getItemProps: le
            } = z$([z, G, q, B, Q, U]);
        return R.useEffect(() => {
            if (!E) return;

            function oe() {
                s(!1)
            }

            function $(Z) {
                Z.nodeId !== S && Z.parentId === A && s(!1)
            }
            return E.events.on("click", oe), E.events.on("menuopen", $), () => {
                E.events.off("click", oe), E.events.off("menuopen", $)
            }
        }, [E, S, A]), R.useEffect(() => {
            l && E && E.events.emit("menuopen", {
                parentId: A,
                nodeId: S
            })
        }, [E, l, S, A]), we(m$, {
            id: S,
            children: [x && we("button", {
                ref: Dv([I.setReference, y.ref, r]),
                tabIndex: x ? m.activeIndex === y.index ? 0 : -1 : void 0,
                role: x ? "menuitem" : void 0,
                "data-open": l ? "" : void 0,
                "data-nested": x ? "" : void 0,
                "data-focus-inside": a ? "" : void 0,
                className: x ? "context-menu-item" : "context-menu-list",
                ...H(m.getItemProps({
                    ...n,
                    onFocus(oe) {
                        n.onFocus?.(oe), f(!1), m.setHasFocusInside(!0)
                    }
                })),
                children: [t, x && W("span", {
                    "aria-hidden": !0,
                    style: {
                        marginLeft: 10,
                        fontSize: 10
                    },
                    children: "▶"
                })]
            }), W(Jg.Provider, {
                value: {
                    activeIndex: d,
                    setActiveIndex: p,
                    getItemProps: le,
                    setHasFocusInside: f,
                    isOpen: l
                },
                children: W(f$, {
                    elementsRef: h,
                    labelsRef: v,
                    children: O && W(pb, {
                        children: W(R$, {
                            lockScroll: !0,
                            children: W(T$, {
                                context: D,
                                modal: !0,
                                initialFocus: I.floating,
                                children: W("div", {
                                    ref: I.setFloating,
                                    className: "context-menu-list",
                                    style: {
                                        ...k,
                                        ...L
                                    },
                                    ...ee(),
                                    children: e
                                })
                            })
                        })
                    })
                })
            })]
        })
    }),
    Ni = Ve.forwardRef(({
        label: e,
        disabled: t,
        ...n
    }, r) => {
        const i = R.useContext(Jg),
            l = ib({
                label: t ? null : e
            }),
            s = po(),
            a = l.index === i.activeIndex;
        return W("button", {
            ...n,
            ref: Dv([l.ref, r]),
            type: "button",
            role: "menuitem",
            className: "context-menu-item",
            tabIndex: a ? 0 : -1,
            disabled: t,
            ...i.getItemProps({
                onClick(f) {
                    n.onClick?.(f), s?.events.emit("click")
                },
                onFocus(f) {
                    n.onFocus?.(f), i.setHasFocusInside(!0)
                }
            }),
            children: e
        })
    }),
    Dh = Ve.forwardRef((e, t) => Ko() === null ? W(v$, {
        children: W(yS, {
            ...e,
            ref: t
        })
    }) : W(yS, {
        ...e,
        ref: t
    })),
    d8 = () => {
        const t = Gr(i => i.contextMenu).item,
            n = i => {
                if (t) switch (i && i.action) {
                    case "use":
                        Rk({
                            name: t.name,
                            slot: t.slot
                        });
                        break;
                    case "give":
                        c8({
                            name: t.name,
                            slot: t.slot
                        });
                        break;
                    case "drop":
                        on(t) && zg({
                            item: t,
                            inventory: "player"
                        });
                        break;
                    case "remove":
                        zn("removeComponent", {
                            component: i?.component,
                            slot: i?.slot
                        });
                        break;
                    case "removeAmmo":
                        zn("removeAmmo", t.slot);
                        break;
                    case "copy":
                        f8(i.serial || "");
                        break;
                    case "custom":
                        zn("useButton", {
                            id: (i?.id || 0) + 1,
                            slot: t.slot
                        });
                        break
                }
            },
            r = i => i.reduce((l, s, a) => {
                if (s.group) {
                    const f = l.findIndex(d => d.groupName === s.group);
                    f !== -1 ? l[f].buttons.push({
                        ...s,
                        index: a
                    }) : l.push({
                        groupName: s.group,
                        buttons: [{
                            ...s,
                            index: a
                        }]
                    })
                } else l.push({
                    groupName: null,
                    buttons: [{
                        ...s,
                        index: a
                    }]
                });
                return l
            }, []);
        return W(Bn, {
            children: we(Dh, {
                children: [t && on(t) && we("div", {
                    className: "context-header",
                    children: [W("img", {
                        src: Ur(t),
                        style: {
                            width: "90px"
                        }
                    }), we("div", {
                        className: "context-header-texts",
                        children: [W("p", {
                            className: "context-title",
                            children: t.metadata?.label ? t.metadata.label : tt[t.name]?.label || t.name
                        }), W("p", {
                            className: "context-description",
                            children: t.metadata?.description
                        })]
                    })]
                }), we("div", {
                    className: "context-button-group",
                    children: [W(Ni, {
                        onClick: () => n({
                            action: "use"
                        }),
                        label: bt.ui_use || "Use"
                    }), W(Ni, {
                        onClick: () => n({
                            action: "give"
                        }),
                        label: bt.ui_give || "Give"
                    }), W(Ni, {
                        onClick: () => n({
                            action: "drop"
                        }),
                        label: bt.ui_drop || "Drop"
                    }), t && t.metadata?.ammo > 0 && W(Ni, {
                        onClick: () => n({
                            action: "removeAmmo"
                        }),
                        label: bt.ui_remove_ammo
                    }), t && t.metadata?.serial && W(Ni, {
                        onClick: () => n({
                            action: "copy",
                            serial: t.metadata?.serial
                        }),
                        label: bt.ui_copy
                    }), t && t.metadata?.components && t.metadata?.components.length > 0 && W(Dh, {
                        label: bt.ui_removeattachments,
                        children: t && t.metadata?.components.map((i, l) => W(Ni, {
                            onClick: () => n({
                                action: "remove",
                                component: i,
                                slot: t.slot
                            }),
                            label: tt[i]?.label || ""
                        }, l))
                    }), (t && t.name && tt[t.name]?.buttons?.length || 0) > 0 && W(Bn, {
                        children: t && t.name && r(tt[t.name]?.buttons).map((i, l) => W(Ve.Fragment, {
                            children: i.groupName ? W(Dh, {
                                label: i.groupName,
                                children: i.buttons.map(s => W(Ni, {
                                    onClick: () => n({
                                        action: "custom",
                                        id: s.index
                                    }),
                                    label: s.label
                                }, s.index))
                            }) : i.buttons.map(s => W(Ni, {
                                onClick: () => n({
                                    action: "custom",
                                    id: s.index
                                }),
                                label: s.label
                            }, s.index))
                        }, l))
                    })]
                })]
            })
        })
    },
    n_ = e => {
        const t = R.useRef(null);
        return W(Tk, {
            in: e.in,
            nodeRef: t,
            classNames: "transition-fade",
            timeout: 200,
            unmountOnExit: !0,
            children: W("span", {
                ref: t,
                children: e.children
            })
        })
    },
    p8 = () => {
        const [e, t] = R.useState(!1), n = lu();
        return $r("setInventoryVisible", t), $r("closeInventory", () => {
            t(!1), n(Ck()), n(ns())
        }), j4(t), $r("setupInventory", r => {
            n(wk(r)), !e && t(!0)
        }), $r("refreshSlots", r => n(s4(r))), $r("displayMetadata", r => {
            n(n4(r))
        }), we(Bn, {
            children: [W(n_, {
                in: e,
                children: we("div", {
                    className: "inventory-wrapper",
                    children: [we("div", {
                        className: "inventory-wrapper2",
                        children: [W(J$, {}), W(Z$, {})]
                    }), W(a8, {}), W(d8, {})]
                })
            }), W(U4, {})]
        })
    },
    em = (e, t) => ({
        x: e.x - t.x,
        y: e.y - t.y
    }),
    h8 = e => {
        const t = e.getInitialClientOffset(),
            n = e.getInitialSourceClientOffset();
        return t === null || n === null || t.x === void 0 || t.y === void 0 ? {
            x: 0,
            y: 0
        } : em(t, n)
    },
    g8 = (e, t) => {
        const n = e.getClientOffset();
        if (n === null) return null;
        if (!t.current || !t.current.getBoundingClientRect) return em(n, h8(e));
        const r = t.current.getBoundingClientRect(),
            i = {
                x: r.width / 2,
                y: r.height / 2
            };
        return em(n, i)
    },
    m8 = () => {
        const e = R.useRef(null),
            {
                data: t,
                isDragging: n,
                currentOffset: r
            } = WF(i => ({
                data: i.getItem(),
                currentOffset: g8(i, e),
                isDragging: i.isDragging()
            }));
        return W(Bn, {
            children: n && r && t.item && W("div", {
                className: "item-drag-preview",
                ref: e,
                style: {
                    transform: `translate(${r.x}px, ${r.y}px)`,
                    backgroundImage: t.image
                }
            })
        })
    },
    v8 = e => {
        const [t, n] = R.useState(!1), r = R.useCallback(s => ({
            key: a
        }) => {
            a === e && n(s)
        }, [e]), i = r(!0), l = r(!1);
        return R.useEffect(() => (window.addEventListener("keydown", i), window.addEventListener("keyup", l), () => {
            window.removeEventListener("keydown", i), window.removeEventListener("keyup", l)
        }), [i, l]), t
    },
    y8 = () => {
        const e = lu(),
            t = v8("Shift");
        return R.useEffect(() => {
            e(i4(t))
        }, [t, e]), W(Bn, {})
    },
    w8 = () => {
        const e = lu(),
            t = xi();
        return $r("init", ({
            locale: n,
            items: r,
            leftInventory: i,
            imagepath: l
        }) => {
            for (const s in n) bt[s] = n[s];
            for (const s in r) tt[s] = r[s];
            V3(l), e(wk({
                leftInventory: i
            }))
        }), zn("uiLoaded", {}), R.useEffect(() => {
            (async () => {
                try {
                    const r = await zn("getConfiguration");
                    if (r.success) {
                        const i = typeof r.data == "string" ? JSON.parse(r.data) : r.data;
                        e(x4(i))
                    } else console.error("Error loading config:", r.error)
                } catch (r) {
                    console.error("FetchNUI error:", r)
                }
            })()
        }, [e]), $r("closeInventory", () => {
            t.dispatch({
                type: "dnd-core/END_DRAG"
            })
        }), we("div", {
            className: "app-wrapper",
            children: [W(p8, {}), W(m8, {}), W(y8, {})]
        })
    };
addEventListener("dragstart", function(e) {
    e.preventDefault()
});
const x8 = (e = []) => {
        const [t, n] = R.useState(e);
        return {
            add: r => {
                n(i => [...i, r])
            },
            remove: () => {
                let r;
                return n(([i, ...l]) => (r = i, l)), r
            },
            get values() {
                return t
            },
            get first() {
                return t[0]
            },
            get last() {
                return t[t.length - 1]
            },
            get size() {
                return t.length
            }
        }
    },
    S8 = Ve.createContext(null),
    E8 = Ve.forwardRef((e, t) => {
        const n = e.item.item;
        return W("div", {
            className: "item-notification-item-box",
            style: {
                backgroundImage: `
        url(${Ur(n)||"none"}),
        radial-gradient(circle, rgb(70 70 70 / 53%) 0%, rgb(32 32 32 / 72%) 100%)
      `,
                backgroundSize: "5vh, auto",
                ...e.style
            },
            ref: t,
            children: we("div", {
                className: "item-slot-wrapper",
                children: [W("div", {
                    className: "item-notification-action-box",
                    children: W("p", {
                        children: e.item.text
                    })
                }), W("div", {
                    className: "inventory-slot-label-box",
                    children: W("div", {
                        className: "inventory-slot-label-text",
                        children: n.metadata?.label || tt[n.name]?.label
                    })
                })]
            })
        })
    }),
    C8 = ({
        children: e
    }) => {
        const t = x8(),
            n = r => {
                const i = Ve.createRef(),
                    l = {
                        id: Date.now(),
                        item: r,
                        ref: i
                    };
                t.add(l);
                const s = setTimeout(() => {
                    t.remove(), clearTimeout(s)
                }, 2500)
            };
        return $r("itemNotify", ([r, i, l]) => {
            n({
                item: r,
                text: l ? `${bt[i]} ${l}x` : `${bt[i]}`
            })
        }), we(S8.Provider, {
            value: {
                add: n
            },
            children: [e, iu.createPortal(W($4, {
                className: "item-notification-container",
                children: t.values.map((r, i) => W(n_, {
                    children: W(E8, {
                        item: r.item,
                        ref: r.ref
                    })
                }, `item-notification-${i}`))
            }), document.body)]
        })
    },
    Wu = document.getElementById("root");
vk() && (Wu.style.backgroundImage = 'url("https://media.discordapp.net/attachments/1214659253428559963/1365661940038238279/Discord_Qnlvq3Vzhj.jpg?ex=681d488b&is=681bf70b&hm=068ae3f94040eb379bcb4de8162b4ffc24f82f54a7ecdc8c3a7efdbb563506af&=&format=webp&width=1267&height=713")', Wu.style.backgroundSize = "cover", Wu.style.backgroundRepeat = "no-repeat", Wu.style.backgroundPosition = "center");
AC(Wu).render(W(Ve.StrictMode, {
    children: W(KL, {
        store: Nn,
        children: W(xF, {
            backend: s3,
            options: {
                enableMouseEvents: !0
            },
            children: W(C8, {
                children: W(w8, {})
            })
        })
    })
}));