<?php
declare(strict_types=1);

namespace App\Core;

final class ApiRouter
{
    private array $routes = [];

    public function add(string $method, string $path, callable $handler): void
    {
        $this->routes[] = [
            'method' => strtoupper($method),
            'path' => '/' . trim($path, '/'),
            'handler' => $handler,
        ];
    }

    public function dispatch(string $method, string $path): void
    {
        $method = strtoupper($method);
        $path = '/' . trim($path, '/');
        $path = $path === '//' ? '/' : $path;
        $allowedMethods = [];

        foreach ($this->routes as $route) {
            $parameters = [];
            $segments = trim($route['path'], '/') === ''
                ? []
                : explode('/', trim($route['path'], '/'));
            $patternSegments = [];
            foreach ($segments as $segment) {
                if (preg_match('/^\{([a-zA-Z_][a-zA-Z0-9_]*)\}$/', $segment, $matches)) {
                    $parameters[] = $matches[1];
                    $patternSegments[] = '([^/]+)';
                } else {
                    $patternSegments[] = preg_quote($segment, '~');
                }
            }
            $pattern = '~^/' . implode('/', $patternSegments) . '/?$~D';
            if (!preg_match($pattern, $path, $matches)) {
                continue;
            }
            $allowedMethods[] = $route['method'];
            if ($route['method'] !== $method) {
                continue;
            }
            array_shift($matches);
            $values = array_map('rawurldecode', $matches);
            ($route['handler'])(...$values);
            ApiResponse::error('The endpoint did not return a response.', 500);
        }

        if ($allowedMethods !== []) {
            ApiResponse::error(
                'Method not allowed for this endpoint.',
                405,
                ['allowed_methods' => array_values(array_unique($allowedMethods))]
            );
        }
        ApiResponse::error('API endpoint not found.', 404);
    }
}
