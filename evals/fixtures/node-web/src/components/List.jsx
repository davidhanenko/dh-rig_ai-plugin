import { EmptyState } from './EmptyState.jsx';

// A list of items with loading, error and empty states.
export function List({ items, loading, error, renderItem, empty }) {
  if (loading) return <p className="list-loading" aria-live="polite">Loading…</p>;
  if (error) return <p className="list-error" role="alert">{error}</p>;
  if (!items.length) return <EmptyState {...empty} />;
  return <ul className="list">{items.map((it) => <li key={it.id}>{renderItem(it)}</li>)}</ul>;
}
