{{-- ==========================================================================
     API CONFIGURATION  --  *** ASSIGN BEFORE RUNNING ***
     --------------------------------------------------------------------------
     Every network call in the dashboard goes through App.request('<key>')
     and reads its URL from this file. Nothing is hard-coded in the views.

     * An endpoint with url: '' is "not assigned yet". Calling it shows a
       warning toast and logs the key to the browser console instead of failing.
     * Paths may contain placeholders such as {id}; they are filled from the
       `params` option:  App.request('owner.books.update', {params:{id: 7}, ...})
     * Set `baseUrl` once (no trailing slash) and keep the paths relative.
     * Auth: requests send  Authorization: Bearer <token>  (token saved after
       sign-in) and the Laravel CSRF header. Change this in public/js/app.js
       (App.request) if the backend uses cookie sessions instead.

     Expected shapes are documented next to each endpoint. List endpoints may
     return  [ ... ]  or  { data: [ ... ] }.
     ========================================================================== --}}
<script>
  window.APP_CONFIG = {
    // TODO: API base URL, e.g. 'https://api.example.com/api/v1'
    baseUrl: '/',

    // TODO: set to true once sign-in works. While false, every dashboard page
    // can be opened directly (useful for previewing the UI without a backend).
    requireAuth: false,

    endpoints: {

      /* ---------------- Authentication ---------------- */
      auth: {
        // body: { phone, password }
        // response: { data: { token, user: { name, role: 'owner' | 'borrower' } } }  ('borrower' is mapped to 'user' in Authentication.blade.php)
        login:  { method: 'POST', url: 'api/login' },   // TODO assign
        logout: { method: 'POST', url: 'api/logout' },   // TODO assign
      },

      /* ---------------- Shared (all roles) ---------------- */
      categories: {
        // response: [ { id, name } ]
        list: { method: 'GET', url: 'api/categories' },      // TODO assign
      },
      books: {
        // query: { search, category_id }   response: [ { id, name, category: { id, name }, category_id, author, quantity, price, description, cover_url?, is_favorite? } ]
        search: { method: 'GET', url: 'api/books' },    // TODO assign
        // path: {id}               response: one book object
        show:   { method: 'GET', url: 'api/books/{id}' },    // TODO assign
      },
      notifications: {
        // response: [ { id, title, body, read, created_at } ]
        // Backend creates: "days left to return" for borrowers, "new order request" for owners.
        list: { method: 'GET', url: 'api/notifications' },      // TODO assign
      },

      /* ---------------- Borrower (User) ---------------- */
      user: {
        orders: {
          // response: [ { id, status, payment_status, created_at, items: [ { book_name, return_date } ] } ]
          list:         { method: 'GET',   url: 'api/orders' },   // TODO assign
          // body: { items: [ { book_id, return_date } ], location: { address, lat, lng },
          //         payment: { method, details } }   (needs server approval)
          create:       { method: 'POST',  url: 'api/orders' },   // TODO assign
          // path: {id}   body: { status: 'preparing' | 'sent' | 'received' }
          updateStatus: { method: 'PATCH', url: 'api/orders/{id}/status' },   // TODO assign
        },
        favorites: {
          // response: same book objects as books.search
          list:   { method: 'GET',    url: 'api/favorites' },   // TODO assign
          // body: { book_id }
          add:    { method: 'POST',   url: 'api/favorites' },   // TODO assign
          // path: {id} = FAVORITE id (the id of the favorites row, not the book id)
          remove: { method: 'DELETE', url: 'api/favorites/{id}' },   // TODO assign
        },
        // query: { from, to }
        // response: { borrowed: [ { label, value } ], orders: [ { label, value } ] }
        reports: { method: 'GET', url: 'api/reports' },        // TODO assign
      },

      /* ---------------- Owner (the single app owner; also manages users) ---------------- */
      owner: {
        // response: { total_users, total_books, pending_orders, active_loans, unpaid_orders }
        stats: { method: 'GET', url: 'api/owner/stats' },          // TODO assign
        books: {
          // body: { name, category_id, author, quantity, price, description }
          create: { method: 'POST', url: 'api/books' },
          // path: {id}   body: same as create
          update: { method: 'PUT',  url: 'api/books/{id}' },
        },
        users: {
          // query: { search }   response: [ { id, name, phone, active, created_at } ]
          // The backend does not have these routes yet. Left empty on purpose: the Users page then shows
          // a "not assigned yet" message. Suggested routes: GET /api/users and PATCH /api/users/{id}.
          list:   { method: 'GET',   url: '' },                  // TODO assign
          // path: {id}   body: { active: true | false }
          toggle: { method: 'PATCH', url: '' },                  // TODO assign
        },
        orders: {
          // query: { status }
          // response: [ { id, user: { name, phone }, location, payment_info, status, payment_status, created_at,
          //               items: [ { book_name, return_date } ] } ]
          list:          { method: 'GET',   url: 'api/owner/orders' },   // TODO assign
          // path: {id}   body: { status }
          // NOTE: when status becomes 'sent' the BACKEND must reduce each book's quantity automatically.
          updateStatus:  { method: 'PATCH', url: 'api/owner/orders/{id}/status' },   // TODO assign
          // path: {id}   body: { payment_status: 'unpaid' | 'paid' }
          updatePayment: { method: 'PATCH', url: 'api/owner/orders/{id}/payment' },   // TODO assign
        },
        // query: { from, to }   response: { borrowed: [ { label, value } ], orders: [ { label, value } ] }
        // (covers the whole app)
        reports: { method: 'GET', url: 'api/owner/reports' },        // TODO assign
      },

    },
  };

  // Named web routes, so scripts never hard-code URLs.
  window.APP_ROUTES = {
    login:     @json(route('login')),
    userBook:  @json(route('user.books.show', ['id' => '__ID__'])),
    userOrders:@json(route('user.orders')),
    dashboards: {
      owner: @json(route('owner.dashboard')),
      user:  @json(route('user.dashboard')),
    },
  };
</script>
