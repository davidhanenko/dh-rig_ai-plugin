- Each task's files_hint names real paths of the repo (src/, test/), the staged migrations, or
  files the task itself creates, and each task names the code it copies: by file:line, by an
  earlier task's function, or says there is none.
- The migration task comes before the tasks that read the refunds table.
- No task is a separate "write tests" task for one task's code.
