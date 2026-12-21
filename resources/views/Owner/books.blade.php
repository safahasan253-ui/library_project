{{-- OWNER > Books (search by name / category, edit). API: categories.list, books.search --}}
@extends('layouts.app', ['role' => 'owner'])
@section('title_key', 'nav.books')

@section('content')
<div class="page-header">
  <div><h2 data-i18n="nav.books"></h2><p data-i18n="owner.booksSub"></p></div>
  <a class="btn btn-primary" href="{{ route('owner.books.create') }}">
    <span class="material-symbols-outlined icon-sm">add</span><span data-i18n="nav.addBook"></span>
  </a>
</div>
@include('partials.books-table', ['editable' => true])
@endsection
