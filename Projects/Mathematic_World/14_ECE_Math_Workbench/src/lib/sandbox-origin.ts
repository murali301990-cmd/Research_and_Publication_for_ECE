// Sandboxes are served on their own origin, http://sandbox.localhost:<port>. Chromium (and Electron)
// resolve *.localhost to loopback, so this same server answers, but the browser treats it as
// cross-origin to the dashboard: sandbox code can't read the dashboard or call its APIs, while the
// iframe can keep allow-same-origin so its relative assets (vendor/katex, *.js) load normally.
export const SANDBOX_HOST = "sandbox.localhost";

export const hostOf = (hostHeader: string | null) => (hostHeader ?? "").replace(/:\d+$/, "").toLowerCase();
