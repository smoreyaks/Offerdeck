import { TestBed } from '@angular/core/testing';
import { Router, UrlTree, provideRouter } from '@angular/router';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { adminGuard, signedInGuard, signedOutGuard } from './auth.guards';
import { AuthService } from './auth.service';

describe('auth guards', () => {
  let auth: AuthService;
  let router: Router;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideRouter([]), provideHttpClient(), provideHttpClientTesting()],
    });
    auth = TestBed.inject(AuthService);
    router = TestBed.inject(Router);
  });

  const run = (guard: typeof signedInGuard) =>
    TestBed.runInInjectionContext(() => guard({} as never, {} as never)) as boolean | UrlTree;
  const path = (result: boolean | UrlTree) => (result instanceof UrlTree ? router.serializeUrl(result) : result);

  it('sends signed-out visitors to the login page', () => {
    expect(path(run(signedInGuard))).toBe('/login');
    expect(run(signedOutGuard)).toBe(true);
  });

  it('lets a signed-in account into the app, and away from the login page', () => {
    auth.user.set({ id: 1, email_address: 'ben@example.com', admin: false });

    expect(run(signedInGuard)).toBe(true);
    expect(path(run(signedOutGuard))).toBe('/search');
  });

  it('opens the admin page for the admin only', () => {
    auth.user.set({ id: 1, email_address: 'ben@example.com', admin: false });
    expect(path(run(adminGuard))).toBe('/search');

    auth.user.set({ id: 1, email_address: 'ben@example.com', admin: true });
    expect(run(adminGuard)).toBe(true);
  });
});
