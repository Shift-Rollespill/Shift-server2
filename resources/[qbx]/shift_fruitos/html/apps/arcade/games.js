/* Spillene i arkaden. Hvert spill har en fast verden (world.w × world.h) som
   arkaden skalerer til spillflaten, og lager en instans med:
     reset()        startbildet (før første runde)
     start()        ny runde
     update(dt)     ett steg (sekunder)
     draw(ctx)      tegn verden
     key(k)         tastetrykk under runden
     pointer(t,x,y) mus ("down" / "move") i verdenskoordinater
   api: addScore(n), end() (runden er over). */
(function () {
    "use strict";
    var GAMES = window.ArcadeGames = [];

    function rand(a, b) { return a + Math.random() * (b - a); }
    function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
    function roundRect(ctx, x, y, w, h, r) {
        ctx.beginPath();
        ctx.moveTo(x + r, y);
        ctx.arcTo(x + w, y, x + w, y + h, r);
        ctx.arcTo(x + w, y + h, x, y + h, r);
        ctx.arcTo(x, y + h, x, y, r);
        ctx.arcTo(x, y, x + w, y, r);
        ctx.closePath();
    }
    var ARROWS = { ArrowUp: [0, -1], w: [0, -1], W: [0, -1], ArrowDown: [0, 1], s: [0, 1], S: [0, 1], ArrowLeft: [-1, 0], a: [-1, 0], A: [-1, 0], ArrowRight: [1, 0], d: [1, 0], D: [1, 0] };

    // ------------------------------------------------------------------ Shaft Dodger
    GAMES.push({
        id: "tunnel",
        title: "Shaft Dodger",
        subtitle: "Bytt tyngdekraft. Overlev tunnelen.",
        info: "Bytt tyngdekraft. Unngå blokkene. Samle gullbiter for 250 bonuspoeng.",
        icon: '<path d="M12 3v18"/><path d="m8 7 4-4 4 4"/><path d="m8 17 4 4 4-4"/>',
        tint: ["#123a30", "#7ff0c4"],
        world: { w: 760, h: 340 },
        hints: { idle: [["SPACE", "Start runde"]], run: [["SPACE", "Bytt tyngdekraft"]] },
        create: function (api) {
            var W = 760, H = 340, TOP = 46, BOT = 294, R = 11, PX = 150;
            var s;

            function spawn(x) {
                var inner = BOT - TOP;
                var side = Math.random() < 0.5 ? "top" : "bottom";
                // Aldri mer enn to på rad på samme side.
                if (side === s.lastSide) { s.same += 1; if (s.same >= 2) { side = side === "top" ? "bottom" : "top"; s.same = 0; } } else { s.same = 0; }
                s.lastSide = side;
                var h = inner * rand(0.42, 0.6), w = rand(44, 66);
                s.blocks.push({ x: x, y: side === "top" ? TOP : BOT - h, w: w, h: h });
                if (Math.random() < 0.45) {
                    // Gullbit på den ledige siden; noen ganger midt i åpningen (krever timing).
                    var gy = side === "top" ? BOT - R - 2 : TOP + R + 2;
                    if (Math.random() < 0.35) gy = side === "top" ? (TOP + h + BOT) / 2 : (TOP + BOT - h) / 2;
                    s.gems.push({ x: x + w / 2, y: gy });
                }
            }

            function reset() {
                s = { y: BOT - R, vy: 0, dir: 1, speed: 270, t: 0, next: 0, blocks: [], gems: [], lines: 0, lastSide: null, same: 0, flash: 0 };
                spawn(520);
                s.gems.push({ x: 340, y: BOT - R - 2 });
            }

            function flip() {
                s.dir = -s.dir;
                s.vy = s.dir * 80;
            }

            function hits(b) {
                var nx = clamp(PX, b.x, b.x + b.w), ny = clamp(s.y, b.y, b.y + b.h);
                var dx = PX - nx, dy = s.y - ny;
                return dx * dx + dy * dy < (R - 1) * (R - 1);
            }

            reset();
            return {
                reset: reset,
                start: function () {
                    reset();
                    s.blocks = []; s.gems = [];
                    s.next = 0.6;
                },
                update: function (dt) {
                    s.t += dt;
                    s.speed = Math.min(560, 270 + s.t * 9);
                    var dx = s.speed * dt;
                    s.lines = (s.lines + dx * 0.6) % 60;
                    api.addScore(dx / 8);
                    s.flash = Math.max(0, s.flash - dt * 3);

                    // Spilleren faller mot «bakken» (dir 1 = ned, -1 = opp).
                    s.vy += 2600 * s.dir * dt;
                    s.y += s.vy * dt;
                    if (s.y > BOT - R) { s.y = BOT - R; s.vy = 0; }
                    if (s.y < TOP + R) { s.y = TOP + R; s.vy = 0; }

                    // Ny blokk med jevne tidsmellomrom; tettere etter hvert.
                    s.next -= dt;
                    if (s.next <= 0) {
                        spawn(W + 30);
                        s.next = rand(0.85, 1.25) - Math.min(0.3, s.t / 200);
                    }
                    for (var i = s.blocks.length - 1; i >= 0; i -= 1) {
                        var b = s.blocks[i];
                        b.x -= dx;
                        if (b.x + b.w < -20) { s.blocks.splice(i, 1); continue; }
                        if (hits(b)) { api.end(); return; }
                    }
                    for (var j = s.gems.length - 1; j >= 0; j -= 1) {
                        var g = s.gems[j];
                        g.x -= dx;
                        if (g.x < -20) { s.gems.splice(j, 1); continue; }
                        var gx = g.x - PX, gy = g.y - s.y;
                        if (gx * gx + gy * gy < (R + 9) * (R + 9)) {
                            s.gems.splice(j, 1);
                            api.addScore(250);
                            s.flash = 1;
                        }
                    }
                },
                draw: function (ctx) {
                    ctx.fillStyle = "#05070a";
                    ctx.fillRect(0, 0, W, H);
                    ctx.fillStyle = "#0a0e14";
                    ctx.fillRect(0, TOP, W, BOT - TOP);
                    // Fartsstriper
                    ctx.strokeStyle = "#16202b";
                    ctx.lineWidth = 1.5;
                    for (var x = -s.lines; x < W + 20; x += 60) {
                        ctx.beginPath(); ctx.moveTo(x, TOP); ctx.lineTo(x - 10, BOT); ctx.stroke();
                    }
                    // Skinner
                    ctx.fillStyle = "#23404b";
                    ctx.fillRect(0, TOP - 7, W, 7);
                    ctx.fillRect(0, BOT, W, 7);
                    ctx.fillStyle = "#3f7282";
                    ctx.fillRect(0, TOP - 2, W, 2);
                    ctx.fillRect(0, BOT, W, 2);
                    // Blokker
                    s.blocks.forEach(function (b) {
                        ctx.fillStyle = "#e0636d";
                        ctx.fillRect(b.x, b.y, b.w, b.h);
                        ctx.fillStyle = "#f28c94";
                        if (b.y === TOP) ctx.fillRect(b.x, b.y + b.h - 3, b.w, 3); else ctx.fillRect(b.x, b.y, b.w, 3);
                    });
                    // Gullbiter
                    s.gems.forEach(function (g) {
                        ctx.save();
                        ctx.translate(g.x, g.y);
                        ctx.rotate(Math.PI / 4);
                        ctx.fillStyle = "#e9b949";
                        ctx.fillRect(-7, -7, 14, 14);
                        ctx.fillStyle = "#f8da83";
                        ctx.fillRect(-7, -7, 14, 4);
                        ctx.restore();
                    });
                    // Spilleren: trekanten peker dit man bytter til.
                    if (s.flash > 0) {
                        ctx.fillStyle = "rgba(233, 185, 73," + (s.flash * 0.35) + ")";
                        ctx.beginPath(); ctx.arc(PX, s.y, R + 10 * s.flash + 4, 0, Math.PI * 2); ctx.fill();
                    }
                    ctx.fillStyle = "#4fd1e0";
                    ctx.beginPath(); ctx.arc(PX, s.y, R, 0, Math.PI * 2); ctx.fill();
                    ctx.fillStyle = "#0b3a43";
                    ctx.beginPath();
                    var up = -s.dir;
                    ctx.moveTo(PX, s.y + up * 5.5);
                    ctx.lineTo(PX - 5, s.y - up * 3.5);
                    ctx.lineTo(PX + 5, s.y - up * 3.5);
                    ctx.closePath(); ctx.fill();
                },
                key: function (k) {
                    if (k === " " || k === "ArrowUp" || k === "ArrowDown" || k === "w" || k === "s" || k === "W" || k === "S") flip();
                },
                pointer: function (type) { if (type === "down") flip(); }
            };
        }
    });

    // ------------------------------------------------------------------ Dong
    GAMES.push({
        id: "sprett",
        title: "Dong",
        subtitle: "T-racket. Hold ballene i live.",
        info: "Styr racketen med musa og hold ballene oppe. Nye baller kommer etter hvert. Treff gullmyntene for 100 bonuspoeng.",
        icon: '<path d="M4 17h16"/><path d="M12 17v4"/><circle cx="12" cy="8" r="3"/>',
        tint: ["#3a2c0f", "#f5c542"],
        world: { w: 580, h: 380 },
        hints: { idle: [["SPACE", "Start runde"]], run: [["MUS", "Styr racketen"], ["← →", "Flytt"]] },
        create: function (api) {
            var W = 580, H = 380, PY = 336, BALL = 7;
            var s;

            function newBall(x, y, angle, speed) {
                return { x: x, y: y, vx: Math.sin(angle) * speed, vy: Math.cos(angle) * speed, trail: [] };
            }
            function placeCoin() { s.coin = { x: rand(60, W - 60), y: rand(50, 170), wait: 0 }; }

            function reset() {
                s = { px: W / 2, tx: W / 2, pw: 100, balls: [newBall(W / 2, 200, 0.4, 0)], t: 0, speed: 320, nextBall: 18, coin: null };
                placeCoin();
            }

            reset();
            return {
                reset: reset,
                start: function () {
                    reset();
                    s.balls = [newBall(W / 2, PY - 40, Math.PI + rand(-0.5, 0.5), 320)];
                },
                update: function (dt) {
                    s.t += dt;
                    s.speed = Math.min(640, 320 + s.t * 6);
                    api.addScore(5 * dt);
                    s.px += (s.tx - s.px) * Math.min(1, dt * 18);
                    s.px = clamp(s.px, s.pw / 2, W - s.pw / 2);

                    s.nextBall -= dt;
                    if (s.nextBall <= 0 && s.balls.length < 3) {
                        s.balls.push(newBall(rand(80, W - 80), 30, rand(-0.5, 0.5), s.speed * 0.8));
                        s.nextBall = 18;
                    }
                    if (s.coin.wait > 0) { s.coin.wait -= dt; if (s.coin.wait <= 0) placeCoin(); }

                    for (var i = s.balls.length - 1; i >= 0; i -= 1) {
                        var b = s.balls[i];
                        // Farten økes jevnt (retningen beholdes).
                        var v = Math.sqrt(b.vx * b.vx + b.vy * b.vy) || 1;
                        var target = Math.max(v, s.speed);
                        b.vx = b.vx / v * target; b.vy = b.vy / v * target;
                        b.trail.push([b.x, b.y]); if (b.trail.length > 6) b.trail.shift();
                        b.x += b.vx * dt; b.y += b.vy * dt;
                        if (b.x < BALL) { b.x = BALL; b.vx = Math.abs(b.vx); }
                        if (b.x > W - BALL) { b.x = W - BALL; b.vx = -Math.abs(b.vx); }
                        if (b.y < BALL) { b.y = BALL; b.vy = Math.abs(b.vy); }
                        // Racketen: treffpunktet avgjør vinkelen.
                        if (b.vy > 0 && b.y + BALL >= PY && b.y + BALL <= PY + 16 && Math.abs(b.x - s.px) <= s.pw / 2 + BALL) {
                            var off = clamp((b.x - s.px) / (s.pw / 2), -1, 1);
                            var ang = off * 1.05;
                            var sp = Math.sqrt(b.vx * b.vx + b.vy * b.vy);
                            b.vx = Math.sin(ang) * sp; b.vy = -Math.cos(ang) * sp;
                            b.y = PY - BALL;
                            api.addScore(10);
                        }
                        if (s.coin.wait <= 0) {
                            var cx = b.x - s.coin.x, cy = b.y - s.coin.y;
                            if (cx * cx + cy * cy < (BALL + 11) * (BALL + 11)) { api.addScore(100); s.coin.wait = 5; }
                        }
                        if (b.y > H + 20) s.balls.splice(i, 1);
                    }
                    if (!s.balls.length) api.end();
                },
                draw: function (ctx) {
                    ctx.fillStyle = "#0a0e14";
                    ctx.fillRect(0, 0, W, H);
                    ctx.strokeStyle = "#151d27";
                    ctx.lineWidth = 2;
                    ctx.setLineDash([8, 10]);
                    ctx.beginPath(); ctx.moveTo(0, H / 2); ctx.lineTo(W, H / 2); ctx.stroke();
                    ctx.setLineDash([]);
                    // Mynt
                    if (s.coin.wait <= 0) {
                        ctx.fillStyle = "#e9b949";
                        ctx.beginPath(); ctx.arc(s.coin.x, s.coin.y, 10, 0, Math.PI * 2); ctx.fill();
                        ctx.strokeStyle = "#f8da83"; ctx.lineWidth = 2;
                        ctx.beginPath(); ctx.arc(s.coin.x, s.coin.y, 6, 0, Math.PI * 2); ctx.stroke();
                    }
                    // Baller med hale
                    s.balls.forEach(function (b) {
                        b.trail.forEach(function (p, i) {
                            ctx.fillStyle = "rgba(79, 209, 224," + ((i + 1) / b.trail.length * 0.35) + ")";
                            ctx.beginPath(); ctx.arc(p[0], p[1], BALL * (0.5 + i / 12), 0, Math.PI * 2); ctx.fill();
                        });
                        ctx.fillStyle = "#f4f7fb";
                        ctx.beginPath(); ctx.arc(b.x, b.y, BALL, 0, Math.PI * 2); ctx.fill();
                    });
                    // T-racketen
                    ctx.fillStyle = "#f5c542";
                    roundRect(ctx, s.px - s.pw / 2, PY, s.pw, 10, 4); ctx.fill();
                    ctx.fillRect(s.px - 6, PY + 10, 12, 18);
                    ctx.fillStyle = "#fbe29a";
                    ctx.fillRect(s.px - s.pw / 2 + 4, PY + 1, s.pw - 8, 2);
                },
                key: function (k) {
                    if (k === "ArrowLeft" || k === "a" || k === "A") s.tx = clamp(s.tx - 70, s.pw / 2, W - s.pw / 2);
                    if (k === "ArrowRight" || k === "d" || k === "D") s.tx = clamp(s.tx + 70, s.pw / 2, W - s.pw / 2);
                },
                pointer: function (type, x) { s.tx = clamp(x, s.pw / 2, W - s.pw / 2); }
            };
        }
    });

    // ------------------------------------------------------------------ Stack
    GAMES.push({
        id: "stabel",
        title: "Stack",
        subtitle: "Slipp blokkene. Bygg høyest mulig.",
        info: "Slipp blokken når den er over tårnet. Det som stikker utenfor faller av. Treff helt nøyaktig for 50 bonuspoeng.",
        icon: '<rect x="5" y="15" width="14" height="5" rx="1"/><rect x="7" y="9" width="12" height="5" rx="1"/><rect x="4" y="3" width="11" height="5" rx="1"/>',
        tint: ["#1b2a4a", "#8fb4ff"],
        world: { w: 440, h: 520 },
        hints: { idle: [["SPACE", "Start runde"]], run: [["SPACE", "Slipp blokken"]] },
        create: function (api) {
            var W = 440, H = 520, BH = 24, BASE_W = 220, GROUND = H - 36;
            var s;

            function color(i, light) { return "hsl(" + ((200 + i * 9) % 360) + ", 68%, " + (light ? 68 : 56) + "%)"; }
            function yOf(i) { return GROUND - (i + 1) * BH + s.cam; }

            function nextBlock() {
                var top = s.stack[s.stack.length - 1];
                s.dir = -s.dir;
                s.cur = { x: s.dir > 0 ? 0 : W - top.w, w: top.w };
                s.speed = Math.min(470, 170 + s.stack.length * 10);
            }

            function reset() {
                s = { stack: [{ x: (W - BASE_W) / 2, w: BASE_W }], cur: null, dir: -1, speed: 170, cam: 0, falling: [], note: 0 };
                for (var i = 1; i < 4; i += 1) s.stack.push({ x: (W - BASE_W) / 2, w: BASE_W });
            }

            function drop() {
                var top = s.stack[s.stack.length - 1], c = s.cur;
                var y = yOf(s.stack.length);
                if (Math.abs(c.x - top.x) < 5) {
                    c.x = top.x;
                    s.stack.push({ x: c.x, w: c.w });
                    api.addScore(60);
                    s.note = 1;
                } else {
                    var left = Math.max(c.x, top.x), right = Math.min(c.x + c.w, top.x + top.w);
                    if (right - left <= 0) {
                        s.falling.push({ x: c.x, w: c.w, y: y, vy: 0, i: s.stack.length });
                        s.cur = null;
                        api.end();
                        return;
                    }
                    // Biten som stikker utenfor faller av.
                    if (c.x < left) s.falling.push({ x: c.x, w: left - c.x, y: y, vy: 0, i: s.stack.length });
                    if (c.x + c.w > right) s.falling.push({ x: right, w: c.x + c.w - right, y: y, vy: 0, i: s.stack.length });
                    s.stack.push({ x: left, w: right - left });
                    api.addScore(10);
                }
                nextBlock();
            }

            reset();
            return {
                reset: reset,
                start: function () { reset(); nextBlock(); },
                update: function (dt) {
                    if (s.cur) {
                        s.cur.x += s.dir * s.speed * dt;
                        if (s.cur.x < 0) { s.cur.x = 0; s.dir = 1; }
                        if (s.cur.x + s.cur.w > W) { s.cur.x = W - s.cur.w; s.dir = -1; }
                    }
                    var target = Math.max(0, (s.stack.length + 1) * BH - H * 0.55);
                    s.cam += (target - s.cam) * Math.min(1, dt * 6);
                    s.note = Math.max(0, s.note - dt * 1.5);
                    for (var i = s.falling.length - 1; i >= 0; i -= 1) {
                        var f = s.falling[i];
                        f.vy += 900 * dt; f.y += f.vy * dt;
                        if (f.y > H + 60) s.falling.splice(i, 1);
                    }
                },
                draw: function (ctx) {
                    var g = ctx.createLinearGradient(0, 0, 0, H);
                    g.addColorStop(0, "#0b1220"); g.addColorStop(1, "#131c2c");
                    ctx.fillStyle = g;
                    ctx.fillRect(0, 0, W, H);
                    ctx.fillStyle = "#1c2636";
                    ctx.fillRect(0, GROUND + s.cam, W, H);
                    s.stack.forEach(function (b, i) {
                        var y = yOf(i);
                        if (y > H || y < -BH) return;
                        ctx.fillStyle = color(i); ctx.fillRect(b.x, y, b.w, BH - 2);
                        ctx.fillStyle = color(i, true); ctx.fillRect(b.x, y, b.w, 4);
                    });
                    s.falling.forEach(function (f) {
                        ctx.fillStyle = color(f.i); ctx.fillRect(f.x, f.y, f.w, BH - 2);
                    });
                    if (s.cur) {
                        var y = yOf(s.stack.length);
                        ctx.fillStyle = color(s.stack.length); ctx.fillRect(s.cur.x, y, s.cur.w, BH - 2);
                        ctx.fillStyle = color(s.stack.length, true); ctx.fillRect(s.cur.x, y, s.cur.w, 4);
                    }
                    if (s.note > 0) {
                        ctx.fillStyle = "rgba(245, 197, 66," + s.note + ")";
                        ctx.font = "700 22px Inter, Arial";
                        ctx.textAlign = "center";
                        ctx.fillText("Perfekt! +50", W / 2, 60);
                    }
                },
                key: function (k) { if (k === " " || k === "ArrowDown" || k === "Enter") drop(); },
                pointer: function (type) { if (type === "down") drop(); }
            };
        }
    });

    // ------------------------------------------------------------------ Snake
    GAMES.push({
        id: "snake",
        title: "Snake",
        subtitle: "Spis eplene. Ikke bit deg selv.",
        info: "Styr slangen med piltastene eller WASD. Hvert eple gir ett poeng, og slangen går fortere etter hvert.",
        icon: '<path d="M5 17h8a3 3 0 0 0 0-6h-2a3 3 0 0 1 0-6h8"/><circle cx="19" cy="5" r="1"/>',
        tint: ["#10331f", "#4ade80"],
        world: { w: 480, h: 320 },
        startOnKey: function (k) { return !!ARROWS[k]; },
        hints: { idle: [["SPACE", "Start runde"], ["← ↑ ↓ →", "Styr"]], run: [["← ↑ ↓ →", "Styr"]] },
        create: function (api) {
            var COLS = 24, ROWS = 16, C = 20;
            var s;
            function place() {
                do { s.food = [Math.floor(Math.random() * COLS), Math.floor(Math.random() * ROWS)]; }
                while (s.snake.some(function (p) { return p[0] === s.food[0] && p[1] === s.food[1]; }));
            }
            function reset() { s = { snake: [[8, 8], [7, 8], [6, 8]], dir: [1, 0], next: [1, 0], food: [15, 5], acc: 0, step: 0.11 }; }
            function stepOnce() {
                s.dir = s.next;
                var head = [s.snake[0][0] + s.dir[0], s.snake[0][1] + s.dir[1]];
                var hit = head[0] < 0 || head[1] < 0 || head[0] >= COLS || head[1] >= ROWS ||
                    s.snake.some(function (p) { return p[0] === head[0] && p[1] === head[1]; });
                if (hit) { api.end(); return false; }
                s.snake.unshift(head);
                if (head[0] === s.food[0] && head[1] === s.food[1]) {
                    api.addScore(1);
                    s.step = Math.max(0.065, s.step - 0.002);
                    place();
                } else {
                    s.snake.pop();
                }
                return true;
            }
            reset();
            return {
                reset: reset,
                start: function () { reset(); place(); },
                update: function (dt) {
                    s.acc += dt;
                    while (s.acc >= s.step) { s.acc -= s.step; if (!stepOnce()) return; }
                },
                draw: function (ctx) {
                    for (var y = 0; y < ROWS; y += 1) {
                        for (var x = 0; x < COLS; x += 1) {
                            ctx.fillStyle = (x + y) % 2 ? "#0f261a" : "#12301f";
                            ctx.fillRect(x * C, y * C, C, C);
                        }
                    }
                    var fx = s.food[0] * C + C / 2, fy = s.food[1] * C + C / 2;
                    ctx.fillStyle = "#ff4d4d";
                    ctx.beginPath(); ctx.arc(fx, fy, C * 0.4, 0, Math.PI * 2); ctx.fill();
                    ctx.fillStyle = "#ffc6c6";
                    ctx.beginPath(); ctx.arc(fx - 3, fy - 3, 2, 0, Math.PI * 2); ctx.fill();
                    s.snake.forEach(function (p, i) {
                        ctx.fillStyle = i === 0 ? "#d9ffe6" : (i % 2 ? "#3fcf73" : "#4ade80");
                        roundRect(ctx, p[0] * C + 2, p[1] * C + 2, C - 4, C - 4, 5); ctx.fill();
                    });
                    var h = s.snake[0];
                    ctx.fillStyle = "#0b2a16";
                    var ex = s.dir[1] !== 0 ? 4 : 0, ey = s.dir[0] !== 0 ? 4 : 0;
                    [[-1, -1], [1, 1]].forEach(function (k) {
                        ctx.beginPath();
                        ctx.arc(h[0] * C + C / 2 + s.dir[0] * 3 + k[0] * ex, h[1] * C + C / 2 + s.dir[1] * 3 + k[1] * ey, 2, 0, Math.PI * 2);
                        ctx.fill();
                    });
                },
                key: function (k) {
                    var d = ARROWS[k];
                    if (d && !(d[0] === -s.dir[0] && d[1] === -s.dir[1])) s.next = d;
                }
            };
        }
    });

    // ------------------------------------------------------------------ 2048
    GAMES.push({
        id: "2048",
        title: "2048",
        subtitle: "Slå sammen like tall.",
        info: "Skyv brikkene med piltastene eller WASD. Like tall slås sammen. Spillet er over når ingen trekk er igjen.",
        icon: '<rect x="3" y="3" width="8" height="8" rx="1.5"/><rect x="13" y="3" width="8" height="8" rx="1.5"/><rect x="3" y="13" width="8" height="8" rx="1.5"/><rect x="13" y="13" width="8" height="8" rx="1.5"/>',
        tint: ["#3a2210", "#ffb454"],
        world: { w: 380, h: 380 },
        startOnKey: function (k) { return !!ARROWS[k]; },
        hints: { idle: [["SPACE", "Start runde"], ["← ↑ ↓ →", "Skyv"]], run: [["← ↑ ↓ →", "Skyv"]] },
        create: function (api) {
            var board;
            var COLORS = { 2: ["#eee4da", "#3a2c20"], 4: ["#ede0c8", "#3a2c20"], 8: ["#f2b179", "#fff"], 16: ["#f59563", "#fff"], 32: ["#f67c5f", "#fff"], 64: ["#f65e3b", "#fff"],
                128: ["#edcf72", "#fff"], 256: ["#edcc61", "#fff"], 512: ["#edc850", "#fff"], 1024: ["#edc53f", "#fff"], 2048: ["#edc22e", "#fff"] };
            function add() {
                var empty = [];
                board.forEach(function (v, i) { if (!v) empty.push(i); });
                if (empty.length) board[empty[Math.floor(Math.random() * empty.length)]] = Math.random() < 0.9 ? 2 : 4;
            }
            function reset() { board = new Array(16).fill(0); add(); add(); }
            function line(idx) {
                var vals = idx.map(function (i) { return board[i]; }).filter(Boolean);
                for (var i = 0; i < vals.length - 1; i += 1) {
                    if (vals[i] === vals[i + 1]) { vals[i] *= 2; api.addScore(vals[i]); vals.splice(i + 1, 1); }
                }
                var moved = false;
                idx.forEach(function (bi, j) { var v = vals[j] || 0; if (board[bi] !== v) moved = true; board[bi] = v; });
                return moved;
            }
            function canMove() {
                for (var i = 0; i < 16; i += 1) {
                    if (!board[i]) return true;
                    if (i % 4 < 3 && board[i] === board[i + 1]) return true;
                    if (i < 12 && board[i] === board[i + 4]) return true;
                }
                return false;
            }
            function move(d) {
                var moved = false;
                for (var k = 0; k < 4; k += 1) {
                    var idx = [];
                    for (var j = 0; j < 4; j += 1) {
                        if (d[0] === -1) idx.push(k * 4 + j);
                        if (d[0] === 1) idx.push(k * 4 + 3 - j);
                        if (d[1] === -1) idx.push(j * 4 + k);
                        if (d[1] === 1) idx.push((3 - j) * 4 + k);
                    }
                    if (line(idx)) moved = true;
                }
                if (!moved) return;
                add();
                if (!canMove()) api.end();
            }
            reset();
            return {
                reset: reset,
                start: reset,
                update: function () {},
                draw: function (ctx) {
                    ctx.fillStyle = "#0a0e14";
                    ctx.fillRect(0, 0, 380, 380);
                    ctx.fillStyle = "#3b3129";
                    roundRect(ctx, 10, 10, 360, 360, 10); ctx.fill();
                    for (var i = 0; i < 16; i += 1) {
                        var v = board[i], x = 20 + (i % 4) * 87, y = 20 + Math.floor(i / 4) * 87;
                        var col = COLORS[v] || (v ? ["#3c3a32", "#fff"] : ["#4d4239", "#fff"]);
                        ctx.fillStyle = col[0];
                        roundRect(ctx, x, y, 79, 79, 7); ctx.fill();
                        if (v) {
                            var digits = String(v).length;
                            ctx.fillStyle = col[1];
                            ctx.font = "700 " + (digits <= 2 ? 34 : digits === 3 ? 28 : 22) + "px Inter, Arial";
                            ctx.textAlign = "center";
                            ctx.textBaseline = "middle";
                            ctx.fillText(String(v), x + 39.5, y + 41);
                        }
                    }
                },
                key: function (k) { if (ARROWS[k]) move(ARROWS[k]); }
            };
        }
    });
})();
