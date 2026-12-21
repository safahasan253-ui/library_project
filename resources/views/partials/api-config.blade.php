
{{-- ==========================================================================
     API CONFIGURATION
     --------------------------------------------------------------------------
     Every network call in the dashboard goes through App.request('<key>').

     * An endpoint with url: '' is not assigned yet.
     * Paths may contain placeholders such as {id}.
     * Set baseUrl once (no trailing slash).
     * Auth: requests send Authorization: Bearer <token>.
     ========================================================================== --}}

<script>
window.APP_CONFIG = {

    baseUrl: 'http://127.0.0.1:8000',

    requireAuth: false,

    endpoints: {

        /* ---------------- Authentication ---------------- */
        auth: {
            login: {
                method: 'POST',
                url: '/api/login'
            },

            logout: {
                method: 'POST',
                url: '/api/logout'
            },
        },

        /* ---------------- Shared (all roles) ---------------- */
        categories: {
            list: {
                method: 'GET',
                url: '/api/categories'
            },
        },

        books: {
            search: {
                method: 'GET',
                url: '/api/books'
            },

            show: {
                method: 'GET',
                url: '/api/books/{id}'
            },
        },

        notifications: {
            list: {
                method: 'GET',
                url: '/api/notifications'
            },

            read: {
                method: 'PUT',
                url: '/api/notifications/{id}/read'
            },
        },

        /* ---------------- Borrower (User) ---------------- */
        user: {

            orders: {
                list: {
                    method: 'GET',
                    url: '/api/my-orders'
                },

                create: {
                    method: 'POST',
                    url: '/api/orders'
                },
            },

            favorites: {
                list: {
                    method: 'GET',
                    url: '/api/favorites'
                },

                add: {
                    method: 'POST',
                    url: '/api/favorites'
                },

                remove: {
                    method: 'DELETE',
                    url: '/api/favorites/{id}'
                },
            },

            reports: {
                method: 'GET',
                url: ''
            },
        },

        /* ---------------- Owner ---------------- */
        owner: {

            books: {
                create: {
                    method: 'POST',
                    url: '/api/books'
                },

                update: {
                    method: 'PUT',
                    url: '/api/books/{id}'
                },
            },

            users: {
                list: {
                    method: 'GET',
                    url: '/api/users'
                },

                toggle: {
                    method: 'PATCH',
                    url: '/api/users/{id}'
                },
            },

            orders: {

                // Get all orders
                list: {
                    method: 'GET',
                    url: '/api/orders'
                },

                // Update order status
                updateStatus: {
                    method: 'PUT',
                    url: '/api/orders/{id}/status'
                },

                // Update payment status
                updatePayment: {
                    method: 'PUT',
                    url: '/api/orders/{id}/payment'
                },

                // Confirm book return
                returnItem: {
                    method: 'PUT',
                    url: '/api/order-items/{id}/return'
                },
            },

            // Orders reports
            reports: {
                method: 'GET',
                url: '/api/orders/reports'
            },
        },
    },
};


// Named web routes
window.APP_ROUTES = {

    login: @json(route('login')),

    userBook: @json(route('user.books.show', ['id' => '__ID__'])),

    userOrders: @json(route('user.orders')),

    dashboards: {
        owner: @json(route('owner.dashboard')),
        user: @json(route('user.dashboard')),
    },
};
</script>
