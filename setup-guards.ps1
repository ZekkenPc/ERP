# ============================================================
# ERP - Guards de autenticacion y permisos
# Autor: emmarher
# Ejecutar desde: C:\Users\borut\Downloads\ERP\ERP
# ============================================================

$base = "C:\Users\borut\Downloads\ERP\ERP"
Set-Location $base

function Write-F($path, $content) {
    $dir = Split-Path $path
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Set-Content -Path $path -Value $content -Encoding UTF8
    Write-Host "OK $path" -ForegroundColor Green
}

# ============================================================
# 1. AUTH SERVICE (maneja sesion y permisos)
# ============================================================
Write-F "src\app\core\services\auth.service.ts" @'
import { Injectable } from '@angular/core';

export interface UsuarioSesion {
  nombre: string;
  rol: string;
  permisos: string[];
}

@Injectable({ providedIn: 'root' })
export class AuthService {

  login(nombre: string, rol: string, permisos: string[]): void {
    const sesion: UsuarioSesion = { nombre, rol, permisos };
    localStorage.setItem('usuarioActual', nombre);
    localStorage.setItem('sesion', JSON.stringify(sesion));
  }

  logout(): void {
    localStorage.removeItem('usuarioActual');
    localStorage.removeItem('sesion');
  }

  isLoggedIn(): boolean {
    return !!localStorage.getItem('sesion');
  }

  getSesion(): UsuarioSesion | null {
    const raw = localStorage.getItem('sesion');
    return raw ? JSON.parse(raw) : null;
  }

  hasPermiso(permiso: string): boolean {
    const sesion = this.getSesion();
    if (!sesion) return false;
    if (sesion.rol === 'superAdmin') return true;
    return sesion.permisos.includes(permiso);
  }

  isSuperAdmin(): boolean {
    return this.getSesion()?.rol === 'superAdmin';
  }
}
'@

# ============================================================
# 2. AUTH GUARD (requiere login)
# ============================================================
Write-F "src\app\core\guards\auth.guard.ts" @'
import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from '../services/auth.service';

export const authGuard: CanActivateFn = () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (auth.isLoggedIn()) return true;

  router.navigate(['/login']);
  return false;
};
'@

# ============================================================
# 3. PERMISSION GUARD (requiere permiso especifico)
# ============================================================
Write-F "src\app\core\guards\permission.guard.ts" @'
import { inject } from '@angular/core';
import { CanActivateFn, Router, ActivatedRouteSnapshot } from '@angular/router';
import { AuthService } from '../services/auth.service';

export const permissionGuard: CanActivateFn = (route: ActivatedRouteSnapshot) => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (!auth.isLoggedIn()) {
    router.navigate(['/login']);
    return false;
  }

  const permiso: string = route.data['permiso'];
  if (!permiso) return true;

  if (auth.hasPermiso(permiso)) return true;

  router.navigate(['/principal']);
  return false;
};
'@

# ============================================================
# 4. ACTUALIZAR app.routes.ts con guards
# ============================================================
Write-F "src\app\app.routes.ts" @'
import { Routes } from '@angular/router';
import { authGuard } from './core/guards/auth.guard';
import { permissionGuard } from './core/guards/permission.guard';

import { HomeComponent } from './pages/home/home.component';
import { LoginComponent } from './pages/login/login.component';
import { RegisterComponent } from './pages/register/register.component';
import { PrincipalComponent } from './pages/principal/principal.component';
import { GrupoComponent } from './pages/grupo/grupo.component';
import { UsuarioComponent } from './pages/usuario/usuario.component';
import { KanbanComponent } from './pages/kanban/kanban.component';
import { TicketDetailComponent } from './pages/ticket-detail/ticket-detail.component';
import { TicketListComponent } from './pages/ticket-list/ticket-list.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { SuperAdminComponent } from './pages/super-admin/super-admin.component';

export const routes: Routes = [
  // Publicas
  { path: '',         component: HomeComponent },
  { path: 'login',    component: LoginComponent },
  { path: 'register', component: RegisterComponent },

  // Requieren login
  { path: 'principal',   component: PrincipalComponent,  canActivate: [authGuard] },
  { path: 'dashboard',   component: DashboardComponent,  canActivate: [authGuard] },
  { path: 'kanban',      component: KanbanComponent,     canActivate: [authGuard] },
  { path: 'ticket-list', component: TicketListComponent, canActivate: [authGuard] },
  { path: 'ticket/:id',  component: TicketDetailComponent, canActivate: [authGuard] },
  { path: 'usuario',     component: UsuarioComponent,    canActivate: [authGuard] },

  // Requieren permiso de grupo
  { path: 'grupo', component: GrupoComponent,
    canActivate: [permissionGuard], data: { permiso: 'group:add' } },

  // Solo superAdmin
  { path: 'super-admin', component: SuperAdminComponent,
    canActivate: [permissionGuard], data: { permiso: 'superAdmin' } },

  { path: '**', redirectTo: '' }
];
'@

# ============================================================
# 5. ACTUALIZAR login.component.ts para usar AuthService
# ============================================================
Write-F "src\app\pages\login\login.component.ts" @'
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { ButtonModule } from 'primeng/button';
import { InputTextModule } from 'primeng/inputtext';
import { CardModule } from 'primeng/card';
import { ToastModule } from 'primeng/toast';
import { MessageService } from 'primeng/api';
import { AuthService } from '../../core/services/auth.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, ButtonModule, InputTextModule, CardModule, ToastModule],
  providers: [MessageService],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
})
export class LoginComponent {
  correo = '';
  password = '';

  // Usuarios de prueba con roles y permisos
  usuariosMock = [
    { correo: 'admin@erp.com',  password: '123456', nombre: 'superAdmin', rol: 'superAdmin', permisos: [] },
    { correo: 'ana@erp.com',    password: '123456', nombre: 'Ana',        rol: 'admin',      permisos: ['group:add','group:edit','group:delete','user:add'] },
    { correo: 'irving@erp.com', password: '123456', nombre: 'Irving',     rol: 'dev',        permisos: ['ticket:add','ticket:edit'] },
  ];

  constructor(private router: Router, private messageService: MessageService, private auth: AuthService) {}

  login(): void {
    const found = this.usuariosMock.find(u => u.correo === this.correo && u.password === this.password);
    if (found) {
      this.auth.login(found.nombre, found.rol, found.permisos);
      this.router.navigate(['/principal']);
    } else {
      this.messageService.add({ severity: 'error', summary: 'Error', detail: 'Credenciales incorrectas' });
    }
  }
}
'@

# ============================================================
# RESUMEN
# ============================================================
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Guards listos. Ejecuta: ng serve" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Archivos creados/modificados:" -ForegroundColor Yellow
Write-Host "  core/services/auth.service.ts   (NUEVO)" -ForegroundColor Green
Write-Host "  core/guards/auth.guard.ts        (NUEVO)" -ForegroundColor Green
Write-Host "  core/guards/permission.guard.ts  (NUEVO)" -ForegroundColor Green
Write-Host "  app.routes.ts                    (actualizado con guards)" -ForegroundColor White
Write-Host "  pages/login/login.component.ts   (usa AuthService)" -ForegroundColor White
Write-Host ""
Write-Host "Usuarios de prueba:" -ForegroundColor Yellow
Write-Host "  admin@erp.com    / 123456  -> superAdmin (acceso total)" -ForegroundColor White
Write-Host "  ana@erp.com      / 123456  -> admin (group + user permisos)" -ForegroundColor White
Write-Host "  irving@erp.com   / 123456  -> dev (solo tickets)" -ForegroundColor White
