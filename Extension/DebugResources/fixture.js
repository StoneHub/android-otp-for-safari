document.querySelector("#start").addEventListener("click", () => {
  document.querySelector("#start").disabled = true;
  document.querySelector("#progress").textContent = "Armed. Switch to another tab now.";
  setTimeout(() => {
    const message = document.createElement("p");
    message.className = "text-msg";
    message.textContent = "ExampleID: If someone asks for your code, STOP; it's a SCAM. We will never contact you for this code. Only enter it online at login. Your code is: 735204.";
    document.querySelector("#messages").append(message);
    document.querySelector("#progress").textContent = "Synthetic message arrived. Receipt below contains no code or message text.";
  }, 8000);
});
