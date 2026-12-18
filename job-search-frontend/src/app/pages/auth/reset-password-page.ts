import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { NotificationService } from '../../core/notification.service';
import { MIN_PASSWORD_LENGTH, passwordProblem, takeTokenFromUrl } from './password-rules';

// Opened from the password reset email (/reset-password?token=…).
@Component({
  selector: 'app-reset-password-page',
  imports: [FormsModule, RouterLink],
  templateUrl: './reset-password-page.html',
  styleUrl: './auth-page.scss',
})
export class ResetPasswordPage {
  private auth = inject(AuthService);
  private router = inject(Router);
  private notifications = inject(NotificationService);

  readonly token = takeTokenFromUrl('token');
  readonly minLength = MIN_PASSWORD_LENGTH;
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
    this.auth.resetPassword(this.token, this.password).subscribe({
      next: () => this.router.navigateByUrl('/login?reset=1'),
      error: (err) => {
        this.busy.set(false);
        this.notifications.error("Couldn't change the password", err);
      },
    });
  }
}
