# ============================================================
# ERP - Script de estructura de vistas
# Autor: emmarher
# Ejecutar desde: C:\Users\borut\Downloads\ERP\ERP
# ============================================================

$base = "C:\Users\borut\Downloads\ERP\ERP"
Set-Location $base

# ── Funcion helper ──────────────────────────────────────────
function Write-F($path, $content) {
    $dir = Split-Path $path
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Set-Content -Path $path -Value $content -Encoding UTF8
    Write-Host "OK $path" -ForegroundColor Green
}

# ============================================================
# 1. CORREGIR app.routes.ts
# ============================================================
Write-F "src\app\app.routes.ts" @'
import { Routes } from '@angular/router';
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
  { path: '', component: HomeComponent },
  { path: 'login', component: LoginComponent },
  { path: 'register', component: RegisterComponent },
  { path: 'principal', component: PrincipalComponent },
  { path: 'grupo', component: GrupoComponent },
  { path: 'usuario', component: UsuarioComponent },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'kanban', component: KanbanComponent },
  { path: 'ticket-list', component: TicketListComponent },
  { path: 'ticket/:id', component: TicketDetailComponent },
  { path: 'super-admin', component: SuperAdminComponent },
  { path: '**', redirectTo: '' }
];
'@

# ============================================================
# 2. CORREGIR sidebar.component.ts (rutas actualizadas)
# ============================================================
Write-F "src\app\shared\components\sidebar\sidebar.component.ts" @'
import { Component, Input, Output, EventEmitter } from '@angular/core';
import { MenuItem } from 'primeng/api';
import { DrawerModule } from 'primeng/drawer';
import { MenuModule } from 'primeng/menu';
import { RouterModule } from '@angular/router';

@Component({
  selector: 'app-slidebar',
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.css'],
  standalone: true,
  imports: [DrawerModule, MenuModule, RouterModule],
})
export class SlidebarComponent {
  @Input() visible: boolean = false;
  @Output() visibleChange = new EventEmitter<boolean>();

  onVisibleChange(value: boolean) {
    this.visible = value;
    this.visibleChange.emit(value);
  }

  menuItems: MenuItem[] = [
    { label: 'Inicio', icon: 'pi pi-home', routerLink: ['/principal'] },
    { label: 'Dashboard', icon: 'pi pi-chart-bar', routerLink: ['/dashboard'] },
    { separator: true },
    { label: 'Tablero Kanban', icon: 'pi pi-table', routerLink: ['/kanban'] },
    { label: 'Lista de Tickets', icon: 'pi pi-list', routerLink: ['/ticket-list'] },
    { separator: true },
    { label: 'Grupos', icon: 'pi pi-users', routerLink: ['/grupo'] },
    { label: 'Usuario', icon: 'pi pi-id-card', routerLink: ['/usuario'] },
    { label: 'Super Admin', icon: 'pi pi-shield', routerLink: ['/super-admin'] },
  ];
}
'@

# ============================================================
# 3. CORREGIR package.json (agregar author)
# ============================================================
$pkg = Get-Content "package.json" -Raw | ConvertFrom-Json
$pkg | Add-Member -NotePropertyName "author" -NotePropertyValue "emmarher" -Force
$pkg | ConvertTo-Json -Depth 10 | Set-Content "package.json" -Encoding UTF8
Write-Host "OK package.json (author: emmarher)" -ForegroundColor Green

# ============================================================
# 4. NUEVA VISTA: Dashboard
# ============================================================
Write-F "src\app\pages\dashboard\dashboard.component.ts" @'
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { MenuItem } from 'primeng/api';
import { MessageService } from 'primeng/api';
import { ToastModule } from 'primeng/toast';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, RouterModule, CardModule, ButtonModule, TagModule,
    SlidebarComponent, ToolbarModule, AvatarModule, MenuModule, ToastModule],
  providers: [MessageService],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.css'],
})
export class DashboardComponent {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  resumen = [
    { label: 'Pendiente',   count: 4, severity: 'warn',      icon: 'pi pi-clock' },
    { label: 'En Progreso', count: 3, severity: 'info',      icon: 'pi pi-spin pi-spinner' },
    { label: 'Revisión',    count: 2, severity: 'secondary', icon: 'pi pi-eye' },
    { label: 'Hecho',       count: 7, severity: 'success',   icon: 'pi pi-check-circle' },
  ];

  ticketsRecientes = [
    { id: 1, titulo: 'Error en login', estado: 'En Progreso', asignado: 'Irving' },
    { id: 2, titulo: 'Diseño Kanban',  estado: 'Pendiente',   asignado: 'Brisa' },
    { id: 3, titulo: 'Fix API grupos', estado: 'Hecho',       asignado: 'Jonathan' },
  ];
}
'@

Write-F "src\app\pages\dashboard\dashboard.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Dashboard</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="padding:2rem;">
  <div style="display:grid; grid-template-columns:repeat(auto-fit,minmax(180px,1fr)); gap:1rem; margin-bottom:2rem;">
    <p-card *ngFor="let item of resumen" style="text-align:center;">
      <i [class]="item.icon" style="font-size:2rem; color:var(--primary-color)"></i>
      <h2 style="margin:0.5rem 0;">{{ item.count }}</h2>
      <p-tag [value]="item.label" [severity]="item.severity"></p-tag>
    </p-card>
  </div>

  <p-card header="Tickets Recientes">
    <div *ngFor="let t of ticketsRecientes" style="display:flex; justify-content:space-between; padding:0.5rem 0; border-bottom:1px solid var(--surface-border);">
      <span>{{ t.titulo }}</span>
      <span style="color:var(--text-color-secondary)">{{ t.asignado }}</span>
      <p-tag [value]="t.estado"></p-tag>
    </div>
    <div style="margin-top:1rem;">
      <p-button label="Crear Ticket" icon="pi pi-plus" routerLink="/kanban"></p-button>
    </div>
  </p-card>
</div>
<p-toast></p-toast>
'@

Write-F "src\app\pages\dashboard\dashboard.component.css" @'
:host { display: block; }
'@

# ============================================================
# 5. NUEVA VISTA: Kanban
# ============================================================
Write-F "src\app\pages\kanban\kanban.component.ts" @'
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { ToastModule } from 'primeng/toast';
import { MessageService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';

export interface Ticket {
  id: number;
  titulo: string;
  asignado: string;
  prioridad: string;
  fechaLimite: string;
  estado: string;
}

@Component({
  selector: 'app-kanban',
  standalone: true,
  imports: [CommonModule, RouterModule, CardModule, ButtonModule, TagModule,
    ToolbarModule, AvatarModule, MenuModule, ToastModule, SlidebarComponent],
  providers: [MessageService],
  templateUrl: './kanban.component.html',
  styleUrls: ['./kanban.component.css'],
})
export class KanbanComponent {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  columnas = ['Pendiente', 'En Progreso', 'Revisión', 'Hecho'];

  tickets: Ticket[] = [
    { id: 1, titulo: 'Error en login',   asignado: 'Irving',   prioridad: 'Alta',  fechaLimite: '2025-07-10', estado: 'Pendiente' },
    { id: 2, titulo: 'Diseño Kanban',    asignado: 'Brisa',    prioridad: 'Media', fechaLimite: '2025-07-15', estado: 'En Progreso' },
    { id: 3, titulo: 'Fix API grupos',   asignado: 'Jonathan', prioridad: 'Baja',  fechaLimite: '2025-07-20', estado: 'Hecho' },
    { id: 4, titulo: 'Revisar permisos', asignado: 'Zekken',   prioridad: 'Alta',  fechaLimite: '2025-07-12', estado: 'Revisión' },
  ];

  ticketsPorColumna(columna: string): Ticket[] {
    return this.tickets.filter(t => t.estado === columna);
  }

  moverTicket(ticket: Ticket, columna: string): void {
    ticket.estado = columna;
    this.tickets = [...this.tickets];
  }

  prioridadSeverity(p: string): string {
    const map: Record<string, string> = { Alta: 'danger', Media: 'warn', Baja: 'success' };
    return map[p] ?? 'secondary';
  }
}
'@

Write-F "src\app\pages\kanban\kanban.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Tablero Kanban</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-button label="Nuevo Ticket" icon="pi pi-plus" style="margin-right:1rem;"></p-button>
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="display:flex; gap:1rem; padding:2rem; overflow-x:auto;">
  <div *ngFor="let col of columnas" style="min-width:260px; flex:1;">
    <div style="font-weight:600; margin-bottom:1rem; padding:0.5rem; background:var(--surface-card); border-radius:8px; text-align:center;">
      {{ col }} <span style="color:var(--text-color-secondary)">({{ ticketsPorColumna(col).length }})</span>
    </div>

    <div *ngFor="let ticket of ticketsPorColumna(col)" style="margin-bottom:0.75rem;">
      <p-card [routerLink]="['/ticket', ticket.id]" style="cursor:pointer;">
        <div style="font-weight:500; margin-bottom:0.5rem;">{{ ticket.titulo }}</div>
        <div style="display:flex; justify-content:space-between; align-items:center; font-size:0.85rem; color:var(--text-color-secondary);">
          <span><i class="pi pi-user" style="margin-right:4px"></i>{{ ticket.asignado }}</span>
          <p-tag [value]="ticket.prioridad" [severity]="prioridadSeverity(ticket.prioridad)"></p-tag>
        </div>
        <div style="font-size:0.8rem; color:var(--text-color-secondary); margin-top:0.5rem;">
          <i class="pi pi-calendar" style="margin-right:4px"></i>{{ ticket.fechaLimite }}
        </div>
        <div style="display:flex; gap:0.25rem; margin-top:0.75rem; flex-wrap:wrap;">
          <p-button *ngFor="let c of columnas" [label]="c" [text]="true" size="small"
            [disabled]="ticket.estado === c" (onClick)="moverTicket(ticket, c)"></p-button>
        </div>
      </p-card>
    </div>
  </div>
</div>
<p-toast></p-toast>
'@

Write-F "src\app\pages\kanban\kanban.component.css" @'
:host { display: block; }
'@

# ============================================================
# 6. NUEVA VISTA: Ticket Detail
# ============================================================
Write-F "src\app\pages\ticket-detail\ticket-detail.component.ts" @'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { SelectModule } from 'primeng/select';
import { TextareaModule } from 'primeng/textarea';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { ToastModule } from 'primeng/toast';
import { DividerModule } from 'primeng/divider';
import { MessageService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';

@Component({
  selector: 'app-ticket-detail',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, CardModule, ButtonModule, TagModule,
    SelectModule, TextareaModule, ToolbarModule, AvatarModule, MenuModule,
    ToastModule, DividerModule, SlidebarComponent],
  providers: [MessageService],
  templateUrl: './ticket-detail.component.html',
  styleUrls: ['./ticket-detail.component.css'],
})
export class TicketDetailComponent implements OnInit {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';
  ticketId: string | null = null;
  nuevoComentario = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  // Prioridades en chino (7 opciones)
  prioridades = [
    { label: '最高 (Crítica)',     value: '最高' },
    { label: '非常高 (Muy Alta)',   value: '非常高' },
    { label: '高 (Alta)',          value: '高' },
    { label: '中 (Media)',         value: '中' },
    { label: '低 (Baja)',          value: '低' },
    { label: '非常低 (Muy Baja)',   value: '非常低' },
    { label: '最低 (Mínima)',      value: '最低' },
  ];

  estados = [
    { label: 'Pendiente',   value: 'Pendiente' },
    { label: 'En Progreso', value: 'En Progreso' },
    { label: 'Revisión',    value: 'Revisión' },
    { label: 'Hecho',       value: 'Hecho' },
  ];

  ticket = {
    id: 1, titulo: 'Error en login', descripcion: 'El usuario no puede iniciar sesión con credenciales correctas.',
    estado: 'En Progreso', asignado: 'Irving', prioridad: '高', fechaCreacion: '2025-07-01', fechaLimite: '2025-07-10',
    creadoPor: 'Admin',
  };

  comentarios = [
    { usuario: 'Admin',  texto: 'Ticket creado.',           fecha: '2025-07-01' },
    { usuario: 'Irving', texto: 'Revisando el problema.',   fecha: '2025-07-02' },
  ];

  historial = [
    { campo: 'Estado', de: 'Pendiente', a: 'En Progreso', fecha: '2025-07-02', usuario: 'Irving' },
  ];

  constructor(private route: ActivatedRoute, private messageService: MessageService) {}

  ngOnInit(): void {
    this.ticketId = this.route.snapshot.paramMap.get('id');
  }

  agregarComentario(): void {
    if (!this.nuevoComentario.trim()) return;
    this.comentarios.push({ usuario: this.usuario, texto: this.nuevoComentario.trim(), fecha: new Date().toISOString().split('T')[0] });
    this.nuevoComentario = '';
    this.messageService.add({ severity: 'success', summary: 'Comentario agregado' });
  }

  get esCreador(): boolean { return this.usuario === this.ticket.creadoPor || this.usuario === 'Admin'; }
}
'@

Write-F "src\app\pages\ticket-detail\ticket-detail.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <p-button icon="pi pi-arrow-left" [text]="true" routerLink="/kanban"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Detalle de Ticket #{{ ticketId }}</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="padding:2rem; display:grid; grid-template-columns:2fr 1fr; gap:1.5rem;">

  <div>
    <p-card>
      <ng-template pTemplate="header">
        <div style="padding:1rem 1rem 0;">
          <h2 style="margin:0;">{{ ticket.titulo }}</h2>
        </div>
      </ng-template>
      <p>{{ ticket.descripcion }}</p>
      <p-divider></p-divider>

      <div style="display:grid; grid-template-columns:1fr 1fr; gap:1rem;">
        <div>
          <label style="font-weight:600;">Estado</label>
          <p-select [options]="estados" [(ngModel)]="ticket.estado" optionLabel="label" optionValue="value"
            [disabled]="!esCreador && ticket.asignado !== usuario" style="width:100%;margin-top:0.25rem;"></p-select>
        </div>
        <div>
          <label style="font-weight:600;">Prioridad (优先级)</label>
          <p-select [options]="prioridades" [(ngModel)]="ticket.prioridad" optionLabel="label" optionValue="value"
            [disabled]="!esCreador" style="width:100%;margin-top:0.25rem;"></p-select>
        </div>
        <div>
          <label style="font-weight:600;">Asignado a</label>
          <p style="margin:0.25rem 0 0;">{{ ticket.asignado }}</p>
        </div>
        <div>
          <label style="font-weight:600;">Fecha límite</label>
          <p style="margin:0.25rem 0 0;">{{ ticket.fechaLimite }}</p>
        </div>
      </div>

      <p-divider></p-divider>
      <h4>Comentarios</h4>
      <div *ngFor="let c of comentarios" style="padding:0.5rem 0; border-bottom:1px solid var(--surface-border);">
        <strong>{{ c.usuario }}</strong> <span style="font-size:0.8rem; color:var(--text-color-secondary); margin-left:0.5rem;">{{ c.fecha }}</span>
        <p style="margin:0.25rem 0 0;">{{ c.texto }}</p>
      </div>
      <div style="margin-top:1rem; display:flex; gap:0.5rem;">
        <textarea pTextarea [(ngModel)]="nuevoComentario" rows="2" placeholder="Agregar comentario..." style="flex:1;"></textarea>
        <p-button icon="pi pi-send" (onClick)="agregarComentario()"></p-button>
      </div>
    </p-card>
  </div>

  <div>
    <p-card header="Historial de cambios">
      <div *ngFor="let h of historial" style="font-size:0.85rem; padding:0.5rem 0; border-bottom:1px solid var(--surface-border);">
        <strong>{{ h.usuario }}</strong> cambió <em>{{ h.campo }}</em><br>
        <span style="color:var(--text-color-secondary)">{{ h.de }} → {{ h.a }}</span><br>
        <span style="color:var(--text-color-secondary)">{{ h.fecha }}</span>
      </div>
    </p-card>
    <p-card header="Info" style="margin-top:1rem;">
      <div style="font-size:0.9rem; line-height:2;">
        <div><i class="pi pi-user" style="margin-right:6px"></i>Creado por: {{ ticket.creadoPor }}</div>
        <div><i class="pi pi-calendar" style="margin-right:6px"></i>Creación: {{ ticket.fechaCreacion }}</div>
      </div>
    </p-card>
  </div>
</div>
<p-toast></p-toast>
'@

Write-F "src\app\pages\ticket-detail\ticket-detail.component.css" @'
:host { display: block; }
'@

# ============================================================
# 7. NUEVA VISTA: Ticket List
# ============================================================
Write-F "src\app\pages\ticket-list\ticket-list.component.ts" @'
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { TableModule } from 'primeng/table';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { SelectModule } from 'primeng/select';
import { InputTextModule } from 'primeng/inputtext';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { ToastModule } from 'primeng/toast';
import { MessageService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';

@Component({
  selector: 'app-ticket-list',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, TableModule, ButtonModule, TagModule,
    SelectModule, InputTextModule, ToolbarModule, AvatarModule, MenuModule, ToastModule, SlidebarComponent],
  providers: [MessageService],
  templateUrl: './ticket-list.component.html',
  styleUrls: ['./ticket-list.component.css'],
})
export class TicketListComponent {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';
  filtroEstado = '';
  filtroPrioridad = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  estadoOpts = [
    { label: 'Todos', value: '' },
    { label: 'Pendiente', value: 'Pendiente' },
    { label: 'En Progreso', value: 'En Progreso' },
    { label: 'Revisión', value: 'Revisión' },
    { label: 'Hecho', value: 'Hecho' },
  ];

  prioridadOpts = [
    { label: 'Todas', value: '' },
    { label: 'Alta', value: 'Alta' },
    { label: 'Media', value: 'Media' },
    { label: 'Baja', value: 'Baja' },
  ];

  tickets = [
    { id: 1, titulo: 'Error en login',   estado: 'En Progreso', asignado: 'Irving',   prioridad: 'Alta',  fechaLimite: '2025-07-10' },
    { id: 2, titulo: 'Diseño Kanban',    estado: 'Pendiente',   asignado: 'Brisa',    prioridad: 'Media', fechaLimite: '2025-07-15' },
    { id: 3, titulo: 'Fix API grupos',   estado: 'Hecho',       asignado: 'Jonathan', prioridad: 'Baja',  fechaLimite: '2025-07-20' },
    { id: 4, titulo: 'Revisar permisos', estado: 'Revisión',    asignado: 'Zekken',   prioridad: 'Alta',  fechaLimite: '2025-07-12' },
  ];

  get ticketsFiltrados() {
    return this.tickets.filter(t =>
      (!this.filtroEstado || t.estado === this.filtroEstado) &&
      (!this.filtroPrioridad || t.prioridad === this.filtroPrioridad)
    );
  }

  prioridadSeverity(p: string): string {
    const map: Record<string, string> = { Alta: 'danger', Media: 'warn', Baja: 'success' };
    return map[p] ?? 'secondary';
  }
}
'@

Write-F "src\app\pages\ticket-list\ticket-list.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Lista de Tickets</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-button label="Nuevo Ticket" icon="pi pi-plus" style="margin-right:1rem;" routerLink="/kanban"></p-button>
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="padding:2rem;">
  <div style="display:flex; gap:1rem; margin-bottom:1.5rem; flex-wrap:wrap;">
    <p-select [options]="estadoOpts" [(ngModel)]="filtroEstado" optionLabel="label" optionValue="value" placeholder="Estado"></p-select>
    <p-select [options]="prioridadOpts" [(ngModel)]="filtroPrioridad" optionLabel="label" optionValue="value" placeholder="Prioridad"></p-select>
    <p-button label="Mis Tickets" icon="pi pi-user" [text]="true"></p-button>
    <p-button label="Sin Asignar" icon="pi pi-question-circle" [text]="true"></p-button>
    <p-button label="Alta Prioridad" icon="pi pi-exclamation-triangle" [text]="true" severity="danger"></p-button>
  </div>

  <p-table [value]="ticketsFiltrados" [paginator]="true" [rows]="10" styleClass="p-datatable-gridlines">
    <ng-template pTemplate="header">
      <tr>
        <th pSortableColumn="id">ID <p-sortIcon field="id"></p-sortIcon></th>
        <th pSortableColumn="titulo">Título <p-sortIcon field="titulo"></p-sortIcon></th>
        <th pSortableColumn="estado">Estado <p-sortIcon field="estado"></p-sortIcon></th>
        <th pSortableColumn="asignado">Asignado <p-sortIcon field="asignado"></p-sortIcon></th>
        <th pSortableColumn="prioridad">Prioridad <p-sortIcon field="prioridad"></p-sortIcon></th>
        <th pSortableColumn="fechaLimite">Fecha Límite <p-sortIcon field="fechaLimite"></p-sortIcon></th>
        <th>Acciones</th>
      </tr>
    </ng-template>
    <ng-template pTemplate="body" let-ticket>
      <tr>
        <td>#{{ ticket.id }}</td>
        <td>{{ ticket.titulo }}</td>
        <td><p-tag [value]="ticket.estado"></p-tag></td>
        <td>{{ ticket.asignado }}</td>
        <td><p-tag [value]="ticket.prioridad" [severity]="prioridadSeverity(ticket.prioridad)"></p-tag></td>
        <td>{{ ticket.fechaLimite }}</td>
        <td><p-button icon="pi pi-eye" [text]="true" [routerLink]="['/ticket', ticket.id]"></p-button></td>
      </tr>
    </ng-template>
  </p-table>
</div>
<p-toast></p-toast>
'@

Write-F "src\app\pages\ticket-list\ticket-list.component.css" @'
:host { display: block; }
'@

# ============================================================
# 8. NUEVA VISTA: Super Admin
# ============================================================
Write-F "src\app\pages\super-admin\super-admin.component.ts" @'
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { TableModule } from 'primeng/table';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { DialogModule } from 'primeng/dialog';
import { CheckboxModule } from 'primeng/checkbox';
import { InputTextModule } from 'primeng/inputtext';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { ToastModule } from 'primeng/toast';
import { ConfirmDialogModule } from 'primeng/confirmdialog';
import { MessageService, ConfirmationService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';

export interface UsuarioAdmin {
  id: number; nombre: string; correo: string; rol: string;
  permisos: string[];
}

@Component({
  selector: 'app-super-admin',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, RouterModule, TableModule,
    ButtonModule, TagModule, DialogModule, CheckboxModule, InputTextModule,
    ToolbarModule, AvatarModule, MenuModule, ToastModule, ConfirmDialogModule, SlidebarComponent],
  providers: [MessageService, ConfirmationService],
  templateUrl: './super-admin.component.html',
  styleUrls: ['./super-admin.component.css'],
})
export class SuperAdminComponent {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';
  usuarioDialog = false;
  editMode = false;
  selectedUsuario: UsuarioAdmin | null = null;
  userForm!: FormGroup;

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  todosLosPermisos = [
    'group:add', 'group:edit', 'group:delete',
    'user:add', 'user:edit', 'user:delete',
    'ticket:add', 'ticket:edit', 'ticket:delete',
  ];

  usuarios: UsuarioAdmin[] = [
    { id: 1, nombre: 'Ana García',   correo: 'ana@uteq.edu.mx',     rol: 'Admin',  permisos: ['group:add', 'group:edit', 'user:add'] },
    { id: 2, nombre: 'Irving López', correo: 'irving@uteq.edu.mx',  rol: 'Dev',    permisos: ['ticket:add', 'ticket:edit'] },
    { id: 3, nombre: 'Brisa Ruiz',   correo: 'brisa@uteq.edu.mx',   rol: 'UX',     permisos: ['ticket:add'] },
  ];

  constructor(private fb: FormBuilder, private messageService: MessageService, private confirmationService: ConfirmationService) {
    this.userForm = this.fb.group({ nombre: ['', Validators.required], correo: ['', [Validators.required, Validators.email]], rol: ['', Validators.required] });
  }

  openNew(): void {
    this.editMode = false;
    this.selectedUsuario = { id: 0, nombre: '', correo: '', rol: '', permisos: [] };
    this.userForm.reset();
    this.usuarioDialog = true;
  }

  editUsuario(u: UsuarioAdmin): void {
    this.editMode = true;
    this.selectedUsuario = { ...u, permisos: [...u.permisos] };
    this.userForm.patchValue({ nombre: u.nombre, correo: u.correo, rol: u.rol });
    this.usuarioDialog = true;
  }

  saveUsuario(): void {
    if (this.userForm.invalid || !this.selectedUsuario) return;
    const vals = this.userForm.value;
    if (this.editMode) {
      const idx = this.usuarios.findIndex(u => u.id === this.selectedUsuario!.id);
      this.usuarios[idx] = { ...this.selectedUsuario, ...vals };
      this.usuarios = [...this.usuarios];
    } else {
      const newId = this.usuarios.length ? Math.max(...this.usuarios.map(u => u.id)) + 1 : 1;
      this.usuarios = [...this.usuarios, { id: newId, ...vals, permisos: this.selectedUsuario.permisos }];
    }
    this.usuarioDialog = false;
    this.messageService.add({ severity: 'success', summary: 'Guardado' });
  }

  deleteUsuario(u: UsuarioAdmin): void {
    this.confirmationService.confirm({
      message: `¿Eliminar a "${u.nombre}"?`, header: 'Confirmar', icon: 'pi pi-exclamation-triangle',
      acceptLabel: 'Sí', rejectLabel: 'No', acceptButtonStyleClass: 'p-button-danger',
      accept: () => {
        this.usuarios = this.usuarios.filter(x => x.id !== u.id);
        this.messageService.add({ severity: 'warn', summary: 'Eliminado' });
      }
    });
  }

  togglePermiso(permiso: string): void {
    if (!this.selectedUsuario) return;
    const idx = this.selectedUsuario.permisos.indexOf(permiso);
    if (idx === -1) this.selectedUsuario.permisos.push(permiso);
    else this.selectedUsuario.permisos.splice(idx, 1);
  }

  tienePermiso(permiso: string): boolean {
    return this.selectedUsuario?.permisos.includes(permiso) ?? false;
  }
}
'@

Write-F "src\app\pages\super-admin\super-admin.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Super Admin — Gestión de Usuarios</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-button label="Nuevo Usuario" icon="pi pi-plus" style="margin-right:1rem;" (onClick)="openNew()"></p-button>
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="padding:2rem;">
  <p-table [value]="usuarios" styleClass="p-datatable-gridlines">
    <ng-template pTemplate="header">
      <tr>
        <th>Nombre</th><th>Correo</th><th>Rol</th><th>Permisos</th><th>Acciones</th>
      </tr>
    </ng-template>
    <ng-template pTemplate="body" let-u>
      <tr>
        <td>{{ u.nombre }}</td>
        <td>{{ u.correo }}</td>
        <td><p-tag [value]="u.rol"></p-tag></td>
        <td>
          <p-tag *ngFor="let p of u.permisos" [value]="p" severity="secondary" style="margin:2px;"></p-tag>
        </td>
        <td>
          <p-button icon="pi pi-pencil" [text]="true" (onClick)="editUsuario(u)"></p-button>
          <p-button icon="pi pi-trash" [text]="true" severity="danger" (onClick)="deleteUsuario(u)"></p-button>
        </td>
      </tr>
    </ng-template>
  </p-table>
</div>

<p-dialog [(visible)]="usuarioDialog" [modal]="true" header="Usuario" [style]="{width:'500px'}">
  <div style="display:flex; flex-direction:column; gap:1rem; padding:1rem 0;">
    <div>
      <label>Nombre</label>
      <input pInputText [formControl]="userForm.controls['nombre']" style="width:100%;" />
    </div>
    <div>
      <label>Correo</label>
      <input pInputText [formControl]="userForm.controls['correo']" style="width:100%;" />
    </div>
    <div>
      <label>Rol</label>
      <input pInputText [formControl]="userForm.controls['rol']" style="width:100%;" />
    </div>
    <div>
      <label style="display:block; margin-bottom:0.5rem;">Permisos</label>
      <div style="display:flex; flex-wrap:wrap; gap:0.5rem;">
        <div *ngFor="let p of todosLosPermisos" style="display:flex; align-items:center; gap:0.25rem;">
          <p-checkbox [binary]="true" [ngModel]="tienePermiso(p)" (ngModelChange)="togglePermiso(p)"></p-checkbox>
          <label>{{ p }}</label>
        </div>
      </div>
    </div>
  </div>
  <ng-template pTemplate="footer">
    <p-button label="Cancelar" [text]="true" (onClick)="usuarioDialog = false"></p-button>
    <p-button label="Guardar" (onClick)="saveUsuario()"></p-button>
  </ng-template>
</p-dialog>

<p-confirmDialog></p-confirmDialog>
<p-toast></p-toast>
'@

Write-F "src\app\pages\super-admin\super-admin.component.css" @'
:host { display: block; }
'@

# ============================================================
# RESUMEN FINAL
# ============================================================
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Estructura lista. Ejecuta: ng serve" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Vistas creadas/modificadas:" -ForegroundColor Yellow
Write-Host "  - app.routes.ts        (corregido)" -ForegroundColor White
Write-Host "  - sidebar.component.ts (rutas actualizadas)" -ForegroundColor White
Write-Host "  - package.json         (author: emmarher)" -ForegroundColor White
Write-Host "  - dashboard            (NUEVA)" -ForegroundColor Green
Write-Host "  - kanban               (NUEVA)" -ForegroundColor Green
Write-Host "  - ticket-detail        (NUEVA)" -ForegroundColor Green
Write-Host "  - ticket-list          (NUEVA)" -ForegroundColor Green
Write-Host "  - super-admin          (NUEVA)" -ForegroundColor Green
