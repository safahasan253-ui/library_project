{{-- ADMIN > All books (read only). API: categories.list, books.search --}}
@extends('layouts.app', ['role' => 'admin'])
@section('title_key', 'nav.books')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.books"></h2></div></div>
@include('partials.books-table', ['editable' => false])
@endsection
