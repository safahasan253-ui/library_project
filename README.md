# Book Lending Dashboard: Developer Guide

A Laravel Blade dashboard for the book-lending Flutter app.
Two roles: the **Owner** (one person who owns and runs the whole app, so there is no separate admin) and **Borrowers**. A single sign-in page, light and dark themes,
English and Arabic (with RTL), and Material Symbols icons.

This guide explains every part of the code and what to edit when you want to change something.
Use the table of contents to jump to the part you need.

1. [Quick start](#1-quick-start)
2. [Project map](#2-project-map)
3. [How a page is built](#3-how-a-page-is-built)
4. [Connecting the API](#4-connecting-the-api-partialsapi-configbladephp)
5. [Changing colors and the theme](#5-changing-colors-and-the-theme-publiccssthemecss)
6. [Languages and translations](#6-languages-and-translations-publicjsi18njs)
7. [JavaScript reference](#7-javascript-reference-publicjsappjs)
8. [Layouts and partials](#8-layouts-and-partials)
9. [Every view, one by one](#9-every-view-one-by-one)
10. [Routes](#10-routes-routeswebphp)
11. [Common changes (recipes)](#11-common-changes-recipes)
12. [Known limits and security notes](#12-known-limits-and-security-notes)
13. [Troubleshooting](#13-troubleshooting)

---

## 1. Quick start

Blade files cannot be opened by double-clicking; they need a Laravel app.

```bash
composer create-project laravel/laravel booklend
```

Copy this project into it, keeping the paths:

| From this project | To your Laravel project |
|---|---|
| `resources/views/*` | `resources/views/` |
| `public/css`, `public/js` | `public/` |
| `routes/web.php` | `routes/web.php` (replace, or merge with yours) |

Then run it:

```bash
cd booklend
php artisan serve
```

Open `http://127.0.0.1:8000/login`. With `requireAuth: false` (the default), every dashboard page can be opened directly:

| Role | URLs |
|---|---|
| Sign-in | `/login` |
| Owner | `/owner`, `/owner/users`, `/owner/books`, `/owner/books/create`, `/owner/books/1/edit`, `/owner/orders`, `/owner/reports` |
| User | `/user`, `/user/books/1`, `/user/orders/new`, `/user/orders`, `/user/favorites`, `/user/reports` |

The icons and fonts load from Google Fonts, so the browser needs internet access. If Laravel shows a database or session error on first load, set `SESSION_DRIVER=file` in `.env`.

---

## 2. Project map

```
public/
  css/theme.css                    Colors, layout and all component styles (the only CSS file)
  js/app.js                        Shared behavior: theme, language, API calls, helpers
  js/i18n.js                       English and Arabic text
resources/views/
  Authentication.blade.php         The sign-in page (the only public page)
  layouts/
    app.blade.php                  Page shell for signed-in pages (sidebar + top bar)
    guest.blade.php                Page shell for the sign-in page
  partials/
    head.blade.php                 <head> contents: fonts, icons, theme.css, no-flash script
    api-config.blade.php           ALL API endpoints (fill this in before running)
    sidebar.blade.php              Side menu (items depend on the role)
    topbar.blade.php               Top bar: menu buttons, language, theme, notifications
    toggles.blade.php              The language button and the theme button
    orders-table.blade.php         Orders table (owner and user versions)
    books-table.blade.php          Searchable books table (Owner Books page)
    reports-panel.blade.php        Date filter and the two report charts
  Owner/                           dashboard, users, books, book-form, orders, reports
  User/                            dashboard, book-details, new-order, orders, favorites, reports
routes/web.php                     One route per page
```

---

## 3. How a page is built

Every dashboard page follows the same pattern:

```blade
@extends('layouts.app', ['role' => 'owner'])    {{-- which role's sidebar to show --}}
@section('title_key', 'nav.orders')              {{-- translation key for the page title --}}

@section('content')
  ... the page HTML ...
@endsection

@push('scripts')
  <script> ... page-specific JavaScript ... </script>
@endpush
```

| Part | What it does |
|---|---|
| `@extends('layouts.app', ['role' => '...'])` | Wraps the page in the sidebar and top bar. Role is `owner` or `user`. |
| `@section('title_key', '...')` | Sets the title in the top bar and the browser tab. Must be a key from `i18n.js`. |
| `@section('content')` | The main area of the page. |
| `@push('scripts')` | Adds this page's JavaScript at the end of the layout, after `app.js` has loaded. |

**The data flow on every page is the same:**
1. The view renders an empty shell (a table, a grid, stat tiles).
2. The page script calls `App.request('some.endpoint')`.
3. The response goes through `App.rows()` (lists) or `App.one()` (single objects).
4. The script builds the HTML and puts it into the page.
5. The script also listens for `app:langchange` and re-renders, so changing language updates the data that JavaScript built.

---

## 4. Connecting the API (`partials/api-config.blade.php`)

This is the **only** file where you enter URLs. Nothing is hard-coded in the views.

### 4.1 The two top-level settings

```js
window.APP_CONFIG = {
  baseUrl: '',          // e.g. 'https://api.example.com/api/v1'  (no trailing slash)
  requireAuth: false,   // true = pages redirect to /login when there is no token
  endpoints: { ... }
};
```

| Setting | Meaning |
|---|---|
| `baseUrl` | Added in front of every endpoint path. Leave empty if the API is on the same domain and paths are absolute. |
| `requireAuth` | `false` lets you preview every page with no backend. Set to `true` once login works. |

### 4.2 Endpoint format

```js
list: { method: 'GET', url: '' },     // TODO assign
```

| Field | Meaning |
|---|---|
| `method` | `GET`, `POST`, `PUT`, `PATCH` or `DELETE`. Change it if the backend uses another method. |
| `url` | The path, relative to `baseUrl`. An empty string means "not assigned yet". |

- Paths can contain placeholders: `'api/owner/orders/{id}/status'`. The page fills `{id}` for you.
- **`baseUrl` and paths work together.** The project currently uses `baseUrl: '/'` with paths written **without** a leading slash (`'api/login'`), which gives `/api/login` from every page. If you keep `baseUrl: '/'`, never start a path with `/`, because `//api/login` is read as another website. If you prefer, set `baseUrl: ''` and write every path with a leading slash (`'/api/login'`).
- **Unassigned endpoint:** the page does not crash. It shows a warning toast ("API endpoint not assigned yet: owner.orders.list") and writes the key to the browser console.
- Query strings (search text, filters, dates) are added automatically. Empty values are skipped.

### 4.3 Every endpoint, what sends it, and what it must return

| Key | Method | Used by | Request | Response |
|---|---|---|---|---|
| `auth.login` | POST | Sign-in | `{ phone, password }` | `{ data: { token, user: { name, role: 'owner'\|'borrower' } } }` (the page maps `borrower` to the dashboard's `user`) |
| `auth.logout` | POST | Sign out button | `{}` | anything (the browser signs out even if this fails) |
| `categories.list` | GET | Book filters, book form | none | `[ { id, name } ]` |
| `books.search` | GET | Browse, books tables | `search`, `category_id` (a number) | `[ { id, name, category: { id, name }, category_id, author, quantity, price, description, cover_url?, is_favorite? } ]` |
| `books.show` | GET | Book details, edit form | path `{id}` | one book object |
| `notifications.list` | GET | Bell icon (owner, user) | none | `[ { id, title, body, read, created_at } ]` |
| `user.orders.list` | GET | My orders | none | `[ { id, status, payment_status, created_at, items: [ { book_name, return_date } ] } ]` |
| `user.orders.create` | POST | New order | `{ items: [ { book_id, return_date } ], location: { address, lat, lng }, payment: { method, details } }` | the created order |
| `user.orders.updateStatus` | PATCH | My orders | path `{id}`, `{ status }` | anything |
| `user.favorites.list` | GET | Favorites | none | `[ { id, book_id, book: {...} } ]` (the page uses the nested `book` and keeps `id` as `favorite_id`) |
| `user.favorites.add` | POST | Heart button | `{ book_id }` | anything |
| `user.favorites.remove` | DELETE | Heart button | path `{id}` = the **favorite's** id (not the book id) | anything |
| `user.reports` | GET | User reports | `from`, `to` | `{ borrowed: [ { label, value } ], orders: [ { label, value } ] }` |
| `owner.stats` | GET | Owner dashboard | none | `{ total_users, total_books, pending_orders, active_loans, unpaid_orders }` |
| `owner.users.list` | GET | Owner Users page | `search` | `[ { id, name, phone, active, created_at } ]` |
| `owner.users.toggle` | PATCH | Owner Users page | path `{id}`, `{ active: true\|false }` | anything |
| `owner.books.create` | POST | Add book | `{ name, category_id, author, quantity, price, description }` | the created book |
| `owner.books.update` | PUT | Edit book | path `{id}`, same body | the updated book |
| `owner.orders.list` | GET | Owner orders and dashboard | `status` | `[ { id, user: { name, phone }, location, payment_info, status, payment_status, created_at, items: [...] } ]` |
| `owner.orders.updateStatus` | PATCH | Owner orders | path `{id}`, `{ status }` | anything |
| `owner.orders.updatePayment` | PATCH | Owner orders | path `{id}`, `{ payment_status }` | anything |
| `owner.reports` | GET | Owner reports (whole app) | `from`, `to` | same shape as `user.reports` |

**Allowed values**
- Order `status`: `preparing`, `sent`, `received`.
- `payment_status`: `unpaid`, `paid`.
- List endpoints may return `[ ... ]`, `{ data: [ ... ] }` or `{ data: { data: [ ... ] } }` (Laravel pagination). All three work.
- Single-object endpoints may return `{ ... }` or `{ data: { ... } }`.

**Backend responsibilities (not done in the browser)**
- When an order becomes `sent`, the backend must reduce the stock of each book. The owner orders page shows a note about this.
- The backend must create notifications: "days left to return" for borrowers and "new order request" for the owner.
- **Endpoints marked `url: ''`** (the new `owner.users.*`, and any others you leave empty) have no backend route yet. The page shows a yellow "not assigned yet" message instead of a red error. Fill them in when the route exists.
- For `owner.books.create` and `owner.books.update` the dashboard calls the same routes as the app: `POST api/books` and `PUT api/books/{id}`. Those routes are protected by the `role:owner` middleware.
- The server must approve or reject new orders. The dashboard only sends the request.

### 4.4 The second block: `window.APP_ROUTES`

```js
window.APP_ROUTES = { login: ..., userBook: ..., userOrders: ..., dashboards: { owner, user } };
```

These are page addresses generated by Laravel's `route()` helper, so the JavaScript never hard-codes URLs. `userBook` contains `__ID__`, which the book card replaces with the real book id. If you rename a route in `routes/web.php`, update the name here too.

---

## 5. Changing colors and the theme (`public/css/theme.css`)

### 5.1 File layout

| Section | Lines (approx.) | Contents |
|---|---|---|
| Header comment | 1 to 45 | Explains the system and maps your palette-sheet labels to token names |
| 1. Light palette | `:root, [data-theme="light"]` | Every color for light mode |
| 2. Dark palette | `[data-theme="dark"]` | The same names with dark values |
| 3. Non-color tokens | | Fonts, radius, sidebar width, content width |
| 4. Base / reset | | Body, headings, links, focus ring, the icon font class |
| 5. Layout | | Sidebar, collapsed sidebar, top bar, content area, sign-in layout |
| 6. Components | | Buttons, cards, stat tiles, forms, tables, badges, book cards, dropdown, toasts, cart rows |
| 7. Reports chart | | The pure-CSS bar chart |
| 8. RTL | | Fixes for Arabic that logical properties cannot cover |
| 9. Responsive | | Rules for tablets and phones |

**The rule:** below section 2 there are no hard-coded colors. Everything uses `var(--token)`. To re-color the app you only edit sections 1 and 2.

### 5.2 Color tokens

Change the hex value in **both** blocks (light and dark).

| Token | Used for |
|---|---|
| `--bg` | Page background ("Ground" on your palette sheet) |
| `--bg-alt` | Table headers, row hover, subtle fills |
| `--surface` | Cards, sidebar, top bar, inputs |
| `--surface-raised` | Dropdown and toast backgrounds |
| `--border`, `--border-strong` | Normal borders; input borders and heavier dividers |
| `--text`, `--text-muted`, `--text-faint` | Main text; secondary text; placeholders and hints |
| `--primary` | Main buttons, active filter chip, logo square |
| `--primary-hover` | Primary button on hover |
| `--primary-soft` | Tinted background of the active menu item and primary badges |
| `--primary-text` | Links, and text sitting on `--primary-soft` |
| `--on-primary` | Text on primary buttons |
| `--accent`, `--accent-soft`, `--on-accent` | Terracotta accent button, notification count dot |
| `--accent-text` | Accent used as text or icon color (badges, stat icons). Darker than `--accent` in light mode so it stays readable |
| `--warning` / `--warning-soft` / `--warning-text` | "Due soon" and "Preparing" statuses |
| `--danger` / `--danger-soft` | Late, unpaid, errors, delete buttons |
| `--success` / `--success-soft` / `--success-text` | "Received" and "Paid" statuses |
| `--info` / `--info-soft` | "Sent" status, info notices |
| `--focus-ring` | Glow around a focused input |
| `--shadow-sm`, `--shadow-md` | Card shadows |
| `--overlay` | Dark layer behind the mobile menu |

### 5.3 Switching to another palette from your sheet

| Sheet label | Token |
|---|---|
| Ground | `--bg` |
| Primary (Actions) | `--primary` (and a darker shade for `--primary-hover`) |
| Accent | `--accent` |
| Status Due | `--warning` |
| Status Late | `--danger` |
| Ink | `--text` |

After changing colors, check that text is still readable. The text tokens must keep a contrast ratio of at least 4.5 to 1 against their background (use any online contrast checker). The current palette was checked for this in both modes.

### 5.4 Other tokens (section 3)

| Token | Meaning |
|---|---|
| `--font-body`, `--font-display`, `--font-mono` | Font stacks. Arabic switches to Cairo automatically through `html[lang="ar"]`. |
| `--radius-sm`, `--radius`, `--radius-lg` | Corner roundness for buttons, cards, large cards |
| `--sidebar-w` | Width of the full sidebar (260px) |
| `--topbar-h` | Top bar height (64px) |
| `--content-max` | Maximum width of the page content (1200px) |
| `--transition` | Speed of hover effects |

To change fonts, update both the stack here and the Google Fonts link in `partials/head.blade.php`.

### 5.5 How dark mode works

The attribute `data-theme="dark"` on the `<html>` element activates the dark token block. `app.js` sets it when the theme button is clicked and saves the choice in `localStorage` under `bl_theme`. On the first visit the theme follows the device setting (`prefers-color-scheme`).

### 5.6 Sidebar and layout styles

| Class | Purpose |
|---|---|
| `.app-shell` | Two-column grid: sidebar and main area |
| `.sidebar` | Sticky full-height menu. On screens up to 960px it becomes a slide-in drawer |
| `.brand`, `.brand-mark`, `.role-tag` | Logo, logo square, role label under the logo |
| `.nav`, `.nav-link`, `.is-active` | Menu list, each item, the current page |
| `.sidebar-footer` | The sign-out area, pinned to the bottom |
| `.topbar` | Sticky top bar |
| `.btn.menu-toggle` | Hamburger that opens the drawer (phones and tablets only) |
| `.btn.sidebar-collapse-btn` | Button that folds the sidebar (wide screens only) |
| `.content` | Page content wrapper (centered, max width) |
| `.page-header` | Title row at the top of each page |
| `.backdrop` | Dark layer behind the open mobile drawer |
| `.auth-shell`, `.auth-card` | Sign-in page layout and card |

### 5.7 The collapsible sidebar (wide screens only)

Everything is inside `@media (min-width: 961px)`, so phones and tablets never see it.

```css
html.sidebar-collapsed { --sidebar-w: 76px; }
```

- **Change the collapsed width:** edit `76px`.
- **How it works:** the top-bar button adds the class `sidebar-collapsed` to `<html>`. The CSS then shrinks `--sidebar-w` and hides the text elements `.brand-text`, `.nav-label` and `.role-tag`. The icons stay, and hovering shows the page name as a tooltip.
- **Memory:** the choice is saved in `localStorage` under `bl_sidebar` (`collapsed` or `expanded`). `head.blade.php` re-applies it before the page paints, so the sidebar does not jump on load.
- **To make a new menu element hide when collapsed,** give it one of the hidden classes or add its class to that rule.

### 5.8 Responsive rules (section 9)

| Breakpoint | What changes |
|---|---|
| up to 960px | One column layout. The sidebar becomes an off-canvas drawer opened by the hamburger. The drawer is `visibility: hidden` while closed so keyboard users cannot tab into it. The collapse button is hidden. Book details stack vertically. |
| up to 560px | Smaller paddings, cart rows stack, sign-in card gets tighter padding |

### 5.9 Empty states ("Nothing to show yet")

- The `.empty` class styles the centered message with an icon.
- For tables, `App.tableEmpty()` (in `app.js`) hides the whole table and its horizontal scroll area when there are no rows, and shows the message as a normal block in its place. On a phone this means the message can no longer slide sideways with the table. When rows arrive, the table returns.

### 5.10 RTL (section 8)

Most styles use logical properties (`margin-inline-start`, `inset-inline-end`, `text-align: start`, `border-inline-end`), so they flip by themselves when `<html dir="rtl">`. Section 8 only handles what cannot flip automatically:

| Rule | Purpose |
|---|---|
| `.icon-flip` | Mirrors direction icons (arrows). Add this class to any arrow or chevron icon. |
| `.ltr` | Keeps phone numbers and codes left-to-right inside Arabic text |
| number, tel and date inputs | Align to the end in RTL |
| mobile drawer | Slides in from the right in Arabic (`[dir="rtl"] .sidebar`) |

When you write new CSS, prefer `inline-start` / `inline-end` over `left` / `right` so Arabic keeps working.

---

## 6. Languages and translations (`public/js/i18n.js`)

```js
window.I18N = {
  en: { 'nav.orders': 'Orders', ... },
  ar: { 'nav.orders': 'الطلبات', ... }
};
```

### 6.1 Using translations

| Where | How |
|---|---|
| HTML text | `<span data-i18n="nav.orders"></span>` |
| Input placeholder | `<input data-i18n-placeholder="books.searchPlaceholder">` |
| Tooltip and screen-reader label | `<button data-i18n-title="common.menu">` |
| JavaScript | `App.t('nav.orders')` |
| With a number or name | `App.t('common.daysLeft', { n: 3 })` for the string `'{n} days left'` |

If a key is missing in Arabic, English is shown. If it is missing in both, the key itself is shown (a quick way to spot a typo).

### 6.2 Adding or changing text

1. Add the key in **both** `en` and `ar`.
2. Use it in the view with `data-i18n="your.key"`.

Key names are grouped by prefix: `nav.*` (menu), `auth.*` (sign-in), `common.*` (shared words), `status.*`, `book.*`, `order.*`, `reports.*`, `users.*`, `owner.*`, `user.*`, `toast.*`.

### 6.3 The language button

`toggle-lang` in `app.js` calls `setLang()`, which:
1. Saves the choice (`bl_lang`).
2. Sets `<html lang="ar" dir="rtl">` or `<html lang="en" dir="ltr">`.
3. Re-translates every `data-i18n` element.
4. Fires `app:langchange`, so tables and cards built by JavaScript re-render in the new language.

The button label always shows the *other* language ("العربية" while in English, "English" while in Arabic).

### 6.4 Adding a third language

1. Add a new block (for example `fr`) in `i18n.js`.
2. In `app.js`, change `lang()` and `setLang()` (they currently accept only `en` and `ar`) and decide which languages are right-to-left.
3. Change the language button so it cycles through three languages.
4. Add a font for the language in `theme.css` section 3, like the existing `html[lang="ar"]` rule.

---

## 7. JavaScript reference (`public/js/app.js`)

The file is wrapped in one function and exposes a single object, `window.App`.

### 7.1 Storage keys (localStorage)

| Key | Stores |
|---|---|
| `bl_theme` | `light` or `dark` |
| `bl_lang` | `en` or `ar` |
| `bl_sidebar` | `collapsed` or `expanded` |
| `bl_token` | Sign-in token |
| `bl_role` | Role returned at sign-in |
| `bl_cart` | The borrower's current order (books and return dates) until it is sent |

All reads and writes are wrapped in `try/catch`, so the app still works if the browser blocks storage.

### 7.2 Functions on `App`

| Function | What it does |
|---|---|
| `App.t(key, vars)` | Translate a key |
| `App.lang()` | Returns `'en'` or `'ar'` |
| `App.setLang(l)` | Switch language |
| `App.theme()` / `App.setTheme(t)` | Read or set the theme |
| `App.translateDom(scope)` | Translate everything inside an element. Call it after inserting new HTML that contains `data-i18n` |
| `App.request(key, opts)` | Call an endpoint from `api-config`. `opts`: `query`, `params`, `body`. Returns a promise that resolves to the data, or `null` on failure (a toast explains why). Never throws |
| `App.rows(res)` | Turn any list response into a plain array |
| `App.one(res)` | Turn any single-object response into an object |
| `App.toast(msg, type)` | Show a message. Types: `success`, `error`, `warning`, or none |
| `App.esc(text)` | Escape HTML. **Always use it for data from the API** before putting it in HTML strings |
| `App.qs(sel)`, `App.qsa(sel)` | Shortcuts for `querySelector` and `querySelectorAll` |
| `App.badge(status)` | Colored pill for an order or payment status |
| `App.dueBadge(date)` | Pill saying "N days left" (orange at 2 days or less) or "Overdue N d" (red) |
| `App.money(v)` | Format a number (no currency symbol) |
| `App.fmtDate(v)` | Format a date in the current language |
| `App.daysLeft(date)` | Whole days from today until a date (negative = overdue) |
| `App.emptyRow(cols, icon)` | HTML for an empty table row (kept for custom tables) |
| `App.tableEmpty(tbody, isEmpty, icon)` | Hide a table and show the non-scrolling empty message, or restore the table |
| `App.statusSelect(kind, id, current)` | Dropdown to change a `status` or `payment` value |
| `App.bookCard(book)` | HTML for one book card (cover, name, author, category, price, stock, heart) |
| `App.barChart(el, data, accent)` | Draw a bar chart from `[ { label, value } ]` |
| `App.cart` | `get()`, `set()`, `add(book, returnDate)`, `remove(id)`, `clear()` for the borrower's order |
| `App.logout(silent)` | Sign out. Clears the token and goes to the sign-in page |
| `App.onRender(fn)` | Run `fn` now and again on every language change |
| `App.storage` | Safe localStorage helpers and the key names |

### 7.3 What `app.js` does when the page loads (`init`)

1. Syncs the collapse-button icon with the saved sidebar state.
2. Syncs the theme-button icon with the theme applied by `head.blade.php`.
3. Translates the page and sets the browser tab title.
4. Wires every button that has a `data-action`.
5. For signed-in pages (those with `data-role` on `<body>`): runs the auth guard and loads notifications.

### 7.4 Buttons wired by `data-action`

| `data-action` | Result |
|---|---|
| `toggle-lang` | Switch language |
| `toggle-theme` | Switch light and dark |
| `toggle-sidebar` | Open or close the mobile drawer |
| `toggle-sidebar-collapse` | Fold or unfold the wide-screen sidebar |
| `logout` | Sign out |
| `toggle-notifications` | Open or close the bell panel (loads notifications when opened) |

Clicking the dark backdrop closes the drawer. Clicking outside the bell panel closes it.

### 7.5 How `App.request` works

1. Looks up the endpoint by key (for example `owner.orders.list`).
2. If its `url` is empty: shows a warning toast and returns `null`.
3. Fills `{id}`-style placeholders from `params`, adds `baseUrl`, adds the query string.
4. Sends headers: `Accept: application/json`, `Accept-Language` (current language), `Authorization: Bearer <token>` if a token exists, and `X-CSRF-TOKEN` **only when the request goes to the same site** (a relative URL).
5. Sends `body` as JSON.
6. If the response is `401` and `requireAuth` is on: signs out and redirects to the sign-in page.
7. If the response is not OK: shows the server's `message` (or a generic error) as a toast and returns `null`.
8. On a network failure: shows a network error toast and returns `null`.

**To use cookie sessions instead of a token,** remove the `Authorization` line in this function and add `credentials: 'include'` to the `init` object. Your backend then needs the correct CORS settings.

### 7.6 Authentication guard

`guard(role)` runs only when `requireAuth` is `true`. If there is no token, or the stored role does not match the page's role, the user is sent to `/login`. This is a **browser-side convenience, not real security**. The API must enforce permissions on the server (see section 12).

---

## 8. Layouts and partials

### 8.1 `layouts/app.blade.php`

Shell for every signed-in page.

| Part | Purpose |
|---|---|
| `<html lang="en" dir="ltr" data-theme="light">` | Defaults. The inline script in `head.blade.php` replaces them with the saved values before the page shows |
| `@include('partials.head')` | Fonts, icons, styles, no-flash script |
| `<body data-role data-title-key>` | `data-role` enables the guard and notifications. `data-title-key` sets the browser tab title |
| `.app-shell` containing the sidebar, top bar and `<main class="content">` | The layout grid |
| `.backdrop` | The layer behind the mobile drawer |
| `#toastStack` | Where toasts appear |
| `partials.api-config`, `i18n.js`, `app.js`, then `@stack('scripts')` | Script order matters: config, then translations, then app code, then page scripts |

### 8.2 `layouts/guest.blade.php`

Same idea for the sign-in page: a top row with the language and theme buttons, and a centered card.

### 8.3 `partials/head.blade.php`

| Part | Purpose |
|---|---|
| `csrf-token` meta | Laravel token read by `App.request` for same-site calls |
| Inline script | Reads `bl_theme`, `bl_lang` and `bl_sidebar` from localStorage and sets `data-theme`, `lang`, `dir` and the `sidebar-collapsed` class **before first paint**. Keep it inline and in the `<head>`; moving it to a file or the end of the page brings back a flash of the wrong theme |
| Google Fonts link | Inter, Fraunces and Cairo |
| Material Symbols link | The icon font. `:FILL@0..1` is needed so the favorite heart can switch between outline and filled |
| `theme.css` link | The stylesheet |

**To load fewer icons** (the full set is about 295 KB), add `&icon_names=` followed by a comma-separated, alphabetically sorted list of every icon name used in the views.

### 8.4 `partials/sidebar.blade.php`

A `$menus` array defines the menu for each role. Each item is `[route name, Material icon name, translation key]`:

```php
['owner.orders', 'receipt_long', 'nav.orders'],
```

- **Add a menu item:** add a line to the role's list (and the route in `routes/web.php`, and the key in `i18n.js`).
- **Change an icon:** change the second value to any name from <https://fonts.google.com/icons>.
- **The current page is highlighted** by `request()->routeIs(...)`. Each link also has `data-i18n-title`, which provides the tooltip shown when the sidebar is collapsed.
- The text parts use the classes `.brand-text`, `.nav-label` and `.role-tag`, which the collapsed state hides.

### 8.5 `partials/topbar.blade.php`

Left to right (flipped in Arabic): hamburger (small screens), fold button (wide screens), page title, spacer, language and theme buttons, notification bell. The bell is shown for both roles. The count dot (`#notifCount`) is hidden until there are unread notifications.

### 8.6 `partials/toggles.blade.php`

The language button (shows the other language's name) and the theme button (icon changes between `dark_mode` and `light_mode`). Used by both layouts.

### 8.7 `partials/orders-table.blade.php`

Reusable orders table. Include it with parameters:

```blade
@include('partials.orders-table', ['listKey' => 'owner.orders.list', 'mode' => 'owner'])
@include('partials.orders-table', ['listKey' => 'owner.orders.list', 'mode' => 'owner', 'limit' => 5])
```

| Parameter | Meaning |
|---|---|
| `listKey` | Endpoint that returns the orders |
| `mode` | `owner`: can change order status **and** payment status. `user`: can change order status only, no borrower or location columns. Any other value: read-only |
| `limit` | Optional. Show only the first N rows and hide the status filter (used for dashboard "recent orders") |

Inside: it lists each book with its return date and a due badge (hidden once the order is `received`). Changing a dropdown sends `owner.orders.updateStatus`, `owner.orders.updatePayment` or `user.orders.updateStatus` and then reloads.

### 8.8 `partials/books-table.blade.php`

Searchable books table. Parameter `editable`: `true` adds an Edit button (the Owner page uses it), `false` makes the table read-only. Search text is debounced by 350 ms. The category dropdown is filled from `categories.list`.

### 8.9 `partials/reports-panel.blade.php`

Date range form and two charts (borrowed books, orders) with totals. Parameter `endpoint` is the API key (`'owner.reports'` or `'user.reports'`).

---

## 9. Every view, one by one

### 9.1 Sign-in: `Authentication.blade.php`

- Fields: phone number and password. **No sign-up** (accounts are created in the mobile app).
- On submit it calls `auth.login`, stores the token and role, then redirects to `APP_ROUTES.dashboards[role]`.
- It shows an error line for empty fields or an unknown role. Failed logins show the server's message as a toast.
- **To sign in with email instead of phone:** change the input type and name, the label key `auth.phone`, and the field sent in `auth.login`.

### 9.2 Owner (`Owner/`)

The owner is the single person who owns and runs the app, so this one role covers everything an admin would normally do: books, orders, payments, reports and user accounts.

| View | Shows | API |
|---|---|---|
| `dashboard` | Stat tiles (borrowers, books, pending orders, active loans, unpaid orders), "Add a book" button, latest 5 orders | `owner.stats`, `owner.orders.list` |
| `users` | Searchable list of borrowers with an Activate or Deactivate button | `owner.users.list`, `owner.users.toggle` |
| `books` | All books with search by name or author, a category filter, and an Edit button | `categories.list`, `books.search` |
| `book-form` | Add or edit a book: name, category, author, quantity, price, description | `owner.books.create`, `owner.books.update`, `books.show`, `categories.list` |
| `orders` | All incoming orders; change order status and payment status | `owner.orders.list`, `owner.orders.updateStatus`, `owner.orders.updatePayment` |
| `reports` | Borrowed books and orders across the whole app | `owner.reports` |

`book-form` serves both `/owner/books/create` (empty) and `/owner/books/{id}/edit` (loads the book first). The category field is a dropdown filled from `categories.list`. It sends `category_id` (a number), which is what the backend expects, and the edit form fills the dropdown **before** selecting the book's category. There is no page for creating categories yet; add them through the API.

**Users page:** the backend does not have routes for it yet (`owner.users.list` and `owner.users.toggle` are empty in `api-config`). Until they exist the page shows the "not assigned yet" message. It expects an `active` flag on each user.

### 9.3 User / borrower (`User/`)

| View | Shows | API |
|---|---|---|
| `dashboard` | Browse books: search, category chips, book cards with a heart button | `categories.list`, `books.search`, `user.favorites.add`, `user.favorites.remove` |
| `book-details` | One book with description, price, stock, return date picker, "Add to my order", favorite button | `books.show`, `user.favorites.*` |
| `new-order` | Books in the order (each with a return date), delivery address or current location, payment method and details, Send | `user.orders.create` |
| `orders` | The borrower's orders with return dates and days left; can change order status | `user.orders.list`, `user.orders.updateStatus` |
| `favorites` | Saved books | `user.favorites.list`, `user.favorites.remove` |
| `reports` | The borrower's own reports | `user.reports` |

**The order cart** lives in the browser (`bl_cart`). "Add to my order" on a book page saves the book and its return date there. The "New order" page lists the cart, lets the user change or remove dates, and sends everything in one `user.orders.create` call. After a successful send the cart is cleared.

**Location:** the "Use my current location" button uses the browser geolocation (it needs HTTPS or `localhost`) and sends `lat` and `lng` with the address.

**Payment:** the method options (cash, bank transfer, card) are in `User/new-order.blade.php` and their labels in `i18n.js` (`order.payCash`, etc.). Edit them to match what the app supports. Do not collect real card numbers in this form; send only a reference unless a payment provider is integrated.

---

## 10. Routes (`routes/web.php`)

All routes only return views (`Route::view`). The data comes from the API through JavaScript.

| Group | Prefix | Route-name prefix |
|---|---|---|
| Owner | `/owner` | `owner.` |
| User | `/user` | `user.` |

`/` redirects to `/login`. Routes with an `{id}` (`/owner/books/{id}/edit`, `/user/books/{id}`) pass it to the view as `$bookId`.

**To add a page:**
1. Create the view file.
2. Add a route in `web.php`.
3. Add a menu item in `sidebar.blade.php`.
4. Add its translation keys in `i18n.js`.

Folder names must match exactly (`Owner`, `User`) because Linux servers are case-sensitive.

---

## 11. Common changes (recipes)

| I want to... | Do this |
|---|---|
| Change the main color | `--primary` (and `--primary-hover`, `--primary-soft`, `--primary-text`) in both blocks of `theme.css` |
| Change the page background | `--bg` in both blocks |
| Make corners rounder or sharper | `--radius-sm`, `--radius`, `--radius-lg` |
| Change the fonts | `--font-body`, `--font-display` and the Google Fonts link in `head.blade.php` |
| Change the app name | `app.name` in `i18n.js` (both languages) |
| Change the logo icon | `auto_stories` in `sidebar.blade.php` and `Authentication.blade.php` |
| Change the collapsed sidebar width | `--sidebar-w: 76px` in the collapsed block |
| Change the full sidebar width | `--sidebar-w: 260px` in section 3 |
| Start with the sidebar collapsed | In `head.blade.php`, treat an empty `bl_sidebar` as collapsed |
| Make dark the default | In `head.blade.php`, replace the `prefers-color-scheme` check with `'dark'` |
| Add a menu item | `sidebar.blade.php` (see 8.4) |
| Add a stat tile | Copy a `.card.stat` block, give it a `data-stat="your_field"`, and return that field from the stats endpoint |
| Add a column to a table | Add a `<th>` in the partial and a `<td>` in the row template in the same file |
| Add an order status | `STATUS_BADGE` and `statusSelect` in `app.js`, plus `status.*` keys in `i18n.js` |
| Change days-left warning threshold | `n <= 2` in `App.dueBadge` |
| Add a currency symbol | Edit `App.money` in `app.js` |
| Change the date format | Edit `App.fmtDate` in `app.js` |
| Change toast duration | `4500` in `App.toast` |
| Change search delay | `350` in the `setTimeout` of the books and users views |
| Use cookie sessions instead of a token | See 7.5 |
| Show a book cover | Return `cover_url` from the API; cards and the details page already display it |

---

## 12. Known limits and security notes

- **Server-side permissions are required.** The role guard in the browser only hides pages. Anyone can open `/owner` by typing it. The API must check the role on every request (your `role:owner` middleware does this for the book and category routes).
- **The token is stored in `localStorage`.** This is simple, but any script injected into the page could read it. All API data is escaped with `App.esc()`, so keep doing that for anything you add. If your backend supports it, HttpOnly cookies are safer (see 7.5).
- **Only one owner account must exist.** Your registration endpoint currently accepts `role: owner` from anyone, so a stranger could register as an owner and manage books and categories (and users, once that page has a backend). Remove `owner` from the allowed roles in `AuthController::register` (borrowers only) and create the owner account yourself, for example with a seeder or `php artisan tinker`.
- **Use HTTPS in production.** Geolocation also requires it.
- **Fonts and icons come from Google.** For an offline or private deployment, download the fonts and host them yourself.
- **Reports** show bar charts only and take simple `{ label, value }` rows. For richer charts, replace `App.barChart` with a chart library.
- **No pagination.** Lists load everything the API returns. Add paging on the backend and extend the page scripts when the data grows.
- **Single currency.** Prices are shown as plain numbers.
- **The "days left" calculation uses the browser's date.** A wrong device clock gives wrong values. Notifications about return dates should come from the backend.
- **This guide was written without running the app inside Laravel.** The code was checked for JavaScript syntax, Blade directive pairing, missing translation keys, undefined API keys and color contrast, but not visually in a browser. Test each page after connecting the API.

---

## 13. Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| Icons appear as words ("dashboard", "menu_book") | The Material Symbols font did not load. Check the internet connection and the link in `head.blade.php` |
| Page shows English keys like `nav.orders` | Key missing from `i18n.js`, or `i18n.js` did not load before `app.js` |
| Toast says "API endpoint not assigned yet" | Fill the matching `url` in `api-config.blade.php` |
| Every page redirects to `/login` | `requireAuth` is `true` and there is no token. Sign in, or set it to `false` while previewing |
| Sign-in does nothing | The login response has no `token` field, or the user's `role` is not `owner` or `borrower`. Open the browser console and network tab |
| `419 Page Expired` on API calls | The API is on the same Laravel app and CSRF is enforced. Exclude the API routes from CSRF or send them through `routes/api.php` |
| CORS error in the console | The API is on another domain. Allow the dashboard's origin in the backend CORS settings, and allow the `Authorization` header |
| 404 for `/css/theme.css` | Files are not inside Laravel's `public/` folder |
| Wrong view is found ("View [Owner.books] not found") | Folder name case differs from the route. Use `Owner` and `User` exactly |
| Theme or language flashes on load | The inline script in `head.blade.php` was moved or removed |
| Arabic looks wrong | `<html dir>` is not changing. Check that `app.js` loads and that no cached old version is used (hard refresh) |
| Collapsed sidebar does not remember | The browser blocks localStorage (private mode) |
| Heart icon is outline only when favorited | The Material Symbols link lost `:FILL@0..1` |
