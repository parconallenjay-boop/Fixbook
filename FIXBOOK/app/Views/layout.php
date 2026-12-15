<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= e($title ?? 'FixBook') ?> · FixBook</title>
    <link rel="stylesheet" href="assets/css/app.css">
</head>
<body>
<div class="page">
    <header class="topbar">
        <a class="brand" href="<?= e(route_url('/')) ?>">
            <span class="brand-mark">F</span>
            <span><strong>FixBook</strong><small>HOME SERVICE DESK</small></span>
        </a>
        <?php $user = current_user(); ?>
        <nav class="top-nav">
            <a href="<?= e(route_url('/')) ?>">Services</a>
            <?php if ($user !== null): ?>
                <a href="<?= e(route_url('/dashboard')) ?>">My dashboard</a>
                <?php if ($user['role'] === 'provider'): ?>
                    <a href="<?= e(route_url('/expenses')) ?>">Expenses</a>
                    <a href="<?= e(route_url('/categories')) ?>">Manage</a>
                <?php endif; ?>
                <form method="post" action="<?= e(route_url('/logout')) ?>">
                    <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                    <button class="nav-button" type="submit">Log out</button>
                </form>
            <?php else: ?>
                <a href="<?= e(route_url('/login')) ?>">Log in</a>
                <a class="nav-button" href="<?= e(route_url('/register')) ?>">Get started</a>
            <?php endif; ?>
        </nav>
    </header>
    <main>
        <?php if ($notice = consume_flash()): ?>
            <div class="notice <?= e($notice['type'] === 'error' ? 'error' : '') ?>" role="status"><?= e($notice['message']) ?></div>
        <?php endif; ?>
        <?= $content ?>
    </main>
    <footer class="footer">
        <a class="brand footer-brand" href="<?= e(route_url('/')) ?>">
            <span class="brand-mark">F</span><strong>FixBook</strong>
        </a>
        <span>Good work starts at home.</span>
    </footer>
</div>
</body>
</html>
