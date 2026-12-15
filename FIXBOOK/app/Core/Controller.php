<?php
declare(strict_types=1);

namespace App\Core;

abstract class Controller
{
    protected function render(string $template, array $data = []): void
    {
        extract($data, EXTR_SKIP);
        ob_start();
        require dirname(__DIR__) . '/Views/' . $template . '.php';
        $content = (string) ob_get_clean();
        require dirname(__DIR__) . '/Views/layout.php';
    }

    protected function redirect(string $route): never
    {
        header('Location: ' . route_url($route));
        exit;
    }

    protected function requireLogin(): array
    {
        $user = current_user();
        if ($user === null) {
            flash('error', 'Please sign in to continue.');
            $this->redirect('/login');
        }
        return $user;
    }

    protected function requireProvider(): array
    {
        $user = $this->requireLogin();
        if ($user['role'] !== 'provider') {
            http_response_code(403);
            $this->render('errors/forbidden', ['title' => 'Access denied']);
            exit;
        }
        return $user;
    }

    protected function requireCustomer(): array
    {
        $user = $this->requireLogin();
        if ($user['role'] !== 'customer') {
            http_response_code(403);
            $this->render('errors/forbidden', ['title' => 'Access denied']);
            exit;
        }
        return $user;
    }

    protected function verifyCsrf(): void
    {
        $token = (string) ($_POST['_token'] ?? '');
        if (!hash_equals(csrf_token(), $token)) {
            http_response_code(419);
            $this->render('errors/csrf', ['title' => 'Session expired']);
            exit;
        }
    }
}
