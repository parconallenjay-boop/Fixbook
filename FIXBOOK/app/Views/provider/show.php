<section class="dashboard-main">
    <a class="back-link" href="<?= e(route_url('/')) ?>">&larr; Back to services</a>
    <div class="dashboard-heading">
        <div>
            <p class="eyebrow">Service provider profile</p>
            <?php $picture = profile_picture_url($provider); ?>
            <?php if ($picture !== ''): ?><img class="provider-profile-avatar" src="<?= e($picture) ?>" alt="<?= e($provider['name']) ?> profile photo">
            <?php else: ?><span class="provider-profile-avatar provider-avatar"><?= e(strtoupper(substr($provider['name'], 0, 1))) ?></span><?php endif; ?>
            <h1><?= e($provider['name']) ?></h1>
            <p class="dashboard-intro"><?= e($provider['service']) ?></p>
        </div>
        <a class="button compact-button" href="<?= e(route_url('/booking', ['provider' => $provider['email']])) ?>">Book this provider</a>
    </div>
    <?php $isBooked = (new \App\Models\Booking())->providerIsBooked($provider['email']); ?>
    <section class="provider-profile-card">
        <div class="provider-profile-details">
            <p class="eyebrow">Contact and experience</p>
            <?php foreach ([
                'Email' => $provider['email'],
                'Contact number' => $provider['phone'] ?: 'Not provided',
                'Address' => $provider['address'] ?: 'Not provided',
                'Working experience' => $provider['credentials'] ?: 'Not provided',
            ] as $label => $value): ?>
                <p><strong><?= e($label) ?>:</strong> <?= e($value) ?></p>
            <?php endforeach; ?>
            <p><strong>Status:</strong> <span class="provider-status <?= $isBooked ? 'booked' : 'available' ?>"><?= $isBooked ? 'Booked' : 'Available' ?></span></p>
        </div>
        <div class="provider-profile-rating">
            <p class="eyebrow">Customer rating</p>
            <?php if ($reviews !== []): ?><strong><?= e($rating) ?> / 5</strong><span><?= count($reviews) ?> customer <?= count($reviews) === 1 ? 'review' : 'reviews' ?></span>
            <?php else: ?><strong>No ratings yet</strong><span>Feedback appears after completed bookings.</span><?php endif; ?>
        </div>
        <div class="provider-profile-feedback">
            <p class="eyebrow">Customer feedback</p>
            <?php if ($reviews === []): ?><p class="table-subtext">No customer feedback yet.</p>
            <?php else: foreach ($reviews as $review): ?><p class="review-quote"><strong><?= (int) $review['rating'] ?>/5</strong> — <?= e($review['feedback']) ?></p><?php endforeach; endif; ?>
        </div>
    </section>
</section>
