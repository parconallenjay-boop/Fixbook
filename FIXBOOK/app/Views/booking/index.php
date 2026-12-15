<section class="booking-main">
    <a class="back-link" href="<?= e(route_url('/')) ?>">&larr; Back to services</a>
    <div class="booking-layout">
        <section class="booking-form-panel">
            <p class="eyebrow">Appointment request</p>
            <h1>Let's get it<br><em>taken care of.</em></h1>
            <p class="auth-intro">Choose a time that works for you and tell the provider a little about the repair.</p>
            <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
            <?php if ($provider !== null): ?>
                <form class="form-card" method="post" action="<?= e(route_url('/booking', ['provider' => $provider['email']])) ?>">
                    <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                    <input type="hidden" name="provider_email" value="<?= e($provider['email']) ?>">
                    <p class="form-field"><label>Appointment date
                        <input type="date" name="appointment_date" value="<?= e($values['appointment_date']) ?>" min="<?= e(date('Y-m-d')) ?>" required>
                    </label></p>
                    <p class="form-field"><label>Appointment time
                        <input type="time" name="appointment_time" value="<?= e($values['appointment_time']) ?>" required>
                    </label></p>
                    <p class="form-field"><label>Where is the service needed?
                        <input type="text" name="service_location" value="<?= e($values['service_location']) ?>" maxlength="250" placeholder="Service address" required>
                    </label></p>
                    <p class="form-field"><label>What needs fixing?
                        <textarea name="description" maxlength="5000" placeholder="Describe the issue for your provider..." required><?= e($values['description']) ?></textarea>
                    </label></p>
                    <p class="form-field"><label>Payment method
                        <select name="payment_method" required>
                            <option value="">Choose a payment method</option>
                            <?php foreach (['GCash', 'Cash'] as $method): ?>
                                <option value="<?= e($method) ?>" <?= $values['payment_method'] === $method ? 'selected' : '' ?>><?= e($method) ?></option>
                            <?php endforeach; ?>
                        </select>
                    </label><small class="field-note">All payments are in Philippine pesos (PHP / ₱).</small></p>
                    <button class="button full-button" type="submit">Send request <span aria-hidden="true">&rarr;</span></button>
                </form>
            <?php endif; ?>
        </section>
        <?php if ($provider !== null): ?>
            <aside class="provider-summary">
                <p class="eyebrow">Your selected provider</p>
                <?php $picture = profile_picture_url($provider); ?>
                <span class="summary-avatar"><?php if ($picture !== ''): ?><img class="avatar-photo" src="<?= e($picture) ?>" alt=""><?php else: ?><?= e(strtoupper(substr($provider['name'], 0, 1))) ?><?php endif; ?></span>
                <h2><?= e($provider['name']) ?></h2>
                <span class="service-tag"><?= e($provider['service']) ?></span>
                <p class="provider-email"><?= e($provider['email']) ?></p>
                <p class="provider-rating">Status: <?= $isBooked ? 'Booked' : 'Available' ?></p>
                <p class="provider-rating">Rating: <?= e($rating) ?></p>
                <a class="provider-profile-button" href="<?= e(route_url('/provider', ['provider' => $provider['email']])) ?>">View full profile</a>
                <?php if (!empty($provider['credentials'])): ?><p class="summary-note"><?= e($provider['credentials']) ?></p><?php endif; ?>
                <div class="summary-divider"></div>
                <p class="summary-note">Your request will be sent as pending. The provider can review it and update its status.</p>
            </aside>
        <?php endif; ?>
    </div>
</section>
