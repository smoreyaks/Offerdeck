import { Component, effect, inject, signal, untracked } from '@angular/core';
import { RouterOutlet, RouterLink, RouterLinkActive } from '@angular/router';
import { ConfigModal } from './components/config-modal/config-modal';
import { ConfigStore } from './core/state/config-store';
import { CatalogStore } from './core/state/catalog-store';
import { TrackingStore } from './core/state/tracking-store';
import { LoadingService } from './core/loading.service';
import { NotificationService } from './core/notification.service';
import { AuthService } from './core/auth/auth.service';

@Component({
  imports: [RouterOutlet, RouterLink, RouterLinkActive, ConfigModal],
  selector: 'app-root',
  styleUrl: './app.scss',
  templateUrl: './app.html',
})
export class App {
  private configStore = inject(ConfigStore);
  private catalog = inject(CatalogStore);
  private tracking = inject(TrackingStore);
  readonly loading = inject(LoadingService);
  readonly notifications = inject(NotificationService);
  readonly auth = inject(AuthService);

  readonly showConfig = signal(false);

  constructor() {
    // App load pulls everything the pages show from the database, once, into
    // local state. Pages read from these stores and never fetch on open.
    // (JSearch is never called here: only the Tracking refresh button does.)
    // It waits for a signed-in account: on app load if a session is already
    // there, otherwise right after signing in. Signing out reloads the page,
    // which empties every store.
    // untracked: only signing in should run this, not the stores' own signals
    // changing as they load.
    effect(() => {
      if (!this.auth.isSignedIn()) return;
      untracked(() => {
        this.configStore.load();
        this.catalog.load();
        this.tracking.load();
      });
    });
  }

  signOut(): void {
    this.auth.signOut();
  }
}
