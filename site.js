const waves = document.querySelector('#waves')
for (let i = 0; i < 50; i++) {
  const path = document.createElementNS('http://www.w3.org/2000/svg', 'path')
  path.setAttribute('d', `M-10 ${75+i*5} C240 ${400-i*5} 300 ${215+i*7} 690 390 S1150 ${-30+i*10} 1450 ${190-i*3}`)
  waves.append(path)
}
const screenLink = document.querySelector('.screen')
const buttons = document.querySelectorAll('button[data-view]')
buttons.forEach(button => button.onclick = () => {
  buttons.forEach(item => item.setAttribute('aria-pressed', item === button))
  screenLink.href = button.dataset.view + '.png'
  screenLink.firstChild.src = screenLink.href
  screenLink.firstChild.alt = button.textContent + ' in Lyven Calendar vergrößern'
})
