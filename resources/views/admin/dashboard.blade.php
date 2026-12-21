{{-- ADMIN > Dashboard : platform overview. API: admin.stats, admin.orders.list --}}
@extends('layouts.app', ['role' => 'admin'])
@section('title_key', 'nav.dashboard')

@section('content')
<div class="page-header">
  <div>
    <h2 data-i18n="admin.dashTitle"></h2>
    <p data-i18n="admin.dashSub"></p>
  </div>
</div>

<div class="grid grid-stats">
  <div class="card stat"><div class="stat-icon"><span class="material-symbols-outlined">group</span></div>
    <div><div class="stat-value" data-stat="users">-</div><div class="stat-label" data-i18n="admin.statUsers"></div></div></div>
  <div class="card stat"><div class="stat-icon is-accent"><span class="material-symbols-outlined">storefront</span></div>
    <div><div class="stat-value" data-stat="owners">-</div><div class="stat-label" data-i18n="admin.statOwners"></div></div></div>
  <div class="card stat"><div class="stat-icon is-warning"><span class="material-symbols-outlined">menu_book</span></div>
    <div><div class="stat-value" data-stat="books">-</div><div class="stat-label" data-i18n="admin.statBooks"></div></div></div>
  <div class="card stat"><div class="stat-icon is-danger"><span class="material-symbols-outlined">receipt_long</span></div>
    <div><div class="stat-value" data-stat="orders">-</div><div class="stat-label" data-i18n="admin.statOrders"></div></div></div>
</div>

<div class="card-header" style="padding-inline:0"><h3 data-i18n="admin.recentOrders"></h3>
  <a class="btn btn-ghost btn-sm" href="{{ route('admin.orders') }}"><span data-i18n="common.viewAll"></span><span class="material-symbols-outlined icon-sm icon-flip">arrow_forward</span></a>
</div>
@include('partials.orders-table', ['listKey' => 'admin.orders.list', 'mode' => 'admin', 'limit' => 5])
@endsection

@push('scripts')
<script>
  // API: admin.stats  -> { users, owners, books, orders }
  App.request('admin.stats').then(function (res) {
    var s = App.one(res); if (!s) return;
    App.qsa('[data-stat]').forEach(function (el) { var v = s[el.getAttribute('data-stat')]; if (v != null) el.textContent = v; });
  });
</script>
@endpush
