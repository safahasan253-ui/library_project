{{-- USER > Favourite books. API: user.favorites.list, user.favorites.remove --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'nav.favorites')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.favorites"></h2><p data-i18n="user.favoritesSub"></p></div></div>
<div class="book-grid" id="favGrid"></div>
@endsection

@push('scripts')
<script>
  (function () {
    var books = [];
    var grid = document.getElementById('favGrid');

    function render() {
      if (!books.length) {
        grid.innerHTML = '<div class="empty" style="grid-column:1/-1"><span class="material-symbols-outlined">favorite</span>' + App.esc(App.t('user.noFavorites')) + '</div>';
        return;
      }
      grid.innerHTML = books.map(function (b) { b.is_favorite = true; return App.bookCard(b); }).join('');
      App.translateDom(grid);
    }

       // API: user.favorites.list  (GET /api/favorites)
    // Backend returns [ { id, book_id, book: {...} } ]. The card needs the book,
    // and removing needs the favorite's own id, so keep it on the book as favorite_id.
    App.request('user.favorites.list').then(function (res) {
      books = App.rows(res)
        .filter(function (f) { return f && f.book; })
        .map(function (f) {
          var b = f.book;
          b.favorite_id = f.id;      // id of the favorites row, NOT the book id
          return b;
        });
      render();
    });

    grid.addEventListener('click', function (e) {
      var f = e.target.closest('[data-fav]'); if (!f) return;
      var bookId = f.getAttribute('data-fav');                       // the heart carries the book id
      var book = books.filter(function (b) { return String(b.id) === String(bookId); })[0];
      if (!book || book.favorite_id == null) return;
      // API: user.favorites.remove  (DELETE /api/favorites/{id}, id = FAVORITE id)
      App.request('user.favorites.remove', { params: { id: book.favorite_id } }).then(function (res) {
        if (res) { books = books.filter(function (b) { return String(b.id) !== String(bookId); }); render(); }
      });
    });

    document.addEventListener('app:langchange', render);
    render();
  })();
</script>
@endpush
