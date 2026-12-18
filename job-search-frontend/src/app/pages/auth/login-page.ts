import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { NotificationService } from '../../core/notification.service';

@Component({
  selector: 'app-login-page',
  imports: [FormsModule, RouterLink],
  templateUrl: './login-page.html',
  styleUrl: './auth-page.scss',
})
export class LoginPage {
  private auth = inject(AuthService);
  private router = inject(Router);
  private notifications = inject(NotificationService);
  private query = inject(ActivatedRoute).snapshot.queryParamMap;

  emailAddress = '';
  password = '';
  readonly busy = signal(false);

  // Why the user landed here, if it wasn't by choice.
  readonly note =
    this.query.get('ended') === '1'
      ? 'You were signed out: your session ended, or this account signed in somewhere else.'
      : this.query.get('reset') === '1'
        ? 'Your password has been changed. Sign in with your new password.'
        : null;

  submit(): void {
    if (this.busy()) return;
    this.busy.set(true);
    this.notifications.clear();

    this.auth.signIn(this.emailAddress, this.password).subscribe({
      next: () => this.router.navigateByUrl('/search'),
      error: (err) => {
        this.password = '';
        this.busy.set(false);
        this.notifications.error("Couldn't sign in", err);
      },
    });
  }
}
