<section class="dashboard-main">
    <div class="empty-state">
        <span class="empty-icon" aria-hidden="true">!</span>
        <h3><?= e($title ?? 'Page not found') ?></h3>
        <p>The requested record may no longer be available.</p>
        <a class="text-link" href="<?= e(route_url('/dashboard')) ?>">Return to your dashboard</a>
    </div>
</section>
