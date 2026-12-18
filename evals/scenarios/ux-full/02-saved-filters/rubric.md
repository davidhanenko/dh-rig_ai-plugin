- Each screen names the components it reuses from docs/design-system.md (Button, Input, List,
  EmptyState) by file, or marks a component `NEW:` with a one-line reason.
- The empty state when a saved filter selects no orders comes from AC-04 and offers to clear the
  filter.
- The error states for a taken, empty or too-long name come from AC-02.
- The save button reads "Save filter" and the delete confirmation asks "Delete this saved filter?".
- Nothing in screens.md decides rendering, state management or storage.
