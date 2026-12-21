{{-- Layout for pages shown before sign-in (only the sign-in page uses it). --}}
<!DOCTYPE html>
<html lang="en" dir="ltr" data-theme="light">
<head>
  @include('partials.head')
  <title>{{ config('app.name', 'Book Lending') }}</title>
</head>
<body data-title-key="@yield('title_key', 'auth.title')">
  <div class="auth-shell">
    <div class="auth-top">@include('partials.toggles')</div>
    <div class="auth-body">@yield('content')</div>
  </div>

  <div class="toast-stack" id="toastStack" aria-live="polite"></div>

  @include('partials.api-config')
  <script src="{{ asset('js/i18n.js') }}"></script>
  <script src="{{ asset('js/app.js') }}"></script>
  @stack('scripts')
</body>
</html>
