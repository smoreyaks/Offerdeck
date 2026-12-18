import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from './auth.service';

// The app's pages need a signed-in account.
export const signedInGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  return auth.isSignedIn() || inject(Router).createUrlTree(['/login']);
};

// Login, sign-up and password pages are for signed-out visitors.
export const signedOutGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  return !auth.isSignedIn() || inject(Router).createUrlTree(['/search']);
};

// The hidden admin page. Anyone else is sent to Search, as if the address
// didn't exist; the API refuses them regardless.
export const adminGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  return auth.user()?.admin === true || inject(Router).createUrlTree(['/search']);
};
