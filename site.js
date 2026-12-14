const screenLink = document.querySelector('.screen')
const buttons = document.querySelectorAll('button[data-view]')
buttons.forEach(button => button.onclick = () => {
  buttons.forEach(item => item.setAttribute('aria-pressed', item === button))
  screenLink.href = button.dataset.view + '.png'
  screenLink.firstChild.src = screenLink.href
  screenLink.firstChild.alt = 'Enlarge the ' + button.textContent + ' view in Lyven Calendar'
})
