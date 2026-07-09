  $(function () {

    function delay(time) {
        return new Promise(resolve => setTimeout(resolve, time));
    }

    function turnOn() {
        $( ".bral-power-button" ).fadeOut(500, function() {
          $( ".bral-mnscr-container" ).show();
          $(".bral-menu").css({'display':'block'}).animate({
              opacity: "100%",
          }, 500);
        });
    }

    $(".bral-power-button").on("click", function() {
      turnOn()
    })

    function open(elements) {
        fillMenu(elements);
        $(".bral-container").css({'display':'block'}).animate({
            bottom: "65vh",
        }, 500);    
        $.post('https://weave_immersive_consumables/nuiOpened', JSON.stringify({}));  
    }

    function openTurnedOn(elements) {
        fillMenu(elements);
        $( ".bral-power-button" ).hide()
        $( ".bral-mnscr-container" ).show();
        $( ".bral-menu" ).show();
        $(".bral-menu").css({'opacity':'100%'});
        $(".bral-container").css({'display':'block'}).animate({
            bottom: "65vh",
        }, 500);    
        $.post('https://weave_immersive_consumables/nuiOpened', JSON.stringify({}));   
    }

    function openWithDigits(digits, elements) {
        $( ".bral-digits" ).text(digits);
        $( ".bral-mnscr-container" ).show();
        fillMenu(elements);
        $( ".bral-menu" ).show();
        $( ".bral-power-button" ).hide()
        $(".bral-menu").css({'opacity':'100%'});
        $(".bral-container").css({'display':'block'}).animate({
            bottom: "65vh",
        }, 500);      
        $.post('https://weave_immersive_consumables/nuiOpened', JSON.stringify({})); 
    }

    function setResult(result) {
        $(".bral-digits").css({'display':'block'}).animate({
            opacity: "0%",
        }, 200, function() {
          $( ".bral-digits" ).text(result);
          $(".bral-digits").css({'display':'block'}).animate({
              opacity: "100%",
          }, 200);             
        });        
    }

    function setResultAndClose(result) {
        $(".bral-digits").css({'display':'block'}).animate({
            opacity: "0%",
        }, 200, function() {
            $( ".bral-digits" ).text(result);
            $(".bral-digits").css({'display':'block'}).animate({
                opacity: "100%",
            }, 200, function() {
                delay(1000).then(function () {
                    $(".bral-container").css({'display':'block'}).animate({
                        bottom: "-50vh",
                    }, 500, function(){
                        $( ".bral-mnscr-container" ).hide();
                        $(".bral-menu").css({'display':'none'});
                        $(".bral-menu").css({'opacity':'0%'});
                        $(".bral-power-button").css({'opacity':'100%'});
                        $(".bral-power-button").css({'display':'block'});
                        $(".bral-container").css({'display':'none'});
                        $( ".bral-digits" ).text('0.00');
                    }); 
                });
            });      
        });        
    }

    function createMenuItem(name, id)
    {
        $( ".bral-menu" ).append( '<div class = "bral-menu-item" id = "'+ id.toString() + '">' + name.toString() + '</div>' );
    }

    function fillMenu(elements) {
        $( ".bral-menu" ).empty()
        for (var i = 0; i < elements.length; i++) { 
            createMenuItem(elements[i].label, elements[i].action)
        }
    }

    function refillMenu(elements) {
          $(".bral-menu").css({'display':'block'}).animate({
              opacity: "0%",
          }, 300, function() {
            fillMenu(elements)
            $(".bral-menu").css({'display':'block'}).animate({
                opacity: "100%",
            }, 300);             
          });
    }

    function close() {
        $(".bral-container").css({'display':'block'}).animate({
            bottom: "-50vh",
        }, 500, function(){
            $( ".bral-mnscr-container" ).hide();
            $( ".bral-digits" ).text('0.00');
            $(".bral-menu").css({'display':'none'});
            $(".bral-menu").css({'opacity':'0%'});
            $(".bral-power-button").css({'opacity':'100%'});
            $(".bral-power-button").css({'display':'block'});
            $(".bral-container").css({'display':'none'});
        });
        $.post('https://weave_immersive_consumables/close', JSON.stringify({}));
    }

    function action(id) {
        if (id === 'exit') 
        {
            close()
        }
        else if (id === 'back') 
        {
            $.post('https://weave_immersive_consumables/back', JSON.stringify({}));
        }
        else
        {
            $.post('https://weave_immersive_consumables/action', JSON.stringify({id: id}));
        }
    }

    window.addEventListener('message', function(event) {
        var menuData = event.data;

        if (menuData.action === "openTester") 
        {
            open(menuData.elements)
        }
        else if (menuData.action === "back") 
        {
            refillMenu(menuData.elements)
        }
        else if (menuData.action === "choose_player") 
        {
            refillMenu(menuData.elements)
        }
        else if (menuData.action === "closeTester") 
        {
            close()
        }
        else if (menuData.action === "checkOthersTest") 
        {
            openWithDigits(menuData.alcoLvl, menuData.elements)
        }
        else if (menuData.action === "test") 
        {
            refillMenu(menuData.elements)
        }
        else if (menuData.action === "receive_test") 
        {
            openTurnedOn(menuData.elements)
        }
        else if (menuData.action === "instantResult") 
        {
            setResult(menuData.promile)
        }
        else if (menuData.action === "instantResultSend") 
        {
            setResultAndClose(menuData.promile)
        }
    })

    document.addEventListener("click", (e) => {
        if (e.target.className == "bral-menu-item")
        {
            action(e.target.id);
        }
    })

    document.addEventListener("mouseover", (e) => {
        if (e.target.className == "bral-menu-item")
        {
            $.post('https://weave_immersive_consumables/onMouseOver', JSON.stringify({id: e.target.id}));
        }
    })

    document.addEventListener("mouseout", (e) => {
        if (e.target.className == "bral-menu-item")
        {
            $.post('https://weave_immersive_consumables/onMouseOut', JSON.stringify({id: e.target.id}));
        }
    })

    document.onkeydown = function (data) {
        if (data.which == 27 || data.which == 8) 
        {
            close()
            return
        }
    }; 

  })