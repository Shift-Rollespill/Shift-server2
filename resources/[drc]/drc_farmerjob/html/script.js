
let currentExp = 100;
var menu = {}
const menuEl      = document.querySelector('.menu');

document.addEventListener("DOMContentLoaded", function() {
    const progressBar = document.querySelector('.progress-bar');
    const progressBar2 = document.querySelector('.progressCircle');
    const expNumberEl = document.querySelector('.exp-number');
    const missionButtons = document.querySelectorAll('.mission');

    

    function updateProgressBar() {
        const percentage = (currentExp / 100) * 100;
        progressBar2.style.setProperty("--progress", `${percentage}deg`)
        progressBar.style.width = `${percentage}%`;
        expNumberEl.textContent = currentExp;
    }
    menu["updateProgressBar"] = updateProgressBar;

    function checkMissionLocks() {
        missionButtons.forEach(button => {
            const requiredExp = parseInt(button.getAttribute('data-exp'), 10);
            const expRequiredEl = button.querySelector('.exp-required');
            if (currentExp < requiredExp) {
                button.classList.add('locked');
                button.setAttribute('disabled', true);
                expRequiredEl.textContent = `${requiredExp} XP Required`;
                expRequiredEl.style.display = 'block';
            } else {
                button.classList.remove('locked');
                button.removeAttribute('disabled');
                expRequiredEl.style.display = 'none'; 
            }
        });
    }
    
    menu["checkMissionLocks"] = checkMissionLocks;
});

window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === "setExperience") {
        currentExp = data.value;

        menu["updateProgressBar"]();
        menu["checkMissionLocks"]();
    }
    if (data.action === 'closeUI') {
      const menuEl      = document.querySelector('.menu');
      menuEl.classList.remove('visible');
      menuEl.classList.add('fading-out');
      setTimeout(() => {
        menuEl.classList.remove('fading-out');
        menuEl.style.display = 'none';
      }, 300);
  }
});

let menuOpen   = false;

window.addEventListener('message', (e) => {
  const { action, value } = e.data;
  if (action !== 'toggleMenu') return;

  menuOpen = !!value;             

  if (menuOpen) {
    menuEl.classList.remove('fading-out');
    menuEl.style.display = 'block';
    setTimeout(() => menuEl.classList.add('visible'), 10);
  } else {
    menuEl.classList.remove('visible');
    menuEl.classList.add('fading-out');

    setTimeout(() => {
      menuEl.classList.remove('fading-out');
      menuEl.style.display = 'none';
    }, 300); 
  }
});


document.querySelector('.close-btn').addEventListener('click', function() {
    document.querySelector('.menu').classList.remove('visible');
    setTimeout(() => {
        document.querySelector('.menu').style.display = 'none';
    }, 300);
    fetch(`https://${GetParentResourceName()}/closeUIButtonPressed`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({}),
    }).catch(error => console.error('Error sending message to server:', error));
});


function sendMessageToServer(action, data) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(data),
    })
    .then(response => response.text())
    .then(text => {
        let result = {}
        if (text) {
            result = JSON.parse(text);
        }
    })
    .catch(error => {
        console.error('Error sending message to server:', error);
    });
}


document.querySelectorAll('.mission').forEach(button => {
    button.addEventListener('click', function() {
        let missionType = this.getAttribute('data-mission');
        sendMessageToServer('startMission', { missionType: missionType });
    });
});

function updateProgressBar() {
    const percentage = (currentExp / 100) * 100;
    progressBar2.style.setProperty("--progress", `${percentage}deg`);
    progressBar.style.width = `${percentage}%`;
    progressBar.classList.add('animate'); // Add the class to trigger the animation
    expNumberEl.textContent = currentExp;
}
function resetAnimation(element) {
    element.classList.remove('animate');
    // Trigger a reflow in between removing and adding the class
    void element.offsetWidth;
    element.classList.add('animate');
}







let score = 0;
const minigame = document.getElementById("minigame");
const leftLetterEl = document.getElementById("left-letter");
const rightLetterEl = document.getElementById("right-letter");
const movingSquare = document.getElementById("moving-square");
const scoreDisplay = document.getElementById("score");

let leftLetter = randomLetter();
let rightLetter = randomLetter();
leftLetterEl.textContent = leftLetter;
rightLetterEl.textContent = rightLetter;

const containerWidth = minigame.offsetWidth;
const squareWidth = movingSquare.offsetWidth;
let squareX = containerWidth - squareWidth - 10;
let direction = -1;
const speed = 2;
let canPress = true;
let gameRunning = false;
let animationId = null;

function animateSquare() {
  if (!gameRunning) {
    if (animationId) {
      cancelAnimationFrame(animationId);
      animationId = null;
    }
    return;
  }

  const currentContainerWidth = minigame.offsetWidth;
  const currentSquareWidth = movingSquare.offsetWidth;
  
  squareX += speed * direction;
  
  if (squareX < 10) {
    squareX = 10;
    direction = 1;
    canPress = true;
  } else if (squareX > currentContainerWidth - currentSquareWidth - 10) {
    squareX = currentContainerWidth - currentSquareWidth - 10;
    direction = -1;
    canPress = true;
  }
  
  movingSquare.style.left = squareX + "px";
  animationId = requestAnimationFrame(animateSquare);
}

function startMiniGame() {
  score = 0;
  updateScore();
  leftLetter = randomLetter();
  rightLetter = randomLetter();
  leftLetterEl.textContent = leftLetter;
  rightLetterEl.textContent = rightLetter;
  minigame.style.display = "block";

  const currentContainerWidth = minigame.offsetWidth;
  const currentSquareWidth = movingSquare.offsetWidth;
  squareX = currentContainerWidth - currentSquareWidth - 10;
  direction = -1;
  canPress = true;
  
  gameRunning = true;
  animateSquare();
}

function stopMiniGame() {
  gameRunning = false;
  if (animationId) {
    cancelAnimationFrame(animationId);
    animationId = null;
  }
  minigame.style.display = "none";
  
  score = 0;
  updateScore();
  canPress = true;
  
  fetch(`https://${GetParentResourceName()}/closeMiniGame`, {
    method: 'POST',
    body: JSON.stringify({}),
    headers: { "Content-Type": "application/json; charset=UTF-8" }
  }).catch(err => console.log("Není FiveM prostředí"));
}

function isOver(letterEl) {
  const rectSquare = movingSquare.getBoundingClientRect();
  const rectLetter = letterEl.getBoundingClientRect();
  const centerX = rectSquare.left + rectSquare.width / 2;
  const centerY = rectSquare.top + rectSquare.height / 2;
  return centerX >= rectLetter.left && centerX <= rectLetter.right && centerY >= rectLetter.top && centerY <= rectLetter.bottom;
}

function updateScore() {
  scoreDisplay.textContent = score;
}

function randomLetter() {
  const code = Math.floor(Math.random() * 26) + 65;
  return String.fromCharCode(code);
}

function updateLeftLetter() {
  leftLetter = randomLetter();
  leftLetterEl.textContent = leftLetter;
}

function updateRightLetter() {
  rightLetter = randomLetter();
  rightLetterEl.textContent = rightLetter;
}

document.addEventListener("keydown", (e) => {
  if (e.key === "Escape" && gameRunning) {
    stopMiniGame();
    return;
  }
  
  if (!gameRunning || !canPress) return;
  
  const pressedKey = e.key.toUpperCase();
  
  if (isOver(leftLetterEl) && pressedKey === leftLetter) {
    score += 10;
    updateScore();
    canPress = false;
    updateLeftLetter();
    if (score >= 100) completeMilking();
  } else if (isOver(rightLetterEl) && pressedKey === rightLetter) {
    score += 10;
    updateScore();
    canPress = false;
    updateRightLetter();
    if (score >= 100) completeMilking();
  }
});

function completeMilking() {
  gameRunning = false;
  if (animationId) {
    cancelAnimationFrame(animationId);
    animationId = null;
  }
  
  minigame.style.display = "none";
  score = 0;
  updateScore();
  
  fetch(`https://${GetParentResourceName()}/milkingComplete`, {
    method: 'POST',
    body: JSON.stringify({}),
    headers: { "Content-Type": "application/json; charset=UTF-8" }
  }).then(resp => resp.json()).then(data => {
    canPress = true;
  }).catch(err => console.log("Není FiveM prostředí"));
}

window.addEventListener("message", function(event) {
  if (event.data.type === "openMilkingMiniGame") {
    startMiniGame();
  } else if (event.data.type === "closeMilkingMiniGame") {
    stopMiniGame();
  }
});

document.addEventListener("keydown", function(e) {
  if (e.key === "Escape" && gameRunning) {
    e.preventDefault();
  }
});







document.addEventListener('DOMContentLoaded', () => {

  const menu      = document.querySelector('.menu');       
  const infoMenu  = document.getElementById('infoMenu');   
  const infoList  = document.getElementById('infoList');
  const infoBtn   = document.getElementById('openInfo');
  const infoClose = document.getElementById('closeInfo');

  let menuOpen = false;
  let infoOpen = false;

function toggleMenu(force) {
  if (typeof force === 'boolean') menuOpen = force;
    else menuOpen = !menuOpen;

    if (menuOpen) {
      menuEl.classList.add('visible');
    } else {
      setTimeout(() => { if (!menuOpen) menuEl.classList.remove('visible'); }, 60)
    }
  }
  function toggleInfo(force) {
    if (typeof force === 'boolean') infoOpen = force;
    else infoOpen = !infoOpen;

    if (infoOpen) infoMenu.classList.remove('hidden');
    else infoMenu.classList.add('hidden');
  }

  function setInstructions(steps = []) {
    infoList.innerHTML = steps.map(step => `<li>${step}</li>`).join('');
  }

  infoBtn?.addEventListener('click', () => toggleInfo());
  infoClose?.addEventListener('click', () => toggleInfo(false));

  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.action) return;

    switch (data.action) {
      case 'toggleMenu':
        toggleMenu(!!data.value);
        break;
    

      case 'setInstructions':
        if (Array.isArray(data.steps)) setInstructions(data.steps);
        if (data.autoOpen) toggleInfo(true);
        break;

      case 'toggleInfo':
        toggleInfo(typeof data.show === 'boolean' ? data.show : undefined);
        break;
    }
  });

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      if (menuOpen || infoOpen) {
        document.querySelector('.menu').classList.remove('visible');
        setTimeout(() => {
            document.querySelector('.menu').style.display = 'none';
        }, 300);
        fetch(`https://${GetParentResourceName()}/closeUIButtonPressed`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({}),
        }).catch(error => console.error('Error sending message to server:', error));
      }
    }
  });
});






  let visible = true;

  window.addEventListener('message', (event) => {
    const data = event.data;
    const container = document.getElementById('todoContainer');
  
    if (data.action === 'toggleUI') {
      if (data.visible) {
        container.classList.add('visible');
      } else {
        container.classList.remove('visible');
      }
    }
  
    if (data.action === 'updateTasks') {
      const list = document.getElementById('todoList');
      list.innerHTML = '';
      data.tasks.forEach(task => {
        const li = document.createElement('li');
        li.textContent = task.text;
        if (task.isDone) li.classList.add('completed');
        list.appendChild(li);
      });
    }
  });
  