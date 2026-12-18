{{-- ==========================================================================
     Orders table. Params:
       $listKey     endpoint key that lists orders   (e.g. 'owner.orders.list')
       $mode        'owner'  -> can change order status AND payment status
                    'user'   -> can change order status only
                    (any other value: read-only, no dropdowns)
       $limit       optional, show only the first N rows (dashboard widgets)
     ========================================================================== --}}
@php $limit = $limit ?? null; @endphp

@if (!$limit)
  <div class="toolbar">
    <select class="select" id="orderFilter" style="width:auto">
      <option value="" data-i18n="common.allStatuses"></option>
      <option value="preparing" data-i18n="status.preparing"></option>
      <option value="shipped" data-i18n="status.shipped"></option>
      <option value="received" data-i18n="status.received"></option>
    </select>
  </div>
@endif

<div class="card">
  <div class="table-wrap">
    <table class="table">
      <thead>
        <tr>
          <th>#</th>
          @if ($mode !== 'user')<th data-i18n="order.borrower"></th>@endif
          <th data-i18n="order.books"></th>
          @if ($mode !== 'user')<th data-i18n="order.location"></th>@endif
          <th data-i18n="order.status"></th>
          <th data-i18n="order.payment"></th>
        </tr>
      </thead>
      <tbody id="ordersBody"></tbody>
    </table>
  </div>
</div>

@push('scripts')
<script>
  (function () {
    var mode = @json($mode), limit = @json($limit);
    var cols = mode === 'user' ? 4 : 6;
    var orders = [], all = [];

    function applyFilter() {
      var f = document.getElementById('orderFilter');
      orders = f && f.value ? all.filter(function (o) { return o.status === f.value; }) : all;
      render();
    }

    function itemsHtml(o) {
      return (o.items || []).map(function (i) {
        return '<span class="cell-sub" style="color:var(--text)">' + App.esc((i.book && i.book.name) || i.book_name) + (Number(i.quantity) > 1 ? ' ×' + App.esc(i.quantity) : '') +
          ' <span class="muted">· ' + App.esc(App.t('order.returnBy')) + ' ' + App.fmtDate(i.return_date) + '</span> ' +
          (o.status !== 'received' ? App.dueBadge(i.return_date) : '') + '</span>';
      }).join('');
    }

    function render() {
      var body = document.getElementById('ordersBody');
      var list = limit ? orders.slice(0, limit) : orders;
      App.tableEmpty(body, !list.length, 'receipt_long'); if (!list.length) { body.innerHTML = ''; return; }
      body.innerHTML = list.map(function (o) {
        var canStatus  = mode === 'owner';   /* backend: only the owner can change the order status */
        var canPayment = mode === 'owner';
        return '<tr>' +
          '<td><strong class="mono">#' + App.esc(o.id) + '</strong><span class="cell-sub">' + App.fmtDate(o.created_at) + '</span></td>' +
          (mode !== 'user' ? '<td>' + App.esc(o.user && o.user.name) + '<span class="cell-sub ltr">' + App.esc(o.user && o.user.phone) + '</span></td>' : '') +
          '<td>' + itemsHtml(o) + '</td>' +
          (mode !== 'user' ? '<td>' + App.esc(o.location && (o.location.address || o.location)) + '<span class="cell-sub">' + App.esc(o.payment_info || [o.payment_method, o.payment_reference].filter(Boolean).join(' · ')) + '</span></td>' : '') +
          '<td>' + (canStatus ? App.statusSelect('status', o.id, o.status) : App.badge(o.status)) + '</td>' +
          '<td>' + (canPayment ? App.statusSelect('payment', o.id, o.payment_status) : App.badge(o.payment_status)) + '</td>' +
          '</tr>';
      }).join('');
    }

    function load() {
      var f = document.getElementById('orderFilter');
      // API: {{ $listKey }}  (the backend does not filter, so the status filter is applied here)
      App.request(@json($listKey)).then(function (res) { all = App.rows(res); applyFilter(); });
    }

    /* Status / payment changes */
    document.getElementById('ordersBody').addEventListener('change', function (e) {
      var s = e.target.closest('[data-status-select]'), p = e.target.closest('[data-payment-select]');
      if (!s && !p) return;
      var id = (s || p).getAttribute(s ? 'data-status-select' : 'data-payment-select');
      // API: owner.orders.updateStatus | owner.orders.updatePayment
      var key  = p ? 'owner.orders.updatePayment' : 'owner.orders.updateStatus';
      var body = p ? { payment_status: p.value } : { status: s.value };
      App.request(key, { params: { id: id }, body: body }).then(function (res) {
        if (res) { App.toast(App.t('toast.saved'), 'success'); load(); } else { load(); }
      });
    });

    var f = document.getElementById('orderFilter');
    if (f) f.addEventListener('change', applyFilter);
    document.addEventListener('app:langchange', render);
    render();
    load();
  })();
</script>
@endpush
