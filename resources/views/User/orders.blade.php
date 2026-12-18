{{-- USER > My orders: view orders, return dates (days left) and see the order status.
     API: user.orders.list (read-only: the backend lets only the owner change statuses) --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'nav.myOrders')

@section('content')
<div class="page-header">
  <div><h2 data-i18n="nav.myOrders"></h2><p data-i18n="user.ordersSub"></p></div>
  <a class="btn btn-primary" href="{{ route('user.orders.create') }}">
    <span class="material-symbols-outlined icon-sm">add</span><span data-i18n="nav.newOrder"></span>
  </a>
</div>
@include('partials.orders-table', ['listKey' => 'user.orders.list', 'mode' => 'user'])
@endsection
