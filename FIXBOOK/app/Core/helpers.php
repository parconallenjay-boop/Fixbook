<?php
declare(strict_types=1);

function e(mixed $value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function text_length(string $value): int
{
    if (function_exists('mb_strlen')) {
        return mb_strlen($value, 'UTF-8');
    }
    preg_match_all('/./us', $value, $characters);
    return count($characters[0]);
}

function route_url(string $route = '/', array $parameters = []): string
{
    return 'index.php?' . http_build_query(['route' => $route] + $parameters);
}

function valid_contact_number(string $phone): bool
{
    return preg_match('/^[0-9+() -]{7,20}$/', $phone) === 1
        && preg_match_all('/[0-9]/', $phone) >= 7;
}

function profile_picture_url(array $user): string
{
    $picture = $user['profile_picture'] ?? '';
    if (!is_string($picture) || !preg_match('#^uploads/profile-pictures/[a-f0-9]{32}\.(jpg|png|webp)$#', $picture)) {
        return '';
    }
    return is_file(dirname(__DIR__, 2) . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $picture))
        ? $picture
        : '';
}

function csrf_token(): string
{
    if (empty($_SESSION['_token'])) {
        $_SESSION['_token'] = bin2hex(random_bytes(32));
    }
    return (string) $_SESSION['_token'];
}

function current_user(): ?array
{
    return isset($_SESSION['user']) && is_array($_SESSION['user']) ? $_SESSION['user'] : null;
}

function flash(string $type, string $message): void
{
    $_SESSION['_flash'] = ['type' => $type, 'message' => $message];
}

function consume_flash(): ?array
{
    $message = $_SESSION['_flash'] ?? null;
    unset($_SESSION['_flash']);
    return is_array($message) ? $message : null;
}
