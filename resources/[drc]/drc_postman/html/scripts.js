window.addEventListener('message', function(event) {
    if (event.data.action === "showSquare") {
        const rectangle = document.querySelector('.blue-bordered-rectangle');
        rectangle.style.display = 'block';
        setTimeout(() => {
            rectangle.classList.add('blue-bordered-rectangle-visible');
        }, 1000);
    }
});

document.getElementById("closeButton").addEventListener("click", function() {
    const rectangle = document.querySelector('.blue-bordered-rectangle');
    rectangle.classList.remove('blue-bordered-rectangle-visible');
    rectangle.style.animation = 'fadeOut 1s ease-in-out';

    setTimeout(() => {
        rectangle.style.animation = 'slideInFromTop 1s ease-in-out forwards';
        rectangle.style.opacity = '1';
        rectangle.style.display = 'none';
        fetch('http://drc_postman/exit', { method: 'POST' });
    }, 1000);  
    fetch('http://drc_postman/closeButtonClicked', { method: 'POST' });
});
