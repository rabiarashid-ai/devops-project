// NoteFlow App — app.js

const STORAGE_KEY = 'noteflow_notes';

let notes = JSON.parse(localStorage.getItem(STORAGE_KEY) || '[]');

const tagLabels = {
  idea: '💡 Idea',
  task: '✅ Task',
  bug: '🐛 Bug',
  note: '📝 Note'
};

function saveNotes() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(notes));
}

function render() {
  const list = document.getElementById('notesList');
  const empty = document.getElementById('emptyState');
  const count = document.getElementById('noteCount');

  count.textContent = notes.length;
  list.innerHTML = '';

  if (notes.length === 0) {
    empty.classList.remove('hidden');
    return;
  }

  empty.classList.add('hidden');

  notes.slice().reverse().forEach((note, idx) => {
    const realIdx = notes.length - 1 - idx;
    const card = document.createElement('div');
    card.className = 'note-card';
    card.innerHTML = `
      <button class="note-delete" onclick="deleteNote(${realIdx})" title="Delete">✕</button>
      <div class="note-tag">${tagLabels[note.tag] || note.tag}</div>
      <div class="note-title">${escapeHtml(note.title)}</div>
      ${note.body ? `<div class="note-body">${escapeHtml(note.body)}</div>` : ''}
      <div class="note-timestamp">${note.time}</div>
    `;
    list.appendChild(card);
  });
}

function addNote() {
  const title = document.getElementById('noteTitle').value.trim();
  const body = document.getElementById('noteBody').value.trim();
  const tag = document.getElementById('noteTag').value;

  if (!title) {
    document.getElementById('noteTitle').focus();
    shakElement(document.getElementById('noteTitle'));
    return;
  }

  const now = new Date();
  const time = now.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })
    + ' · ' + now.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });

  notes.push({ title, body, tag, time });
  saveNotes();
  render();

  document.getElementById('noteTitle').value = '';
  document.getElementById('noteBody').value = '';
  document.getElementById('charCount').textContent = '0 / 300';
  document.getElementById('noteTitle').focus();
}

function deleteNote(idx) {
  notes.splice(idx, 1);
  saveNotes();
  render();
}

function clearAll() {
  if (notes.length === 0) return;
  if (confirm('Clear all notes?')) {
    notes = [];
    saveNotes();
    render();
  }
}

function escapeHtml(str) {
  return str.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

function shakElement(el) {
  el.style.borderColor = '#f06060';
  el.style.animation = 'none';
  setTimeout(() => {
    el.style.borderColor = '';
  }, 800);
}

// Char counter
document.getElementById('noteBody').addEventListener('input', function() {
  document.getElementById('charCount').textContent = `${this.value.length} / 300`;
});

// Enter to submit
document.getElementById('noteTitle').addEventListener('keydown', function(e) {
  if (e.key === 'Enter') addNote();
});

// Initial render
render();
