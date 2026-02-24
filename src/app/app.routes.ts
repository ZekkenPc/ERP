import { Routes } from '@angular/router';

export const routes: Routes = [
  // Rutas de Landing (pueden expandirse luego)
  {
    path: '',
    loadComponent: () => import('./features/landing/landing').then((m) => m.LandingComponent),
  },
  // Rutas de Autenticación (Login y Register)
  {
    path: 'auth',
    children: [
      {
        path: 'login',
        loadComponent: () => import('./features/login/login').then((m) => m.LoginComponent),
      },
      {
        path: 'register',
        loadComponent: () =>
          import('./features/register/register').then((m) => m.RegisterComponent),
      },
    ],
  },
  // Comodín para redirigir si la ruta no existe
  { path: '**', redirectTo: '' },
];
