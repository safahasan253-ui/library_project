{{-- ==========================================================================
     API CONFIGURATION  --  *** ASSIGN BEFORE RUNNING ***
     --------------------------------------------------------------------------
     Every network call in the dashboard goes through App.request('<key>')
     and reads its URL from this file. Nothing is hard-coded in the views.

     * An endpoint with url: '' is "not assigned yet". Calling it shows a
       warning toast and logs the key to the browser console instead of failing.
     * Paths may contain placeholders such as {id}; they are filled from the
       `params` option:  App.request('owner.books.update', {params:{id: 7}, ...})
     * Set `baseUrl` once (no trailing slash); every path below starts with a slash.
     * Auth: requests send  Authorization: Bearer <token>  (token saved after
       sign-in) and the Laravel CSRF header. Change this in public/js/app.js
       (App.request) if the backend uses cookie sessions instead.

     Expected shapes are documented next to each endpoint. List endpoints may
     return  [ ... ]  or  { data: [ ... ] }.
     ========================================================================== --}}
<script>
  window.APP_CONFIG = {
    // TODO: replace TEAMMATE-IP with the backend address, no trailing slash, e.g. 'http://192.168.1.20:8000'
    baseUrl: 'http://192.168.1.5:8000',

    // TODO: set to true once sign-in works. While false, every dashboard page
    // can be opened directly (useful for previewing the UI without a backend).
    requireAuth: false,

    endpoints: {

      /* ---------------- Authentication ---------------- */
      auth: {
        // body: { phone, password }
        // response: { data: { token, user: { name, role: 'owner' | 'borrower' } } }  ('borrower' is mapped to 'user' in Authentication.blade.php)
        login:  { method: 'POST', url: '/api/login' },   // TODO assign
        logout: { method: 'POST', url: '/api/logout' },   // TODO assign
      },

      /* ---------------- Shared (all roles) ---------------- */
      categories: {
        // response: [ { id, name } ]
        list: { method: 'GET', url: '/api/categories' },      // TODO assign
      },
      books: {
        // query: { search, category_id }   response: [ { id, name, category: { id, name }, category_id, author, quantity, price, description, cover_url?, is_favorite? } ]
        search: { method: 'GET', url: '/api/books' },    // TODO assign
        // path: {id}               response: one book object
        show:   { method: 'GET', url: '/api/books/{id}' },    // TODO assign
      },
      notifications: {
        // response: { notifications: [ { id, data:{...}, read_at, created_at } ] }   (Laravel database notifications)
        list: { method: 'GET', url: '/api/notifications' },
        // path: {id}   marks one notification as read
        read: { method: 'PUT', url: '/api/notifications/{id}/read' },
      },

      /* ---------------- Borrower (User) ---------------- */
      user: {
        orders: {
          // response: { orders: [ { id, status, payment_status, payment_method, payment_reference, location, created_at,
          //                         items: [ { book_id, quantity, return_date, book: { name } } ] } ] }
          list:   { method: 'GET',  url: '/api/my-orders' },
          // body: { items: [ { book_id, quantity, return_date } ], location: 'text', payment_method, payment_reference? }
          create: { method: 'POST', url: '/api/orders' },
        },
        favorites: {
          // response: same book objects as books.search
          list:   { method: 'GET',    url: '/api/favorites' },   // TODO assign
          // body: { book_id }
          add:    { method: 'POST',   url: '/api/favorites' },   // TODO assign
          // path: {id} = FAVORITE id (the id of the favorites row, not the book id)
          remove: { method: 'DELETE', url: '/api/favorites/{id}' },   // TODO assign
        },
        // The backend has no borrower report route yet (api/orders/reports is owner-only), so this stays empty.
        reports: { method: 'GET', url: '' },                  // TODO assign when the backend adds it
      },

      /* ---------------- Owner (the single app owner; also manages users) ---------------- */
      owner: {
        
        // (no stats route on the backend: the Owner dashboard computes its tiles from books.search + owner.orders.list)
        books: {
          // body: { name, category_id, author, quantity, price, description }
          create: { method: 'POST', url: '/api/books' },
          // path: {id}   body: same as create
          update: { method: 'PUT',  url: '/api/books/{id}' },
        },
        users: {
          // query: { search }   response: [ { id, name, phone, active, created_at } ]
          // The backend does not have these routes yet. Left empty on purpose: the Users page then shows
          // a "not assigned yet" message. Suggested routes: GET /api/users and PATCH /api/users/{id}.
          list:   { method: 'GET',   url: '/api/users' },                  // TODO assign
          // path: {id}   body: { active: true | false }
          toggle: { method: 'PATCH', url: '/api/users/{id}' },                  // TODO assign
        },
        orders: {
          // response: { orders: [ { id, user:{ name, phone }, location, payment_method, payment_reference, status,
          //                         payment_status, created_at, items:[ { quantity, return_date, book:{ name } } ] } ] }
          list:          { method: 'GET', url: '/api/orders' },
          // path: {id}   body: { status: 'shipped' | 'received' }   (preparing -> shipped -> received only)
          // The BACKEND reduces each book's quantity when the status becomes 'shipped'.
          updateStatus:  { method: 'PUT', url: '/api/orders/{id}/status' },
          // path: {id}   body: { payment_status: 'paid' }   (the backend only accepts 'paid')
          updatePayment: { method: 'PUT', url: '/api/orders/{id}/payment' },
        },
        // query: { from, to } (both required)   response: { orders_count, borrowed_books_count, period:{from,to} }
        reports: { method: 'GET', url: '/api/orders/reports' },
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