<?php
declare(strict_types=1);

use App\Controllers\Api\AuthController;
use App\Controllers\Api\BookingController;
use App\Controllers\Api\CatalogController;
use App\Controllers\Api\DashboardController;
use App\Controllers\Api\ExpenseController;
use App\Controllers\Api\ProfileController;
use App\Controllers\Api\ReviewController;
use App\Core\ApiResponse;
use App\Core\ApiRouter;

define('FIXBOOK_API_REQUEST', true);

try {
    require __DIR__ . '/app/bootstrap.php';

    $router = new ApiRouter();
    $auth = new AuthController();
    $catalog = new CatalogController();
    $dashboard = new DashboardController();
    $bookings = new BookingController();
    $profiles = new ProfileController();
    $reviews = new ReviewController();
    $expenses = new ExpenseController();

    $router->add('POST', '/api/v1/auth/register', [$auth, 'register']);
    $router->add('POST', '/api/v1/auth/login', [$auth, 'login']);
    $router->add('POST', '/api/v1/auth/logout', [$auth, 'logout']);
    $router->add('GET', '/api/v1/auth/me', [$auth, 'me']);

    $router->add('GET', '/api/v1/services', [$catalog, 'services']);
    $router->add('POST', '/api/v1/services', [$catalog, 'createService']);
    $router->add('PUT', '/api/v1/services/{id}', [$catalog, 'updateService']);
    $router->add('DELETE', '/api/v1/services/{id}', [$catalog, 'deleteService']);
    $router->add('GET', '/api/v1/providers', [$catalog, 'providers']);
    $router->add('GET', '/api/v1/providers/{email}', [$catalog, 'provider']);
    $router->add('GET', '/api/v1/providers/{email}/reviews', [$catalog, 'reviews']);

    $router->add('GET', '/api/v1/dashboard', [$dashboard, 'show']);
    $router->add('GET', '/api/v1/bookings', [$bookings, 'index']);
    $router->add('POST', '/api/v1/bookings', [$bookings, 'create']);
    $router->add('GET', '/api/v1/bookings/{id}', [$bookings, 'show']);
    $router->add('PATCH', '/api/v1/bookings/{id}/status', [$bookings, 'updateStatus']);
    $router->add('POST', '/api/v1/bookings/{id}/reviews', [$reviews, 'create']);

    $router->add('GET', '/api/v1/profile', [$profiles, 'show']);
    $router->add('PATCH', '/api/v1/profile/customer', [$profiles, 'updateCustomer']);
    $router->add('PATCH', '/api/v1/profile/provider', [$profiles, 'updateProvider']);
    $router->add('POST', '/api/v1/profile/photo', [$profiles, 'uploadPhoto']);

    $router->add('GET', '/api/v1/expenses', [$expenses, 'index']);
    $router->add('POST', '/api/v1/expenses', [$expenses, 'create']);
    $router->add('GET', '/api/v1/expenses/{id}', [$expenses, 'show']);
    $router->add('PUT', '/api/v1/expenses/{id}', [$expenses, 'update']);
    $router->add('DELETE', '/api/v1/expenses/{id}', [$expenses, 'delete']);

    $path = (string) ($_GET['path'] ?? '/');
    $router->dispatch($_SERVER['REQUEST_METHOD'] ?? 'GET', $path);
} catch (Throwable $exception) {
    error_log((string) $exception);
    if (class_exists(ApiResponse::class)) {
        ApiResponse::error('An unexpected server error occurred.', 500);
    }
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo '{"success":false,"data":null,"message":"An unexpected server error occurred.","errors":{}}';
}
