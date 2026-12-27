import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting } from '@angular/common/http/testing';
import { App } from './app';
import { AuthService } from './core/auth/auth.service';

describe('App', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
      // App load calls the API through the stores; the testing backend keeps
      // those requests in memory so no real server is needed.
      providers: [provideRouter([]), provideHttpClient(), provideHttpClientTesting()],
    })
      .compileComponents();
  });

  it('should create the app', () => {
    const fixture = TestBed.createComponent(App);
    const app = fixture.componentInstance;
    expect(app).toBeTruthy();
  });

  it('should render the top nav brand', async () => {
    const fixture = TestBed.createComponent(App);
    await fixture.whenStable();
    const compiled = fixture.nativeElement as HTMLElement;
    expect(compiled.querySelector('.brand')?.textContent).toContain('Offerdeck');
  });

  describe('Admin link', () => {
    const adminLink = (el: HTMLElement) => el.querySelector('a[href="/admin"]');

    async function render(user: { admin: boolean } | null) {
      const fixture = TestBed.createComponent(App);
      TestBed.inject(AuthService).user.set(user ? { id: 1, email_address: 'a@b.co', admin: user.admin } : null);
      fixture.detectChanges();
      await fixture.whenStable();
      return fixture.nativeElement as HTMLElement;
    }

    it('shows next to Tracking for the admin', async () => {
      const nav = await render({ admin: true });
      expect(adminLink(nav)).toBeTruthy();
      expect(nav.querySelector('a[href="/tracking"]')?.nextElementSibling?.getAttribute('href')).toBe('/admin');
    });

    it('is not rendered for a regular account', async () => {
      expect(adminLink(await render({ admin: false }))).toBeNull();
    });

    it('is not rendered when signed out', async () => {
      expect(adminLink(await render(null))).toBeNull();
    });
  });
});
