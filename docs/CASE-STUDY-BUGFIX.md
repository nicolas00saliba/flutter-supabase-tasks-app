# Case study: stale workspace after an organization switch

This is a demonstration write-up for the public Taskboard sample. The bug, the data, and the organizations are fictional. Nothing here is from a client engagement.

## Symptom

The board could paint one workspace's tasks under another workspace's name.

Two sequences produced it:

1. A refresh for Northwind Studio was still in flight when the user opened Harbor & Co. When the Northwind response arrived, it replaced the Harbor board.
2. Marking a Northwind task done updated the card immediately. If that write then failed, the error path restored the snapshot it had taken at the start of the write. After a switch, that snapshot was the Northwind list, so the Harbor board was overwritten and an error banner appeared on the wrong workspace.

The failure is timing-dependent in the UI. The automated test below makes it deterministic by holding the repository call open.

## Exact reproduction

The regression tests live in `test/task_board_controller_test.dart`, group `organization switch races`. This is the list-response case, step for step:

1. Bootstrap the controller on the demo repository. The first `listTasks` for `org_northwind` returns immediately. The board shows Northwind Studio.
2. Call `refresh()`. The repository holds that second `listTasks('org_northwind')` open and does not complete it.
3. Call `selectOrganization('org_harbor')` and let it finish. The board now shows Harbor & Co. titles, including "Confirm the vendor shortlist".
4. Release the Northwind `listTasks` that was started in step 2.
5. Observe the organization id and the task ids.

The optimistic-write case:

1. Bootstrap on Northwind Studio.
2. Call `setStatus('task_hero', done)`. The card flips to done immediately, then the repository holds `updateTask` open.
3. Switch to Harbor & Co. and let that load finish.
4. Release the held update so it fails with `RepositoryException('The server rejected the update.')`.
5. Observe the board and the banner.

Run just these tests:

```bash
flutter test test/task_board_controller_test.dart
```

## Root cause

`TaskBoardController` kept a single `tasks` list and treated every completing future as the latest truth.

A refresh captured no token for "which organization was current when I started". `selectOrganization` changed `organizationId` and later assigned whatever `listTasks` returned. The older future assigned its list afterwards, so the last future to finish won, even when it belonged to the previous tenant.

The optimistic path had a second version of the same mistake. `setStatus` copied the visible list into `snapshot`, painted the new status, and on failure did `tasks = snapshot`. The snapshot was closed over at the start of the write. It was not "the list currently on screen". After a switch, restoring it threw away the workspace the user had just selected.

The demo repository itself was not mixing rows. `updateTask` matches on task id and `organization_id`, and `listTasks` filters by organization. The bug was in the controller applying a late result to the live selection. A cache that only keyed tasks by id would have had the same shape of bug; the controller now refuses to apply a result unless both the generation and the organization still match.

## The fix

`selectOrganization` increments `_generation` before it awaits, and it clears `tasks` and `projects` in that same turn. Clearing is what stops the previous workspace from remaining visible under the new name while the next load is in flight.

Every async path (`selectOrganization`, `refresh`, `setStatus`, `saveTask`) captures the generation and the organization id before the await. When the future completes it calls `_isCurrent`:

```dart
bool _isCurrent(int generation, String organizationId) {
  return !_disposed &&
      generation == _generation &&
      _organizationId == organizationId;
}
```

If that is false, the method returns without assigning `tasks`, without restoring `snapshot`, and without setting a banner. The in-flight failure belongs to a workspace the user has already left.

`refresh` deliberately does not increment the generation. A newer `selectOrganization` does. The refresh that started on Northwind therefore sees a mismatched generation once Harbor is selected, and its payload is dropped.

The same check wraps the optimistic rollback:

```dart
} on RepositoryException catch (error) {
  if (!_isCurrent(generation, organizationId)) return false;
  _tasks = snapshot;
  _applyFailure(error);
  _emit();
  return false;
}
```

## Before and after

| | Before | After |
| --- | --- | --- |
| Switch during a slow refresh | The late response replaces the new workspace with the old task list. | The late response is ignored. Harbor stays on screen. |
| Switch during a failing optimistic complete | The error path restores the previous workspace and shows its error banner. | The failure is ignored. Harbor stays, and the banner stays clear. |
| Switch, before the next list returns | The previous cards stay up under the new workspace name. | The board clears immediately and shows the loading state until the new list arrives. |

## Why the tests fail without the fix

`a late list from the previous organization does not overwrite the board` records Harbor's task ids after the switch, releases the Northwind response, and expects those same ids. Without the `_isCurrent` return in `refresh` / `selectOrganization`, the late list assigns Northwind tasks and the expectation fails.

`a failed optimistic update does not restore the previous organization` records Harbor's titles, then lets the Northwind update fail. Without the `_isCurrent` return in the `setStatus` catch, `tasks = snapshot` puts the Northwind list back and sets a banner. The title expectation and `banner` is null both fail.

`switching organizations drops the previous board immediately` fails if the clear-before-await is removed, because the Northwind cards are still present while Harbor's list is held open.

## Files

- `lib/features/board/task_board_controller.dart` — generation token, immediate clear, guarded apply and rollback
- `lib/data/demo/demo_task_repository.dart` — `latency` hook the tests use to hold a call open, and organization-scoped updates
- `test/task_board_controller_test.dart` — the regression group
