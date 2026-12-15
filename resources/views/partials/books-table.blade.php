{{-- ==========================================================================
     Searchable books table (Owner "Books" page).
     Params:  $editable (bool) show an Edit button (owner only)
     API: categories.list, books.search
     ========================================================================== --}}
<div class="toolbar">
  <div class="input-icon">
    <span class="material-symbols-outlined">search</span>
    <input class="input" type="search" id="bookSearch" data-i18n-placeholder="books.searchPlaceholder">
  </div>
  <select class="select" id="bookCategory" style="width:auto">
    <option value="" data-i18n="common.allCategories"></option>
  </select>
</div>

<div class="card">
  <div class="table-wrap">
    <table class="table">
      <thead>
        <tr>
          <th data-i18n="book.name"></th>
          <th data-i18n="book.category"></th>
          <th data-i18n="book.author"></th>
          <th data-i18n="book.quantity"></th>
          <th data-i18n="book.price"></th>
          @if ($editable)<th data-i18n="common.actions"></th>@endif
        </tr>
      </thead>
      <tbody id="booksBody"></tbody>
    </table>
  </div>
</div>

@push('scripts')
<script>
  (function () {
    var editable = @json((bool) $editable);
    var editUrl  = @json($editable ? route('owner.books.edit', ['id' => '__ID__']) : '');
    var books = [];
    var cols = editable ? 6 : 5;
    var timer, seq = 0;   // seq: ignore answers that arrive after a newer search

    function render() {
      var body = document.getElementById('booksBody');
      App.tableEmpty(body, !books.length, 'menu_book'); if (!books.length) { body.innerHTML = ''; return; }
      body.innerHTML = books.map(function (b) {
        return '<tr>' +
          '<td><strong>' + App.esc(b.name) + '</strong><span class="cell-sub">' + App.esc((b.description || '').slice(0, 70)) + '</span></td>' +
          '<td><span class="badge badge-primary">' + App.esc(b.category && b.category.name) + '</span></td>' +
          '<td>' + App.esc(b.author) + '</td>' +
          '<td>' + (Number(b.quantity) > 0 ? App.esc(b.quantity) : '<span class="badge badge-danger">' + App.esc(App.t('book.outOfStock')) + '</span>') + '</td>' +
          '<td>' + App.esc(App.money(b.price)) + '</td>' +
          (editable ? '<td><a class="btn btn-outline btn-sm" href="' + editUrl.replace('__ID__', encodeURIComponent(b.id)) + '"><span class="material-symbols-outlined icon-sm">edit</span><span>' + App.esc(App.t('common.edit')) + '</span></a></td>' : '') +
          '</tr>';
      }).join('');
    }

    function loadBooks() {
      var mine = ++seq;
      // API: books.search  (query: search, category_id)
      App.request('books.search', { query: {
        search: document.getElementById('bookSearch').value.trim(),
        category_id: document.getElementById('bookCategory').value
      } }).then(function (res) { if (mine !== seq) return; books = App.rows(res); render(); });
    }

    function loadCategories() {
      // API: categories.list
      App.request('categories.list').then(function (res) {
        var sel = document.getElementById('bookCategory');
        App.rows(res).forEach(function (c) {
          var o = document.createElement('option'); o.value = c.id; o.textContent = c.name; sel.appendChild(o);
        });
      });
    }

    document.getElementById('bookSearch').addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(loadBooks, 350); });
    document.getElementById('bookCategory').addEventListener('change', loadBooks);
    document.addEventListener('app:langchange', render);
    render();
    loadCategories();
    loadBooks();
  })();
</script>
@endpush
