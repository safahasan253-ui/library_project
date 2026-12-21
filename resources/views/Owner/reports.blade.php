{{-- OWNER > Reports (borrowed books + orders over a period). API: owner.reports --}}
@extends('layouts.app', ['role' => 'owner'])
@section('title_key', 'nav.reports')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.reports"></h2><p data-i18n="reports.subOwner"></p></div></div>
@include('partials.reports-panel', ['endpoint' => 'owner.reports'])
@endsection
