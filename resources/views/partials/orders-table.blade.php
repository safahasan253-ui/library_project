{{-- ==========================================================================
     Orders table.
     $listKey: endpoint key that lists orders
     $mode: owner / user / read-only
     $limit: optional number of rows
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
    var orders = [], all = [];

    function applyFilter() {
      var f = document.getElementById('orderFilter');
      orders = f && f.value
        ? all.filter(function (o) { return o.status === f.value; })
        : all;
      render();
    }

    function itemsHtml(o) {
      return (o.items || []).map(function (i) {
        var html =
          '<span class="cell-sub" style="color:var(--text)">' +
          App.esc((i.book && i.book.name) || i.book_name) +
          (Number(i.quantity) > 1 ? ' ×' + App.esc(i.quantity) : '') +
          ' <span class="muted">· ' +
          App.esc(App.t('order.returnBy')) + ' ' +
          App.fmtDate(i.return_date) +
          '</span> ' +
          (o.status !== 'received' ? App.dueBadge(i.return_date) : '');

        // الإرجاع متاح للمالك فقط بعد استلام الطلب
        // الإرجاع متاح للمالك فقط بعد استلام الطلب
if (mode === 'owner' && o.status === 'received') {
  if (i.returned_at) {
    html +=
      '<span style="color:var(--success);font-size:12px;font-weight:600;margin-right:8px">' +
      '✓ تم الإرجاع' +
      '</span>';
  } else {
    html +=
      '<button type="button" ' +
      'data-return-item="' + App.esc(i.id) + '" ' +
      'style="display:inline-block;background:var(--primary);color:white;border:1px solid var(--primary);border-radius:6px;padding:5px 12px;font-size:12px;font-weight:600;cursor:pointer;margin:0 6px">' +
      'تأكيد الإرجاع' +
      '</button>';
  }
}

        html += '</span>';
        return html;
      }).join('');
    }

    function render() {
      var body = document.getElementById('ordersBody');
      var list = limit ? orders.slice(0, limit) : orders;

      App.tableEmpty(body, !list.length, 'receipt_long');

      if (!list.length) {
        body.innerHTML = '';
        return;
      }

      body.innerHTML = list.map(function (o) {
        var canStatus = mode === 'owner';
        var canPayment = mode === 'owner';

        return '<tr>' +
          '<td><strong class="mono">#' + App.esc(o.id) +
          '</strong><span class="cell-sub">' +
          App.fmtDate(o.created_at) + '</span></td>' +

          (mode !== 'user'
            ? '<td>' + App.esc(o.user && o.user.name) +
              '<span class="cell-sub ltr">' +
              App.esc(o.user && o.user.phone) +
              '</span></td>'
            : '') +

          '<td>' + itemsHtml(o) + '</td>' +

          (mode !== 'user'
            ? '<td>' +
              App.esc(o.location && (o.location.address || o.location)) +
              '<span class="cell-sub">' +
              App.esc(o.payment_info ||
                [o.payment_method, o.payment_reference]
                  .filter(Boolean).join(' · ')) +
              '</span></td>'
            : '') +

          '<td>' +
          (canStatus
            ? App.statusSelect('status', o.id, o.status)
            : App.badge(o.status)) +
          '</td>' +

          '<td>' +
          (canPayment
            ? App.statusSelect('payment', o.id, o.payment_status)
            : App.badge(o.payment_status)) +
          '</td>' +
          '</tr>';
      }).join('');
    }

    function load() {
      App.request(@json($listKey)).then(function (res) {
        all = App.rows(res);
        applyFilter();
      });
    }

    // تغيير حالة الطلب أو الدفع
    document.getElementById('ordersBody').addEventListener('change', function (e) {
      var s = e.target.closest('[data-status-select]');
      var p = e.target.closest('[data-payment-select]');

      if (!s && !p) return;

      var id = (s || p).getAttribute(
        s ? 'data-status-select' : 'data-payment-select'
      );

      var key = p
        ? 'owner.orders.updatePayment'
        : 'owner.orders.updateStatus';

      var body = p
        ? { payment_status: p.value }
        : { status: s.value };

      App.request(key, {
        params: { id: id },
        body: body
      }).then(function (res) {
        if (res) {
          App.toast(App.t('toast.saved'), 'success');
          load();
        } else {
          load();
        }
      });
    });

    // تأكيد إرجاع كتاب
    document.getElementById('ordersBody').addEventListener('click', function (e) {
      var btn = e.target.closest('[data-return-item]');

      if (!btn) return;

      var itemId = btn.getAttribute('data-return-item');

      if (!confirm('هل أنت متأكد من تأكيد استلام الكتاب المُرجع؟')) {
        return;
      }

      btn.disabled = true;

      App.request('owner.orders.returnItem', {
        params: { id: itemId }
      }).then(function (res) {
        if (res) {
          App.toast('تم تأكيد إرجاع الكتاب بنجاح', 'success');
        }

        load();
      }).catch(function () {
        btn.disabled = false;
        load();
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