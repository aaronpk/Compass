<?php

namespace App\Providers;

use Illuminate\Support\Facades\URL;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Build redirects and other links from BASE_URL, not from the request.
        // Behind a proxy that handles HTTPS (as in the Docker setup), the
        // request arrives as plain HTTP and would otherwise give http:// links.
        $base = config('compass.base_url');
        if ($base) {
            URL::forceRootUrl(rtrim($base, '/'));
            if (str_starts_with($base, 'https://')) {
                URL::forceScheme('https');
                if (in_array(config('session.secure'), [null, ''], true)) {
                    config(['session.secure' => true]);
                }
            }
        }
    }
}
