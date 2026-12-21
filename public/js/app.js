/* ==========================================================================
   BOOK LENDING DASHBOARD : app.js
   Shared behaviour for every view. No dependencies.

   What lives here
     1. Storage helpers       (localStorage, safe against being blocked)
     2. Language (EN / AR)    (text swap + <html lang dir>, see i18n.js)
     3. Theme (light / dark)  (<html data-theme>)
     4. API helper            (App.request, driven by window.APP_CONFIG)
     5. UI helpers            (toast, badges, book card, bar chart, cart)
     6. Page wiring           (buttons, sidebar, notifications, auth guard)

   The page <head> also runs a tiny inline script (partials/head.blade.php)
   that applies the saved theme and language BEFORE the first paint, so there
   is no flash of the wrong theme.
   ========================================================================== */
(function () {
  'use strict';

  var KEY = { theme: 'bl_theme', lang: 'bl_lang', token: 'bl_token', role: 'bl_role', cart: 'bl_cart', sidebar: 'bl_sidebar' };
  var root = document.documentElement;
  var cfg = window.APP_CONFIG || { baseUrl: '', requireAuth: false, endpoints: {} };

  /* ---------------------------------------------------------------- 1 --- */
  function lsGet(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function lsSet(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* storage blocked */ } }
  function lsDel(k) { try { localStorage.removeItem(k); } catch (e) { /* storage blocked */ } }
  function qs(sel, scope) { return (scope || document).querySelector(sel); }
  function qsa(sel, scope) { return Array.prototype.slice.call((scope || document).querySelectorAll(sel)); }
  function esc(v) {
    return String(v == null ? '' : v).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  /* ---------------------------------------------------------------- 2 --- */
  function lang() { return root.getAttribute('lang') === 'ar' ? 'ar' : 'en'; }

  /** Translate a key. Falls back to English, then to the key itself.
   *  Placeholders: t('x', {n: 3}) replaces "{n}" in the string. */
  function t(key, vars) {
    var all = window.I18N || {};
    var s = (all[lang()] || {})[key];
    if (s == null) s = (all.en || {})[key];
    if (s == null) s = key;
    if (vars) Object.keys(vars).forEach(function (k) { s = s.replace(new RegExp('\\{' + k + '\\}', 'g'), vars[k]); });
    return s;
  }

  /** Apply translations to every [data-i18n*] element inside scope. */
  function translateDom(scope) {
    qsa('[data-i18n]', scope).forEach(function (el) { el.textContent = t(el.getAttribute('data-i18n')); });
    qsa('[data-i18n-placeholder]', scope).forEach(function (el) { el.setAttribute('placeholder', t(el.getAttribute('data-i18n-placeholder'))); });
    qsa('[data-i18n-title]', scope).forEach(function (el) {
      var v = t(el.getAttribute('data-i18n-title'));
      el.setAttribute('title', v); el.setAttribute('aria-label', v);
    });
  }

  function refreshLangUi() {
    var other = lang() === 'ar' ? 'English' : 'العربية';
    qsa('[data-lang-label]').forEach(function (el) { el.textContent = other; });
    var key = document.body && document.body.getAttribute('data-title-key');
    if (key) document.title = t(key) + ' · ' + t('app.name');
  }

  function setLang(l) {
    l = l === 'ar' ? 'ar' : 'en';
    lsSet(KEY.lang, l);
    root.setAttribute('lang', l);
    root.setAttribute('dir', l === 'ar' ? 'rtl' : 'ltr');
    translateDom();
    refreshLangUi();
    /* Views listen to this to re-render JS-built content (tables, cards...) */
    document.dispatchEvent(new CustomEvent('app:langchange', { detail: { lang: l } }));
  }

  /* ---------------------------------------------------------------- 3 --- */
  function theme() { return root.getAttribute('data-theme') === 'dark' ? 'dark' : 'light'; }

  function setTheme(th) {
    th = th === 'dark' ? 'dark' : 'light';
    lsSet(KEY.theme, th);
    root.setAttribute('data-theme', th);
    qsa('[data-theme-icon]').forEach(function (el) { el.textContent = th === 'dark' ? 'light_mode' : 'dark_mode'; });
  }

  /* Sidebar fold (wide screens only; CSS ignores the class on small screens). */
  function syncCollapseIcon() {
    var c = root.classList.contains('sidebar-collapsed');
    qsa('[data-collapse-icon]').forEach(function (el) { el.textContent = c ? 'menu' : 'menu_open'; });
  }
  function setSidebarCollapsed(c) {
    root.classList.toggle('sidebar-collapsed', c);
    lsSet(KEY.sidebar, c ? 'collapsed' : 'expanded');
    syncCollapseIcon();
  }

  /* ---------------------------------------------------------------- 4 --- */
  function toast(msg, type) {
    var stack = qs('#toastStack');
    if (!stack) return;
    var el = document.createElement('div');
    el.className = 'toast' + (type ? ' is-' + type : '');
    el.textContent = msg;
    stack.appendChild(el);
    setTimeout(function () { el.remove(); }, 4500);
  }

  function resolveEndpoint(key) {
    return key.split('.').reduce(function (o, k) { return o && o[k]; }, cfg.endpoints);
  }

  /**
   * Call an endpoint declared in partials/api-config.blade.php.
   *   App.request('owner.orders.list', { query: {status:'shipped'} })
   *   App.request('owner.orders.updateStatus', { params: {id: 5}, body: {status:'shipped'} })
   * Resolves with the parsed JSON, or null when the endpoint is not assigned
   * yet / the request failed (a toast explains why). Never rejects.
   */
  function request(key, opts) {
    opts = opts || {};
    var ep = resolveEndpoint(key);
    if (!ep || !ep.url) {
      console.warn('[API] Endpoint not assigned: ' + key + '  (see partials/api-config.blade.php)');
      toast(t('toast.apiMissing', { key: key }), 'warning');
      return Promise.resolve(null);
    }
    var url = ep.url;
    Object.keys(opts.params || {}).forEach(function (p) { url = url.replace('{' + p + '}', encodeURIComponent(opts.params[p])); });
    url = (cfg.baseUrl || '') + url;
    var query = Object.keys(opts.query || {}).filter(function (k) { var v = opts.query[k]; return v !== '' && v != null; })
      .map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(opts.query[k]); }).join('&');
    if (query) url += (url.indexOf('?') > -1 ? '&' : '?') + query;

    var headers = { 'Accept': 'application/json', 'Accept-Language': lang() };
    var csrf = qs('meta[name="csrf-token"]');
    if (csrf && !/^https?:\/\//i.test(url)) headers['X-CSRF-TOKEN'] = csrf.getAttribute('content');   /* same-origin only */
    var token = lsGet(KEY.token);
    if (token) headers['Authorization'] = 'Bearer ' + token;   /* adjust if the backend uses cookies */
    var init = { method: ep.method || 'GET', headers: headers };
    if (opts.body !== undefined) { headers['Content-Type'] = 'application/json'; init.body = JSON.stringify(opts.body); }

    return fetch(url, init).then(function (res) {
      if (res.status === 401 && cfg.requireAuth) { logout(true); return null; }
      return res.text().then(function (txt) {
        var json = null;
        try { json = txt ? JSON.parse(txt) : {}; } catch (e) { /* non JSON body */ }
        if (!res.ok) {
          toast((json && json.message) || t('toast.error'), 'error');
          return null;
        }
        return json || {};
      });
    }).catch(function () { toast(t('toast.network'), 'error'); return null; });
  }

  /** Normalise list responses: accepts [..], {data:[..]} or {data:{data:[..]}} */
  function rows(res) {
    if (!res) return [];
    if (Array.isArray(res)) return res;
    if (Array.isArray(res.data)) return res.data;
    if (res.data && Array.isArray(res.data.data)) return res.data.data;
    if (Array.isArray(res.orders)) return res.orders;               /* OrderController: { orders: [...] } */
    if (Array.isArray(res.notifications)) return res.notifications; /* { notifications: [...] } */
    return [];
  }
  /** Normalise single-object responses: {..} or {data:{..}} */
  function one(res) { return res ? (res.data && !Array.isArray(res.data) ? res.data : res) : null; }

  /* ---------------------------------------------------------------- 5 --- */
  var STATUS_BADGE = { preparing: 'warning', shipped: 'info', received: 'success', unpaid: 'danger', paid: 'success' };
  function badge(status) {
    return '<span class="badge badge-' + (STATUS_BADGE[status] || '') + '">' + esc(t('status.' + status)) + '</span>';
  }

  function money(v) {
    if (v == null || v === '') return '-';
    return Number(v).toLocaleString(lang() === 'ar' ? 'ar-u-nu-latn' : 'en-US');
  }
  function fmtDate(v) {
    if (!v) return '-';
    var d = new Date(v);
    if (isNaN(d)) return esc(v);
    return d.toLocaleDateString(lang() === 'ar' ? 'ar-u-nu-latn' : 'en-GB', { year: 'numeric', month: 'short', day: 'numeric' });
  }
  function daysLeft(v) {
    if (!v) return null;
    var d = new Date(v); if (isNaN(d)) return null;
    var today = new Date(); today.setHours(0, 0, 0, 0);
    return Math.round((d - today) / 86400000);
  }
  /** Return-date label with colour: "3 days left" / "Overdue 2 d" */
  function dueBadge(v) {
    var n = daysLeft(v);
    if (n === null) return '';
    if (n < 0) return '<span class="badge badge-danger">' + esc(t('common.overdue', { n: Math.abs(n) })) + '</span>';
    return '<span class="badge badge-' + (n <= 2 ? 'warning' : 'primary') + '">' + esc(t('common.daysLeft', { n: n })) + '</span>';
  }

  function emptyRow(cols, icon) {
    return '<tr><td colspan="' + cols + '"><div class="empty"><span class="material-symbols-outlined">' + (icon || 'inbox') +
      '</span><span>' + esc(t('common.noData')) + '</span></div></td></tr>';
  }

  /**
   * Empty state for tables. When there are no rows the whole table (and its
   * horizontal scroll area) is hidden and a normal, non-scrolling message is
   * shown in its place; when rows exist the table comes back.
   *   App.tableEmpty(tbodyEl, rows.length === 0, 'receipt_long')
   */
  function tableEmpty(tbody, isEmpty, icon) {
    var wrap = tbody && tbody.closest('.table-wrap'); if (!wrap) return;
    var slot = wrap.parentNode.querySelector(':scope > .table-empty');
    if (!isEmpty) { wrap.hidden = false; if (slot) slot.remove(); return; }
    wrap.hidden = true;
    if (!slot) { slot = document.createElement('div'); slot.className = 'empty table-empty'; wrap.parentNode.appendChild(slot); }
    slot.innerHTML = '<span class="material-symbols-outlined">' + (icon || 'inbox') + '</span><span>' + esc(t('common.noData')) + '</span>';
  }

  /** Select used to change an order status / payment status. */
  function statusSelect(kind, id, current) {
    /* The backend only allows preparing -> shipped -> received and unpaid -> paid, so only the
       current value and the next allowed one are offered. A finished value is locked. */
    var flow = kind === 'payment' ? ['unpaid', 'paid'] : ['preparing', 'shipped', 'received'];
    var at = Math.max(0, flow.indexOf(current));
    var opts = flow.slice(at, at + 2);
    var locked = opts.length < 2;
    return '<select class="select select-sm" data-' + kind + '-select="' + esc(id) + '"' + (locked ? ' disabled' : '') + '>' + opts.map(function (o) {
      return '<option value="' + o + '"' + (o === current ? ' selected' : '') + '>' + esc(t('status.' + o)) + '</option>';
    }).join('') + '</select>';
  }

  /* Book card used by the browse grid and favourites. `b` = book object. */
  function bookCard(b) {
    var href = (window.APP_ROUTES && window.APP_ROUTES.userBook || '#').replace('__ID__', encodeURIComponent(b.id));
    var cover = b.cover_url ? '<img src="' + esc(b.cover_url) + '" alt="">' : '<span class="material-symbols-outlined icon-lg">menu_book</span>';
    var out = Number(b.quantity) <= 0;
    return '<article class="book-card">' +
      '<div class="book-cover">' + cover +
      '<button type="button" class="btn btn-icon fav-btn' + (b.is_favorite ? ' is-fav' : '') + '" data-fav="' + esc(b.id) + '" data-i18n-title="book.favorite">' +
      '<span class="material-symbols-outlined icon-sm" style="font-variation-settings:\'FILL\' ' + (b.is_favorite ? 1 : 0) + '">favorite</span></button></div>' +
      '<div class="book-info">' +
      '<a class="book-title" href="' + href + '">' + esc(b.name) + '</a>' +
      '<span class="book-meta">' + esc(b.author) + '</span>' +
      ((b.category && b.category.name) ? '<span class="badge badge-primary" style="align-self:flex-start">' + esc(b.category.name) + '</span>' : '') +
      '<div class="book-foot"><span class="price">' + esc(money(b.price)) + '</span>' +
      (out ? '<span class="badge badge-danger">' + esc(t('book.outOfStock')) + '</span>'
        : '<span class="badge badge-success">' + esc(t('book.available', { n: b.quantity })) + '</span>') +
      '</div></div></article>';
  }

  /** Render a bar chart into `el`. data = [{label, value}] */
  function barChart(el, data, accent) {
    if (!el) return;
    if (!data || !data.length) {
      el.innerHTML = '<div class="empty" style="width:100%"><span class="material-symbols-outlined">bar_chart</span>' + esc(t('common.noData')) + '</div>';
      return;
    }
    var max = Math.max.apply(null, data.map(function (d) { return Number(d.value) || 0; })) || 1;
    var cls = 'chart-bar' + (accent ? ' is-accent' : '');
    el.innerHTML = '<div class="chart">' + data.map(function (d) {
      var h = Math.max(2, Math.round(((Number(d.value) || 0) / max) * 100));
      return '<div class="chart-col"><span class="chart-val">' + esc(d.value) + '</span><div class="' + cls + '" style="height:' + h + '%"></div></div>';
    }).join('') + '</div><div class="chart-labels">' + data.map(function (d) { return '<span title="' + esc(d.label) + '">' + esc(d.label) + '</span>'; }).join('') + '</div>';
  }

  /* Order cart (books the borrower added, kept in this browser until the order is sent) */
  var cart = {
    get: function () { try { return JSON.parse(lsGet(KEY.cart) || '[]'); } catch (e) { return []; } },
    set: function (items) { lsSet(KEY.cart, JSON.stringify(items)); },
    add: function (book, returnDate) {
      var items = cart.get().filter(function (i) { return String(i.book_id) !== String(book.id); });
      items.push({ book_id: book.id, name: book.name, author: book.author, return_date: returnDate });
      cart.set(items);
    },
    remove: function (id) { cart.set(cart.get().filter(function (i) { return String(i.book_id) !== String(id); })); },
    clear: function () { lsDel(KEY.cart); }
  };

  /* ---------------------------------------------------------------- 6 --- */
  function logout(silent) {
    var done = function () {
      lsDel(KEY.token); lsDel(KEY.role);
      window.location.href = (window.APP_ROUTES && window.APP_ROUTES.login) || '/login';
    };
    if (silent) return done();
    request('auth.logout', { body: {} }).then(done);   /* signs out locally even if the endpoint is not assigned */
  }

  /** Redirect to the sign-in page unless a session exists for `role`.
   *  Only enforced when APP_CONFIG.requireAuth = true. */
  function guard(role) {
    if (!cfg.requireAuth) return;
    if (!lsGet(KEY.token) || (role && lsGet(KEY.role) !== role)) logout(true);
  }

  /** Marks the notifications that were unread as read on the backend (PUT notifications/{id}/read). */
  function markNotificationsRead() {
    setTimeout(function () {
      (loadNotifications.items || []).filter(function (n) { return !n.read_at && !n.read; }).forEach(function (n) {
        request('notifications.read', { params: { id: n.id }, body: {} });
      });
      var dot = qs('#notifCount'); if (dot) dot.hidden = true;
    }, 1200);
  }

  function loadNotifications() {
    var list = qs('#notifList'); if (!list) return;
    request('notifications.list').then(function (res) {
      var items = rows(res);
      loadNotifications.items = items;
      /* Laravel database notifications: { id, data:{...}, read_at, created_at } */
      items = items.map(function (n) {
        var d = n.data || {};
        return { id: n.id, read: n.read != null ? n.read : !!n.read_at, created_at: n.created_at,
                 title: n.title || d.title || t('nav.notifications'),
                 body: n.body || d.message || d.body || d.text || '' };
      });
      var unread = items.filter(function (n) { return !n.read; }).length;
      var dot = qs('#notifCount');
      if (dot) { dot.textContent = unread; dot.hidden = unread === 0; }
      list.innerHTML = items.length ? items.map(function (n) {
        return '<div class="notif-item' + (n.read ? '' : ' is-unread') + '"><strong>' + esc(n.title) + '</strong><span>' + esc(n.body) + '</span><small>' + fmtDate(n.created_at) + '</small></div>';
      }).join('') : '<div class="empty">' + esc(t('notif.empty')) + '</div>';
      var panel = qs('#notifPanel'); if (panel && !panel.hidden) markNotificationsRead();   /* panel is open: mark as read */
    });
  }

  function wire() {
    document.addEventListener('click', function (e) {
      var btn = e.target.closest('[data-action]');
      if (btn) {
        var a = btn.getAttribute('data-action');
        if (a === 'toggle-lang') setLang(lang() === 'ar' ? 'en' : 'ar');
        else if (a === 'toggle-theme') setTheme(theme() === 'dark' ? 'light' : 'dark');
        else if (a === 'toggle-sidebar') document.body.classList.toggle('sidebar-open');
        else if (a === 'toggle-sidebar-collapse') setSidebarCollapsed(!root.classList.contains('sidebar-collapsed'));
        else if (a === 'logout') logout();
        else if (a === 'toggle-notifications') {
          var p = qs('#notifPanel'); if (p) { p.hidden = !p.hidden; if (!p.hidden) loadNotifications(); }
        }
        return;
      }
      if (e.target.closest('.backdrop')) document.body.classList.remove('sidebar-open');
      if (!e.target.closest('.dropdown')) { var panel = qs('#notifPanel'); if (panel) panel.hidden = true; }
    });
  }

  function init() {
    syncCollapseIcon();
    setTheme(theme());               /* syncs the toggle icon with what head.blade.php applied */
    translateDom();
    refreshLangUi();
    wire();
    var role = document.body.getAttribute('data-role');
    if (role) { guard(role); loadNotifications(); }
  }

  window.App = {
    t: t, lang: lang, setLang: setLang, theme: theme, setTheme: setTheme, translateDom: translateDom,
    request: request, rows: rows, one: one, toast: toast, esc: esc, qs: qs, qsa: qsa,
    badge: badge, money: money, fmtDate: fmtDate, daysLeft: daysLeft, dueBadge: dueBadge,
    emptyRow: emptyRow, tableEmpty: tableEmpty, statusSelect: statusSelect, bookCard: bookCard, barChart: barChart, cart: cart,
    storage: { get: lsGet, set: lsSet, del: lsDel, KEY: KEY }, logout: logout,
    /** Run fn now and again whenever the language changes (for JS-built content). */
    onRender: function (fn) { fn(); document.addEventListener('app:langchange', fn); }
  };

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();
