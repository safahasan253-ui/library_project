{{-- ==========================================================================
     USER > New order: books in the order + return date for each, delivery
     location and payment information. The server must approve the order.
     API: user.orders.create
       body: { items:[{book_id, quantity, return_date}], location:'text', payment_method, payment_reference? }
     ========================================================================== --}}
@extends('layouts.app', ['role' => 'user'])
@section('title_key', 'nav.newOrder')

@section('content')
<div class="page-header"><div><h2 data-i18n="nav.newOrder"></h2><p data-i18n="user.newOrderSub"></p></div></div>

<div class="card" style="margin-bottom:20px">
  <div class="card-header"><h3 data-i18n="user.orderBooks"></h3></div>
  <div id="cartList"></div>
</div>

<form class="card" id="orderForm" novalidate>
  <div class="card-header"><h3 data-i18n="user.deliveryPayment"></h3></div>
  <div class="card-body">
    <div class="form-grid">
      <div class="form-group span-all">
        <label class="label" for="address" data-i18n="order.location"></label>
        <textarea class="textarea" id="address" style="min-height:80px" data-i18n-placeholder="order.addressPlaceholder"></textarea>
        <div>
          <button class="btn btn-outline btn-sm" type="button" id="geoBtn">
            <span class="material-symbols-outlined icon-sm">my_location</span><span data-i18n="order.useMyLocation"></span>
          </button>
          <span class="hint" id="geoStatus"></span>
        </div>
      </div>
      <div class="form-group">
        <label class="label" for="payMethod" data-i18n="order.payMethod"></label>
        <select class="select" id="payMethod">
          <option value="cash" data-i18n="order.payCash"></option>
          <option value="transfer" data-i18n="order.payTransfer"></option>
          <option value="card" data-i18n="order.payCard"></option>
        </select>
      </div>
      <div class="form-group">
        <label class="label" for="payDetails" data-i18n="order.payDetails"></label>
        <input class="input" id="payDetails" data-i18n-placeholder="order.payDetailsPlaceholder">
      </div>
    </div>

    <div class="form-error" id="orderError" role="alert"></div>
    <button class="btn btn-primary" type="submit" id="sendBtn">
      <span class="material-symbols-outlined icon-sm">send</span><span data-i18n="user.sendOrder"></span>
    </button>
  </div>
</form>
@endsection

@push('scripts')
<script>
  (function () {
    var geo = { lat: null, lng: null };
    var list = document.getElementById('cartList');
    var minDate = new Date(Date.now() + 86400000).toISOString().slice(0, 10);   /* backend: return_date must be after today */

    function render() {
      var items = App.cart.get();
      if (!items.length) {
        list.innerHTML = '<div class="empty"><span class="material-symbols-outlined">shopping_basket</span><div>' + App.esc(App.t('user.cartEmpty')) + '</div>' +
          '<a class="btn btn-primary btn-sm" style="margin-top:12px" href="' + @json(route('user.dashboard')) + '">' + App.esc(App.t('nav.browse')) + '</a></div>';
        return;
      }
      list.innerHTML = items.map(function (i) {
        return '<div class="cart-row"><div><strong>' + App.esc(i.name) + '</strong><span class="cell-sub">' + App.esc(i.author) + '</span></div>' +
          '<div><label class="sr-only" for="rd' + App.esc(i.book_id) + '">' + App.esc(App.t('order.returnDate')) + '</label>' +
          '<input class="input" type="date" id="rd' + App.esc(i.book_id) + '" data-return="' + App.esc(i.book_id) + '" min="' + minDate + '" value="' + App.esc(i.return_date) + '"></div>' +
          '<button type="button" class="btn btn-danger btn-sm" data-remove="' + App.esc(i.book_id) + '"><span class="material-symbols-outlined icon-sm">delete</span><span>' + App.esc(App.t('common.remove')) + '</span></button></div>';
      }).join('');
    }

    list.addEventListener('click', function (e) {
      var r = e.target.closest('[data-remove]'); if (!r) return;
      App.cart.remove(r.getAttribute('data-remove')); render();
    });
    list.addEventListener('change', function (e) {
      var d = e.target.closest('[data-return]'); if (!d) return;
      var items = App.cart.get().map(function (i) { if (String(i.book_id) === d.getAttribute('data-return')) i.return_date = d.value; return i; });
      App.cart.set(items);
    });

    document.getElementById('geoBtn').addEventListener('click', function () {
      var st = document.getElementById('geoStatus');
      if (!navigator.geolocation) { st.textContent = App.t('order.geoUnsupported'); return; }
      navigator.geolocation.getCurrentPosition(function (p) {
        geo.lat = p.coords.latitude; geo.lng = p.coords.longitude;
        st.textContent = App.t('order.geoSaved');
      }, function () { st.textContent = App.t('order.geoDenied'); });
    });

    document.getElementById('orderForm').addEventListener('submit', function (e) {
      e.preventDefault();
      var err = document.getElementById('orderError'); err.textContent = '';
      var items = App.cart.get();
      var address = document.getElementById('address').value.trim();
      if (!items.length) { err.textContent = App.t('user.cartEmpty'); return; }
      if (items.some(function (i) { return !i.return_date; })) { err.textContent = App.t('order.pickReturnDate'); return; }
      if (!address && geo.lat === null) { err.textContent = App.t('order.locationRequired'); return; }

      // API: user.orders.create
      // The backend wants location as ONE string, a flat payment_method / payment_reference and a quantity per item.
      var where = address + (geo.lat !== null ? (address ? ' ' : '') + '(' + geo.lat.toFixed(6) + ', ' + geo.lng.toFixed(6) + ')' : '');
      var ref = document.getElementById('payDetails').value.trim();
      var body = {
        items: items.map(function (i) { return { book_id: i.book_id, quantity: 1, return_date: i.return_date }; }),
        location: where,
        payment_method: document.getElementById('payMethod').value
      };
      if (ref) body.payment_reference = ref;
      App.request('user.orders.create', { body: body }).then(function (res) {
        if (!res) return;
        App.cart.clear();
        App.toast(App.t('user.orderSent'), 'success');
        setTimeout(function () { window.location.href = window.APP_ROUTES.userOrders; }, 800);
      });
    });

    document.addEventListener('app:langchange', render);
    render();
  })();
</script>
@endpush
