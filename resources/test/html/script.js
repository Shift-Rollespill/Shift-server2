window.addEventListener("message", function (event) {
  if (event.data.type === "openReportUI") {
    document.body.style.display = "flex";
  }
});

document.getElementById("submit").addEventListener("click", function () {
  const reason = document.getElementById("reason").value;
  const timeplace = document.getElementById("timeplace").value;
  const fullname = document.getElementById("fullname").value;
  const phone = document.getElementById("phone").value;

  fetch(`https://${GetParentResourceName()}/submitReport`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ reason, timeplace, fullname, phone })
  });
});

document.getElementById("close").addEventListener("click", function () {
  fetch(`https://${GetParentResourceName()}/closeUI`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: "{}"
  });
  document.body.style.display = "none";
});

// Skjul som standard
document.body.style.display = "none";
