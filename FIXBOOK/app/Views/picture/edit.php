<section class="auth-main">
    <div class="auth-panel">
        <p class="eyebrow">Profile picture</p>
        <h1>Choose your<br><em>photo.</em></h1>
        <p class="auth-intro">Upload a JPG, PNG, or WebP photo. The file must be 3 MB or smaller.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <form class="form-card" method="post" enctype="multipart/form-data" action="<?= e(route_url('/picture')) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <p class="form-field"><label>Choose a photo
                <input type="file" name="photo" accept=".jpg,.jpeg,.png,.webp" required>
            </label></p>
            <button class="button full-button" type="submit">Save profile picture</button>
        </form>
    </div>
    <aside class="auth-aside profile-picture-preview">
        <?php $picture = profile_picture_url($user); ?>
        <?php if ($picture !== ''): ?><img class="profile-picture-large" src="<?= e($picture) ?>" alt="<?= e($user['name']) ?> profile photo">
        <?php else: ?><span class="profile-picture-placeholder"><?= e(strtoupper(substr($user['name'], 0, 1))) ?></span><?php endif; ?>
        <p class="eyebrow"><?= e(ucfirst($user['role'])) ?> account</p>
        <h2><?= e($user['name']) ?></h2>
        <p>Your profile photo appears on your dashboard and provider listing.</p>
    </aside>
</section>
