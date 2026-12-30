(function () {
  var state = {
    showSeconds: false,
    showDate: true,
    use24HourFormat: true
  };

  var timeElement = document.getElementById("time");
  var periodElement = document.getElementById("period");
  var dateElement = document.getElementById("date");
  var menu = document.getElementById("menu");
  var secondsOption = document.getElementById("seconds-option");
  var dateOption = document.getElementById("date-option");
  var formatOption = document.getElementById("format-option");
  var weekdays = ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"];
  var months = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"];

  function addEvent(element, name, handler) {
    if (element.addEventListener) {
      element.addEventListener(name, handler, false);
    } else if (element.attachEvent) {
      element.attachEvent("on" + name, function () {
        handler(window.event);
      });
    } else {
      element["on" + name] = handler;
    }
  }

  function eventTarget(event) {
    return event.target || event.srcElement;
  }

  function twoDigits(value) {
    return value < 10 ? "0" + value : String(value);
  }

  function updateClock() {
    var now = new Date();
    var hours = now.getHours();
    var displayHours = hours;
    var suffix = "";

    if (!state.use24HourFormat) {
      displayHours = hours % 12;
      if (displayHours === 0) displayHours = 12;
      suffix = hours < 12 ? "a. m." : "p. m.";
    }

    var value = twoDigits(displayHours) + ":" + twoDigits(now.getMinutes());
    if (state.showSeconds) value += ":" + twoDigits(now.getSeconds());

    timeElement.innerHTML = value;
    periodElement.innerHTML = suffix;
    dateElement.innerHTML = weekdays[now.getDay()] + ", " + now.getDate() + " de " + months[now.getMonth()];
    dateElement.style.display = state.showDate ? "block" : "none";
    formatOption.setAttribute("aria-checked", state.use24HourFormat ? "true" : "false");
    secondsOption.setAttribute("aria-checked", state.showSeconds ? "true" : "false");
    dateOption.setAttribute("aria-checked", state.showDate ? "true" : "false");
    formatOption.getElementsByTagName("span")[0].innerHTML = state.use24HourFormat ? "✓" : "";
    secondsOption.getElementsByTagName("span")[0].innerHTML = state.showSeconds ? "✓" : "";
    dateOption.getElementsByTagName("span")[0].innerHTML = state.showDate ? "✓" : "";
  }

  function hideMenu() {
    menu.style.display = "none";
    menu.setAttribute("aria-hidden", "true");
  }

  function showMenu(event) {
    var left = event.clientX;
    var top = event.clientY;
    var pageWidth;
    var pageHeight;
    var maxLeft;
    var maxTop;

    menu.style.display = "block";
    pageWidth = document.documentElement.clientWidth || document.body.clientWidth;
    pageHeight = document.documentElement.clientHeight || document.body.clientHeight;
    maxLeft = pageWidth - menu.offsetWidth;
    maxTop = pageHeight - menu.offsetHeight;

    if (left > maxLeft) left = Math.max(0, maxLeft);
    if (top > maxTop) top = Math.max(0, maxTop);

    menu.style.left = left + "px";
    menu.style.top = top + "px";
    menu.setAttribute("aria-hidden", "false");
  }

  addEvent(document, "contextmenu", function (event) {
    if (event.preventDefault) event.preventDefault();
    event.returnValue = false;
    showMenu(event);
  });

  addEvent(document, "click", function (event) {
    var target = eventTarget(event);
    if (target !== secondsOption && target.parentNode !== secondsOption &&
        target !== dateOption && target.parentNode !== dateOption &&
        target !== formatOption && target.parentNode !== formatOption) {
      hideMenu();
    }
  });

  addEvent(secondsOption, "click", function () {
    state.showSeconds = !state.showSeconds;
    updateClock();
  });

  addEvent(dateOption, "click", function () {
    state.showDate = !state.showDate;
    updateClock();
  });

  addEvent(formatOption, "click", function () {
    state.use24HourFormat = !state.use24HourFormat;
    updateClock();
  });

  addEvent(document.getElementById("clock"), "dblclick", function () {
    state.use24HourFormat = !state.use24HourFormat;
    updateClock();
  });

  addEvent(document, "keydown", function (event) {
    if (event.keyCode === 27) hideMenu();
  });

  updateClock();
  window.setInterval(updateClock, 250);
}());
