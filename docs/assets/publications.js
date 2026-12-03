/* Filter existing HTML so every publication remains available without JavaScript. */
(function () {
  'use strict';
  const library = document.querySelector('.publication-library');
  if (!library) return;
  const search = library.querySelector('#pub-search');
  const year = library.querySelector('#pub-year');
  const kind = library.querySelector('#pub-kind');
  const buttons = [...library.querySelectorAll('.topic-filter')];
  const normalize = value => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase();
  const cards = [...library.querySelectorAll('.pub-card')].map(element => ({
    element, tags: JSON.parse(element.dataset.tags),
    text: normalize(element.querySelector('.pub-card-main').textContent)
  }));
  let topic = '';
  function applyFilters() {
    const words = normalize(search.value.trim()).split(/\s+/).filter(Boolean);
    let visible = 0;
    cards.forEach(card => {
      const match = (!year.value || card.element.dataset.year === year.value)
        && (!kind.value || card.element.dataset.kind === kind.value)
        && (!topic || card.tags.includes(topic))
        && words.every(word => card.text.includes(word));
      card.element.hidden = !match;
      if (match) visible++;
    });
    library.querySelectorAll('.pub-year-group').forEach(group => {
      const count = group.querySelectorAll('.pub-card:not([hidden])').length;
      group.hidden = count === 0;
      group.querySelector('.pub-year-count').textContent = `${count} publication${count === 1 ? '' : 's'}`;
    });
    const proceedings = library.querySelector('.pub-proceedings');
    if (proceedings) proceedings.hidden = !proceedings.querySelector('.pub-card:not([hidden])');
    buttons.forEach(button => button.setAttribute('aria-pressed', String(button.dataset.topic === topic)));
    library.querySelector('#pub-count').textContent = `${visible} of ${cards.length} publications`;
    library.querySelector('#pub-empty').hidden = visible !== 0;
  }
  search.addEventListener('input', applyFilters);
  year.addEventListener('change', applyFilters);
  kind.addEventListener('change', applyFilters);
  buttons.forEach(button => button.addEventListener('click', () => {
    topic = button.dataset.topic;
    applyFilters();
  }));
  library.querySelector('#pub-reset').addEventListener('click', () => {
    search.value = ''; year.value = ''; kind.value = ''; topic = '';
    applyFilters();
    search.focus();
  });
  applyFilters();
  library.querySelector('.pub-tools').hidden = false;
})();
