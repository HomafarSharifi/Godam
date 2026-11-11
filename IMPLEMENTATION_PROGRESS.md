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

## Populated-screen UI correction — 2026-11-11

- Refactored the populated Home, Inventory, Expense, and Sell tab layouts into focused screen files and shared presentation widgets; extracted the home header/navigation and added the reference-sized menu drawer.
- Matched the visible reference geometry for the Home summary/chart/activity panels, Inventory search/stat/detail panels, Expense and Sell summary/list panels, and the menu drawer width and placement. Populated screens continue to use repository records, and the existing empty-state widgets are still used when records are absent.
- Added repository-backed date-filtered dashboard totals/breakdowns and recent activity, plus stored sale-line names in receipt rows. Inventory search/filter, item edit/delete, expense edit/delete, sale deletion, and add actions remain wired to existing callbacks.
- Captured and visually compared Flutter renders of all five populated-state SVG references using in-memory fixtures; visual comparison passed for the screen structures, spacing, surfaces, colors, RTL layout, and navigation. The SVG labels are paths, so the dashboard greeting uses the available app data and does not fabricate a profile name.
- `dart format` completed for the changed Dart files. Static analysis reported no implementation issues. All 19 project tests passed; the temporary five-reference visual capture test also passed and was removed after review.
- Android debug build was attempted through Flutter and directly with Gradle (including JDK 17 and `--no-daemon`); both attempts stopped before compilation with `java.io.IOException: Unable to establish loopback connection`. ADB could not start for the same local connection failure, so emulator/device verification was unavailable.
- Reference and rendered-screen comparison images are retained in the Codex visualizations folder for this task.
