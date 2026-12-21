{{-- ==========================================================================
     USER > Book details + "add to my order" (with the return date for this book).
     API: books.show (path {id}), user.favorites.add / user.favorites.remove
     The cart is kept in this browser; it is sent from "New order" (User/new-order).
     ========================================================================== --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'user.bookDetails')

@section('content')
<div class="page-header">
  <div><h2 data-i18n="user.bookDetails"></h2></div>
  <a class="btn btn-ghost" href="{{ route('user.dashboard') }}">
    <span class="material-symbols-outlined icon-sm icon-flip">arrow_back</span><span data-i18n="common.back"></span>
  </a>
</div>

<div class="card"><div class="card-body">
  <div class="details" id="details">
    <div class="empty" style="grid-column:1/-1"><span data-i18n="common.loading"></span></div>
  </div>
</div></div>
@endsection

@push('scripts')
<script>
  (function () {
    var bookId = @json($bookId);
    var book = null;
    var box = document.getElementById('details');

    function render() {
      if (!book) return;
      var out = Number(book.quantity) <= 0;
      var cover = book.cover_url ? '<img src="' + App.esc(book.cover_url) + '" alt="">' : '<span class="material-symbols-outlined" style="font-size:64px">menu_book</span>';
      var minDate = new Date(Date.now() + 86400000).toISOString().slice(0, 10);
      box.innerHTML =
        '<div class="book-cover">' + cover + '</div>' +
        '<div>' +
          ((book.category && book.category.name) ? '<span class="badge badge-primary">' + App.esc(book.category.name) + '</span>' : '') +
          '<h2 style="margin-top:10px">' + App.esc(book.name) + '</h2>' +
          '<p class="muted">' + App.esc(book.author) + '</p>' +
          '<dl class="details-meta">' +
            '<div><dt>' + App.esc(App.t('book.price')) + '</dt><dd>' + App.esc(App.money(book.price)) + '</dd></div>' +
            '<div><dt>' + App.esc(App.t('book.quantity')) + '</dt><dd>' + (out ? '<span class="badge badge-danger">' + App.esc(App.t('book.outOfStock')) + '</span>' : App.esc(book.quantity)) + '</dd></div>' +
          '</dl>' +
          '<p>' + App.esc(book.description || '') + '</p>' +
          '<div class="form-group" style="max-width:260px;margin-top:20px">' +
            '<label class="label" for="returnDate">' + App.esc(App.t('order.returnDate')) + '</label>' +
            '<input class="input" type="date" id="returnDate" min="' + minDate + '"' + (out ? ' disabled' : '') + '>' +
          '</div>' +
          '<div class="form-error" id="detailError" role="alert"></div>' +
          '<div style="display:flex;gap:10px;flex-wrap:wrap">' +
            '<button class="btn btn-primary" id="addBtn"' + (out ? ' disabled' : '') + '><span class="material-symbols-outlined icon-sm">add_shopping_cart</span><span>' + App.esc(App.t('user.addToOrder')) + '</span></button>' +
            '<button class="btn btn-outline" id="favBtn"><span class="material-symbols-outlined icon-sm" style="font-variation-settings:\'FILL\' ' + (book.is_favorite ? 1 : 0) + '">favorite</span><span>' + App.esc(App.t(book.is_favorite ? 'user.removeFavorite' : 'user.addFavorite')) + '</span></button>' +
          '</div>' +
        '</div>';
    }

    // API: books.show (path {id})
    App.request('books.show', { params: { id: bookId } }).then(function (res) {
      book = App.one(res);
      if (!book) { box.innerHTML = '<div class="empty" style="grid-column:1/-1">' + App.esc(App.t('common.noData')) + '</div>'; return; }
      render();
    });

    box.addEventListener('click', function (e) {
      if (e.target.closest('#addBtn')) {
        var d = document.getElementById('returnDate').value;
        if (!d) { document.getElementById('detailError').textContent = App.t('order.pickReturnDate'); return; }
        App.cart.add(book, d);
        App.toast(App.t('user.addedToOrder'), 'success');
      } else if (e.target.closest('#favBtn')) {
        // API: user.favorites.remove (path {id}) / user.favorites.add (body {book_id})
        var req = book.is_favorite ? App.request('user.favorites.remove', { params: { id: book.id } })
                                   : App.request('user.favorites.add', { body: { book_id: book.id } });
        req.then(function (res) { if (res) { book.is_favorite = !book.is_favorite; render(); } });
      }
    });

    document.addEventListener('app:langchange', render);
  })();
</script>
@endpush
