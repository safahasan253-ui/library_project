<header class="topbar">
  <button type="button" class="btn btn-ghost btn-icon menu-toggle" data-action="toggle-sidebar" data-i18n-title="common.menu">
    <span class="material-symbols-outlined">menu</span>
  </button>
  {{-- Folds the sidebar to icons only. Visible on wide screens only (see theme.css). --}}
  <button type="button" class="btn btn-ghost btn-icon sidebar-collapse-btn" data-action="toggle-sidebar-collapse" data-i18n-title="common.collapseMenu">
    <span class="material-symbols-outlined icon-flip" data-collapse-icon>menu_open</span>
  </button>
  <h1 class="topbar-title" data-i18n="@yield('title_key', 'nav.dashboard')"></h1>
  <div class="topbar-spacer"></div>

  @include('partials.toggles')

  {{-- Notifications (owner: new order requests, borrower: days left to return) --}}
    <div class="dropdown">
      <button type="button" class="btn btn-ghost btn-icon" style="position:relative" data-action="toggle-notifications" data-i18n-title="nav.notifications">
        <span class="material-symbols-outlined">notifications</span>
        <span class="notif-dot" id="notifCount" hidden>0</span>
      </button>
      <div class="dropdown-panel" id="notifPanel" hidden>
        <div class="dropdown-head" data-i18n="nav.notifications"></div>
        <div id="notifList"></div>
      </div>
    </div>
</header>
