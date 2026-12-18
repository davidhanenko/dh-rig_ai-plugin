// What a list shows when it has nothing: a title, a line of help and an optional action.
export function EmptyState({ title = 'Nothing here yet', help, action }) {
  return (
    <div className="empty-state">
      <h2>{title}</h2>
      {help && <p>{help}</p>}
      {action}
    </div>
  );
}
