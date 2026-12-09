{{-- ==========================================================================
     SIGN-IN  (the only public page).
     There is intentionally NO sign-up: accounts are created in the mobile app.
     Users sign in with the phone number they registered with.
     API: auth.login  ->  see partials/api-config.blade.php
     ========================================================================== --}}
@extends('layouts.guest')
@section('title_key', 'auth.title')

@section('content')
<div class="auth-card">
  <a class="brand" href="{{ route('login') }}">
    <span class="brand-mark"><span class="material-symbols-outlined">auto_stories</span></span>
    <span data-i18n="app.name">Book Lending</span>
  </a>
  <h1 data-i18n="auth.title">Sign in</h1>
  <p class="subtitle" data-i18n="auth.subtitle"></p>

  <form id="loginForm" novalidate>
    <div class="form-group">
      <label class="label" for="phone" data-i18n="auth.phone"></label>
      <div class="input-icon">
        <span class="material-symbols-outlined">call</span>
        <input class="input ltr" id="phone" name="phone" type="tel" inputmode="tel" autocomplete="username" required
               data-i18n-placeholder="auth.phonePlaceholder">
      </div>
    </div>

    <div class="form-group">
      <label class="label" for="password" data-i18n="auth.password"></label>
      <div class="input-icon">
        <span class="material-symbols-outlined">lock</span>
        <input class="input" id="password" name="password" type="password" autocomplete="current-password" required>
      </div>
    </div>

    <div class="form-error" id="loginError" role="alert"></div>

    <button class="btn btn-primary btn-block" id="loginBtn" type="submit">
      <span data-i18n="auth.submit"></span>
      <span class="material-symbols-outlined icon-sm icon-flip">arrow_forward</span>
    </button>
  </form>

  <p class="hint" style="text-align:center;margin:18px 0 0" data-i18n="auth.noAccountHint"></p>
</div>
@endsection

@push('scripts')
<script>
  (function () {
    var form = document.getElementById('loginForm');
    var err  = document.getElementById('loginError');
    var btn  = document.getElementById('loginBtn');

    form.addEventListener('submit', function (e) {
      e.preventDefault();
      err.textContent = '';
      var phone = form.phone.value.trim(), password = form.password.value;
      if (!phone || !password) { err.textContent = App.t('auth.required'); return; }

      btn.disabled = true;
      // API: auth.login (assign its URL in partials/api-config.blade.php)
      App.request('auth.login', { body: { phone: phone, password: password } }).then(function (res) {
        btn.disabled = false;
        var data = App.one(res);
        if (!data || !data.token) return;          // endpoint missing or request failed (toast already shown)
        var role = data.user && data.user.role;
        if (role === 'borrower') role = 'user';     // backend says "borrower", dashboard says "user"

        App.storage.set(App.storage.KEY.token, data.token);
        App.storage.set(App.storage.KEY.role, role);
        var target = window.APP_ROUTES.dashboards[role];
        if (!target) { err.textContent = App.t('auth.unknownRole'); return; }
        window.location.href = target;
      });
    });
  })();
</script>
@endpush
