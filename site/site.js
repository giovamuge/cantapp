// The opening notebook: plays once when it is seen, again when touched.
const opening = document.querySelector('.opening');
const video = opening.querySelector('video');
const dark = matchMedia('(prefers-color-scheme: dark)');
const still = matchMedia('(prefers-reduced-motion: reduce)');
const dress = () => {
  const theme = dark.matches ? 'dark' : 'light';
  video.poster = video.dataset.poster.replace('*', theme);
  video.src = video.dataset.src.replace('*', theme);
};
dress();
dark.addEventListener('change', dress);
const play = () => { video.currentTime = 0; video.play().catch(() => {}); };
opening.addEventListener('click', play);
new IntersectionObserver((entries, seen) => {
  if (!entries[0].isIntersecting) return;
  seen.disconnect();
  if (!still.matches) setTimeout(play, 900);
}, { threshold: 0.6 }).observe(video);

// The song to try: the same names as the app (packages/song_format/lib/src/chord.dart).
const names = {
  english: [['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'], ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B']],
  italian: [['Do', 'Do#', 'Re', 'Re#', 'Mi', 'Fa', 'Fa#', 'Sol', 'Sol#', 'La', 'La#', 'Si'], ['Do', 'Reb', 'Re', 'Mib', 'Mi', 'Fa', 'Solb', 'Sol', 'Lab', 'La', 'Sib', 'Si']],
};
const withFlats = new Set([5, 10, 3, 8, 1]);
const demo = document.querySelector('.demo');
const song = demo.querySelector('.song');
const chords = [...song.querySelectorAll('[data-chord]')].map((el) => {
  const [, root, minor] = el.dataset.chord.match(/^([A-G])(m?)$/);
  return { el, root: names.english[0].indexOf(root), minor };
});
let key = 0;
let notation = demo.dataset.notation;
const show = () => {
  const list = names[notation][withFlats.has(key) ? 1 : 0];
  for (const { el, root, minor } of chords) {
    el.dataset.chord = list[(root + key) % 12] + (minor && (notation === 'italian' ? '-' : 'm'));
  }
  demo.querySelector('output').value = demo.dataset.key.replace('*', list[key]);
  demo.querySelector('[data-do="notation"]').textContent = notation === 'italian' ? 'C D E' : 'Do Re Mi';
};
const actions = {
  down: () => { key = (key + 11) % 12; },
  up: () => { key = (key + 1) % 12; },
  notation: () => { notation = notation === 'italian' ? 'english' : 'italian'; },
  chords: (button) => button.setAttribute('aria-pressed', song.classList.toggle('no-chords')),
};
demo.addEventListener('click', ({ target }) => {
  const button = target.closest('[data-do]');
  if (!button) return;
  actions[button.dataset.do](button);
  show();
});
demo.querySelector('.controls').hidden = false;
show();
