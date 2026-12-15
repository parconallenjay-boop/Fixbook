<section class="auth-main">
    <div class="auth-panel">
        <p class="eyebrow">Welcome back</p>
        <h1>Good to see<br><em>you again.</em></h1>
        <p class="auth-intro">Log in to check your appointments or manage your service requests.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <form class="form-card" method="post" action="<?= e(route_url('/login')) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <p class="form-field"><label>Email address
                <input type="email" name="email" autocomplete="email" value="<?= e($old['email'] ?? '') ?>" placeholder="you@example.com" maxlength="190" required>
            </label></p>
            <p class="form-field"><label>Password
                <input type="password" name="password" autocomplete="current-password" placeholder="Enter your password" required>
            </label></p>
            <button class="button full-button" type="submit">Log in <span aria-hidden="true">&rarr;</span></button>
        </form>
        <p class="auth-switch">New to FixBook? <a href="<?= e(route_url('/register')) ?>">Create an account</a></p>
    </div>
    <aside class="auth-aside">
        <span class="aside-mark" aria-hidden="true">F</span>
        <p class="eyebrow">Home care, made easier</p>
        <h2>One place for every repair.</h2>
        <p>Browse services, send a request, and keep up with appointment updates from your dashboard.</p>
        <div class="aside-line"><span>01</span> Find a service provider</div>
        <div class="aside-line"><span>02</span> Pick a date and time</div>
        <div class="aside-line"><span>03</span> Follow your booking</div>
    </aside>
</section>
