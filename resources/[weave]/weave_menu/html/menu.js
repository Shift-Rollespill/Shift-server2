$(function () {   
    const wrapper = document.querySelector(".wmenu-container")
    let header = wrapper.querySelector(".wtitle")
    let items = {};

    $.post('https://weave_menu/loadMenuPosition', JSON.stringify({}));

    function display(bool) {
        if (bool) {
            $(".wmenu-container").show();
        } else {
            $(".wmenu-container").hide();
        }
    }

    display(false)

    function createMenuItem(name, id)
    {
        var node;
        var textnode;

        $( ".witems" ).append( '<div class = "wmenu-item" id = "'+ id.toString() + '">' + name.toString() + '</div>' );
    }

    function closeMenu() {
        display(false)
        $.post('https://weave_menu/Close', JSON.stringify({}));        
    }

    function openMenu(title, elements, previous)
    {
        clearMenu()
        $(".wtitle").text(title.toString())
        if (previous === true) 
        { 
            $( ".wclose" ).empty();
            $( ".wclose" ).append('<svg class="wicon" xmlns="http://www.w3.org/2000/svg" height="24px" viewBox="0 -960 960 960" width="24px" fill="#e8eaed"><path d="M280-200v-80h284q63 0 109.5-40T720-420q0-60-46.5-100T564-560H312l104 104-56 56-200-200 200-200 56 56-104 104h252q97 0 166.5 63T800-420q0 94-69.5 157T564-200H280Z"/></svg>') 
        } 
        else 
        { 
            $( ".wclose" ).empty();
            $( ".wclose" ).append('<svg class="wicon" xmlns="http://www.w3.org/2000/svg" height="24px" viewBox="0 -960 960 960" width="24px" fill="#e8eaed"><path d="m256-200-56-56 224-224-224-224 56-56 224 224 224-224 56 56-224 224 224 224-56 56-224-224-224 224Z"/></svg>') 
        }
        for (var i = 0; i < elements.length; i++) { 
            createMenuItem(elements[i].label, i+1)
        }
        display(true)
    }

    function clearMenu()
    {
        $(".witems").empty();
    }

    function Action(i)
    {
        $.post('https://weave_menu/Action', JSON.stringify({id: i}));
        return
    }

    function onDrag({movementX, movementY}) {
        let getStyle = window.getComputedStyle(wrapper);
        let left = parseInt(getStyle.left);
        let top = parseInt(getStyle.top);
        wrapper.style.left = `${left + movementX}px`
        wrapper.style.top = `${top + movementY}px`
    }

    document.onkeydown = function (data) {
        if (data.which == 27 || data.which == 8) 
        {
            closeMenu()
            return
        }
    };    

    window.addEventListener('message', function(event) {
        var menuData = event.data;
        //Initial called to show NUI
        if (menuData.type === "openMenu") 
        {
            openMenu(menuData.title || "", menuData.elements, menuData.previous)
        }
        else if (menuData.type === "goBack")
        {
            openMenu(menuData.title || "", menuData.elements, menuData.previous)
        }
        else if (menuData.type === "close")
        {
            display(false)
        }
        else if (menuData.type === "setMenuPosition")
        {
            wrapper.style.left = menuData.x
            wrapper.style.top = menuData.y          
        }
        else if (menuData.type === "flushMenuPosition")
        {
            wrapper.style.left = "100vh"
            wrapper.style.top = "40vh"
        }
    })

    document.addEventListener("click", (e) => {
        if (e.target.className == "wmenu-item")
        {
            Action(parseInt(e.target.id));
        }
        else if (e.target.className == "wclose")
        {
            Action(0);
        }
    })

    document.addEventListener("mouseover", (e) => {
        if (e.target.className == "wmenu-item")
        {
            $.post('https://weave_menu/onMouseOver', JSON.stringify({id: parseInt(e.target.id)}));
        }
    })

    document.addEventListener("mouseout", (e) => {
        if (e.target.className == "wmenu-item")
        {
            $.post('https://weave_menu/onMouseOut', JSON.stringify({id: parseInt(e.target.id)}));
        }
    })

    header.addEventListener("mousedown", ()=>{
        header.addEventListener("mousemove", onDrag);
    })

    document.addEventListener("mouseup", ()=>{
        header.removeEventListener("mousemove", onDrag);
        let getStyle = window.getComputedStyle(wrapper);
        let left = parseInt(getStyle.left);
        let top = parseInt(getStyle.top);
        $.post('https://weave_menu/saveMenuPosition', JSON.stringify({x: getStyle.left, y: getStyle.top}));
    })

})