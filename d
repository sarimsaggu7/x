<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Simple Image Viewer</title>
  <style>
    :root {
      --bg: #0b0f14;
      --card: #111723;
      --muted: #9fb3c8;
      --text: #e6edf3;
      --accent: #2dd4bf;
      --accent-2: #60a5fa;
      --ring: rgba(45, 212, 191, 0.35);
    }
    * { box-sizing: border-box; }
    body {
      margin: 0; font-family: ui-sans-serif, system-ui, -apple-system, Segoe UI, Roboto, "Helvetica Neue", Arial, "Noto Sans", "Apple Color Emoji", "Segoe UI Emoji";
      color: var(--text); background: radial-gradient(1200px 600px at 10% -10%, rgba(96,165,250,0.12), transparent 70%),
                              radial-gradient(1000px 500px at 110% 10%, rgba(45,212,191,0.10), transparent 70%), var(--bg);
      min-height: 100vh;
    }
    header {
      padding: 28px 20px; display: flex; align-items: center; justify-content: space-between; gap: 16px;
    }
    .brand { font-weight: 800; letter-spacing: 0.3px; font-size: 20px; }
    .wrap { max-width: 1100px; margin: 0 auto; padding: 0 16px 40px; }

    .panel {
      background: linear-gradient(180deg, rgba(255,255,255,0.02), rgba(255,255,255,0));
      border: 1px solid rgba(148, 163, 184, 0.15);
      outline: 1px solid rgba(148, 163, 184, 0.08);
      border-radius: 18px;
      padding: 18px;
      box-shadow: 0 10px 30px rgba(2,6,23,0.45);
    }

    .controls { display: grid; grid-template-columns: 1fr auto auto; gap: 10px; align-items: center; }
    .controls input[type="url"] {
      appearance: none;
      width: 100%; padding: 12px 14px; border-radius: 12px; border: 1px solid rgba(148,163,184,0.25);
      background: #0d131d; color: var(--text); outline: none; transition: box-shadow .2s ease, border-color .2s ease;
    }
    .controls input[type="url"]:focus { box-shadow: 0 0 0 6px var(--ring); border-color: var(--accent); }

    button {
      padding: 12px 14px; border-radius: 12px; border: 1px solid rgba(148,163,184,0.25); background: #0d131d;
      color: var(--text); cursor: pointer; font-weight: 600; letter-spacing: .2px; transition: transform .05s ease, border-color .2s, box-shadow .2s;
    }
    button:hover { border-color: rgba(148,163,184,0.45); }
    button:active { transform: translateY(1px); }
    .btn-primary { background: linear-gradient(180deg, rgba(45,212,191,0.18), rgba(45,212,191,0.12)); border-color: rgba(45,212,191,0.55); }
    .btn-clear { background: linear-gradient(180deg, rgba(96,165,250,0.18), rgba(96,165,250,0.12)); border-color: rgba(96,165,250,0.55); }

    .dropzone {
      margin-top: 14px; border: 2px dashed rgba(148,163,184,0.25); border-radius: 18px; padding: 24px; text-align: center; color: var(--muted);
    }
    .dropzone.dragover { border-color: var(--accent); background: rgba(45,212,191,0.06); color: var(--text); }

    .grid { margin-top: 18px; display: grid; grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 12px; }
    figure { margin: 0; display: flex; flex-direction: column; gap: 8px; background: var(--card); border-radius: 16px; overflow: hidden; border: 1px solid rgba(148,163,184,0.15); }
    figure img { width: 100%; aspect-ratio: 1 / 1; object-fit: cover; display: block; }
    figcaption { padding: 8px 10px 12px; font-size: 12px; color: var(--muted); display: flex; align-items: center; justify-content: space-between; gap: 8px; }
    .small { font-size: 12px; color: var(--muted); }

    .footer { margin-top: 26px; text-align: center; color: var(--muted); font-size: 13px; }
    .kbd { font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace; font-size: 11px; background: #0d131d; border: 1px solid rgba(148,163,184,0.25); padding: 2px 6px; border-radius: 6px; }
  </style>
</head>
<body>
  <header class="wrap">
    <div class="brand">Simple Image Viewer</div>
  </header>

  <main class="wrap">
    <section class="panel">
      <div class="controls">
        <input id="imageUrl" type="url" placeholder="Paste an image URL (e.g., https://.../image.jpg)" />
        <button class="btn-primary" id="addUrlBtn" title="Add image from URL">Add URL</button>
        <button class="btn-clear" id="clearBtn" title="Remove all images">Clear</button>
      </div>
      <div id="dropzone" class="dropzone" tabindex="0" aria-label="Drop images here">
        Drag & drop images here, or click to select files
        <div class="small">Tip: You can also paste an image (use <span class="kbd">Ctrl/⌘+V</span>)</div>
        <input id="fileInput" type="file" accept="image/*" multiple hidden />
      </div>
      <div id="grid" class="grid" aria-live="polite"></div>
      <div class="footer">No data leaves this page. Everything runs locally in your browser.</div>
    </section>
  </main>

  <script>
    const grid = document.getElementById('grid');
    const addUrlBtn = document.getElementById('addUrlBtn');
    const clearBtn = document.getElementById('clearBtn');
    const imageUrl = document.getElementById('imageUrl');
    const dropzone = document.getElementById('dropzone');
    const fileInput = document.getElementById('fileInput');

    function addImage(src, label = '') {
      const fig = document.createElement('figure');
      const img = document.createElement('img');
      img.loading = 'lazy';
      img.src = src;
      img.alt = label || 'image';
      const cap = document.createElement('figcaption');
      cap.innerHTML = `<span>${label || 'Image'}</span>`;

      const removeBtn = document.createElement('button');
      removeBtn.textContent = 'Remove';
      removeBtn.style.padding = '6px 10px';
      removeBtn.style.borderRadius = '8px';
      removeBtn.style.border = '1px solid rgba(148,163,184,0.25)';
      removeBtn.style.background = '#0d131d';
      removeBtn.style.color = 'inherit';
      removeBtn.style.cursor = 'pointer';
      removeBtn.addEventListener('click', () => fig.remove());

      cap.appendChild(removeBtn);
      fig.appendChild(img);
      fig.appendChild(cap);
      grid.prepend(fig);
    }

    addUrlBtn.addEventListener('click', () => {
      const url = imageUrl.value.trim();
      if (!url) return;
      addImage(url, 'From URL');
      imageUrl.value = '';
    });

    clearBtn.addEventListener('click', () => {
      grid.innerHTML = '';
    });

    // Drag & drop
    ['dragenter', 'dragover'].forEach(evt => {
      dropzone.addEventListener(evt, e => { e.preventDefault(); e.stopPropagation(); dropzone.classList.add('dragover'); });
    });
    ;['dragleave', 'drop'].forEach(evt => {
      dropzone.addEventListener(evt, e => { e.preventDefault(); e.stopPropagation(); dropzone.classList.remove('dragover'); });
    });
    dropzone.addEventListener('drop', e => {
      const files = Array.from(e.dataTransfer.files || []);
      handleFiles(files);
    });
    dropzone.addEventListener('click', () => fileInput.click());

    fileInput.addEventListener('change', () => {
      handleFiles(Array.from(fileInput.files || []));
      fileInput.value = '';
    });

    function handleFiles(files) {
      files.filter(f => f.type.startsWith('image/')).forEach(f => {
        const reader = new FileReader();
        reader.onload = () => addImage(reader.result, f.name);
        reader.readAsDataURL(f);
      });
    }

    // Paste support
    window.addEventListener('paste', e => {
      const items = Array.from(e.clipboardData?.items || []);
      items.forEach(item => {
        if (item.type.startsWith('image/')) {
          const file = item.getAsFile();
          const reader = new FileReader();
          reader.onload = () => addImage(reader.result, 'Pasted');
          reader.readAsDataURL(file);
        }
      });
    });
  </script>
</body>
</html>
