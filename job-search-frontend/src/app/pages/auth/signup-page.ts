import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { NotificationService } from '../../core/notification.service';
import { MIN_PASSWORD_LENGTH, passwordProblem, takeTokenFromUrl } from './password-rules';

// Invite-only sign-up: opened from a one-time invite link (/signup?invite=…).
@Component({
  selector: 'app-signup-page',
  imports: [FormsModule, RouterLink],
  templateUrl: './signup-page.html',
  styleUrl: './auth-page.scss',
})
export class SignupPage {
  private auth = inject(AuthService);
  private router = inject(Router);
  private notifications = inject(NotificationService);

  readonly token = takeTokenFromUrl('invite');
  readonly minLength = MIN_PASSWORD_LENGTH;
  emailAddress = '';
  password = '';
  confirmation = '';
  readonly busy = signal(false);

  submit(): void {
    if (this.busy() || !this.token) return;
    const problem = passwordProblem(this.password, this.confirmation);
    if (problem) {
      this.notifications.show(problem);
      return;
    }

    this.busy.set(true);
    this.notifications.clear();
    this.auth.signUp(this.token, this.emailAddress, this.password).subscribe({
      next: () => this.router.navigateByUrl('/search'),
      error: (err) => {
        this.busy.set(false);
        this.notifications.error("Couldn't create the account", err);
      },
    });
  }
}
