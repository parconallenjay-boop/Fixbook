<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class Expense
{
    public function belongsToUser(int $id, int $userId): bool
    {
        $statement = Database::connection()->prepare('SELECT 1 FROM expenses WHERE id = ? AND user_id = ?');
        $statement->execute([$id, $userId]);
        return $statement->fetchColumn() !== false;
    }

    public function forUser(int $userId): array
    {
        $statement = Database::connection()->prepare(
            'SELECT e.id, e.title, e.amount, e.expense_date, e.notes, e.category_id, s.name AS category_name
             FROM expenses e LEFT JOIN services s ON s.id = e.category_id
             WHERE e.user_id = ? ORDER BY e.expense_date DESC, e.id DESC'
        );
        $statement->execute([$userId]);
        return $statement->fetchAll();
    }

    public function findForUser(int $id, int $userId): ?array
    {
        $statement = Database::connection()->prepare(
            'SELECT e.id, e.title, e.amount, e.expense_date, e.notes, e.category_id, s.name AS category_name
             FROM expenses e LEFT JOIN services s ON s.id = e.category_id
             WHERE e.id = ? AND e.user_id = ? LIMIT 1'
        );
        $statement->execute([$id, $userId]);
        $expense = $statement->fetch();
        return $expense ?: null;
    }

    public function save(int $userId, ?int $id, ?int $categoryId, string $title, string $amount, string $date, ?string $notes): int
    {
        if ($id === null) {
            $statement = Database::connection()->prepare(
                'INSERT INTO expenses (user_id, category_id, title, amount, expense_date, notes) VALUES (?, ?, ?, ?, ?, ?)'
            );
            $statement->execute([$userId, $categoryId, $title, $amount, $date, $notes]);
            return (int) Database::connection()->lastInsertId();
        }
        $statement = Database::connection()->prepare(
            'UPDATE expenses SET category_id = ?, title = ?, amount = ?, expense_date = ?, notes = ?
             WHERE id = ? AND user_id = ?'
        );
        $statement->execute([$categoryId, $title, $amount, $date, $notes, $id, $userId]);
        return $id;
    }

    public function delete(int $userId, int $id): void
    {
        $statement = Database::connection()->prepare('DELETE FROM expenses WHERE id = ? AND user_id = ?');
        $statement->execute([$id, $userId]);
    }
}
