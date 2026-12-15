<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Expense;
use App\Models\ServiceCategory;

final class ExpenseController extends Controller
{
    public function index(): void
    {
        $user = $this->requireProvider();
        $this->render('expenses/index', [
            'title' => 'Expenses',
            'expenses' => (new Expense())->forUser((int) $user['id']),
            'categories' => (new ServiceCategory())->all(),
            'errors' => [],
        ]);
    }

    public function save(): void
    {
        $user = $this->requireProvider();
        $this->verifyCsrf();
        $idValue = trim((string) ($_POST['id'] ?? ''));
        $id = $idValue === '' ? null : filter_var($idValue, FILTER_VALIDATE_INT);
        $categoryValue = trim((string) ($_POST['category_id'] ?? ''));
        $categoryId = $categoryValue === '' ? null : filter_var($categoryValue, FILTER_VALIDATE_INT);
        $title = trim((string) ($_POST['title'] ?? ''));
        $amount = trim((string) ($_POST['amount'] ?? ''));
        $date = trim((string) ($_POST['expense_date'] ?? ''));
        $notes = trim((string) ($_POST['notes'] ?? ''));
        $errors = [];

        if (($idValue !== '' && ($id === false || $id < 1))
            || ($categoryValue !== '' && ($categoryId === false || $categoryId < 1))) {
            $errors[] = 'Invalid expense or category.';
        }
        if ($title === '' || text_length($title) > 150) {
            $errors[] = 'Expense title must be between 1 and 150 characters.';
        }
        if (!preg_match('/^\d{1,8}(?:\.\d{1,2})?$/', $amount) || (float) $amount <= 0) {
            $errors[] = 'Enter a positive amount with up to 2 decimal places (maximum 99,999,999.99).';
        }
        $parsedDate = \DateTimeImmutable::createFromFormat('!Y-m-d', $date);
        if ($parsedDate === false || $parsedDate->format('Y-m-d') !== $date) {
            $errors[] = 'Enter a valid expense date.';
        }
        if (text_length($notes) > 5000) {
            $errors[] = 'Notes cannot exceed 5,000 characters.';
        }
        $categoryModel = new ServiceCategory();
        if ($categoryId !== null && $categoryId !== false && $categoryModel->find((int) $categoryId) === null) {
            $errors[] = 'Choose an existing category.';
        }
        $expenseModel = new Expense();
        if ($id !== null && $id !== false && !$expenseModel->belongsToUser((int) $id, (int) $user['id'])) {
            $errors[] = 'That expense could not be found.';
        }
        if ($errors !== []) {
            $this->render('expenses/index', [
                'title' => 'Expenses',
                'expenses' => $expenseModel->forUser((int) $user['id']),
                'categories' => $categoryModel->all(),
                'errors' => $errors,
            ]);
            return;
        }

        $expenseModel->save(
            (int) $user['id'],
            $id === null ? null : (int) $id,
            $categoryId === null ? null : (int) $categoryId,
            $title,
            $amount,
            $date,
            $notes === '' ? null : $notes
        );
        flash('success', $id === null ? 'Expense added.' : 'Expense updated.');
        $this->redirect('/expenses');
    }

    public function delete(): void
    {
        $user = $this->requireProvider();
        $this->verifyCsrf();
        $id = filter_var($_POST['id'] ?? null, FILTER_VALIDATE_INT);
        if ($id === false || $id === null || $id < 1) {
            flash('error', 'Invalid expense.');
        } else {
            (new Expense())->delete((int) $user['id'], (int) $id);
            flash('success', 'Expense deleted.');
        }
        $this->redirect('/expenses');
    }
}
