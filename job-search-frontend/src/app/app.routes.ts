import { Routes } from '@angular/router';
import { adminGuard, signedInGuard, signedOutGuard } from './core/auth/auth.guards';

export const routes: Routes = [
  { path: '', redirectTo: 'search', pathMatch: 'full' },

  // Signed out (Login plan)
  {
    path: 'login',
    canActivate: [signedOutGuard],
    loadComponent: () => import('./pages/auth/login-page').then((m) => m.LoginPage),
  },
  {
    path: 'signup',
    canActivate: [signedOutGuard],
    loadComponent: () => import('./pages/auth/signup-page').then((m) => m.SignupPage),
  },
  {
    path: 'forgot-password',
    canActivate: [signedOutGuard],
    loadComponent: () => import('./pages/auth/forgot-password-page').then((m) => m.ForgotPasswordPage),
  },
  {
    path: 'reset-password',
    canActivate: [signedOutGuard],
    loadComponent: () => import('./pages/auth/reset-password-page').then((m) => m.ResetPasswordPage),
  },

  // Signed in
  {
    path: 'search',
    canActivate: [signedInGuard],
    loadComponent: () => import('./pages/search/search-page').then((m) => m.SearchPage),
  },
  {
    path: 'edit',
    canActivate: [signedInGuard],
    loadComponent: () => import('./pages/edit/edit-page').then((m) => m.EditPage),
  },
  {
    path: 'tracking',
    canActivate: [signedInGuard],
    loadComponent: () => import('./pages/tracking/tracking-page').then((m) => m.TrackingPage),
  },

  // The admin page. The navbar shows its link only when the server says the
  // account is the admin; the guard and the API enforce it regardless.
  {
    path: 'admin',
    canActivate: [signedInGuard, adminGuard],
    loadComponent: () => import('./pages/admin/admin-page').then((m) => m.AdminPage),
  },

  { path: '**', redirectTo: 'search' },
];
