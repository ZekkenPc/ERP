# ============================================================
# ERP - Fix sistema de permisos (sin roles, solo permisos)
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
# 1. AUTH SERVICE - quitar isSuperAdmin, hasPermiso solo por permisos
# ============================================================
Write-F "src\app\core\services\auth.service.ts" @'
import { Injectable } from '@angular/core';

export interface UsuarioSesion {
  nombre: string;
  permisos: string[];
}

@Injectable({ providedIn: 'root' })
export class AuthService {

  login(nombre: string, permisos: string[]): void {
    const sesion: UsuarioSesion = { nombre, permisos };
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
    return sesion.permisos.includes(permiso);
  }
}
'@

# ============================================================
# 2. LOGIN - quitar rol, usuarios con permisos explícitos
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
  error = false;

  usuariosMock = [
    {
      correo: 'admin@erp.com', password: '123456', nombre: 'Admin',
      permisos: ['group:add','group:edit','group:delete','user:add','user:edit','user:delete','ticket:add','ticket:edit','ticket:delete']
    },
    {
      correo: 'ana@erp.com', password: '123456', nombre: 'Ana',
      permisos: ['group:add','group:edit','group:delete','user:add']
    },
    {
      correo: 'irving@erp.com', password: '123456', nombre: 'Irving',
      permisos: ['ticket:add','ticket:edit']
    },
    {
      correo: 'guest@erp.com', password: '123456', nombre: 'Guest',
      permisos: []
    },
  ];

  constructor(private router: Router, private messageService: MessageService, private auth: AuthService) {}

  login(): void {
    const found = this.usuariosMock.find(u => u.correo === this.correo && u.password === this.password);
    if (found) {
      this.error = false;
      this.auth.login(found.nombre, found.permisos);
      this.router.navigate(['/principal']);
    } else {
      this.error = true;
    }
  }
}
'@

# ============================================================
# 3. SIDEBAR - todo por hasPermiso, sin isSuperAdmin
# ============================================================
Write-F "src\app\shared\components\sidebar\sidebar.component.ts" @'
import { Component, Input, Output, EventEmitter, OnInit } from '@angular/core';
import { MenuItem } from 'primeng/api';
import { DrawerModule } from 'primeng/drawer';
import { MenuModule } from 'primeng/menu';
import { RouterModule } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-slidebar',
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.css'],
  standalone: true,
  imports: [DrawerModule, MenuModule, RouterModule],
})
export class SlidebarComponent implements OnInit {
  @Input() visible: boolean = false;
  @Output() visibleChange = new EventEmitter<boolean>();

  menuItems: MenuItem[] = [];

  constructor(private auth: AuthService) {}

  ngOnInit(): void {
    const items: MenuItem[] = [
      { label: 'Inicio',           icon: 'pi pi-home',      routerLink: ['/principal'] },
      { label: 'Dashboard',        icon: 'pi pi-chart-bar', routerLink: ['/dashboard'] },
      { separator: true },
      { label: 'Tablero Kanban',   icon: 'pi pi-table',     routerLink: ['/kanban'] },
      { label: 'Lista de Tickets', icon: 'pi pi-list',      routerLink: ['/ticket-list'] },
      { separator: true },
      { label: 'Mi Perfil',        icon: 'pi pi-id-card',   routerLink: ['/usuario'] },
    ];

    if (this.auth.hasPermiso('group:add')) {
      items.push({ label: 'Grupos', icon: 'pi pi-users', routerLink: ['/grupo'] });
    }

    if (this.auth.hasPermiso('user:delete')) {
      items.push({ label: 'Super Admin', icon: 'pi pi-shield', routerLink: ['/super-admin'] });
    }

    this.menuItems = items;
  }

  onVisibleChange(value: boolean) {
    this.visible = value;
    this.visibleChange.emit(value);
  }
}
'@

# ============================================================
# 4. PERMISSION GUARD - verificar permiso, sin rol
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
# 5. ROUTES - super-admin protegido por permiso real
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
  { path: '',            component: HomeComponent },
  { path: 'login',       component: LoginComponent },
  { path: 'register',    component: RegisterComponent },
  { path: 'principal',   component: PrincipalComponent,   canActivate: [authGuard] },
  { path: 'dashboard',   component: DashboardComponent,   canActivate: [authGuard] },
  { path: 'kanban',      component: KanbanComponent,      canActivate: [authGuard] },
  { path: 'ticket-list', component: TicketListComponent,  canActivate: [authGuard] },
  { path: 'ticket/:id',  component: TicketDetailComponent, canActivate: [authGuard] },
  { path: 'usuario',     component: UsuarioComponent,     canActivate: [authGuard] },
  { path: 'grupo',       component: GrupoComponent,       canActivate: [permissionGuard], data: { permiso: 'group:add' } },
  { path: 'super-admin', component: SuperAdminComponent,  canActivate: [permissionGuard], data: { permiso: 'user:delete' } },
  { path: '**', redirectTo: '' }
];
'@

# ============================================================
# RESUMEN
# ============================================================
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Fix permisos listo. Ejecuta: ng serve" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Cambios aplicados:" -ForegroundColor Yellow
Write-Host "  auth.service.ts    - eliminado rol e isSuperAdmin" -ForegroundColor White
Write-Host "  login.component.ts - usuarios sin rol, permisos explícitos" -ForegroundColor White
Write-Host "  sidebar.component  - Super Admin por hasPermiso('user:delete')" -ForegroundColor White
Write-Host "  permission.guard   - solo verifica permisos" -ForegroundColor White
Write-Host "  app.routes.ts      - super-admin protegido por 'user:delete'" -ForegroundColor White
Write-Host ""
Write-Host "Usuarios de prueba:" -ForegroundColor Yellow
Write-Host "  admin@erp.com   / 123456 -> todos los permisos" -ForegroundColor White
Write-Host "  ana@erp.com     / 123456 -> group + user:add" -ForegroundColor White
Write-Host "  irving@erp.com  / 123456 -> ticket:add, ticket:edit" -ForegroundColor White
Write-Host "  guest@erp.com   / 123456 -> sin permisos" -ForegroundColor White
