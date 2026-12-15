<section class="auth-main register-main">
    <div class="auth-panel">
        <p class="eyebrow">Get started</p>
        <h1>Your home,<br><em>in good hands.</em></h1>
        <p class="auth-intro">Create an account to book a repair or offer your services to the community.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <?php $old = $old ?? []; $providerSelected = ($old['role'] ?? 'customer') === 'provider'; ?>
        <form class="form-card" method="post" action="<?= e(route_url('/register')) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <p class="form-field"><label>Your name
                <input type="text" name="name" value="<?= e($old['name'] ?? '') ?>" placeholder="Full name" maxlength="150" required>
            </label></p>
            <p class="form-field"><label>Email address
                <input type="email" name="email" value="<?= e($old['email'] ?? '') ?>" placeholder="you@example.com" maxlength="190" required>
            </label></p>
            <p class="form-field"><label>Current address
                <input type="text" name="address" maxlength="250" value="<?= e($old['address'] ?? '') ?>" placeholder="Your current address" required>
            </label></p>
            <p class="form-field"><label>Contact number
                <input type="tel" name="phone" maxlength="20" value="<?= e($old['phone'] ?? '') ?>" placeholder="e.g. 09171234567" required>
            </label></p>
            <div id="customer-details" <?= $providerSelected ? 'hidden' : '' ?>>
                <p class="form-field"><label>Age
                    <input type="number" name="age" min="1" max="120" value="<?= e($old['age'] ?? '') ?>" <?= $providerSelected ? '' : 'required' ?>>
                </label></p>
                <p class="form-field"><label>Occupation
                    <input type="text" name="occupation" maxlength="150" value="<?= e($old['occupation'] ?? '') ?>" placeholder="Your occupation" <?= $providerSelected ? '' : 'required' ?>>
                </label></p>
            </div>
            <p class="form-field"><label>Password <span class="label-hint">At least 8 characters</span>
                <input type="password" name="password" minlength="8" placeholder="Create a password" required>
            </label></p>
            <p class="form-field"><label>Account type
                <select name="role" id="role" onchange="showProviderService()" required>
                    <option value="customer" <?= !$providerSelected ? 'selected' : '' ?>>Customer</option>
                    <option value="provider" <?= $providerSelected ? 'selected' : '' ?>>Service provider</option>
                </select>
            </label></p>
            <p class="form-field" id="provider-service" <?= $providerSelected ? '' : 'hidden' ?>>
                <label>Service you provide
                    <select name="service">
                        <option value="">Choose a service</option>
                        <?php foreach ($categories as $category): ?>
                            <option value="<?= e($category['name']) ?>" <?= ($old['service'] ?? '') === $category['name'] ? 'selected' : '' ?>><?= e($category['name']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </label>
            </p>
            <button class="button full-button" type="submit">Create account <span aria-hidden="true">&rarr;</span></button>
        </form>
        <p class="auth-switch">Already registered? <a href="<?= e(route_url('/login')) ?>">Log in</a></p>
    </div>
    <aside class="auth-aside">
        <span class="aside-mark" aria-hidden="true">F</span>
        <p class="eyebrow">A little less home hassle</p>
        <h2>Good help is closer than you think.</h2>
        <p>FixBook brings customers and local repair professionals together with straightforward booking and updates.</p>
        <div class="aside-line"><span>01</span> Browse home services</div>
        <div class="aside-line"><span>02</span> Request a convenient time</div>
        <div class="aside-line"><span>03</span> Track your appointment</div>
    </aside>
</section>
<script>
function showProviderService() {
    const isProvider = document.getElementById('role').value === 'provider';
    document.getElementById('provider-service').hidden = !isProvider;
    document.getElementById('customer-details').hidden = isProvider;
    for (const field of document.querySelectorAll('#customer-details input')) {
        field.required = !isProvider;
    }
}
showProviderService();
</script>
