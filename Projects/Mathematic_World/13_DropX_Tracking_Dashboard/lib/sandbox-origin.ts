// Sandboxes run on their own origin, http://sandbox.localhost:<port>. Chromium (and Electron)
// resolve *.localhost to loopback, so the same server answers it, yet the browser treats it as
// cross-origin to the dashboard: sandbox code can't read the dashboard or call its APIs, and the
// iframe can still use allow-same-origin (a real origin, so its own assets load normally).
export const SANDBOX_HOST = "sandbox.localhost";
