{{-- ==========================================================================
     OWNER > Add / edit a book.
     Fields (from the project brief): name, category (sent as category_id), author, quantity, price, description.
     Add  : /owner/books/create       -> API owner.books.create
     Edit : /owner/books/{id}/edit    -> API books.show (prefill) + owner.books.update
     API also used: categories.list
     ========================================================================== --}}
@extends('layouts.app', ['role' => 'owner'])
@php $editing = isset($bookId); @endphp
@section('title_key', $editing ? 'owner.editBook' : 'nav.addBook')

@section('content')
<div class="page-header">
  <div><h2 data-i18n="{{ $editing ? 'owner.editBook' : 'nav.addBook' }}"></h2></div>
  <a class="btn btn-ghost" href="{{ route('owner.books') }}">
    <span class="material-symbols-outlined icon-sm icon-flip">arrow_back</span><span data-i18n="common.back"></span>
  </a>
</div>

<form class="card" id="bookForm" novalidate>
  <div class="card-body">
    <div class="form-grid">
      <div class="form-group">
        <label class="label" for="fName" data-i18n="book.name"></label>
        <input class="input" id="fName" name="name" required>
      </div>
      <div class="form-group">
        <label class="label" for="fCategory" data-i18n="book.category"></label>
        {{-- Options come from categories.list. The backend expects category_id (a number). --}}
        <select class="select" id="fCategory" name="category_id" required>
          <option value="">-</option>
        </select>
      </div>
      <div class="form-group">
        <label class="label" for="fAuthor" data-i18n="book.author"></label>
        <input class="input" id="fAuthor" name="author" required>
      </div>
      <div class="form-group">
        <label class="label" for="fQuantity" data-i18n="book.quantity"></label>
        <input class="input" id="fQuantity" name="quantity" type="number" min="0" step="1" required>
      </div>
      <div class="form-group">
        <label class="label" for="fPrice" data-i18n="book.price"></label>
        <input class="input" id="fPrice" name="price" type="number" min="0" step="0.01" required>
      </div>
      <div class="form-group span-all">
        <label class="label" for="fDescription" data-i18n="book.description"></label>
        <textarea class="textarea" id="fDescription" name="description"></textarea>
      </div>
    </div>

    <div class="form-error" id="formError" role="alert"></div>
    <div style="display:flex;gap:10px;flex-wrap:wrap">
      <button class="btn btn-primary" type="submit" id="saveBtn">
        <span class="material-symbols-outlined icon-sm">save</span><span data-i18n="common.save"></span>
      </button>
      <a class="btn btn-outline" href="{{ route('owner.books') }}" data-i18n="common.cancel"></a>
    </div>
  </div>
</form>
@endsection

@push('scripts')
<script>
  (function () {
    var bookId = @json($bookId ?? null);
    var form = document.getElementById('bookForm');
    var err  = document.getElementById('formError');

    // API: categories.list -> fills the category dropdown (value = id, text = name)
    App.request('categories.list').then(function (res) {
      var sel = document.getElementById('fCategory');
      App.rows(res).forEach(function (c) {
        var o = document.createElement('option'); o.value = c.id; o.textContent = c.name; sel.appendChild(o);
      });

      // Edit mode: prefill AFTER the dropdown has its options. API: books.show (path {id})
      if (bookId) {
        App.request('books.show', { params: { id: bookId } }).then(function (res) {
          var b = App.one(res); if (!b) return;
          ['name', 'category_id', 'author', 'quantity', 'price', 'description'].forEach(function (k) {
            if (b[k] != null) form.elements[k].value = b[k];
          });
        });
      }
    });

    form.addEventListener('submit', function (e) {
      e.preventDefault(); err.textContent = '';
      var data = {};
      ['name', 'category_id', 'author', 'quantity', 'price', 'description'].forEach(function (k) { data[k] = form.elements[k].value.trim(); });
      if (!data.name || !data.category_id || !data.author || data.quantity === '' || data.price === '') { err.textContent = App.t('form.required'); return; }
      data.category_id = Number(data.category_id); data.quantity = Number(data.quantity); data.price = Number(data.price);

      // API: owner.books.create (add)  /  owner.books.update (edit, path {id})
      var req = bookId ? App.request('owner.books.update', { params: { id: bookId }, body: data })
                       : App.request('owner.books.create', { body: data });
      req.then(function (res) {
        if (!res) return;
        App.toast(App.t('toast.saved'), 'success');
        setTimeout(function () { window.location.href = @json(route('owner.books')); }, 700);
      });
    });
  })();
</script>
@endpush
