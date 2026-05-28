// ===== NAVIGATION =====
function showPage(id) {
  document.querySelectorAll('.page-section').forEach(s => s.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  window.scrollTo({ top: 0, behavior: 'smooth' });
  document.querySelectorAll('.nav-links a').forEach(a => {
    a.style.color = a.dataset.page === id ? '#CE1126' : '';
  });
}

// ===== COUNTDOWN =====
function updateCountdown() {
  const target = new Date('2026-06-11T00:00:00');
  const now = new Date();
  const diff = target - now;
  if (diff <= 0) {
    document.getElementById('days').textContent = '00';
    document.getElementById('hours').textContent = '00';
    document.getElementById('mins').textContent = '00';
    document.getElementById('secs').textContent = '00';
    return;
  }
  const d = Math.floor(diff / 86400000);
  const h = Math.floor((diff % 86400000) / 3600000);
  const m = Math.floor((diff % 3600000) / 60000);
  const s = Math.floor((diff % 60000) / 1000);
  document.getElementById('days').textContent = String(d).padStart(2,'0');
  document.getElementById('hours').textContent = String(h).padStart(2,'0');
  document.getElementById('mins').textContent = String(m).padStart(2,'0');
  document.getElementById('secs').textContent = String(s).padStart(2,'0');
}
setInterval(updateCountdown, 1000);
updateCountdown();

// ===== VOTING =====
let votes = { 'يزن النعيمات': 142, 'معز أبو عرقوب': 98, 'أحمد حيدوس': 87, 'نادر أبو هاشم': 63, 'باسم منطش': 55, 'صالح الخواص': 71 };
let myVote = null;

function renderVotes() {
  const container = document.getElementById('vote-container');
  if (!container) return;
  const players = [
    { name: 'يزن النعيمات', emoji: '⚽', pos: 'مهاجم' },
    { name: 'معز أبو عرقوب', emoji: '🏃', pos: 'مهاجم' },
    { name: 'أحمد حيدوس', emoji: '🦅', pos: 'وسط' },
    { name: 'نادر أبو هاشم', emoji: '🛡️', pos: 'مدافع' },
    { name: 'باسم منطش', emoji: '🧤', pos: 'حارس' },
    { name: 'صالح الخواص', emoji: '⚡', pos: 'وسط' }
  ];
  container.innerHTML = players.map(p => `
    <button class="vote-btn ${myVote === p.name ? 'active' : ''}" onclick="castVote('${p.name}')">
      <div class="vote-emoji">${p.emoji}</div>
      <div class="vote-name">${p.name}</div>
      <div style="font-size:0.65rem;color:rgba(255,255,255,0.4);margin:2px 0">${p.pos}</div>
      <div class="vote-count">${votes[p.name] || 0} صوت</div>
    </button>
  `).join('');
}

function castVote(name) {
  if (myVote === name) return;
  if (myVote) votes[myVote]--;
  myVote = name;
  votes[name] = (votes[name] || 0) + 1;
  renderVotes();
  showToast('🗳️ تم تسجيل صوتك لـ ' + name + '!');
}

// ===== PREDICTION =====
function submitPrediction(e) {
  e.preventDefault();
  const name = document.getElementById('fan-name').value;
  const city = document.getElementById('fan-city').value;
  const score = document.getElementById('fan-score').value;
  if (!name || !city || !score) { showToast('⚠️ يرجى ملء جميع الحقول'); return; }
  showToast(`🇯🇴 شكراً ${name}! توقعك "${score}" تم تسجيله!`);
  e.target.reset();
}

// ===== TOAST =====
function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.classList.add('show');
  setTimeout(() => t.classList.remove('show'), 3000);
}

// Init on load
document.addEventListener('DOMContentLoaded', () => {
  showPage('home');
  renderVotes();
});
