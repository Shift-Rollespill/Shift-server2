var myCitizenId = null;

$(document).ready(function () {
    window.addEventListener('message', function (event) {
        var data = event.data;

        if (data.action === "setupUI") {
            if (data.data && data.data.player) {
                myCitizenId = data.data.player.citizenid || null;
            }
        } else if (data.action === "newCall") {
            var dispatch = data.data.data;
            var timerMs  = data.data.timer;

            // Map new ps-dispatch field names to the original ones
            var info = $.extend({}, dispatch, {
                dispatchCode:    dispatch.code    || "",
                dispatchMessage: dispatch.message || "",
                firstStreet:     dispatch.street  || "",
                model:           dispatch.vehicle || null,
                firstColor:      dispatch.color   || null,
            });

            var isPolice = !dispatch.jobs ||
                (Array.isArray(dispatch.jobs) && dispatch.jobs.indexOf('leo') !== -1);

            addNewCall(dispatch.id, timerMs, info, isPolice);
        } else if (data.action === "updateUnits") {
            updateUnits(data.data.id, data.data.units);
        } else if (data.action === "dismissDispatch") {
            dismissCard(data.data.id);
        }
    });
});

// ── Helpers ──────────────────────────────────────────────────────────────────

function esc(str) {
    if (str == null) return "";
    return String(str)
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;");
}

const MONTH_NAMES = [
    'Januar', 'Februar', 'Mars', 'April', 'Mai', 'Juni',
    'Juli', 'August', 'September', 'Oktober', 'November', 'Desember'
];

function getFormattedDate(date, prefomattedDate = false, hideYear = false) {
    const day     = date.getDate();
    const month   = MONTH_NAMES[date.getMonth()];
    const year    = date.getFullYear();
    const hours   = date.getHours();
    let   minutes = date.getMinutes();
    if (minutes < 10) { minutes = `0${minutes}`; }
    if (prefomattedDate) { return `${prefomattedDate} kl. ${hours}:${minutes}`; }
    if (hideYear)        { return `${day}. ${month} kl. ${hours}:${minutes}`; }
    return `${day}. ${month} ${year}. kl. ${hours}:${minutes}`;
}

function timeAgo(dateParam) {
    if (!dateParam) { return null; }
    const date      = typeof dateParam === 'object' ? dateParam : new Date(dateParam);
    const DAY_IN_MS = 86400000;
    const today     = new Date();
    const yesterday = new Date(today - DAY_IN_MS);
    const seconds   = Math.round((today - date) / 1000);
    const minutes   = Math.round(seconds / 60);
    const isToday     = today.toDateString()     === date.toDateString();
    const isYesterday = yesterday.toDateString() === date.toDateString();
    const isThisYear  = today.getFullYear()      === date.getFullYear();
    if (seconds < 5)  { return 'Akkurat nå'; }
    if (seconds < 60) { return `${seconds} sekunder siden`; }
    if (seconds < 90) { return 'For ca. et minutt siden'; }
    if (minutes < 60) { return `${minutes} minutter siden`; }
    if (isToday)      { return getFormattedDate(date, 'I dag'); }
    if (isYesterday)  { return getFormattedDate(date, 'I går'); }
    if (isThisYear)   { return getFormattedDate(date, false, true); }
    return getFormattedDate(date);
}

// ── Card creation ─────────────────────────────────────────────────────────────

function addNewCall(callID, timerMs, info, isPolice) {
    const prio   = info['priority'];
    const cardId = `call-${callID}`;

    let DispatchItem;
    if (info['isDead']) {
        DispatchItem = `<div class="dispatch-item dispatch-item-${info['isDead']} animate__animated" id="${cardId}" data-id="${callID}">`;
    } else {
        DispatchItem = `<div class="dispatch-item dispatch-item-${isPolice} animate__animated" id="${cardId}" data-id="${callID}">`;
    }

    DispatchItem += `<div class="top-info-holder">
        <div class="call-id">#${callID}</div>
        <div class="call-code priority-${prio}">${esc(info.dispatchCode)}</div>
        <div class="call-name">${esc(info.dispatchMessage)}</div>
    </div>
    <div class="bottom-info-holder">`;

    if (info['time']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-clock"></span>${timeAgo(info['time'])}</div>`;
    }
    if (info['firstStreet']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-map-pin"></span>${esc(info['firstStreet'])}</div>`;
    }
    if (info['heading']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-share"></span>${esc(info['heading'])}</div>`;
    }
    if (info['callsign']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-eye"></span>${esc(info['callsign'])}</div>`;
    }
    if (info['doorCount'] || info['doors']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-door-open"></span>${esc(info['doorCount'] || info['doors'])}</div>`;
    }
    if (info['weapon']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-bullseye"></span>${esc(info['weapon'])}</div>`;
    }
    if (info['camId']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-camera"></span>${esc(info['camId'])}</div>`;
    }
    if (info['gender']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-genderless"></span>${esc(info['gender'])}</div>`;
    }
    if (info['model'] && info['plate']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-car"></span>${esc(info['model'])}<span class="fas fa-digital-tachograph" style="margin-left:2vh;"></span>${esc(info['plate'])}</div>`;
    } else if (info['plate']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-digital-tachograph"></span>${esc(info['plate'])}</div>`;
    } else if (info['model']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-car"></span>${esc(info['model'])}</div>`;
    }
    if (info['firstColor']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-spray-can"></span>${esc(info['firstColor'])}</div>`;
    }
    if (info['automaticGunfire'] === true) {
        DispatchItem += `<div class="call-bottom-info"><span class="fab fa-blackberry"></span>Automatisk skyting</div>`;
    }
    if (info['name'] && info['number']) {
        DispatchItem += `<div class="call-bottom-info"><span class="far fa-id-badge"></span>${esc(info['name'])}<span class="fas fa-mobile-alt" style="margin-left:2vh;"></span>${esc(info['number'])}</div>`;
    } else if (info['number']) {
        DispatchItem += `<div class="call-bottom-info"><span class="fas fa-mobile-alt"></span>${esc(info['number'])}</div>`;
    } else if (info['name']) {
        DispatchItem += `<div class="call-bottom-info"><span class="far fa-id-badge"></span>${esc(info['name'])}</div>`;
    }
    if (info['information']) {
        DispatchItem += `<div class="line"></div><div class="call-bottom-info call-bottom-information"><span class="far fa-question-circle"></span>${esc(info['information'])}</div>`;
    }

    // Close bottom-info-holder, add units table + footer, close card
    DispatchItem += `</div>
    <div class="units-table" style="display:none;">
        <div class="units-table-title">Enheter</div>
        <div class="units-list"></div>
    </div>
    <div class="dispatch-footer">
        <span class="key-badge">E</span> Hold inne for å rykke ut
    </div>
    </div>`;

    $(".dispatch-holder").prepend(DispatchItem);
    $(`#${cardId}`).addClass("animate__backInRight");

    // Auto-remove when timer expires — skip if officer pinned the card
    const removeAfter = timerMs || (prio == 1 ? 12000 : prio == 2 ? 9000 : 4000);
    setTimeout(function () {
        const $card = $(`#${cardId}`);
        if ($card.hasClass("pinned")) return;
        $card.addClass("animate__backOutRight");
        setTimeout(function () { $card.remove(); }, 1000);
    }, removeAfter);
}

// ── Units table ───────────────────────────────────────────────────────────────

function updateUnits(id, units) {
    const $card = $(`.dispatch-item[data-id="${id}"]`);
    if (!$card.length) return;

    if (!units || units.length === 0) {
        $card.find(".units-table").hide();
        return;
    }

    let iResponded = false;
    let html = "";

    for (let i = 0; i < units.length; i++) {
        const u        = units[i];
        const onScene  = (u.status === "pa_stedet");
        const rowClass = onScene ? "unit-row on-scene" : "unit-row en-route";
        const icon     = onScene ? "fas fa-map-pin"    : "fas fa-car";
        const status   = onScene ? "På stedet"         : "Rykker ut";
        const callsign = (u.metadata && u.metadata.callsign) ? u.metadata.callsign : "";
        const name     = u.charinfo
            ? `${u.charinfo.firstname} ${u.charinfo.lastname}`
            : "Ukjent";
        const display  = callsign ? `[${callsign}] ${name}` : name;

        html += `<div class="${rowClass}"><span class="${icon}"></span><span>${esc(display)}</span><span class="unit-status">${status}</span></div>`;

        if (u.citizenid && u.citizenid === myCitizenId) {
            iResponded = true;
        }
    }

    $card.find(".units-list").html(html);
    $card.find(".units-table").show();

    if (iResponded) {
        $card.addClass("pinned");
        $card.find(".dispatch-footer").hide();
    }
}

// ── Dismiss ───────────────────────────────────────────────────────────────────

function dismissCard(id) {
    const $card = $(`.dispatch-item[data-id="${id}"]`);
    if (!$card.length) return;
    $card.addClass("animate__backOutRight");
    setTimeout(function () { $card.remove(); }, 1000);
}
