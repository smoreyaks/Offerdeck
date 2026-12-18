import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { DatePipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { forkJoin } from 'rxjs';
import { AdminApi } from '../../core/api/admin-api';
import { AdminUser, Invite, SignInEvent } from '../../core/models';
import { NotificationService } from '../../core/notification.service';

// The hidden admin page (Login plan: single admin page), at /admin with no
// link to it. Only the admin account can open it; the API answers 404 to
// anyone else. Unlike the other pages it fetches its own data when opened:
// it's admin-only and changes as people sign in, so it isn't part of the
// app-load state.
@Component({
  selector: 'app-admin-page',
  imports: [FormsModule, DatePipe],
  templateUrl: './admin-page.html',
  styleUrl: './admin-page.scss',
})
export class AdminPage implements OnInit {
  private api = inject(AdminApi);
  private notifications = inject(NotificationService);

  readonly invites = signal<Invite[]>([]);
  readonly users = signal<AdminUser[]>([]);
  readonly events = signal<SignInEvent[]>([]);
  readonly loading = signal(true);

  note = '';
  readonly creating = signal(false);
  // The link for the invite just created. It's only ever shown once.
  readonly newInviteUrl = signal<string | null>(null);
  readonly copied = signal(false);

  private readonly emailById = computed(() => new Map(this.users().map((user) => [user.id, user.email_address])));

  ngOnInit(): void {
    forkJoin({ invites: this.api.invites(), users: this.api.users(), events: this.api.signInEvents() }).subscribe({
      next: ({ invites, users, events }) => {
        this.invites.set(invites);
        this.users.set(users);
        this.events.set(events);
        this.loading.set(false);
      },
      error: (err) => {
        this.loading.set(false);
        this.notifications.error("Couldn't load the admin page", err);
      },
    });
  }

  createInvite(): void {
    if (this.creating()) return;
    this.creating.set(true);
    this.copied.set(false);
    this.notifications.clear();

    this.api.createInvite(this.note).subscribe({
      next: ({ invite, invite_url }) => {
        this.invites.update((list) => [invite, ...list]);
        this.newInviteUrl.set(invite_url);
        this.note = '';
        this.creating.set(false);
      },
      error: (err) => {
        this.creating.set(false);
        this.notifications.error("Couldn't create the invite", err);
      },
    });
  }

  copyInviteUrl(): void {
    const url = this.newInviteUrl();
    if (!url) return;
    navigator.clipboard.writeText(url).then(
      () => this.copied.set(true),
      () => this.notifications.show("Couldn't copy the link. Select it and copy it by hand."),
    );
  }

  unlock(user: AdminUser): void {
    this.api.unlock(user.id).subscribe({
      next: (updated) => this.users.update((list) => list.map((u) => (u.id === updated.id ? updated : u))),
      error: (err) => this.notifications.error(`Couldn't unlock ${user.email_address}`, err),
    });
  }

  usedBy(invite: Invite): string {
    return invite.used_by_user_id ? (this.emailById().get(invite.used_by_user_id) ?? 'a deleted account') : '';
  }
}
