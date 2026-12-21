{{-- ADMIN > All orders (read only). API: admin.orders.list --}}
@extends('layouts.app', ['role' => 'admin'])
@section('title_key', 'nav.orders')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.orders"></h2></div></div>
@include('partials.orders-table', ['listKey' => 'admin.orders.list', 'mode' => 'admin'])
@endsection
