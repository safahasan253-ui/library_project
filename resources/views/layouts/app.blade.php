{{-- ==========================================================================
     Dashboard layout (sidebar + topbar + content).
     Child views:
         @extends('layouts.app', ['role' => 'owner'])     // owner | user
         @section('title_key', 'nav.orders')              // i18n key for page title
         @section('content') ... @endsection
         @push('scripts') ... @endpush
     ========================================================================== --}}
<!DOCTYPE html>
<html lang="en" dir="ltr" data-theme="light">
<head>
  @include('partials.head')
  <title>{{ config('app.name', 'Book Lending') }}</title>
</head>
<body data-role="{{ $role }}" data-title-key="@yield('title_key', 'nav.dashboard')">

  <div class="app-shell">
    @include('partials.sidebar')
    <div class="main">
      @include('partials.topbar')
      <main class="content">
        @yield('content')
      </main>
    </div>
  </div>

  <div class="backdrop"></div>
  <div class="toast-stack" id="toastStack" aria-live="polite"></div>

  @include('partials.api-config')
  <script src="{{ asset('js/i18n.js') }}"></script>
  <script src="{{ asset('js/app.js') }}"></script>
  @stack('scripts')
</body>
</html>
