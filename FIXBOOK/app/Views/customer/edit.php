<section class="auth-main">
    <div class="auth-panel">
        <p class="eyebrow">Customer details</p>
        <h1>Your contact<br><em>information.</em></h1>
        <p class="auth-intro">Keep your information up to date so your service provider can prepare for the appointment.</p>
        <?php if (!empty($errors)): ?><div class="notice error"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
        <form class="form-card" method="post" action="<?= e(route_url('/customer')) ?>">
            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
            <?php foreach ([
                'name' => ['Full name', 'text', ''],
                'age' => ['Age', 'number', 'min="1" max="120"'],
                'address' => ['Current address', 'text', 'maxlength="250"'],
                'phone' => ['Contact number', 'tel', 'maxlength="20"'],
                'occupation' => ['Occupation', 'text', 'maxlength="150"'],
            ] as $field => [$label, $type, $attributes]): ?>
                <p class="form-field"><label><?= e($label) ?>
                    <input type="<?= e($type) ?>" name="<?= e($field) ?>" value="<?= e($details[$field]) ?>" <?= $attributes ?> required>
                </label></p>
            <?php endforeach; ?>
            <button class="button full-button" type="submit">Save details <span aria-hidden="true">&rarr;</span></button>
        </form>
    </div>
    <aside class="auth-aside">
        <span class="aside-mark" aria-hidden="true">F</span>
        <p class="eyebrow">Your FixBook profile</p>
        <h2>Help providers arrive prepared.</h2>
        <p>Your contact details are shared with a provider when you request an appointment.</p>
    </aside>
</section>
