{{-- OWNER > Users : list the app's borrowers, search, activate / deactivate accounts.
     API: owner.users.list, owner.users.toggle (the backend must add these routes) --}}
@extends('layouts.app', ['role' => 'owner'])
@section('title_key', 'nav.users')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.users"></h2></div></div>

<div class="toolbar">
  <div class="input-icon">
    <span class="material-symbols-outlined">search</span>
    <input class="input" type="search" id="peopleSearch" data-i18n-placeholder="users.search">
  </div>
</div>

<div class="card">
  <div class="table-wrap">
    <table class="table">
      <thead><tr>
        <th data-i18n="common.name"></th>
        <th data-i18n="common.phone"></th>
        <th data-i18n="users.joined"></th>
        <th data-i18n="common.status"></th>
        <th data-i18n="common.actions"></th>
      </tr></thead>
      <tbody id="peopleBody"></tbody>
    </table>
  </div>
</div>
@endsection

@push('scripts')
<script>
  (function () {
    var people = [], timer, seq = 0;   // seq: ignore answers that arrive after a newer search

    function render() {
      var body = document.getElementById('peopleBody');
      App.tableEmpty(body, !people.length, 'group'); if (!people.length) { body.innerHTML = ''; return; }
      body.innerHTML = people.map(function (p) {
        return '<tr><td><strong>' + App.esc(p.name) + '</strong></td>' +
          '<td class="ltr">' + App.esc(p.phone) + '</td>' +
          '<td>' + App.fmtDate(p.created_at) + '</td>' +
          '<td><span class="badge badge-' + (p.active ? 'success' : 'danger') + '">' + App.esc(App.t(p.active ? 'common.active' : 'common.inactive')) + '</span></td>' +
          '<td><button class="btn btn-outline btn-sm" data-toggle="' + App.esc(p.id) + '" data-active="' + (p.active ? 1 : 0) + '">' +
          '<span class="material-symbols-outlined icon-sm">' + (p.active ? 'block' : 'check_circle') + '</span>' +
          '<span>' + App.esc(App.t(p.active ? 'common.deactivate' : 'common.activate')) + '</span></button></td></tr>';
      }).join('');
    }

    function load() {
      var mine = ++seq;
      // API: owner.users.list (query: q)
      App.request('owner.users.list', { query: { q: document.getElementById('peopleSearch').value.trim() } })
        .then(function (res) { if (mine !== seq) return; people = App.rows(res); render(); });
    }

    document.getElementById('peopleBody').addEventListener('click', function (e) {
      var b = e.target.closest('[data-toggle]'); if (!b) return;
      // API: owner.users.toggle  body: { active }
      App.request('owner.users.toggle', { params: { id: b.getAttribute('data-toggle') }, body: { active: b.getAttribute('data-active') !== '1' } })
        .then(function (res) { if (res) { App.toast(App.t('toast.saved'), 'success'); load(); } });
    });
    document.getElementById('peopleSearch').addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(load, 350); });
    document.addEventListener('app:langchange', render);
    render(); load();
  })();
</script>
@endpush
