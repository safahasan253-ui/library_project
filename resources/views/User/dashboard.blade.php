{{-- ==========================================================================
     USER (borrower) > Browse books. Search by book name / author, filter by category.
     API: categories.list, books.search, user.favorites.add, user.favorites.remove
     ========================================================================== --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'nav.browse')

@section('content')
<div class="page-header"><div><h2 data-i18n="user.browseTitle"></h2><p data-i18n="user.browseSub"></p></div></div>

<div class="toolbar">
  <div class="input-icon">
    <span class="material-symbols-outlined">search</span>
    <input class="input" type="search" id="bookSearch" data-i18n-placeholder="books.searchPlaceholder">
  </div>
</div>
<div class="chips" id="categoryChips"></div>

<div class="book-grid" id="bookGrid"></div>
@endsection

@push('scripts')
<script>
  (function () {
    var books = [], categories = [], active = '', timer, seq = 0;   // seq: ignore answers that arrive after a newer search
    var favs = [];
    var grid = document.getElementById('bookGrid');

    function renderChips() {
      var wrap = document.getElementById('categoryChips');
      var all = '<button type="button" class="chip' + (active === '' ? ' is-active' : '') + '" data-cat="">' + App.esc(App.t('common.allCategories')) + '</button>';
      wrap.innerHTML = all + categories.map(function (c) {
        return '<button type="button" class="chip' + (active === String(c.id) ? ' is-active' : '') + '" data-cat="' + App.esc(c.id) + '">' + App.esc(c.name) + '</button>';
      }).join('');
    }

    function renderBooks() {
      if (!books.length) {
        grid.innerHTML = '<div class="empty" style="grid-column:1/-1"><span class="material-symbols-outlined">search_off</span>' + App.esc(App.t('common.noData')) + '</div>';
        return;
      }
      grid.innerHTML = books.map(App.bookCard).join('');
      App.translateDom(grid);
    }

    function loadBooks() {
      var mine = ++seq;
      // API: books.search (query: search, category_id)
      App.request('user.favorites.list')
        .then(function (res) {favs = App.rows(res);  });
      App.request('books.search', { query: { search: document.getElementById('bookSearch').value.trim(), category_id: active } })
        .then(function (res) { if (mine !== seq) return; books = App.rows(res); var booksWithFav = books.map(function (b) {
        return Object.assign({}, b, { is_favorite: favs.some(function (f) { return String(f.book_id) === String(b.id); }) });
      });
      books = booksWithFav;
      renderBooks();});
      
    }

    // API: categories.list
    App.request('categories.list').then(function (res) { categories = App.rows(res); renderChips(); });

    document.getElementById('categoryChips').addEventListener('click', function (e) {
      var c = e.target.closest('[data-cat]'); if (!c) return;
      active = c.getAttribute('data-cat'); renderChips(); loadBooks();
    });
    document.getElementById('bookSearch').addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(loadBooks, 350); });

    grid.addEventListener('click', function (e) {
      var f = e.target.closest('[data-fav]'); if (!f) return;
      var id = f.getAttribute('data-fav');
      var book = books.filter(function (b) { return String(b.id) === String(id); })[0]; if (!book) return;
      // API: user.favorites.remove (path {id}) / user.favorites.add (body {book_id})
      var req = book.is_favorite ? App.request('user.favorites.remove', { params: { id: id } })
                                 : App.request('user.favorites.add', { body: { book_id: id } });
      req.then(function (res) { if (res) { book.is_favorite = !book.is_favorite; renderBooks(); } });
    });

    document.addEventListener('app:langchange', function () { renderChips(); renderBooks(); });
    renderChips(); renderBooks(); loadBooks();
  })();
</script>
@endpush
