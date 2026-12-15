{{-- Sidebar. Menu items depend on $role ('owner' | 'user').
     Each item: [route name, Material icon, i18n key]. --}}
@php
  $menus = [
    'owner' => [
      ['owner.dashboard',    'dashboard',    'nav.dashboard'],
      ['owner.users',        'group',        'nav.users'],
      ['owner.books',        'menu_book',    'nav.books'],
      ['owner.books.create', 'add_circle',   'nav.addBook'],
      ['owner.orders',       'receipt_long', 'nav.orders'],
      ['owner.reports',      'bar_chart',    'nav.reports'],
    ],
    'user' => [
      ['user.dashboard',     'explore',         'nav.browse'],
      ['user.orders.create', 'shopping_basket', 'nav.newOrder'],
      ['user.orders',        'receipt_long',    'nav.myOrders'],
      ['user.favorites',     'favorite',        'nav.favorites'],
      ['user.reports',       'bar_chart',       'nav.reports'],
    ],
  ];
@endphp

<aside class="sidebar" id="sidebar">
  <a class="brand" href="{{ route($role . '.dashboard') }}">
    <span class="brand-mark"><span class="material-symbols-outlined">auto_stories</span></span>
    <span class="brand-text" data-i18n="app.name">Book Lending</span>
  </a>
  <div class="role-tag" data-i18n="role.{{ $role }}">{{ ucfirst($role) }}</div>

  <nav class="nav">
    @foreach ($menus[$role] as [$routeName, $icon, $label])
      <a class="nav-link {{ request()->routeIs($routeName) ? 'is-active' : '' }}" href="{{ route($routeName) }}" data-i18n-title="{{ $label }}">
        <span class="material-symbols-outlined">{{ $icon }}</span>
        <span class="nav-label" data-i18n="{{ $label }}"></span>
      </a>
    @endforeach
  </nav>

  <div class="sidebar-footer">
    <button type="button" class="nav-link btn-block" style="background:none;border:0;cursor:pointer;font:inherit" data-action="logout" data-i18n-title="nav.logout">
      <span class="material-symbols-outlined">logout</span>
      <span class="nav-label" data-i18n="nav.logout"></span>
    </button>
  </div>
</aside>
