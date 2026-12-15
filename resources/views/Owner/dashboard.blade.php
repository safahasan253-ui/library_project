{{-- OWNER > Dashboard. API: owner.stats (total_users, total_books, pending_orders, active_loans, unpaid_orders), owner.orders.list --}}
@extends('layouts.app', ['role' => 'owner'])
@section('title_key', 'nav.dashboard')

@section('content')
<div class="page-header">
  <div>
    <h2 data-i18n="owner.dashTitle"></h2>
    <p data-i18n="owner.dashSub"></p>
  </div>
  <a class="btn btn-primary" href="{{ route('owner.books.create') }}">
    <span class="material-symbols-outlined icon-sm">add</span><span data-i18n="nav.addBook"></span>
  </a>
</div>

<div class="grid grid-stats">
  <div class="card stat"><div class="stat-icon"><span class="material-symbols-outlined">group</span></div>
    <div><div class="stat-value" data-stat="total_users">-</div><div class="stat-label" data-i18n="owner.statUsers"></div></div></div>
  <div class="card stat"><div class="stat-icon"><span class="material-symbols-outlined">menu_book</span></div>
    <div><div class="stat-value" data-stat="total_books">-</div><div class="stat-label" data-i18n="owner.statBooks"></div></div></div>
  <div class="card stat"><div class="stat-icon is-warning"><span class="material-symbols-outlined">pending_actions</span></div>
    <div><div class="stat-value" data-stat="pending_orders">-</div><div class="stat-label" data-i18n="owner.statPending"></div></div></div>
  <div class="card stat"><div class="stat-icon is-accent"><span class="material-symbols-outlined">swap_horiz</span></div>
    <div><div class="stat-value" data-stat="active_loans">-</div><div class="stat-label" data-i18n="owner.statLoans"></div></div></div>
  <div class="card stat"><div class="stat-icon is-danger"><span class="material-symbols-outlined">payments</span></div>
    <div><div class="stat-value" data-stat="unpaid_orders">-</div><div class="stat-label" data-i18n="owner.statUnpaid"></div></div></div>
</div>

<div class="card-header" style="padding-inline:0"><h3 data-i18n="owner.recentOrders"></h3>
  <a class="btn btn-ghost btn-sm" href="{{ route('owner.orders') }}"><span data-i18n="common.viewAll"></span><span class="material-symbols-outlined icon-sm icon-flip">arrow_forward</span></a>
</div>
@include('partials.orders-table', ['listKey' => 'owner.orders.list', 'mode' => 'owner', 'limit' => 5])
@endsection

@push('scripts')
<script>
  // API: owner.stats -> { total_users, total_books, pending_orders, active_loans, unpaid_orders }
  App.request('owner.stats').then(function (res) {
    var s = App.one(res); if (!s) return;
    App.qsa('[data-stat]').forEach(function (el) { var v = s[el.getAttribute('data-stat')]; if (v != null) el.textContent = v; });
  });
</script>
@endpush
