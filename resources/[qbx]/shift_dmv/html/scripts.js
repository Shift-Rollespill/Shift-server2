var questionNumber = 0;
var questions = [];
var answers = [];
var nbQuestionToAnswer = 10;
var nbAnswerNeeded = 8;

function resetExam() {
    questionNumber = 0;
    questions = [];
    answers = [];

    var indexes = tableauQuestion.map(function (_, index) {
        return index;
    });

    while (indexes.length && questions.length < nbQuestionToAnswer) {
        var randomIndex = Math.floor(Math.random() * indexes.length);
        questions.push(indexes.splice(randomIndex, 1)[0]);
    }

    nbQuestionToAnswer = questions.length;
}

function closeAll() {
    $(".theory-catalog").hide();
    $(".exam").hide();
    $(".result").hide();
}

function openContainer() {
    $(".question-container").css("display", "flex");
    resetExam();
    openQuestion();
}

function openShell() {
    $(".question-container").css("display", "flex");
}

function closeContainer() {
    $(".question-container").css("display", "none");
    closeAll();
}

function renderButtons() {
    $("#previous").prop("disabled", questionNumber === 0);
    $("#next").text(questionNumber === nbQuestionToAnswer - 1 ? "Lever" : "Neste");
}

function refreshSelectedAnswer() {
    $(".answer-row").removeClass("selected");
    $('input[name="question"]:checked').closest(".answer-row").addClass("selected");
}

function openQuestion() {
    closeAll();
    $(".exam").css("display", "flex");

    var question = tableauQuestion[questions[questionNumber]];
    $("#questionNumero").text((questionNumber + 1) + " / " + nbQuestionToAnswer);
    $("#question").text(question.question);
    $(".answerA").text(question.propositionA);
    $(".answerB").text(question.propositionB);
    $(".answerC").text(question.propositionC);
    $(".answerD").text(question.propositionD);

    $('input[name="question"]').prop("checked", false);
    if (answers[questionNumber]) {
        $('input[name="question"][value="' + answers[questionNumber] + '"]').prop("checked", true);
    }

    refreshSelectedAnswer();
    renderButtons();
}

function saveAnswer() {
    var selected = $('input[name="question"]:checked').val();
    if (!selected) {
        return false;
    }

    answers[questionNumber] = selected;
    return true;
}

function finishExam() {
    var correct = 0;

    for (var i = 0; i < nbQuestionToAnswer; i++) {
        if (answers[i] === tableauQuestion[questions[i]].reponse) {
            correct++;
        }
    }

    closeAll();
    if (correct >= nbAnswerNeeded) {
        $(".resultGood").css("display", "flex");
    } else {
        $(".resultBad").css("display", "flex");
    }
}

function getGroupText(group) {
    var descriptions = {
        car: "Velg teoriprøven som passer for personbil eller tilhenger.",
        moped: "For moped. AM gir lisens etter bestått teori.",
        motorcycle: "For lett, mellomtung og tung motorsykkel.",
        truck: "For lett lastebil og lastebil.",
        bus: "For minibuss og buss."
    };

    return descriptions[group.id] || "Velg teoriprøven du ønsker å ta.";
}

function getGroupImage(group) {
    var images = {
        car: "https://cdn.teoritentamen.no/images/6a43b9a986bbd4f037d591269d0986f5e0d8ef47_NORMAL.webp",
        moped: "https://cdn.teoritentamen.no/images/e71db98df167f9a6434005366b29165696f525d3_NORMAL.webp",
        motorcycle: "https://cdn.teoritentamen.no/images/62404cd5ceef91d5dbd2a46f7083cd51d65931a4_NORMAL.webp",
        truck: "https://cdn.teoritentamen.no/images/cc9c9d3b098f05e1f012fc3cf7e26ec646856c8c_NORMAL.webp",
        bus: "https://cdn.teoritentamen.no/images/5e79352b707c252c721777d70a490425dfc702fb_NORMAL.webp"
    };

    return images[group.id] || "";
}

function renderTheoryCatalog(catalog) {
    closeAll();
    openShell();

    var list = $("#catalogList");
    list.empty();

    if (!catalog || catalog.length === 0) {
        $(".empty-catalog").show();
        $(".theory-catalog").css("display", "flex");
        return;
    }

    $(".empty-catalog").hide();

    catalog.forEach(function (group) {
        var card = $('<section class="catalog-card"></section>');
        var media = $('<div class="catalog-media"></div>').attr("data-type", group.image || group.id);
        var imageUrl = getGroupImage(group);
        var body = $('<div class="catalog-body"></div>');
        var actions = $('<div class="catalog-actions"></div>');

        if (imageUrl) {
            media.css("background-image", 'url("' + imageUrl + '")');
        }

        body.append($("<h2></h2>").text(group.title));
        body.append($("<p></p>").text(getGroupText(group)));

        group.classes.forEach(function (item) {
            var button = $('<button class="catalog-option" type="button"></button>');
            button.append($("<strong></strong>").text(item.label.replace("Klasse ", "")));
            button.append($("<span></span>").text(item.description));
            button.append($("<em></em>").text(item.cost + " kr"));
            button.append($('<b aria-hidden="true">›</b>'));
            button.on("click", function () {
                $.post("https://shift_dmv/startTheory", JSON.stringify({ class: item.class }));
            });
            actions.append(button);
        });

        card.append(media);
        card.append(body);
        card.append(actions);
        list.append(card);
    });

    $(".theory-catalog").css("display", "flex");
}

window.addEventListener("message", function (event) {
    var item = event.data;

    if (item.closeAll === true) {
        closeContainer();
    }

    if (item.openTheoryCatalog === true) {
        renderTheoryCatalog(item.catalog || []);
    }

    if (item.openQuestion === true) {
        openContainer();
    }

    if (item.openQuestion === false) {
        closeContainer();
    }
});

$("#previous").click(function () {
    saveAnswer();
    if (questionNumber > 0) {
        questionNumber--;
        openQuestion();
    }
});

$("#next").click(function () {
    if (!saveAnswer()) {
        return;
    }

    if (questionNumber < nbQuestionToAnswer - 1) {
        questionNumber++;
        openQuestion();
    } else {
        finishExam();
    }
});

$("#question-form").submit(function (event) {
    event.preventDefault();
    $("#next").click();
});

$('input[name="question"]').change(refreshSelectedAnswer);

$(".btnClose").click(function () {
    $.post("https://shift_dmv/close", JSON.stringify({}));
    resetExam();
});

$(".btnKick").click(function () {
    $.post("https://shift_dmv/kick", JSON.stringify({}));
    resetExam();
});

$(".btnExit").click(function () {
    if ($(".exam").is(":visible")) {
        $.post("https://shift_dmv/kick", JSON.stringify({}));
        resetExam();
    } else {
        $.post("https://shift_dmv/exit", JSON.stringify({}));
    }
});

$(document).keydown(function (event) {
    if (event.keyCode === 27) {
        if ($(".exam").is(":visible")) {
            $.post("https://shift_dmv/kick", JSON.stringify({}));
            resetExam();
        } else {
            $.post("https://shift_dmv/exit", JSON.stringify({}));
        }
    }
});
