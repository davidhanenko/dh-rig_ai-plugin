// Primary and secondary buttons. `busy` disables the button and shows "Working…".
export function Button({ variant = 'primary', busy = false, disabled = false, onClick, children }) {
  return (
    <button
      type="button"
      className={`btn btn-${variant}`}
      disabled={disabled || busy}
      aria-busy={busy}
      onClick={onClick}
    >
      {busy ? 'Working…' : children}
    </button>
  );
}
