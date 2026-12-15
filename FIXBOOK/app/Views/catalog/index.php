<?php
$user = current_user();
$isCustomer = $user !== null && $user['role'] === 'customer';
$serviceImages = [
    'Plumbing' => 'assets/images/services/PLUMBING.png',
    'Electrical repair' => 'assets/images/services/ELECTRICIAN.png',
    'Painting' => 'assets/images/services/PAINTER.png',
    'Appliance repair' => 'assets/images/services/APPLIANCEREPAIR.png',
];
?>
<section class="hero">
    <div class="hero-copy">
        <p class="eyebrow"><span class="live-dot"></span> A better way to care for your home</p>
        <h1>Home repairs,<br><em>handled.</em></h1>
        <p class="hero-text">Find a local service provider, choose a time that works, and keep every appointment in one place.</p>
        <div class="hero-actions">
            <a class="button" href="#services">Explore services <span aria-hidden="true">&rarr;</span></a>
            <?php if ($user === null): ?><a class="text-link" href="<?= e(route_url('/register')) ?>">Join as a provider</a><?php endif; ?>
        </div>
    </div>
</section>
<section class="services-section" id="services">
    <div class="section-heading">
        <div><p class="eyebrow">Find the right help</p><h2>Services we offer</h2></div>
        <p class="section-caption">Browse a service and find a local provider.</p>
    </div>
    <div class="service-grid">
        <?php foreach ($categories as $category): ?>
            <?php $service = $category['name']; $providers = $providersByService[$service] ?? []; ?>
            <article class="service-card">
                <img class="service-image" src="<?= e($serviceImages[$service] ?? $serviceImages['Appliance repair']) ?>" alt="Photo of <?= e($service) ?> service">
                <div class="service-card-top">
                    <span class="service-icon"><?= e(strtoupper(substr($service, 0, 1))) ?></span>
                    <span class="service-category">HOME SERVICE</span>
                </div>
                <h3><?= e($service) ?></h3>
                <p class="provider-count"><?= count($providers) ?> <?= count($providers) === 1 ? 'provider' : 'providers' ?> available</p>
                <?php if ($providers === []): ?>
                    <p class="empty-note">No providers yet. Check back soon.</p>
                <?php else: ?>
                    <div class="provider-list">
                        <?php foreach ($providers as $provider): ?>
                            <?php
                            $bookUrl = $isCustomer
                                ? route_url('/booking', ['provider' => $provider['email']])
                                : route_url('/login');
                            $profileUrl = $isCustomer
                                ? route_url('/provider', ['provider' => $provider['email']])
                                : route_url('/login');
                            $picture = profile_picture_url($provider);
                            ?>
                            <div class="provider-row">
                                <span class="provider-avatar">
                                    <?php if ($picture !== ''): ?><img class="avatar-photo" src="<?= e($picture) ?>" alt="">
                                    <?php else: ?><?= e(strtoupper(substr($provider['name'], 0, 1))) ?><?php endif; ?>
                                </span>
                                <span class="provider-info"><strong><?= e($provider['name']) ?></strong><small><?= e($provider['email']) ?></small></span>
                                <span class="provider-status <?= !empty($provider['is_booked']) ? 'booked' : 'available' ?>"><?= !empty($provider['is_booked']) ? 'Booked' : 'Available' ?></span>
                                <a class="book-link" href="<?= e($bookUrl) ?>" aria-label="<?= $isCustomer ? 'Book ' . e($provider['name']) : 'Log in to book' ?>">&rarr;</a>
                            </div>
                            <p class="provider-rating">Rating: <?= e($provider['rating']) ?></p>
                            <?php if (!empty($provider['credentials'])): ?><p class="provider-proof"><?= e($provider['credentials']) ?></p><?php endif; ?>
                            <?php if ($isCustomer): ?><a class="provider-profile-button" href="<?= e($profileUrl) ?>">View provider profile</a><?php endif; ?>
                        <?php endforeach; ?>
                    </div>
                <?php endif; ?>
            </article>
        <?php endforeach; ?>
    </div>
</section>
