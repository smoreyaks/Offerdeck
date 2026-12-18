import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { NotificationService } from '../../core/notification.service';

@Component({
  selector: 'app-forgot-password-page',
  imports: [FormsModule, RouterLink],
  templateUrl: './forgot-password-page.html',
  styleUrl: './auth-page.scss',
})
export class ForgotPasswordPage {
  private auth = inject(AuthService);
  private notifications = inject(NotificationService);

  emailAddress = '';
  readonly busy = signal(false);
  // The API's reply, the same whether or not the address has an account.
  readonly sent = signal<string | null>(null);

  submit(): void {
    if (this.busy()) return;
    this.busy.set(true);
    this.notifications.clear();

    this.auth.requestPasswordReset(this.emailAddress).subscribe({
      next: (message) => {
        this.busy.set(false);
        this.sent.set(message);
      },
      error: (err) => {
        this.busy.set(false);
        this.notifications.error("Couldn't send the reset email", err);
      },
    });
  }
}
