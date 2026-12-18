<?php

return [
    // 1. Make sure 'api/*' is included so your API routes allow cross-origin requests
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    // 2. Allow all HTTP methods (GET, POST, PUT, DELETE, OPTIONS)
    'allowed_methods' => ['*'],

    // 3. For local network testing, allow '*' (all origins). 
    // (In production, replace '*' with your actual dashboard URL, e.g., ['https://yourdomain.com'])
    'allowed_origins' => ['*'],

    'allowed_origins_patterns' => [],

    // 4. Allow all headers (needed for Authorization: Bearer <token> and Content-Type)
    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    // 5. Keep this false if you are using Bearer tokens (Sanctum tokens) and allowed_origins is '*'
    // Only set to true if you use cookie-based session auth AND list exact origin URLs above
    'supports_credentials' => false,
];