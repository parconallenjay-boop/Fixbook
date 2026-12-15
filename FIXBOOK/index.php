<?php
declare(strict_types=1);

use App\Controllers\AuthController;
use App\Controllers\BookingController;
use App\Controllers\CategoryController;
use App\Controllers\CustomerController;
use App\Controllers\DashboardController;
use App\Controllers\ExpenseController;
use App\Controllers\PictureController;
use App\Controllers\ProviderController;
use App\Controllers\ReviewController;
use App\Controllers\CatalogController;
use App\Core\Router;

try {
    require __DIR__ . '/app/bootstrap.php';

    $router = new Router();
    $auth = new AuthController();
    $catalog = new CatalogController();
    $dashboard = new DashboardController();
    $booking = new BookingController();
    $customer = new CustomerController();
    $provider = new ProviderController();
    $picture = new PictureController();
    $review = new ReviewController();
    $categories = new CategoryController();
    $expenses = new ExpenseController();

    $router->get('/', [$catalog, 'index']);
    $router->get('/login', [$auth, 'showLogin']);
    $router->post('/login', [$auth, 'login']);
    $router->get('/register', [$auth, 'showRegister']);
    $router->post('/register', [$auth, 'register']);
    $router->post('/logout', [$auth, 'logout']);
    $router->get('/dashboard', [$dashboard, 'index']);
    $router->post('/status', [$booking, 'updateStatus']);
    $router->get('/booking', [$booking, 'create']);
    $router->post('/booking', [$booking, 'create']);
    $router->get('/customer', [$customer, 'edit']);
    $router->post('/customer', [$customer, 'edit']);
    $router->get('/provider', [$provider, 'show']);
    $router->get('/provider-info', [$provider, 'edit']);
    $router->post('/provider-info', [$provider, 'edit']);
    $router->get('/picture', [$picture, 'edit']);
    $router->post('/picture', [$picture, 'edit']);
    $router->get('/review', [$review, 'create']);
    $router->post('/review', [$review, 'create']);
    $router->get('/categories', [$categories, 'index']);
    $router->post('/categories/save', [$categories, 'save']);
    $router->post('/categories/delete', [$categories, 'delete']);
    $router->get('/expenses', [$expenses, 'index']);
    $router->post('/expenses/save', [$expenses, 'save']);
    $router->post('/expenses/delete', [$expenses, 'delete']);

    $router->dispatch($_SERVER['REQUEST_METHOD'], (string) ($_GET['route'] ?? '/'));
} catch (Throwable $exception) {
    error_log((string) $exception);
    http_response_code(500);
    $message = getenv('APP_ENV') === 'development'
        ? htmlspecialchars($exception->getMessage(), ENT_QUOTES, 'UTF-8')
        : 'Something went wrong. Check the application error log and configuration.';
    echo '<!doctype html><html lang="en"><meta charset="utf-8"><title>Application error</title>'
        . '<body style="font:16px system-ui;max-width:680px;margin:12vh auto;padding:24px">'
        . '<h1>Application error</h1><p>' . $message . '</p></body></html>';
}
