{{-- ADMIN > Reports (platform-wide). API: admin.reports --}}
@extends('layouts.app', ['role' => 'admin'])
@section('title_key', 'nav.reports')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.reports"></h2><p data-i18n="reports.subAdmin"></p></div></div>
@include('partials.reports-panel', ['endpoint' => 'admin.reports'])
@endsection
