const screenLink = document.querySelector('.screen')
const buttons = document.querySelectorAll('button[data-view]')
buttons.forEach(button => button.onclick = () => {
  buttons.forEach(item => item.setAttribute('aria-pressed', item === button))
  screenLink.href = button.dataset.view + '.png'
  screenLink.firstChild.src = screenLink.href
  screenLink.firstChild.alt = 'Enlarge the ' + button.textContent + ' view in Lyven Calendar'
})

if ('IntersectionObserver' in window) {
  const reveals = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue
      entry.target.classList.add('arrived')
      reveals.unobserve(entry.target)
    }
  }, { rootMargin: '0px 0px -24px' })
  document.querySelectorAll('#features h2, .cards article, #roadmap, #faq').forEach(el => reveals.observe(el))
}
