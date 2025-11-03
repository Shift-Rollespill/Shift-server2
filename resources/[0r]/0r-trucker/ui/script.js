function FadeIn(Object, Timeout) {
    $(Object).css("display", "block");
} 

function FadeOut(Object, Timeout) {
    $(Object).css("display", "none");
}

$(document).on('click', '#close', function(e) {
    e.preventDefault()
    FadeOut('.invite_cont', 250)
})

$(document).on('click', '#invite_member', function(e) {
    e.preventDefault()
    FadeIn('.invite_cont', 250)
})

$(document).on('click', '.invite_button', function(e) {
    e.preventDefault()
    const searchInput = document.getElementById('member_id');
    const id = Number(searchInput.value);

    if (id > 0) {
        FadeOut('.invite_cont', 250)
        $.post("https://0r-trucker/InviteMember", JSON.stringify({
            id: id
        }));
    }
})

$(document).on('click', '#home_button', function(e) {
    e.preventDefault()
    FadeOut('.leaderboard_container', 250)
    setTimeout(() => {
        FadeIn('.mission_container', 250)
    }, 50);
})

$(document).on('click', '#lead_button', function(e) {
    e.preventDefault()
    $.post("https://0r-trucker/GetLeaderBoard", function(data) {
        UpdateLeaderboard(data)
    });
    FadeOut('.mission_container', 250)
    setTimeout(() => {
        FadeIn('.leaderboard_container', 250)
    }, 50);
})

$(document).on("keydown", function() {
    if (event.repeat) {
        return;
    }
    switch (event.keyCode) {
        case 27:
            FadeOut('.main-container', 250)
            $('.invite_cont').hide()
            $.post("https://0r-trucker/close")
            break;
    }
});

$(document).on('click', '#red', function(e) {
    e.preventDefault()
    FadeOut('.main-container', 250)
    $('.invite_cont').hide()
    $.post("https://0r-trucker/close")
})

$(document).on('click', '.gps-container', function(e) {
    e.preventDefault()
    var id = $(e.currentTarget).attr("data-id");
    var level = $(e.currentTarget).attr("data-level");
    $.post("https://0r-trucker/SelectJob", JSON.stringify({
      id: id,
      level: level
    }));
});

function UpdateLeaderboard(data) {
    $('.leaderboard-container').html('')
    for (var k in data) { 
        let html =  `
            <div class="leaderboard">
                <div class="profil-container"></div>
                <img src="img/profil.png" alt="" id="map">
                <div class="leaderboard-name-text">${data[k].name}</div>
                <div class="price-container">Trucker Services</div>
                <div class="level-container">${data[k].level}</div>
            </div>
        `
        $(".leaderboard-container").append(html);
    }
}

function UpdateJobs(data) {
    $('.mission-container').html('')
    for (var k in data) { 
        let reward = data[k].reward
        let html =  `
            <div class="mission">
                <img src="img/map.png" alt="" id="map">
                <img src="${data[k].icon}" alt="" id="car">
                <div class="mission-location-text">${data[k].title}</div>
                <div class="price-container">$${Convert(reward)}</div>
                <div class="progress-container">
                    <div class="progress" style="width: ${data[k].exp}%;"></div>
                    <div class="progress-bar"></div>
                </div>
                <div class="gps-container" data-id="${data[k].unique_id}" data-level="${data[k].level}" >
                    <img src="img/gps.svg" alt="" id="gps">
                </div>
            </div>
        `
        $(".mission-container").append(html);
    }   
}


let countdownInterval;
let countdownInterval2;
window.onload = function(e) {
    window.addEventListener("message", function(event) {
        var data = event.data;
        switch (data.action) {
            case 'cooldown': 
                clearInterval(countdownInterval);

                timeLeft = data.cooldown * 60;

                function updateCountdown() {
                    let minutes = Math.floor(timeLeft / 60);
                    let seconds = timeLeft % 60;
        
                    $(".cooldown").html(`Remaining Time: ${minutes}:${seconds < 10 ? '0' : ''}${seconds}`);
        
                    if (timeLeft > 0) {
                        timeLeft--;
                    } else if (timeLeft == 0) {
                        $.post("https://0r-trucker/timeout")
                    }
                }
                countdownInterval = setInterval(updateCountdown, 1000);
                break;
            case 'cooldown2': 
                clearInterval(countdownInterval2);

                timeLeft2 = data.cooldown2 * 60;

                function updateCountdown2() {
                    let minutes2 = Math.floor(timeLeft2 / 60);
                    let seconds2 = timeLeft2 % 60;
        
                    $(".cooldown2").html(`First Step: ${minutes2}:${seconds2 < 10 ? '0' : ''}${seconds2}`);
        
                    if (timeLeft2 > 0) {
                        $(".cooldown2").css("display", "block");
                        timeLeft2--;
                    } else if (timeLeft2 === 0) {
                        $(".cooldown2").css("display", "none");
                    }
                }
                countdownInterval2 = setInterval(updateCountdown2, 1000);
                break;
            case 'close':
                $('.invite_cont').hide()
                FadeOut('.main-container', 250)
                break;
            case 'open':
                UpdateJobs(data.data)
                
                $('#level').html('Level ' + data.level)
                $('.reputation-container-bottom-progress').css('width', data.rep+'%')
                $('.reputation-container-bottom-progress-bar-text').html(data.rep+'/100')
                FadeIn('.main-container', 250)
                break;
            case 'update_lobby':
                UpdateMyLobby(data.data)
                break;
            case 'refresh_lobby': 
                $('.group_cont').html('')
                $(".group_cont").append(`
                    <div class="member">
                        <img src="img/crown.svg" alt="" id="crown">
                        <img src="img/member1.svg" alt="" id="group_member">
                    </div>
                `);
                let html =  `
                    <div class="member" id="invite">
                        <img src="img/plus.svg" alt="" id="invite_member">
                    </div>
                `
                $(".group_cont").append(html); 
                break;
            case 'infostate':
                    if (data.state) {
                        updateInfo(data.data)
                        $('.leftinfo').show()
                    } else {
                        $('.leftinfo').hide()
                    }
                break;
            case 'updateinfo':
                updateInfo(data.data);
                break;
        }
    });
};

function UpdateMyLobby(data) {
    $('.group_cont').html('')
    if ((data?.members?.length != undefined)) {
        if (data.members.length == 2) {
            $('.group_cont').html('')
            $(".group_cont").append(`
                <div class="member">
                    <img src="img/crown.svg" alt="" id="crown">
                    <img src="img/member1.svg" alt="" id="group_member">
                </div>
            `);
            $(".group_cont").append(`
                <div class="member">
                    <img src="img/member1.svg" alt="" id="group_member">
                </div>
            `);
        } else {
            $('.group_cont').html('')
            $(".group_cont").append(`
                <div class="member">
                    <img src="img/crown.svg" alt="" id="crown">
                    <img src="img/member1.svg" alt="" id="group_member">
                </div>
            `);
            let html =  `
                <div class="member">
                    <img src="img/member1.svg" alt="" id="group_member">
                </div>
            `
            $(".group_cont").append(html);
        }

    } else {
        $('.group_cont').html('')
        $(".group_cont").append(`
            <div class="member">
                <img src="img/crown.svg" alt="" id="crown">
                <img src="img/member1.svg" alt="" id="group_member">
            </div>
        `);
        let html =  `
            <div class="member" id="invite">
                <img src="img/plus.svg" alt="" id="invite_member">
            </div>
        `
        $(".group_cont").append(html);
    }
}

function Convert(sayi) {
    let moneyone = Math.floor(sayi);
    let moneysecond = (sayi % 1).toFixed(2).substring(2);
  
    let moneyoneFormatli = moneyone.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  
    return `${moneyoneFormatli},${moneysecond}`;
}

function updateInfo(data) {
    $('.leftinfo_top').html(data.header)
    $('.leftinfo_bottom').html(data.info)
}