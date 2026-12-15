<section class="page-heading">
    <div><p class="eyebrow">PROVIDER WORKSPACE</p><h1>Expenses</h1><p class="muted">Track repair-related costs in one place.</p></div>
    <span class="count-pill"><?= count($expenses) ?> records</span>
</section>
<?php if (!empty($errors)): ?><div class="form-errors"><?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?></div><?php endif; ?>
<?php $total = array_sum(array_map(static fn(array $expense): float => (float) $expense['amount'], $expenses)); ?>
<section class="summary-card"><span class="summary-icon">₱</span><div><span class="summary-label">Total recorded expenses</span><strong>₱<?= number_format($total, 2) ?></strong></div><span class="summary-caption">All time</span></section>
<section class="panel">
    <div class="panel-heading"><div><h2>Add an expense</h2><p class="muted">Record materials, travel, or other repair costs.</p></div></div>
    <form method="post" action="<?= e(route_url('/expenses/save')) ?>" class="expense-form">
        <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
        <label class="field-title">Description<input type="text" name="title" maxlength="150" required placeholder="e.g. Replacement faucet"></label>
        <label class="field-amount">Amount (PHP)<div class="input-prefix"><span>₱</span><input type="number" name="amount" min="0.01" max="99999999.99" step="0.01" required placeholder="0.00"></div></label>
        <label class="field-date">Date<input type="date" name="expense_date" value="<?= e(date('Y-m-d')) ?>" required></label>
        <label class="field-category">Category<select name="category_id"><option value="">Uncategorized</option><?php foreach ($categories as $category): ?><option value="<?= (int) $category['id'] ?>"><?= e($category['name']) ?></option><?php endforeach; ?></select></label>
        <label class="field-notes">Notes (optional)<input type="text" name="notes" maxlength="5000" placeholder="Add a note"></label>
        <div class="field-submit"><button class="button button-primary" type="submit">Add expense <span aria-hidden="true">+</span></button></div>
    </form>
</section>
<section class="panel">
    <div class="panel-heading"><div><h2>Expense history</h2><p class="muted">Only you can see and manage your expense records.</p></div></div>
    <?php if ($expenses === []): ?>
        <div class="empty-state"><span class="empty-icon">↗</span><h3>No expenses recorded</h3><p>Your expenses will appear here once added.</p></div>
    <?php else: ?>
        <div class="table-wrap"><table><thead><tr><th>Description</th><th>Category</th><th>Date</th><th>Amount</th><th>Notes</th><th>Action</th></tr></thead><tbody>
        <?php foreach ($expenses as $expense): ?>
            <tr>
                <td><strong><?= e($expense['title']) ?></strong></td>
                <td><span class="category-tag"><?= e($expense['category_name'] ?? 'Uncategorized') ?></span></td>
                <td><?= e(date('M j, Y', strtotime($expense['expense_date']))) ?></td>
                <td class="amount">₱<?= number_format((float) $expense['amount'], 2) ?></td>
                <td class="notes-cell"><?= e($expense['notes'] ?? '—') ?></td>
                <td class="actions-cell">
                    <details class="edit-details"><summary>Edit</summary>
                        <form method="post" action="<?= e(route_url('/expenses/save')) ?>" class="edit-expense-form">
                            <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                            <input type="hidden" name="id" value="<?= (int) $expense['id'] ?>">
                            <label>Description<input name="title" maxlength="150" required value="<?= e($expense['title']) ?>"></label>
                            <label>Amount (PHP)<input type="number" name="amount" min="0.01" max="99999999.99" step="0.01" required value="<?= e($expense['amount']) ?>"></label>
                            <label>Date<input type="date" name="expense_date" required value="<?= e($expense['expense_date']) ?>"></label>
                            <label>Category<select name="category_id"><option value="">Uncategorized</option><?php foreach ($categories as $category): ?><option value="<?= (int) $category['id'] ?>" <?= (int) ($expense['category_id'] ?? 0) === (int) $category['id'] ? 'selected' : '' ?>><?= e($category['name']) ?></option><?php endforeach; ?></select></label>
                            <label>Notes<input name="notes" maxlength="5000" value="<?= e($expense['notes'] ?? '') ?>"></label>
                            <button class="button button-primary button-small" type="submit">Save changes</button>
                        </form>
                    </details>
                    <form method="post" action="<?= e(route_url('/expenses/delete')) ?>" onsubmit="return confirm('Delete this expense?')">
                        <input type="hidden" name="_token" value="<?= e(csrf_token()) ?>">
                        <input type="hidden" name="id" value="<?= (int) $expense['id'] ?>">
                        <button class="text-button" type="submit">Delete</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
        </tbody></table></div>
    <?php endif; ?>
</section>
