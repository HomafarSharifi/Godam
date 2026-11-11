# Data-entry workflow implementation

## Scope and assumptions

- Added local SQLite persistence for inventory items, expenses, sales, and sale lines.
- Money is stored as integer minor units. Dates are stored as ISO 8601 strings.
- Item and expense categories and item units use small built-in choice lists; existing values remain available when editing.
- Sales retain the recorded item name and unit price in each sale line. Creating and deleting a sale updates stock in the same transaction.
- Items referenced by sale history cannot be deleted; SQLite preserves that history and reports the constraint failure to the user.
- The dashboard derives item count, sales total, and expense total from the database.

## Milestones

1. **Persistence:** SQLite schema, repository operations, foreign keys, transactions, and summaries — implemented.
2. **Inventory:** Add/edit/delete, validation, list and empty-state transitions — implemented.
3. **Expenses:** Add/edit/delete, date and category controls, list and empty-state transitions — implemented.
4. **Sales:** In-stock item selection, quantities, derived total, transactional stock decrement, sale deletion with stock restoration — implemented.
5. **Dashboard and refresh:** Database-backed summaries and tab refresh on successful changes — implemented.
6. **Verification:** Inventory, expense, and sale widget journeys plus existing app tests — passed (19 tests).

## Known limits

- Current screens don’t expose sale-line editing; deleting a sale reverses its stock movement and allows it to be entered again.
- Categories and units are intentionally fixed for now because the project has no settings/category management screen.
- SQLite widget tests use an in-memory repository. Native SQLite transaction behavior still needs device-level verification on supported Flutter platforms.
