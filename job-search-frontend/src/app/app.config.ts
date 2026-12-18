import { ApplicationConfig, inject, provideAppInitializer, provideBrowserGlobalErrorListeners } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withFetch, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';
import { TextExtractor } from './core/text-extractor';
import { PdfJsTextExtractor } from './core/pdf-js-text-extractor';
import { loadingInterceptor } from './core/http-interceptors';
import { authInterceptor } from './core/auth/auth.interceptor';
import { AuthService } from './core/auth/auth.service';

export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideRouter(routes),
    provideHttpClient(withFetch(), withInterceptors([authInterceptor, loadingInterceptor])),
    { provide: TextExtractor, useClass: PdfJsTextExtractor },
    // Find out who's signed in before the first route runs, so the guards
    // know whether to show the app or the login page.
    provideAppInitializer(() => inject(AuthService).check()),
  ],
};
