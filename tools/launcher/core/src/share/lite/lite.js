(() => {
  'use strict';

  // Move any ?t= token out of the address bar once the server set the HttpOnly cookie
  if (location.search.includes('t=')) {
    const u = new URL(location.href);
    u.searchParams.delete('t');
    history.replaceState(null, '', u.pathname + (u.search || ''));
  }

  const $ = (id) => document.getElementById(id);
  const root = $('root');
  const metricsEl = $('metrics');
  const modal = $('modal');
  const mImg = $('m-img');

  let phones = [];
  let filter = 'running';
  let view = 'grid';
  let query = '';
  let pollMs = 3000;
  let timer = null;
  let modalTimer = null;
  let modalId = null;

  // Per-(id,width) ETag + objectURL cache so unchanged frames return 304 (zero encode, zero repaint)
  const thumbCache = new Map();
  const visible = new Set();
  const obs = new IntersectionObserver((entries) => {
    for (const e of entries) {
      const id = e.target.dataset.id;
      if (!id) continue;
      if (e.isIntersecting) {
        visible.add(id);
        fetchThumb(id, 220, e.target);
      } else {
        visible.delete(id);
      }
    }
  }, { rootMargin: '120px' });

  async function api(path, opts) {
    const r = await fetch(path, opts);
    if (!r.ok) throw new Error(`${r.status}`);
    return r.json();
  }

  async function post(path) {
    try {
      await fetch(path, { method: 'POST', headers: { 'X-X86sim': '1' } });
      setTimeout(tick, 400);
    } catch (_) {}
  }

  async function fetchThumb(id, width, imgEl) {
    if (document.hidden || !imgEl) return;
    const key = `${id}:${width}`;
    const prev = thumbCache.get(key);
    const headers = prev && prev.etag ? { 'If-None-Match': prev.etag } : {};
    try {
      const r = await fetch(`/api/phones/${encodeURIComponent(id)}/thumb.jpg?w=${width}`, { headers, cache: 'no-store' });
      if (r.status === 304) {
        if (prev && prev.url && imgEl.src !== prev.url) imgEl.src = prev.url;
        return;
      }
      if (r.status === 200) {
        const blob = await r.blob();
        const url = URL.createObjectURL(blob);
        const etag = r.headers.get('etag') || '';
        if (prev && prev.url) URL.revokeObjectURL(prev.url);
        thumbCache.set(key, { etag, url });
        imgEl.src = url;
      }
    } catch (_) {}
  }

  function badgeOf(p) {
    if (p.state === 'off') return ['off', 'b-off'];
    if (p.paused) return ['paused', 'b-run'];
    if (p.home) return ['ready', 'b-home'];
    return [p.state || 'booting', 'b-run'];
  }

  function filtered() {
    const q = query.trim().toLowerCase();
    return phones.filter((p) => {
      const on = p.state !== 'off';
      if (filter === 'running' && !on) return false;
      if (filter === 'off' && on) return false;
      if (filter === 'leased' && !p.hold) return false;
      if (!q) return true;
      const hay = `${p.name} ${p.id} ${p.model} ${p.os} ${p.hold ? p.hold.holder : ''}`.toLowerCase();
      return hay.includes(q);
    });
  }

  function updateCounts() {
    let run = 0, leased = 0, off = 0;
    for (const p of phones) {
      if (p.state === 'off') off++; else run++;
      if (p.hold) leased++;
    }
    $('c-running').textContent = run;
    $('c-leased').textContent = leased;
    $('c-off').textContent = off;
    $('c-all').textContent = phones.length;
  }

  function renderMetrics(lim) {
    const st = lim && (lim.status || lim);
    if (!st || !st.usage) return;
    const u = st.usage;
    const l = st.limits || {};
    metricsEl.textContent = '';
    const items = [];
    if (u.devices != null) {
      const cap = l.max_devices ? `/${l.max_devices}` : '';
      items.push(['Devices', `${u.devices}${cap}`]);
    }
    if (u.mem_available_mb != null) items.push(['Free RAM', `${(u.mem_available_mb / 1024).toFixed(1)} GB`]);
    if (u.load1 != null) {
      const cap = l.max_load ? `/${Math.round(l.max_load)}` : '';
      items.push(['Load', `${Number(u.load1).toFixed(1)}${cap}`]);
    }
    if (Array.isArray(u.gpu_helpers) && u.gpu_helpers[0] && u.gpu_helpers[0].indices) {
      const idx = u.gpu_helpers[0].indices;
      items.push(['GPU', `S ${idx.sampler_used}/${idx.sampler_max} · T ${idx.texture_used}`]);
    }
    if (Array.isArray(st.waiting) && st.waiting.length > 0) items.push(['Queue', `${st.waiting.length}`]);
    if (st.can_boot === false) items.push(['Boot', 'paused']);
    for (const [k, v] of items) {
      const el = document.createElement('span');
      el.className = 'metric';
      el.textContent = `${k}: `;
      const b = document.createElement('b');
      b.textContent = v;
      el.appendChild(b);
      metricsEl.appendChild(el);
    }
  }

  function makeBtn(label, onClick) {
    const b = document.createElement('button');
    b.type = 'button';
    b.textContent = label;
    b.addEventListener('click', (ev) => { ev.stopPropagation(); onClick(); });
    return b;
  }

  function renderGrid(list) {
    root.className = 'grid';
    obs.disconnect();
    visible.clear();
    root.textContent = '';
    if (!list.length) {
      const e = document.createElement('div');
      e.className = 'empty';
      e.textContent = 'No devices match this filter.';
      root.appendChild(e);
      return;
    }
    for (const p of list) {
      const card = document.createElement('article');
      card.className = 'card';

      const head = document.createElement('div');
      head.className = 'card-head';
      const nm = document.createElement('span');
      nm.className = 'name';
      nm.textContent = p.name;
      nm.title = p.id;
      const [bt, bc] = badgeOf(p);
      const badge = document.createElement('span');
      badge.className = `badge ${bc}`;
      badge.textContent = bt;
      head.append(nm, badge);

      const sub = document.createElement('div');
      sub.className = 'sub';
      sub.textContent = `${p.model} · ${p.os}`;

      card.append(head, sub);

      if (p.hold && p.hold.holder) {
        const h = document.createElement('div');
        h.className = 'hold';
        h.textContent = `● ${p.hold.holder}`;
        h.title = `${p.hold.state || ''}: ${p.hold.holder}`;
        card.appendChild(h);
      }

      const tw = document.createElement('div');
      tw.className = 'thumb-wrap';
      if (p.state !== 'off') {
        const img = document.createElement('img');
        img.dataset.id = p.id;
        img.alt = p.name;
        const cached = thumbCache.get(`${p.id}:220`);
        if (cached && cached.url) img.src = cached.url;
        tw.appendChild(img);
        tw.addEventListener('click', () => openModal(p));
        obs.observe(img);
      } else {
        const sp = document.createElement('span');
        sp.className = 'thumb-empty';
        sp.textContent = 'Off';
        tw.appendChild(sp);
      }
      card.appendChild(tw);

      const foot = document.createElement('div');
      foot.className = 'card-foot';
      const stat = document.createElement('span');
      stat.textContent = p.state !== 'off'
        ? `${Math.round(p.memory_mb || 0)} MB${p.cpu_pct != null ? ` · ${Math.round(p.cpu_pct)}%` : ''}`
        : '—';
      const acts = document.createElement('div');
      acts.className = 'acts';
      if (p.state === 'off') {
        acts.appendChild(makeBtn('Start', () => post(`/api/phones/${encodeURIComponent(p.id)}/start`)));
      } else {
        acts.appendChild(makeBtn('↻', () => post(`/api/phones/${encodeURIComponent(p.id)}/restart`)));
        acts.appendChild(makeBtn('Stop', () => post(`/api/phones/${encodeURIComponent(p.id)}/stop`)));
      }
      foot.append(stat, acts);
      card.appendChild(foot);
      root.appendChild(card);
    }
  }

  function renderTable(list) {
    root.className = 'table-wrap';
    obs.disconnect();
    visible.clear();
    root.textContent = '';
    if (!list.length) {
      const e = document.createElement('div');
      e.className = 'empty';
      e.textContent = 'No devices match this filter.';
      root.appendChild(e);
      return;
    }
    const tbl = document.createElement('table');
    const thead = document.createElement('thead');
    const hr = document.createElement('tr');
    for (const h of ['Device', 'State', 'Model', 'OS', 'RAM', 'CPU', 'Holder', 'Actions']) {
      const th = document.createElement('th');
      th.textContent = h;
      hr.appendChild(th);
    }
    thead.appendChild(hr);
    const tb = document.createElement('tbody');
    for (const p of list) {
      const tr = document.createElement('tr');
      const [bt, bc] = badgeOf(p);
      const tdName = document.createElement('td');
      tdName.textContent = p.name;
      const tdState = document.createElement('td');
      const b = document.createElement('span');
      b.className = `badge ${bc}`;
      b.textContent = bt;
      tdState.appendChild(b);
      const tdModel = document.createElement('td'); tdModel.textContent = p.model;
      const tdOs = document.createElement('td'); tdOs.textContent = p.os;
      const tdRam = document.createElement('td'); tdRam.textContent = p.state !== 'off' ? `${Math.round(p.memory_mb || 0)} MB` : '—';
      const tdCpu = document.createElement('td'); tdCpu.textContent = p.cpu_pct != null && p.state !== 'off' ? `${Math.round(p.cpu_pct)}%` : '—';
      const tdHold = document.createElement('td'); tdHold.textContent = p.hold ? p.hold.holder : '—';
      const tdAct = document.createElement('td');
      const acts = document.createElement('div');
      acts.className = 'acts';
      if (p.state === 'off') {
        acts.appendChild(makeBtn('Start', () => post(`/api/phones/${encodeURIComponent(p.id)}/start`)));
      } else {
        acts.appendChild(makeBtn('View', () => openModal(p)));
        acts.appendChild(makeBtn('Restart', () => post(`/api/phones/${encodeURIComponent(p.id)}/restart`)));
        acts.appendChild(makeBtn('Stop', () => post(`/api/phones/${encodeURIComponent(p.id)}/stop`)));
      }
      tdAct.appendChild(acts);
      tr.append(tdName, tdState, tdModel, tdOs, tdRam, tdCpu, tdHold, tdAct);
      tb.appendChild(tr);
    }
    tbl.append(thead, tb);
    root.appendChild(tbl);
  }

  function render() {
    updateCounts();
    const list = filtered();
    if (view === 'table') renderTable(list); else renderGrid(list);
  }

  function refreshVisibleThumbs() {
    if (document.hidden || view !== 'grid') return;
    for (const img of root.querySelectorAll('img[data-id]')) {
      if (visible.has(img.dataset.id)) fetchThumb(img.dataset.id, 220, img);
    }
  }

  function openModal(p) {
    modalId = p.id;
    $('m-title').textContent = p.name;
    $('m-meta').textContent = ` · ${p.model} · ${p.os}`;
    const ma = $('m-actions');
    ma.textContent = '';
    const dl = document.createElement('a');
    dl.className = 'link';
    dl.href = `/api/phones/${encodeURIComponent(p.id)}/screenshot.png`;
    dl.textContent = 'PNG ↓';
    const full = document.createElement('a');
    full.className = 'link';
    full.href = `/?phone=${encodeURIComponent(p.id)}`;
    full.textContent = 'Interactive ↗';
    ma.append(
      dl,
      full,
      makeBtn('Restart', () => post(`/api/phones/${encodeURIComponent(p.id)}/restart`)),
      makeBtn('Stop', () => { post(`/api/phones/${encodeURIComponent(p.id)}/stop`); closeModal(); }),
      makeBtn('✕', closeModal)
    );
    modal.classList.remove('hidden');
    fetchThumb(p.id, 480, mImg);
    clearInterval(modalTimer);
    modalTimer = setInterval(() => {
      if (modalId && !document.hidden) fetchThumb(modalId, 480, mImg);
    }, 1000);
  }

  function closeModal() {
    modalId = null;
    clearInterval(modalTimer);
    modalTimer = null;
    modal.classList.add('hidden');
    mImg.removeAttribute('src');
  }

  modal.addEventListener('click', (e) => { if (e.target === modal) closeModal(); });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && modalId) closeModal(); });

  let lastSig = '';
  async function tick() {
    if (document.hidden) return;
    try {
      const [ps, lim] = await Promise.all([
        api('/api/phones'),
        api('/api/limits').catch(() => null),
      ]);
      phones = Array.isArray(ps) ? ps : (ps && Array.isArray(ps.phones) ? ps.phones : []);
      renderMetrics(lim);
      const sig = phones.map((p) => `${p.id}:${p.state}:${p.home}:${p.paused}:${Math.round(p.memory_mb || 0)}:${p.hold ? p.hold.holder : ''}`).join('|');
      if (sig !== lastSig) {
        lastSig = sig;
        render();
      } else {
        refreshVisibleThumbs();
      }
    } catch (_) {}
  }

  function schedule() {
    clearInterval(timer);
    timer = null;
    if (pollMs > 0 && !document.hidden) {
      timer = setInterval(tick, pollMs);
    }
  }

  $('filters').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-f]');
    if (!b) return;
    filter = b.dataset.f;
    for (const x of $('filters').querySelectorAll('button')) x.classList.toggle('on', x === b);
    render();
  });

  $('views').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-v]');
    if (!b) return;
    view = b.dataset.v;
    for (const x of $('views').querySelectorAll('button')) x.classList.toggle('on', x === b);
    render();
  });

  $('q').addEventListener('input', (e) => { query = e.target.value; render(); });
  $('poll').addEventListener('change', (e) => { pollMs = Number(e.target.value) || 0; schedule(); });
  $('refresh').addEventListener('click', () => { lastSig = ''; tick(); });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) {
      clearInterval(timer);
      timer = null;
    } else {
      tick();
      schedule();
    }
  });

  tick();
  schedule();
})();
