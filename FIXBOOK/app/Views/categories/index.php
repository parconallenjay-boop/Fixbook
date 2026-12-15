<section class="page-heading">
    <div><p class="eyebrow">SERVICE CATALOG</p><h1>Categories</h1><p class="muted">Manage the services customers can book.</p></div>
    <span class="count-pill"><?= count($categories) ?> categories</span>
</section>
<?php if (!empty($errors)): ?><div class="form-errors"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
<section class="panel">
    <div class="panel-heading"><div><h2>Add a category</h2><p class="muted">Keep names clear and easy to recognize.</p></div></div>
    <form method="post" action="<?= e(route_url('/categories/save')) ?>" class="inline-form">
        <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
        <input type="text" name="name" maxlength="100" placeholder="e.g. Carpentry" required aria-label="New category name">
        <button class="button button-primary" type="submit">Add category</button>
    </form>
</section>
<section class="panel">
    <div class="panel-heading"><div><h2>All categories</h2><p class="muted">Changes appear in service and expense category choices.</p></div></div>
    <?php if ($categories === []): ?>
        <div class="empty-state"><span class="empty-icon">✳</span><h3>No categories yet</h3><p>Add your first service category above.</p></div>
    <?php else: ?>
        <div class="category-list">
            <?php foreach ($categories as $category): ?>
                <div class="category-row">
                    <span class="category-icon">⌂</span>
                    <form method="post" action="<?= e(route_url('/categories/save')) ?>" class="category-edit">
                        <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                        <input type="hidden" name="id" value="<?= (int) $category['id'] ?>">
                        <input type="text" name="name" value="<?= e($category['name']) ?>" maxlength="100" required aria-label="Category name">
                        <button class="button button-secondary button-small" type="submit">Save</button>
                    </form>
                    <form method="post" action="<?= e(route_url('/categories/delete')) ?>" onsubmit="return confirm('Delete this category? Existing expenses will be kept without a category.')">
                        <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                        <input type="hidden" name="id" value="<?= (int) $category['id'] ?>">
                        <button class="button button-danger button-small" type="submit">Delete</button>
                    </form>
                </div>
            <?php endforeach; ?>
        </div>
    <?php endif; ?>
</section>
