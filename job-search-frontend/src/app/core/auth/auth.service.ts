import { Injectable, computed, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, catchError, firstValueFrom, map, of, tap } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface AuthUser {
  id: number;
  email_address: string;
  admin: boolean;
}

interface SessionPayload {
  user: AuthUser;
  csrf_token: string;
}

interface MessagePayload {
  message: string;
}

// Who's signed in, and the calls that change it (Login plan). The session
// itself lives in an HTTP-only cookie the browser keeps and this code can't
// read; what's held here is the account it belongs to and the session's CSRF
// token, both from Rails' JSON. The token is kept in memory only, never in
// storage, and is fetched again with GET /session on every page load.
@Injectable({ providedIn: 'root' })
export class AuthService {
  private http = inject(HttpClient);
  private base = environment.apiBaseUrl;

  readonly user = signal<AuthUser | null>(null);
  readonly isSignedIn = computed(() => this.user() !== null);
  private csrf: string | null = null;

  csrfToken(): string | null {
    return this.csrf;
  }

  // App load (before the first route): asks Rails who's signed in. Signed out,
  // an expired session and an unreachable server all just leave no user, so
  // the login page shows.
  check(): Promise<void> {
    return firstValueFrom(
      this.http.get<SessionPayload>(`${this.base}/session`).pipe(
        tap((payload) => this.accept(payload)),
        map(() => undefined),
        catchError(() => {
          this.clear();
          return of(undefined);
        }),
      ),
    );
  }

  signIn(emailAddress: string, password: string): Observable<AuthUser> {
    return this.http
      .post<SessionPayload>(`${this.base}/session`, { email_address: emailAddress, password })
      .pipe(map((payload) => this.accept(payload)));
  }

  signUp(token: string, emailAddress: string, password: string): Observable<AuthUser> {
    return this.http
      .post<SessionPayload>(`${this.base}/signup`, { token, email_address: emailAddress, password })
      .pipe(map((payload) => this.accept(payload)));
  }

  requestPasswordReset(emailAddress: string): Observable<string> {
    return this.http
      .post<MessagePayload>(`${this.base}/passwords`, { email_address: emailAddress })
      .pipe(map((payload) => payload.message));
  }

  resetPassword(token: string, password: string): Observable<string> {
    return this.http
      .patch<MessagePayload>(`${this.base}/passwords`, { token, password })
      .pipe(map((payload) => payload.message));
  }

  // Ends the session on the server, then reloads onto the login page. The
  // full reload clears every store, so nothing from this account stays in
  // memory for whoever uses the browser next.
  signOut(): void {
    this.http.delete(`${this.base}/session`).subscribe({
      next: () => this.leave('/login'),
      error: () => this.leave('/login'),
    });
  }

  // A request came back 401 while signed in: the session ended elsewhere
  // (signed in on another device, 7 days passed, or the account was locked).
  handleSessionEnded(): void {
    if (!this.isSignedIn()) return;
    this.leave('/login?ended=1');
  }

  private accept(payload: SessionPayload): AuthUser {
    this.csrf = payload.csrf_token;
    this.user.set(payload.user);
    return payload.user;
  }

  private clear(): void {
    this.csrf = null;
    this.user.set(null);
  }

  private leave(url: string): void {
    this.clear();
    window.location.assign(url);
  }
}
