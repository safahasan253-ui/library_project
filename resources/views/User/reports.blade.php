{{-- USER > Reports (my borrowed books + my orders over a period). API: user.reports --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'nav.reports')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.reports"></h2><p data-i18n="reports.subUser"></p></div></div>
@include('partials.reports-panel', ['endpoint' => 'user.reports'])
@endsection
