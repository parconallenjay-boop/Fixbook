<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Expense;
use App\Models\ServiceCategory;

final class ExpenseController extends ApiController
{
    public function index(): void
    {
        $user = $this->authenticated('provider');
        $expenses = (new Expense())->forUser((int) $user['id']);
        $total = array_sum(array_map(static fn(array $expense): float => (float) $expense['amount'], $expenses));
        ApiResponse::success([
            'items' => array_map([ApiData::class, 'expense'], $expenses),
            'total_amount' => number_format($total, 2, '.', ''),
            'currency' => 'PHP',
        ]);
    }

    public function show(string $id): void
    {
        $user = $this->authenticated('provider');
        $expenseId = $this->positiveId($id, 'expense id');
        $expense = (new Expense())->findForUser($expenseId, (int) $user['id']);
        if ($expense === null) {
            ApiResponse::error('Expense not found.', 404);
        }
        ApiResponse::success(ApiData::expense($expense));
    }

    public function create(): void
    {
        $user = $this->authenticated('provider');
        $fields = $this->validateExpense($this->body());
        $id = (new Expense())->save(
            (int) $user['id'],
            null,
            $fields['category_id'],
            $fields['title'],
            $fields['amount'],
            $fields['expense_date'],
            $fields['notes']
        );
        $expense = (new Expense())->findForUser($id, (int) $user['id']);
        ApiResponse::success(ApiData::expense($expense ?? []), 'Expense created.', 201);
    }

    public function update(string $id): void
    {
        $user = $this->authenticated('provider');
        $expenseId = $this->positiveId($id, 'expense id');
        $model = new Expense();
        if (!$model->belongsToUser($expenseId, (int) $user['id'])) {
            ApiResponse::error('Expense not found.', 404);
        }
        $fields = $this->validateExpense($this->body());
        $model->save(
            (int) $user['id'],
            $expenseId,
            $fields['category_id'],
            $fields['title'],
            $fields['amount'],
            $fields['expense_date'],
            $fields['notes']
        );
        ApiResponse::success(
            ApiData::expense($model->findForUser($expenseId, (int) $user['id']) ?? []),
            'Expense updated.'
        );
    }

    public function delete(string $id): void
    {
        $user = $this->authenticated('provider');
        $expenseId = $this->positiveId($id, 'expense id');
        $model = new Expense();
        if (!$model->belongsToUser($expenseId, (int) $user['id'])) {
            ApiResponse::error('Expense not found.', 404);
        }
        $model->delete((int) $user['id'], $expenseId);
        ApiResponse::success(['id' => $expenseId], 'Expense deleted.');
    }

    private function validateExpense(array $input): array
    {
        $title = trim((string) ($input['title'] ?? ''));
        $amount = trim((string) ($input['amount'] ?? ''));
        $date = trim((string) ($input['expense_date'] ?? ''));
        $notes = trim((string) ($input['notes'] ?? ''));
        $categoryValue = trim((string) ($input['category_id'] ?? ''));
        $categoryId = $categoryValue === '' ? null : filter_var($categoryValue, FILTER_VALIDATE_INT);
        $errors = [];

        if ($title === '' || text_length($title) > 150) {
            $errors['title'][] = 'Title must be between 1 and 150 characters.';
        }
        if (!preg_match('/^\d{1,8}(?:\.\d{1,2})?$/', $amount) || (float) $amount <= 0) {
            $errors['amount'][] = 'Enter a positive amount with up to 2 decimal places.';
        }
        $parsedDate = \DateTimeImmutable::createFromFormat('!Y-m-d', $date);
        if ($parsedDate === false || $parsedDate->format('Y-m-d') !== $date) {
            $errors['expense_date'][] = 'Enter a valid date in YYYY-MM-DD format.';
        }
        if (text_length($notes) > 5000) {
            $errors['notes'][] = 'Notes cannot exceed 5,000 characters.';
        }
        if ($categoryValue !== '' && ($categoryId === false || $categoryId < 1)) {
            $errors['category_id'][] = 'Choose a valid service category.';
        } elseif ($categoryId !== null && (new ServiceCategory())->find((int) $categoryId) === null) {
            $errors['category_id'][] = 'Choose an existing service category.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }
        return [
            'title' => $title,
            'amount' => $amount,
            'expense_date' => $date,
            'notes' => $notes === '' ? null : $notes,
            'category_id' => $categoryId === null ? null : (int) $categoryId,
        ];
    }
}
