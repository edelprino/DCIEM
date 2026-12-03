// Keep the Markdown tables semantic while giving wide data keyboard-accessible scrolling.
const content = document.querySelector('.main-content');
content.querySelectorAll('table').forEach((table, index) => {
  const wrapper = document.createElement('div');
  wrapper.className = 'table-scroll';
  wrapper.tabIndex = 0;
  wrapper.setAttribute('role', 'region');
  wrapper.setAttribute('aria-label', `Data table ${index + 1}`);
  table.before(wrapper);
  wrapper.append(table);
});
content.querySelectorAll('pre').forEach(block => { block.tabIndex = 0; });

const links = [...document.querySelectorAll('.contents a')];
const sections = links.map(link => document.getElementById(link.hash.slice(1)));
let scheduled = false;
function updateCurrentSection() {
  let current = 0;
  sections.forEach((section, index) => {
    if (section && section.getBoundingClientRect().top <= 120) current = index;
  });
  links.forEach((link, index) => {
    if (index === current) link.setAttribute('aria-current', 'location');
    else link.removeAttribute('aria-current');
  });
  scheduled = false;
}
window.addEventListener('scroll', () => {
  if (!scheduled) {
    scheduled = true;
    requestAnimationFrame(updateCurrentSection);
  }
}, { passive: true });
window.addEventListener('resize', updateCurrentSection);
updateCurrentSection();
