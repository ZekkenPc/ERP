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
