{{-- OWNER > Orders: view, change order status (preparing / shipped / received) and payment status (unpaid / paid).
     API: owner.orders.list, owner.orders.updateStatus, owner.orders.updatePayment --}}
@extends('layouts.app', ['role' => 'owner'])
@section('title_key', 'nav.orders')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.orders"></h2><p data-i18n="owner.ordersSub"></p></div></div>
<div class="notice">
  <span class="material-symbols-outlined">info</span>
  <span data-i18n="owner.stockNote"></span>
</div>
@include('partials.orders-table', ['listKey' => 'owner.orders.list', 'mode' => 'owner'])
@endsection
