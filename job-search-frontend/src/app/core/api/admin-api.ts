import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AdminUser, Invite, SignInEvent } from '../models';

@Injectable({ providedIn: 'root' })
export class AdminApi {
  private http = inject(HttpClient);
  private base = `${environment.apiBaseUrl}/admin`;

  invites(): Observable<Invite[]> {
    return this.http.get<Invite[]>(`${this.base}/invites`);
  }

  // The response is the only time the invite link exists: only a digest of
  // its token is stored.
  createInvite(note: string): Observable<{ invite: Invite; invite_url: string }> {
    return this.http.post<{ invite: Invite; invite_url: string }>(`${this.base}/invites`, { note });
  }

  users(): Observable<AdminUser[]> {
    return this.http.get<AdminUser[]>(`${this.base}/users`);
  }

  unlock(id: number): Observable<AdminUser> {
    return this.http.patch<AdminUser>(`${this.base}/users/${id}/unlock`, {});
  }

  signInEvents(): Observable<SignInEvent[]> {
    return this.http.get<SignInEvent[]>(`${this.base}/sign_in_events`);
  }
}
