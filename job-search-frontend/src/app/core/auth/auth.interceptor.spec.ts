import { TestBed } from '@angular/core/testing';
import { HttpClient, provideHttpClient, withInterceptors } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { environment } from '../../../environments/environment';
import { authInterceptor } from './auth.interceptor';
import { AuthService } from './auth.service';

describe('authInterceptor', () => {
  let http: HttpClient;
  let backend: HttpTestingController;
  let auth: AuthService;
  const api = environment.apiBaseUrl;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(withInterceptors([authInterceptor])), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpClient);
    backend = TestBed.inject(HttpTestingController);
    auth = TestBed.inject(AuthService);
  });

  afterEach(() => backend.verify());

  function signIn(): void {
    auth.signIn('ben@example.com', 'a long enough password').subscribe();
    backend.expectOne(`${api}/session`).flush({
      user: { id: 1, email_address: 'ben@example.com', admin: false },
      csrf_token: 'token-123',
    });
  }

  it('sends the session cookie with every API call', () => {
    http.get(`${api}/jobs/savedList`).subscribe();

    expect(backend.expectOne(`${api}/jobs/savedList`).request.withCredentials).toBe(true);
  });

  it('adds the CSRF token to writes once signed in, but not to reads', () => {
    signIn();

    http.patch(`${api}/config/saveAll`, {}).subscribe();
    http.get(`${api}/config`).subscribe();

    expect(backend.expectOne(`${api}/config/saveAll`).request.headers.get('X-CSRF-Token')).toBe('token-123');
    expect(backend.expectOne(`${api}/config`).request.headers.has('X-CSRF-Token')).toBe(false);
  });

  it('leaves calls to other sites alone', () => {
    http.get('https://example.com/data').subscribe();

    const req = backend.expectOne('https://example.com/data').request;
    expect(req.withCredentials).toBe(false);
  });

  it('sends a signed-in user back to the login page on a 401', () => {
    signIn();
    const ended = vi.spyOn(auth, 'handleSessionEnded').mockImplementation(() => undefined);

    http.get(`${api}/tracking`).subscribe({ error: () => undefined });
    backend.expectOne(`${api}/tracking`).flush({ error: 'Please sign in' }, { status: 401, statusText: 'Unauthorized' });

    expect(ended).toHaveBeenCalled();
  });

  it("doesn't treat a failed sign-in as an ended session", () => {
    const ended = vi.spyOn(auth, 'handleSessionEnded');

    auth.signIn('ben@example.com', 'wrong').subscribe({ error: () => undefined });
    backend.expectOne(`${api}/session`).flush({ error: 'Email or password is incorrect' }, { status: 401, statusText: 'Unauthorized' });

    expect(ended).not.toHaveBeenCalled();
    expect(auth.isSignedIn()).toBe(false);
  });
});
