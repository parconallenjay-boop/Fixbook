<section class="auth-main">
    <div class="auth-panel">
        <p class="eyebrow">Provider information</p>
        <h1>Show your<br><em>experience.</em></h1>
        <p class="auth-intro">Tell customers about your qualifications and experience. Customer ratings are based on completed bookings.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <form class="form-card" method="post" action="<?= e(route_url('/provider-info')) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <p class="form-field"><label>Service you provide
                <input type="text" value="<?= e(current_user()['service'] ?? '') ?>" readonly>
            </label></p>
            <p class="form-field"><label>Working experience
                <textarea name="credentials" maxlength="1000" placeholder="Describe your work experience and qualifications..."><?= e($details['credentials']) ?></textarea>
            </label></p>
            <p class="form-field"><label>Current address
                <input type="text" name="address" maxlength="250" value="<?= e($details['address']) ?>" required>
            </label></p>
            <p class="form-field"><label>Contact number
                <input type="tel" name="phone" maxlength="20" value="<?= e($details['phone']) ?>" required>
            </label></p>
            <p class="summary-note">Your working experience is provided by you and is not independently verified.</p>
            <button class="button full-button" type="submit">Save information <span aria-hidden="true">&rarr;</span></button>
        </form>
    </div>
    <aside class="auth-aside">
        <span class="aside-mark" aria-hidden="true">F</span>
        <p class="eyebrow">Customer feedback</p>
        <h2>Average rating: <?= e($rating) ?></h2>
        <?php if ($reviews === []): ?><p>No customer feedback yet. Reviews appear after completed bookings.</p>
        <?php else: foreach ($reviews as $review): ?><p class="review-quote"><strong><?= (int) $review['rating'] ?>/5</strong> — <?= e($review['feedback']) ?></p><?php endforeach; endif; ?>
    </aside>
</section>
