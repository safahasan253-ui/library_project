{{-- ==========================================================================
     Reports panel (shared by the Owner and User reports pages).
     Two reports over a date range:
       1. Number of borrowed books per period
       2. Number of orders per period
     Include with the endpoint key:  @include('partials.reports-panel', ['endpoint' => 'owner.reports'])
     API response: { borrowed: [ {label, value} ], orders: [ {label, value} ] }
     ========================================================================== --}}
<form class="toolbar" id="reportFilter">
  <div class="form-group" style="margin:0">
    <label class="label" for="repFrom" data-i18n="reports.from"></label>
    <input class="input" type="date" id="repFrom">
  </div>
  <div class="form-group" style="margin:0">
    <label class="label" for="repTo" data-i18n="reports.to"></label>
    <input class="input" type="date" id="repTo">
  </div>
  <button class="btn btn-primary" type="submit" style="align-self:flex-end">
    <span class="material-symbols-outlined icon-sm">filter_alt</span>
    <span data-i18n="reports.apply"></span>
  </button>
</form>

<div class="grid grid-2">
  <section class="card">
    <div class="card-header"><h3 data-i18n="reports.borrowedTitle"></h3><span class="badge badge-primary" id="borrowedTotal">0</span></div>
    <div class="card-body" id="borrowedChart"></div>
  </section>
  <section class="card">
    <div class="card-header"><h3 data-i18n="reports.ordersTitle"></h3><span class="badge badge-accent" id="ordersTotal">0</span></div>
    <div class="card-body" id="ordersChart"></div>
  </section>
</div>

@push('scripts')
<script>
  (function () {
    var data = { borrowed: [], orders: [] };
    function sum(a) { return a.reduce(function (s, d) { return s + (Number(d.value) || 0); }, 0); }

    function render() {
      App.barChart(document.getElementById('borrowedChart'), data.borrowed, false);
      App.barChart(document.getElementById('ordersChart'), data.orders, true);
      document.getElementById('borrowedTotal').textContent = sum(data.borrowed);
      document.getElementById('ordersTotal').textContent = sum(data.orders);
    }

    function iso(d) { return d.toISOString().slice(0, 10); }
    var fromEl = document.getElementById('repFrom'), toEl = document.getElementById('repTo');
    if (!toEl.value)   toEl.value   = iso(new Date());                          /* backend requires from AND to */
    if (!fromEl.value) fromEl.value = iso(new Date(Date.now() - 30 * 86400000));

    function load() {
      // API: {{ $endpoint }}  (assign in partials/api-config.blade.php)
      App.request(@json($endpoint), { query: {
        from: document.getElementById('repFrom').value,
        to:   document.getElementById('repTo').value
      } }).then(function (res) {
        var r = App.one(res) || {};
        var lbl = [fromEl.value, toEl.value].join(' → ');
        /* Backend returns totals { orders_count, borrowed_books_count }; arrays are used if it ever sends them. */
        data.borrowed = r.borrowed || (r.borrowed_books_count != null ? [{ label: lbl, value: r.borrowed_books_count }] : []);
        data.orders   = Array.isArray(r.orders) ? r.orders : (r.orders_count != null ? [{ label: lbl, value: r.orders_count }] : []);
        render();
      });
    }

    document.getElementById('reportFilter').addEventListener('submit', function (e) { e.preventDefault(); load(); });
    document.addEventListener('app:langchange', render);
    render();
    load();
  })();
</script>
@endpush
