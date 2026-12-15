<section class="auth-main">
    <div class="auth-panel">
        <p class="eyebrow">Completed booking</p>
        <h1>Rate your<br><em>experience.</em></h1>
        <p class="auth-intro">Your feedback helps other customers choose a service provider.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <form class="form-card" method="post" action="<?= e(route_url('/review', ['booking' => $booking['id']])) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <input type="hidden" name="booking_id" value="<?= e($booking['id']) ?>">
            <p class="form-field"><label>Rating
                <select name="rating" required>
                    <option value="">Choose a rating</option>
                    <?php for ($score = 5; $score >= 1; $score--): ?>
                        <option value="<?= $score ?>" <?= (string) $rating === (string) $score ? 'selected' : '' ?>><?= $score ?> / 5</option>
                    <?php endfor; ?>
                </select>
            </label></p>
            <p class="form-field"><label>Feedback
                <textarea name="feedback" maxlength="500" placeholder="Share a few words about the service..." required><?= e($feedback) ?></textarea>
            </label></p>
            <button class="button full-button" type="submit">Submit feedback <span aria-hidden="true">&rarr;</span></button>
        </form>
    </div>
    <aside class="auth-aside">
        <span class="aside-mark" aria-hidden="true">F</span>
        <p class="eyebrow"><?= e($booking['service']) ?></p>
        <h2>Feedback for <?= e($booking['provider_email']) ?></h2>
        <p>Submitted feedback is visible to other customers on the provider's profile.</p>
    </aside>
</section>
