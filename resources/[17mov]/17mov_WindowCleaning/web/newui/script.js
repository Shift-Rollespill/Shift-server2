// 17mov_GarbageCollector – newui, Shift-tema.
// Samme NUI-meldinger og callbacks som originalen; bare markup/utseende er endret.

let currentSliderStatus = 0
let currentActiveTab = "mainMenu"
let lastNotifyId = 0
let PlayerOwnsTeam = false
let startJobBtnExist = true
let scriptIntialized = false
let tutorialActive = false
let counterActive = false
let myId
let showingInvite = false
let cleaningActive = false

const resource = () => GetParentResourceName()
const post = (name, data) => $.post(`https://${resource()}/${name}`, data !== undefined ? JSON.stringify(data) : undefined)

const ICONS = {
    host: '<svg viewBox="0 0 24 24"><path d="m3 7 4.5 4L12 4l4.5 7L21 7l-2 12H5L3 7Z"/></svg>',
    member: '<svg viewBox="0 0 24 24"><path d="M12 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Zm0 2c-4.4 0-8 2.2-8 5v2h16v-2c0-2.8-3.6-5-8-5Z"/></svg>',
    nearby: '<svg viewBox="0 0 24 24"><path d="M10 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Zm0 2c-4.4 0-8 2.2-8 5v2h12.3A6 6 0 0 1 14 19c0-1.6.6-3 1.7-4.1A12 12 0 0 0 10 14Zm9 0v3h-3v2h3v3h2v-3h3v-2h-3v-3h-2Z"/></svg>',
    kick: '<svg viewBox="0 0 24 24"><path d="M6.4 4 4 6.4 9.6 12 4 17.6 6.4 20l5.6-5.6 5.6 5.6 2.4-2.4-5.6-5.6L20 6.4 17.6 4 12 9.6 6.4 4Z"/></svg>',
    invite: '<svg viewBox="0 0 24 24"><path d="M10.5 3h3v7.5H21v3h-7.5V21h-3v-7.5H3v-3h7.5V3Z"/></svg>',
    check: '<svg viewBox="0 0 24 24"><path d="m9 16.2-4.2-4.2-2.8 2.8 7 7L22 8.8 19.2 6 9 16.2Z"/></svg>',
    wrong: '<svg viewBox="0 0 24 24"><path d="M6.4 4 4 6.4 9.6 12 4 17.6 6.4 20l5.6-5.6 5.6 5.6 2.4-2.4-5.6-5.6L20 6.4 17.6 4 12 9.6 6.4 4Z"/></svg>',
}

function esc(str) {
    return String(str ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]))
}

function rowTemplate(id, icon, label, name, extra, isHost) {
    return `<div id="${id}" class="row${isHost ? " host" : ""}">
        <span class="row-icon">${ICONS[icon]}</span>
        <span class="row-text"><small>${label}</small><b>${esc(name)}</b></span>
        ${extra || ""}
    </div>`
}

function setHeader(title, sub) {
    $("#headerTitle").text(title)
    $("#headerSub").text(sub)
}

function playOpening() {
    const menu = $(".multiplayerMenu")
    menu.removeClass("opening")
    void menu[0].offsetWidth
    menu.addClass("opening")
}

// ── Antrekk ────────────────────────────────────────────────────────────────
$(".switchFlex .option").click(function () {
    if (this.id != currentSliderStatus) {
        currentSliderStatus = this.id
        $(".switchFlex .option").removeClass("activeOption")
        $(this).addClass("activeOption")
        const status = currentSliderStatus
        setTimeout(function () {
            if (currentSliderStatus == status) {
                post("changeClothes", { type: status == 1 ? "work" : "citizen" })
                $("#clothesId").html(Number(status) + 1)
            }
        }, 200)
    }
})

// ── Faner ──────────────────────────────────────────────────────────────────
function showTab(tab) {
    currentActiveTab = tab
    $(".activeTab").removeClass("activeTab")
    $(`#${tab}`).addClass("activeTab")
    if (tab == "management") {
        $("#slideMainMenu").hide()
        $("#slideManagement").show()
        setHeader("Vindusvasker", "Administrasjon")
    } else {
        $("#slideManagement").hide()
        $("#slideMainMenu").show()
        setHeader("Vindusvasker", "Lobby")
    }
    $(".scroll-content").scrollTop(0)
}

$(".tab").click(function () {
    if (currentActiveTab != this.id) showTab(this.id)
})

// ── Dialoger ───────────────────────────────────────────────────────────────
// Når en dialog vises skal bare dialogen synes - ikke tittel, faner,
// lister, start-knapp eller tastehint bak. Alt skjules med en gang
// (ingen animasjon), så ingenting henger igjen hvis menyen åpnes og
// lukkes raskt etter hverandre.
function openDialog(id) {
    const menu = $(".multiplayerMenu")
    menu.stop(true, true).addClass("dialog-open")
    $(".tutorialScreen").not(`#${id}`).stop(true, true).hide()
    $(".mainScreen").stop(true, true).hide()
    $("#startJob").stop(true, true).hide()
    menu.fadeIn(250)
    $(`#${id}`).stop(true, true).fadeIn(250)
}

function closeDialogs() {
    $(".multiplayerMenu").stop(true, true).fadeOut(250)
    $(".tutorialScreen").stop(true, true).fadeOut(250)
}

function showTutorial(content) {
    $("#tutorialScreen .text").text(content)
    openDialog("tutorialScreen")
}

function showInvitation(inviter) {
    showingInvite = true
    $(".inviterName").text(inviter)
    openDialog("inviteScreen")
}

function showWarning() {
    openDialog("warningScreen")
}

// ── Lag ────────────────────────────────────────────────────────────────────
let oldHostId = 0

async function SetHost(name, playerId, percentage) {
    if (percentage == undefined) percentage = 100

    if (oldHostId != 0) {
        $(`#myTeamHostPlayerId${oldHostId}`).remove()
        $(`#manageRewardHostPlayerId${oldHostId}`).remove()
    }
    oldHostId = playerId

    const input = `<input type="number" class="boxInput" id="rewardInput${playerId}" value="${Number(percentage)}" lastVal="${Number(percentage)}">`
    $(".myTeam").prepend(rowTemplate(`myTeamHostPlayerId${playerId}`, "host", "Sjefens navn", name, "", true))
    $(".teamRewards").prepend(rowTemplate(`manageRewardHostPlayerId${playerId}`, "host", "Sjefens navn", name, input, true))
    addRewardInputEvent(`#rewardInput${playerId}`, playerId)
}

let activeInput = 0
$("body").click(function () {
    if (activeInput != 0) {
        checkReward("#" + activeInput, Number(activeInput.replace(/\D/g, "")))
        activeInput = 0
    }
})

function checkReward(id, plyId) {
    const beforeValue = $(id).attr("lastVal")
    const currentValue = Math.floor($(id).val())
    $(id).attr("value", currentValue)
    $(id).val(currentValue)
    fetch(`https://${resource()}/checkIfThisRewardIsFine`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify({ value: currentValue, plyId: plyId }),
    }).then(resp => resp.json()).then(async function (resp) {
        if (resp) {
            $(id).addClass("ok")
            $(id).attr("lastVal", currentValue)
            $(id).attr("value", currentValue)
        } else {
            $(id).addClass("bad")
            shakeAnim(id, 5)
            $(id).attr("value", beforeValue)
            $(id).val(beforeValue)
        }
        await new Promise(r => setTimeout(r, 600))
        $(id).removeClass("ok bad")
    })
}

function addRewardInputEvent(id, plyId) {
    $(id).keyup(function (event) {
        if (event.keyCode === 13) checkReward(id, plyId)
    })
    $(id).on("focus", function () {
        const idToSet = this.id
        setTimeout(function () { activeInput = idToSet }, 100)
    })
    $(id).on("click", e => e.stopPropagation())
}

async function shakeAnim(id, offsets) {
    $(id).css("transform", `translateX(${offsets}px)`)
    await new Promise(r => setTimeout(r, 120))
    $(id).css("transform", `translateX(-${offsets}px)`)
    await new Promise(r => setTimeout(r, 120))
    $(id).css("transform", "none")
}

function AddMember(name, playerId, addQuitBtn, percentage) {
    const kick = `<div onclick="kickPlayer('${esc(playerId)}')" class="kickBtn" title="Fjern">${ICONS.kick}</div>`
    const input = `<input type="number" class="boxInput" id="rewardInput${playerId}" value="${Number(percentage)}" lastVal="${Number(percentage)}">`

    $(".myTeam").append(rowTemplate(`myTeamPlayerId${playerId}`, "member", "Medlemsnavn", name, addQuitBtn ? kick : ""))
    $(".manageMyTeam").append(rowTemplate(`manageMyTeamPlayerId${playerId}`, "member", "Medlemsnavn", name, kick))
    $(".teamRewards").append(rowTemplate(`manageRewardPlayerId${playerId}`, "member", "Medlemsnavn", name, input))

    addRewardInputEvent(`#rewardInput${playerId}`, playerId)
}

function AddNearbyPlayer(name, playerId) {
    const invite = `<div class="inviteBtn" title="Inviter" onclick="inviteNearbyPlayer('${esc(playerId)}')">${ICONS.invite}</div>`
    $(".nearbyPlayers").append(rowTemplate(`nearbyPlayerId${playerId}`, "nearby", "Medlemsnavn", name, invite))
}

function kickPlayer(id) {
    if (PlayerOwnsTeam) {
        if (myId == id) {
            post("notify", { msg: "Lederen av laget kan ikke forlate det!" })
            return
        }
        post("kickPlayerFromLobby", { id: id })
    } else if (myId == id) {
        post("leaveLobby", { id: id })
    }
}

async function DeletePlayer(id) {
    $(id).addClass("leaving")
    await new Promise(r => setTimeout(r, 400))
    $(id).remove()
}

function inviteNearbyPlayer(id) {
    post("sendRequest", { id: id })
}

// ── Varsler ────────────────────────────────────────────────────────────────
async function ShowNotification(type, msg) {
    msg = String(msg)
    lastNotifyId++
    const thisId = lastNotifyId
    const wrong = type == "wrong"
    const duration = Math.max(3000, msg.split(" ").length * 350)

    const template = `<div class="notification${wrong ? " wrong" : ""}" id="notify${thisId}">
        <div class="flexBox">
            <div class="icon">${wrong ? ICONS.wrong : ICONS.check}</div>
            <div class="text">
                <div class="tittle">${wrong ? "Feil" : "Varsel"}</div>
                <div class="content">${msg}</div>
            </div>
        </div>
        <div class="track"><div class="bar" id="track${thisId}"></div></div>
    </div>`

    $(".notifications").append(template)
    await new Promise(r => setTimeout(r, 20))
    $(`#notify${thisId}`).addClass("show")

    const bar = document.getElementById(`track${thisId}`)
    if (bar) {
        bar.animate([{ transform: "scaleX(1)" }, { transform: "scaleX(0)" }], { duration: duration, easing: "linear", fill: "forwards" })
    }
    await new Promise(r => setTimeout(r, duration))

    $(`#notify${thisId}`).removeClass("show")
    await new Promise(r => setTimeout(r, 500))
    $(`#notify${thisId}`).remove()
}

// ── Knapper ────────────────────────────────────────────────────────────────
function reactInvite(boolean) {
    showingInvite = false
    closeDialogs()
    post("requestReacted", { boolean: boolean })
    post("focusOff")
}

function reactWarning(boolean) {
    closeDialogs()
    if (boolean) post("acceptWarning")
    post("focusOff")
}

function closeTutorial(boolean) {
    tutorialActive = false
    closeDialogs()
    if (boolean) post("dontShowTutorialAgain")
    post("tutorialClosed")
    post("focusOff")
}

function startJob() {
    if (PlayerOwnsTeam || scriptIntialized) {
        post("startJob")
        closeHUD()
    } else {
        post("notify", { msg: "Bare lederen av laget kan starte jobben!" })
    }
}

function setCounter(value) {
    $("#counterValue").text(Number(value) || 0)
}

// ── NUI-meldinger fra Lua ──────────────────────────────────────────────────
window.addEventListener("message", function (event) {
    const data = event.data
    const action = data.action

    if (action == "addNewMember") {
        scriptIntialized = false
        if (data.isHost) {
            SetHost(data.name, data.id, data.rewardPercent)
        } else {
            AddMember(data.name, data.id, data.showQuitBtn, data.rewardPercent)
        }
    } else if (action == "ToggleHostHUD") {
        if (data.boolean) {
            PlayerOwnsTeam = true
            showTab("mainMenu")
            $(".top-nav").fadeIn(250); $(".multiplayerMenu").removeClass("no-tabs")
            $(".nearbyPlayersParent").fadeIn(250)
            $("#startJob").fadeIn(250)
            startJobBtnExist = true
        } else {
            PlayerOwnsTeam = false
            showTab("mainMenu")
            $(".top-nav").fadeOut(250); $(".multiplayerMenu").addClass("no-tabs")
            $(".nearbyPlayersParent").fadeOut(250)
            $("#startJob").fadeOut(250)
            startJobBtnExist = false
        }
    } else if (action == "DeletePlayer") {
        scriptIntialized = false
        DeletePlayer(`#myTeamPlayerId${data.id}`)
        DeletePlayer(`#manageMyTeamPlayerId${data.id}`)
        DeletePlayer(`#manageRewardPlayerId${data.id}`)
    } else if (action == "OpenWorkMenu") {
        if (startJobBtnExist) $("#startJob").fadeIn(250)
        $("#counter").fadeOut(250)
        showTab(currentActiveTab)
        $(".tutorialScreen").stop(true, true).hide()
        $(".multiplayerMenu").stop(true, true).removeClass("dialog-open")
        $(".mainScreen").fadeIn(250)
        $(".multiplayerMenu").fadeIn(250)
        playOpening()
    } else if (action == "hideCloakroom") {
        $("#cloakroom").css("display", "none")
    } else if (action == "openWarning") {
        showWarning()
    } else if (action == "ShowInviteBox") {
        showInvitation(data.name)
    } else if (action == "showTutorial") {
        tutorialActive = true
        showTutorial(data.customText)
    } else if (action == "Init") {
        scriptIntialized = true
        myId = data.myId
        $(".myTeam").empty()
        $(".manageMyTeam").empty()
        $(".teamRewards").empty()
        SetHost(data.name, data.myId, 100)
        $(".top-nav").fadeOut(250); $(".multiplayerMenu").addClass("no-tabs")
        showTab("mainMenu")
        $("#startJob").fadeIn(250)
        startJobBtnExist = true
    } else if (action == "showMyTeamTab") {
        $(".myTeamParent").fadeIn(250)
    } else if (action == "hideMyTeamTab") {
        $(".myTeamParent").fadeOut(250)
    } else if (action == "showCounter") {
        setCounter(0)
        $("#counter").fadeIn(250)
        counterActive = true
    } else if (action == "hideCounter") {
        $("#counter").fadeOut(250)
        counterActive = false
    } else if (action == "updateCounter") {
        setCounter(data.value)
    } else if (action == "hideNearbyPlayersTab") {
        $(".nearbyPlayersParent").fadeOut(250)
    } else if (action == "showNearbyPlayersTab") {
        $(".nearbyPlayersParent").fadeIn(250)
    } else if (action == "addNewNearbyPlayer") {
        AddNearbyPlayer(data.name, data.id)
    } else if (action == "DeleteNearbyPlayer") {
        DeletePlayer(`#nearbyPlayerId${data.id}`)
    } else if (action == "updateMyReward") {
        $(".salaryPercent").text(data.reward + "%")
    } else if (action == "showNotification") {
        ShowNotification(data.type, data.msg)
    } else if (action == "hideManageRewards") {
        $(".manageReward").fadeOut(100)
        $("#cashPercentage").fadeOut(100)
    } else if (action == "updateHostRewards") {
        $(".teamRewards input").attr("lastVal", data.value)
        $(".teamRewards input").attr("value", data.value)
        $(".teamRewards input").val(data.value)
    } else if (action == "startCleaning") {
        startRandomCleaning()
    } else if (action == "setProgressBarAlign") {
        const $counter = $("#counter")
        $counter.css({ top: "auto", bottom: "auto", left: "auto", right: "auto", margin: "", transform: "" })

        const position = data.offset
        switch (data.align) {
            case "top-left":
                $counter.css({ top: position, left: position })
                break
            case "top-center":
                $counter.css({ top: position, left: "50%", transform: "translateX(-50%)" })
                break
            case "top-right":
                $counter.css({ top: position, right: position })
                break
            case "bottom-left":
                $counter.css({ bottom: position, left: position })
                break
            case "bottom-center":
                $counter.css({ bottom: position, left: "50%", transform: "translateX(-50%)" })
                break
            case "bottom-right":
                $counter.css({ bottom: position, right: position })
                break
            default:
        }
    }
})

$(document).keyup(function (e) {
    if (e.keyCode === 27) closeHUD()
})

function closeHUD() {
    if (showingInvite) reactInvite(false)

    $(".mainScreen").fadeOut(250)
    closeDialogs()
    post("menuClosed")

    if (tutorialActive) {
        tutorialActive = false
        post("tutorialClosed")
    }

    if (cleaningActive) {
        post("stopCleaning")
        $(".cleaning").fadeOut(250)
    }

    if (counterActive) $("#counter").fadeIn(250)
}

// ── Vindusvask (samme logikk som originalen) ──────────────────────────────
function setCleaningProgress(p) {
    $("#cleaningProgress").text(p + "%")
    $("#cleaningFill").css("width", p + "%")
}

function startRandomCleaning() {
    cleaningActive = true
    $(".cleaning").css("cursor", "url('newui/assets/imgs/tool.png') 64 10, auto")
    $(".window").html('<img id="dirt" src="newui/assets/imgs/surface' + (Math.floor(Math.random() * 8) + 1) + '.png" height="100%" width="100%">')
    setCleaningProgress(0)
    // Vent til bildet er lastet før eraser startes (ellers kaster pluginen
    // en feil med nyere jQuery hvis bildet ikke er i cache ennå).
    const dirt = document.getElementById("dirt")
    const begin = () => setTimeout(() => {
        $("#dirt").eraser({
            progressFunction: function (p) {
                setCleaningProgress(Math.round(p * 100))
            },
            size: 150,
            completeRatio: .95,
            completeFunction: function () {
                setCleaningProgress(100)
                setTimeout(() => {
                    $(".cleaning").fadeOut(250)
                    cleaningActive = false
                    $(".cleaning").css("cursor", "auto")
                    post("endCleaning")
                    setTimeout(() => {
                        $(".window").empty()
                    }, 250)
                }, 1000)
            }
        })
    }, 150)
    if (dirt.complete && dirt.naturalWidth) begin()
    else dirt.addEventListener("load", begin, { once: true })
    $(".cleaning").fadeIn(250)
}

post("nuiLoaded")
