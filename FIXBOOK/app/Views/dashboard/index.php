<?php
$isProvider = $user['role'] === 'provider';
$roleText = $isProvider ? 'Provider workspace' : 'Your FixBook account';
$overview = $isProvider ? 'your service requests' : 'your home service bookings';
$heading = $isProvider ? 'Service requests' : 'Booking history';
$otherRole = $isProvider ? 'Customer' : 'Provider';
$picture = profile_picture_url($user);
?>
<section class="dashboard-main">
    <div class="dashboard-heading">
        <div class="dashboard-identity">
            <span class="dashboard-avatar"><?php if ($picture !== ''): ?><img class="avatar-photo" src="<?= e($picture) ?>" alt="<?= e($user['name']) ?> profile photo"><?php else: ?><?= e(strtoupper(substr($user['name'], 0, 1))) ?><?php endif; ?></span>
            <div>
                <p class="eyebrow"><?= e($roleText) ?></p>
                <h1>Hello, <em><?= e($user['name']) ?>.</em></h1>
                <p class="dashboard-intro">Here's an overview of <?= e($overview) ?>.</p>
                <a class="text-link" href="<?= e(route_url('/picture')) ?>">Edit profile picture</a>
            </div>
        </div>
        <span class="role-badge"><?= e(ucfirst($user['role'])) ?></span>
    </div>

    <?php if ($isProvider): ?>
        <section class="provider-profile-card">
            <div class="provider-profile-details">
                <p class="eyebrow">Your provider profile</p>
                <p><strong>Working experience:</strong> <?= e($user['credentials'] ?: 'Not added yet') ?></p>
                <p><strong>Current address:</strong> <?= e($user['address'] ?: 'Not added yet') ?></p>
                <p><strong>Contact number:</strong> <?= e($user['phone'] ?: 'Not added yet') ?></p>
                <a class="text-link" href="<?= e(route_url('/provider-info')) ?>">Edit provider information</a>
            </div>
            <div class="provider-profile-rating">
                <p class="eyebrow">Customer rating</p>
                <?php if ($reviews !== []): ?>
                    <strong><?= e($rating) ?> / 5</strong><span><?= count($reviews) ?> customer <?= count($reviews) === 1 ? 'review' : 'reviews' ?></span>
                <?php else: ?>
                    <strong>No ratings yet</strong><span>Reviews appear after completed bookings.</span>
                <?php endif; ?>
            </div>
            <div class="provider-profile-feedback">
                <p class="eyebrow">Recent feedback</p>
                <?php if ($reviews === []): ?><p class="table-subtext">No customer feedback yet.</p>
                <?php else: foreach (array_slice($reviews, 0, 3) as $review): ?>
                    <p class="review-quote"><strong><?= (int) $review['rating'] ?>/5</strong> — <?= e($review['feedback']) ?></p>
                <?php endforeach; endif; ?>
            </div>
        </section>
    <?php endif; ?>

    <section class="stats-grid" aria-label="Booking summary">
        <article class="stat-card"><span class="stat-label">Total bookings</span><strong><?= count($bookings) ?></strong><span class="stat-foot">All requests</span></article>
        <article class="stat-card"><span class="stat-label">Pending</span><strong class="stat-pending"><?= $pendingCount ?></strong><span class="stat-foot">Awaiting an update</span></article>
        <article class="stat-card"><span class="stat-label">Completed</span><strong><?= $completedCount ?></strong><span class="stat-foot">Finished appointments</span></article>
    </section>

    <section class="booking-section">
        <div class="section-heading">
            <div><p class="eyebrow"><?= $isProvider ? 'Your service requests' : 'Your schedule' ?></p><h2><?= e($heading) ?></h2></div>
            <?php if ($isProvider): ?>
                <a class="text-link" href="<?= e(route_url('/provider-info')) ?>">Provider information</a>
            <?php else: ?>
                <a class="text-link" href="<?= e(route_url('/customer')) ?>">Customer details</a>
                <a class="button compact-button" href="<?= e(route_url('/')) ?>">Find a service <span aria-hidden="true">&rarr;</span></a>
            <?php endif; ?>
        </div>
        <?php if ($bookings === []): ?>
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true">&#10003;</span>
                <h3>Nothing on the schedule yet</h3>
                <p><?= $isProvider ? 'New customer requests will appear here.' : 'When you book a provider, your appointment will show up here.' ?></p>
                <?php if (!$isProvider): ?><a class="text-link" href="<?= e(route_url('/')) ?>">Browse available services &rarr;</a><?php endif; ?>
            </div>
        <?php else: ?>
            <div class="table-wrap"><table>
                <thead><tr><th>Service</th><th><?= e($otherRole) ?></th><th>Appointment</th><th>Details</th><?php if (!$isProvider): ?><th>Feedback</th><?php endif; ?><th>Status</th><?php if ($isProvider): ?><th>Update</th><?php endif; ?></tr></thead>
                <tbody>
                <?php foreach ($bookings as $booking): ?>
                    <tr>
                        <td><strong class="table-service"><?= e($booking['service']) ?></strong></td>
                        <td>
                            <?php if ($isProvider): ?>
                                <strong><?= e($booking['customer_name'] ?: $booking['customer_email']) ?></strong>
                                <small class="table-subtext"><?= e($booking['customer_email']) ?></small>
                                <?php foreach (['customer_address', 'customer_phone'] as $field): ?>
                                    <?php if (!empty($booking[$field])): ?><small class="table-subtext"><?= e($booking[$field]) ?></small><?php endif; ?>
                                <?php endforeach; ?>
                                <?php if (!empty($booking['customer_age']) || !empty($booking['customer_occupation'])): ?>
                                    <small class="table-subtext"><?= e(trim(($booking['customer_age'] ?? '') . ' ' . ($booking['customer_occupation'] ?? ''))) ?></small>
                                <?php endif; ?>
                            <?php else: ?><?= e($booking['provider_email']) ?><?php endif; ?>
                        </td>
                        <td><strong><?= e($booking['appointment_date']) ?></strong><small class="table-subtext"><?= e(substr((string) $booking['appointment_time'], 0, 5)) ?></small><small class="table-subtext"><?= e($booking['service_location']) ?></small></td>
                        <td class="booking-description"><?= e($booking['description']) ?><small class="table-subtext">Payment: <?= e($booking['payment_method']) ?> (<?= e($booking['payment_currency']) ?>)</small></td>
                        <?php if (!$isProvider): ?>
                            <td>
                                <?php if ($booking['status'] === 'completed' && !isset($reviewedBookingIds[$booking['id']])): ?>
                                    <a class="text-link" href="<?= e(route_url('/review', ['booking' => $booking['id']])) ?>">Leave feedback</a>
                                <?php elseif (isset($reviewedBookingIds[$booking['id']])): ?><span class="table-subtext">Submitted</span>
                                <?php else: ?><span class="table-subtext">After completion</span><?php endif; ?>
                            </td>
                        <?php endif; ?>
                        <td><span class="badge <?= e($booking['status']) ?>"><?= e($booking['status']) ?></span></td>
                        <?php if ($isProvider): ?>
                            <td><form class="status-form" method="post" action="<?= e(route_url('/status')) ?>">
                                <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                                <input type="hidden" name="booking_id" value="<?= e($booking['id']) ?>">
                                <select name="status" aria-label="Booking status">
                                    <?php foreach (['pending', 'accepted', 'rejected', 'completed', 'cancelled'] as $status): ?>
                                        <option value="<?= e($status) ?>" <?= $booking['status'] === $status ? 'selected' : '' ?>><?= e(ucfirst($status)) ?></option>
                                    <?php endforeach; ?>
                                </select>
                                <button class="button small-button" type="submit">Save</button>
                            </form></td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table></div>
        <?php endif; ?>
    </section>
</section>
