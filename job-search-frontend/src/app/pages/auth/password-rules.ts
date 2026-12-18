// The same rules the API enforces (Domain::PasswordPolicy), checked here first
// so the form can say what's wrong before anything is sent.
export const MIN_PASSWORD_LENGTH = 12;

export function passwordProblem(password: string, confirmation: string): string | null {
  if (password.length < MIN_PASSWORD_LENGTH) return `Passwords must be at least ${MIN_PASSWORD_LENGTH} characters.`;
  if (new TextEncoder().encode(password).length > 72) return 'Passwords can be at most 72 bytes.';
  if (password !== confirmation) return "The two passwords don't match.";
  return null;
}

// Reads a one-time token from the address bar, then takes it out of the
// address, so it doesn't stay in the browser history or get copied with the link.
export function takeTokenFromUrl(name: string): string | null {
  const url = new URL(window.location.href);
  const token = url.searchParams.get(name);
  if (token) {
    url.searchParams.delete(name);
    window.history.replaceState(window.history.state, '', url.pathname + url.search);
  }
  return token;
}
