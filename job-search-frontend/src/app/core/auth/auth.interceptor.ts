import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { catchError, throwError } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AuthService } from './auth.service';

const WRITE_METHODS = ['POST', 'PUT', 'PATCH', 'DELETE'];

// Every call to the Rails API:
// - goes withCredentials, so the browser sends the HTTP-only session cookie
//   (in development the API is on another port; in production Rails serves the
//   app and the API from one address, where apiBaseUrl is '' and every call
//   matches);
// - carries the session's CSRF token on writes (X-CSRF-Token). Angular's
//   built-in XSRF support only covers same-origin calls, so it's added here;
// - on a 401 while signed in, sends the user back to the login page. The 401s
//   from the sign-in call itself and the app-load session check are left to
//   their callers.
export const authInterceptor: HttpInterceptorFn = (req, next) => {
  if (!req.url.startsWith(environment.apiBaseUrl)) return next(req);

  const auth = inject(AuthService);
  const token = auth.csrfToken();
  const headers = token && WRITE_METHODS.includes(req.method) ? req.headers.set('X-CSRF-Token', token) : req.headers;

  return next(req.clone({ withCredentials: true, headers })).pipe(
    catchError((err: unknown) => {
      const isSessionCall = req.url === `${environment.apiBaseUrl}/session`;
      if (err instanceof HttpErrorResponse && err.status === 401 && !isSessionCall) {
        auth.handleSessionEnded();
      }
      return throwError(() => err);
    }),
  );
};
