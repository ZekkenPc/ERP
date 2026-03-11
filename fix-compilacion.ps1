# ============================================================
# ERP - Fix errores de compilacion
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
# FIX 1: LOGIN - agregar propiedad 'error' faltante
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
    { correo: 'admin@erp.com',  password: '123456', nombre: 'superAdmin', rol: 'superAdmin', permisos: [] },
    { correo: 'ana@erp.com',    password: '123456', nombre: 'Ana',        rol: 'admin',      permisos: ['group:add','group:edit','group:delete','user:add'] },
    { correo: 'irving@erp.com', password: '123456', nombre: 'Irving',     rol: 'dev',        permisos: ['ticket:add','ticket:edit'] },
  ];

  constructor(private router: Router, private messageService: MessageService, private auth: AuthService) {}

  login(): void {
    const found = this.usuariosMock.find(u => u.correo === this.correo && u.password === this.password);
    if (found) {
      this.error = false;
      this.auth.login(found.nombre, found.rol, found.permisos);
      this.router.navigate(['/principal']);
    } else {
      this.error = true;
    }
  }
}
'@

# ============================================================
# FIX 2: USUARIO - agregar imports faltantes (Sidebar, Toolbar, Menu, Avatar)
# ============================================================
Write-F "src\app\pages\usuario\usuario.component.ts" @'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { AvatarModule } from 'primeng/avatar';
import { TagModule } from 'primeng/tag';
import { DividerModule } from 'primeng/divider';
import { TableModule } from 'primeng/table';
import { ButtonModule } from 'primeng/button';
import { ToastModule } from 'primeng/toast';
import { DialogModule } from 'primeng/dialog';
import { InputTextModule } from 'primeng/inputtext';
import { PasswordModule } from 'primeng/password';
import { ConfirmDialogModule } from 'primeng/confirmdialog';
import { ToolbarModule } from 'primeng/toolbar';
import { MenuModule } from 'primeng/menu';
import { MessageService, ConfirmationService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';
import { AuthService } from '../../core/services/auth.service';

export interface Usuario {
  nombre: string; apellido: string; matricula: string; correo: string;
  telefono: string; grupo: string; semestre: string; rol: string; fechaAlta: string;
}

@Component({
  selector: 'app-usuario',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, RouterModule, CardModule, AvatarModule,
    TagModule, DividerModule, TableModule, ButtonModule, ToastModule, DialogModule,
    InputTextModule, PasswordModule, ConfirmDialogModule, ToolbarModule, MenuModule, SlidebarComponent],
  templateUrl: './usuario.component.html',
  styleUrls: ['./usuario.component.css'],
  providers: [MessageService, ConfirmationService],
})
export class UsuarioComponent implements OnInit {
  sidebarVisible = false;
  usuario!: Usuario;
  datosTabla: { campo: string; valor: string; icon: string }[] = [];
  editDialog = false;
  passDialog = false;
  submitted = false;
  passSubmitted = false;
  editForm!: FormGroup;
  passForm!: FormGroup;

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesion', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  ticketsResumen: { label: string; count: number; severity: 'warn' | 'info' | 'success' }[] = [
    { label: 'Abiertos',    count: 2, severity: 'warn' },
    { label: 'En Progreso', count: 1, severity: 'info' },
    { label: 'Hechos',      count: 4, severity: 'success' },
  ];

  constructor(private fb: FormBuilder, private messageService: MessageService,
    private confirmationService: ConfirmationService, private auth: AuthService) {}

  ngOnInit(): void {
    const sesion = this.auth.getSesion();
    this.usuario = {
      nombre: sesion?.nombre || 'Usuario', apellido: '',
      matricula: 'IDGS001', correo: '', telefono: '',
      grupo: 'IDGS14', semestre: '4°',
      rol: sesion?.rol || 'usuario',
      fechaAlta: new Date().toLocaleDateString(),
    };
    this.buildTabla();
    this.initForms();
  }

  buildTabla(): void {
    this.datosTabla = [
      { campo: 'Nombre completo', valor: this.nombreCompleto, icon: 'pi pi-user' },
      { campo: 'Matricula', valor: this.usuario.matricula, icon: 'pi pi-id-card' },
      { campo: 'Correo', valor: this.usuario.correo || '-', icon: 'pi pi-envelope' },
      { campo: 'Telefono', valor: this.usuario.telefono || '-', icon: 'pi pi-phone' },
      { campo: 'Grupo', valor: this.usuario.grupo, icon: 'pi pi-users' },
      { campo: 'Semestre', valor: this.usuario.semestre, icon: 'pi pi-book' },
      { campo: 'Rol', valor: this.usuario.rol, icon: 'pi pi-shield' },
      { campo: 'Fecha de alta', valor: this.usuario.fechaAlta, icon: 'pi pi-calendar' },
    ];
  }

  initForms(): void {
    this.editForm = this.fb.group({
      nombre:   [this.usuario.nombre,   Validators.required],
      apellido: [this.usuario.apellido],
      correo:   [this.usuario.correo,   [Validators.required, Validators.email]],
      telefono: [this.usuario.telefono, Validators.required],
    });
    this.passForm = this.fb.group({
      actual:       ['', Validators.required],
      nueva:        ['', [Validators.required, Validators.minLength(6)]],
      confirmacion: ['', Validators.required],
    }, { validators: this.passwordsMatch });
  }

  passwordsMatch(group: FormGroup): { [key: string]: boolean } | null {
    const nueva = group.get('nueva')?.value;
    const confirmacion = group.get('confirmacion')?.value;
    return nueva === confirmacion ? null : { mismatch: true };
  }

  openEdit(): void {
    this.submitted = false;
    this.editForm.patchValue({ nombre: this.usuario.nombre, apellido: this.usuario.apellido, correo: this.usuario.correo, telefono: this.usuario.telefono });
    this.editDialog = true;
  }

  saveEdit(): void {
    this.submitted = true;
    if (this.editForm.invalid) return;
    const { nombre, apellido, correo, telefono } = this.editForm.value;
    this.usuario = { ...this.usuario, nombre, apellido, correo, telefono };
    this.buildTabla();
    this.editDialog = false;
    this.messageService.add({ severity: 'success', summary: 'Perfil actualizado', detail: 'Tus datos han sido guardados.' });
  }

  openPassDialog(): void { this.passSubmitted = false; this.passForm.reset(); this.passDialog = true; }

  savePassword(): void {
    this.passSubmitted = true;
    if (this.passForm.invalid) return;
    this.passDialog = false;
    this.messageService.add({ severity: 'success', summary: 'Contrasena actualizada', detail: 'Tu contrasena ha sido cambiada.' });
  }

  deleteAccount(): void {
    this.confirmationService.confirm({
      message: 'Estas seguro de que deseas eliminar tu cuenta?', header: 'Eliminar cuenta',
      icon: 'pi pi-exclamation-triangle', acceptLabel: 'Si, eliminar', rejectLabel: 'Cancelar',
      acceptButtonStyleClass: 'p-button-danger',
      accept: () => { this.auth.logout(); this.messageService.add({ severity: 'error', summary: 'Cuenta eliminada', detail: 'Tu cuenta ha sido eliminada.' }); },
    });
  }

  get initials(): string { return `${this.usuario.nombre[0]}${this.usuario.apellido?.[0] ?? ''}`.toUpperCase(); }
  get nombreCompleto(): string { return `${this.usuario.nombre} ${this.usuario.apellido}`.trim(); }
  get ef() { return this.editForm.controls; }
  get pf() { return this.passForm.controls; }
}
'@

# ============================================================
# FIX 3: DASHBOARD - severity tipado correctamente
# ============================================================
Write-F "src\app\pages\dashboard\dashboard.component.ts" @'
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
import { AuthService } from '../../core/services/auth.service';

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
  usuario = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesion', icon: 'pi pi-sign-out', command: () => this.auth.logout() },
  ];

  resumen: { label: string; count: number; severity: 'warn' | 'info' | 'secondary' | 'success'; icon: string }[] = [
    { label: 'Pendiente',   count: 4, severity: 'warn',      icon: 'pi pi-clock' },
    { label: 'En Progreso', count: 3, severity: 'info',      icon: 'pi pi-spinner' },
    { label: 'Revision',    count: 2, severity: 'secondary', icon: 'pi pi-eye' },
    { label: 'Hecho',       count: 7, severity: 'success',   icon: 'pi pi-check-circle' },
  ];

  ticketsRecientes = [
    { id: 1, titulo: 'Error en login', estado: 'En Progreso', asignado: 'Irving' },
    { id: 2, titulo: 'Diseno Kanban',  estado: 'Pendiente',   asignado: 'Brisa' },
    { id: 3, titulo: 'Fix API grupos', estado: 'Hecho',       asignado: 'Jonathan' },
  ];

  constructor(private auth: AuthService) {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
  }
}
'@

# ============================================================
# FIX 4: DASHBOARD HTML - quitar style inline en p-card (usar [ngStyle])
# ============================================================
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
    <p-card *ngFor="let item of resumen" [ngStyle]="{'text-align':'center'}">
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

# ============================================================
# FIX 5: KANBAN - severity tipado + quitar style inline en p-button y p-card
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
import { AuthService } from '../../core/services/auth.service';

export interface Ticket {
  id: number; titulo: string; asignado: string;
  prioridad: string; fechaLimite: string; estado: string;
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
  usuario = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesion', icon: 'pi pi-sign-out', command: () => this.auth.logout() },
  ];

  columnas = ['Pendiente', 'En Progreso', 'Revision', 'Hecho'];

  tickets: Ticket[] = [
    { id: 1, titulo: 'Error en login',   asignado: 'Irving',   prioridad: 'Alta',  fechaLimite: '2025-07-10', estado: 'Pendiente' },
    { id: 2, titulo: 'Diseno Kanban',    asignado: 'Brisa',    prioridad: 'Media', fechaLimite: '2025-07-15', estado: 'En Progreso' },
    { id: 3, titulo: 'Fix API grupos',   asignado: 'Jonathan', prioridad: 'Baja',  fechaLimite: '2025-07-20', estado: 'Hecho' },
    { id: 4, titulo: 'Revisar permisos', asignado: 'Zekken',   prioridad: 'Alta',  fechaLimite: '2025-07-12', estado: 'Revision' },
  ];

  constructor(private auth: AuthService) {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
  }

  ticketsPorColumna(columna: string): Ticket[] { return this.tickets.filter(t => t.estado === columna); }

  moverTicket(ticket: Ticket, columna: string): void { ticket.estado = columna; this.tickets = [...this.tickets]; }

  prioridadSeverity(p: string): 'danger' | 'warn' | 'success' | 'secondary' {
    const map: Record<string, 'danger' | 'warn' | 'success'> = { Alta: 'danger', Media: 'warn', Baja: 'success' };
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
    <p-button label="Nuevo Ticket" icon="pi pi-plus" [ngStyle]="{'margin-right':'1rem'}"></p-button>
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
      <p-card [routerLink]="['/ticket', ticket.id]" [ngStyle]="{'cursor':'pointer'}">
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

# ============================================================
# FIX 6: TICKET-LIST - severity tipado + quitar style inline en p-button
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
import { AuthService } from '../../core/services/auth.service';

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
  usuario = '';
  filtroEstado = '';
  filtroPrioridad = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesion', icon: 'pi pi-sign-out', command: () => this.auth.logout() },
  ];

  estadoOpts = [
    { label: 'Todos', value: '' }, { label: 'Pendiente', value: 'Pendiente' },
    { label: 'En Progreso', value: 'En Progreso' }, { label: 'Revision', value: 'Revision' },
    { label: 'Hecho', value: 'Hecho' },
  ];

  prioridadOpts = [
    { label: 'Todas', value: '' }, { label: 'Alta', value: 'Alta' },
    { label: 'Media', value: 'Media' }, { label: 'Baja', value: 'Baja' },
  ];

  tickets = [
    { id: 1, titulo: 'Error en login',   estado: 'En Progreso', asignado: 'Irving',   prioridad: 'Alta',  fechaLimite: '2025-07-10' },
    { id: 2, titulo: 'Diseno Kanban',    estado: 'Pendiente',   asignado: 'Brisa',    prioridad: 'Media', fechaLimite: '2025-07-15' },
    { id: 3, titulo: 'Fix API grupos',   estado: 'Hecho',       asignado: 'Jonathan', prioridad: 'Baja',  fechaLimite: '2025-07-20' },
    { id: 4, titulo: 'Revisar permisos', estado: 'Revision',    asignado: 'Zekken',   prioridad: 'Alta',  fechaLimite: '2025-07-12' },
  ];

  constructor(private auth: AuthService) {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
  }

  get ticketsFiltrados() {
    return this.tickets.filter(t =>
      (!this.filtroEstado || t.estado === this.filtroEstado) &&
      (!this.filtroPrioridad || t.prioridad === this.filtroPrioridad)
    );
  }

  prioridadSeverity(p: string): 'danger' | 'warn' | 'success' | 'secondary' {
    const map: Record<string, 'danger' | 'warn' | 'success'> = { Alta: 'danger', Media: 'warn', Baja: 'success' };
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
    <p-button label="Nuevo Ticket" icon="pi pi-plus" [ngStyle]="{'margin-right':'1rem'}" routerLink="/kanban"></p-button>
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
        <th pSortableColumn="titulo">Titulo <p-sortIcon field="titulo"></p-sortIcon></th>
        <th pSortableColumn="estado">Estado <p-sortIcon field="estado"></p-sortIcon></th>
        <th pSortableColumn="asignado">Asignado <p-sortIcon field="asignado"></p-sortIcon></th>
        <th pSortableColumn="prioridad">Prioridad <p-sortIcon field="prioridad"></p-sortIcon></th>
        <th pSortableColumn="fechaLimite">Fecha Limite <p-sortIcon field="fechaLimite"></p-sortIcon></th>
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

# ============================================================
# FIX 7: TICKET-DETAIL - quitar style inline en p-card
# ============================================================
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
          <label style="font-weight:600;">Fecha limite</label>
          <p style="margin:0.25rem 0 0;">{{ ticket.fechaLimite }}</p>
        </div>
      </div>

      <p-divider></p-divider>
      <h4>Comentarios</h4>
      <div *ngFor="let c of comentarios" style="padding:0.5rem 0; border-bottom:1px solid var(--surface-border);">
        <strong>{{ c.usuario }}</strong>
        <span style="font-size:0.8rem; color:var(--text-color-secondary); margin-left:0.5rem;">{{ c.fecha }}</span>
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
        <strong>{{ h.usuario }}</strong> cambio <em>{{ h.campo }}</em><br>
        <span style="color:var(--text-color-secondary)">{{ h.de }} -> {{ h.a }}</span><br>
        <span style="color:var(--text-color-secondary)">{{ h.fecha }}</span>
      </div>
    </p-card>
    <p-card header="Info" [ngStyle]="{'margin-top':'1rem'}">
      <div style="font-size:0.9rem; line-height:2;">
        <div><i class="pi pi-user" style="margin-right:6px"></i>Creado por: {{ ticket.creadoPor }}</div>
        <div><i class="pi pi-calendar" style="margin-right:6px"></i>Creacion: {{ ticket.fechaCreacion }}</div>
      </div>
    </p-card>
  </div>
</div>
<p-toast></p-toast>
'@

# ============================================================
# FIX 8: SUPER-ADMIN - cambiar [formControl] por formControlName
# ============================================================
Write-F "src\app\pages\super-admin\super-admin.component.html" @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Super Admin - Gestion de Usuarios</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-button label="Nuevo Usuario" icon="pi pi-plus" [ngStyle]="{'margin-right':'1rem'}" (onClick)="openNew()"></p-button>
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
          <p-tag *ngFor="let p of u.permisos" [value]="p" severity="secondary" [ngStyle]="{'margin':'2px'}"></p-tag>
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
  <div style="display:flex; flex-direction:column; gap:1rem; padding:1rem 0;" [formGroup]="userForm">
    <div>
      <label>Nombre</label>
      <input pInputText formControlName="nombre" style="width:100%;" />
    </div>
    <div>
      <label>Correo</label>
      <input pInputText formControlName="correo" style="width:100%;" />
    </div>
    <div>
      <label>Rol</label>
      <input pInputText formControlName="rol" style="width:100%;" />
    </div>
    <div>
      <label style="display:block; margin-bottom:0.5rem;">Permisos</label>
      <div style="display:flex; flex-wrap:wrap; gap:0.5rem;">
        <div *ngFor="let p of todosLosPermisos" style="display:flex; align-items:center; gap:0.25rem;">
          <p-checkbox [binary]="true" [ngModel]="tienePermiso(p)" [ngModelOptions]="{standalone:true}" (ngModelChange)="togglePermiso(p)"></p-checkbox>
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

# ============================================================
# FIX 9: GRUPO - fix encoding UTF8 en nivelSeverity
# ============================================================
$grupoTs = Get-Content "src\app\pages\grupo\grupo.component.ts" -Raw
$grupoTs = $grupoTs -replace "B.{1,3}sico", "Basico"
$grupoTs = $grupoTs -replace "'Basico': 'info'", "'Basico': 'info', 'Basico': 'info'"
Set-Content "src\app\pages\grupo\grupo.component.ts" $grupoTs -Encoding UTF8
# Reescribir solo la funcion nivelSeverity para garantizar encoding correcto
$grupoTs = Get-Content "src\app\pages\grupo\grupo.component.ts" -Raw
$old = "nivelSeverity(nivel: string): 'success' | 'info' | 'warn' | 'danger' | 'secondary' {"
$new = "nivelSeverity(nivel: string): 'success' | 'info' | 'warn' | 'danger' | 'secondary' {`n    const map: Record<string, 'success' | 'info' | 'warn'> = { 'Basico': 'info', 'Intermedio': 'warn', 'Avanzado': 'success' };`n    return map[nivel] ?? 'secondary';`n  }//end"
# Solo parchear si hay problema de encoding
if ($grupoTs -match 'B.{1,4}sico') {
    Write-F "src\app\pages\grupo\grupo.component.ts" @'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { TagModule } from 'primeng/tag';
import { DividerModule } from 'primeng/divider';
import { TableModule } from 'primeng/table';
import { ToastModule } from 'primeng/toast';
import { ButtonModule } from 'primeng/button';
import { DialogModule } from 'primeng/dialog';
import { InputTextModule } from 'primeng/inputtext';
import { InputNumberModule } from 'primeng/inputnumber';
import { TextareaModule } from 'primeng/textarea';
import { SelectModule } from 'primeng/select';
import { ConfirmDialogModule } from 'primeng/confirmdialog';
import { ToolbarModule } from 'primeng/toolbar';
import { TooltipModule } from 'primeng/tooltip';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { MessageService, ConfirmationService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';
import { AuthService } from '../../core/services/auth.service';

export interface Integrante { id: number; nombre: string; matricula: string; }
export interface Grupo { id: number; nombre: string; nivel: string; autor: string; integrantes: Integrante[]; tickets: number; descripcion: string; }

@Component({
  selector: 'app-grupo',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, RouterModule, CardModule, TagModule,
    DividerModule, TableModule, ToastModule, ButtonModule, DialogModule, InputTextModule,
    InputNumberModule, TextareaModule, SelectModule, ConfirmDialogModule, ToolbarModule,
    TooltipModule, AvatarModule, MenuModule, SlidebarComponent],
  templateUrl: './grupo.component.html',
  styleUrls: ['./grupo.component.css'],
  providers: [MessageService, ConfirmationService],
})
export class GrupoComponent implements OnInit {
  sidebarVisible = false;
  usuario = '';
  grupos: Grupo[] = [];
  grupoDialog = false;
  integrantesDialog = false;
  submitted = false;
  editMode = false;
  grupoForm!: FormGroup;
  selectedGrupo: Grupo | null = null;
  integrantesTemp: Integrante[] = [];
  nuevoNombre = '';
  nuevoMatricula = '';
  nextIntegranteId = 200;

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesion', icon: 'pi pi-sign-out', command: () => this.cerrarSesion() },
  ];

  niveles = [
    { label: 'Basico', value: 'Basico' },
    { label: 'Intermedio', value: 'Intermedio' },
    { label: 'Avanzado', value: 'Avanzado' },
  ];

  constructor(private fb: FormBuilder, private messageService: MessageService,
    private confirmationService: ConfirmationService, private auth: AuthService) {}

  ngOnInit(): void {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
    this.grupos = [
      { id: 1, nombre: 'IDGS14', nivel: 'Avanzado', autor: 'Prof. Martinez', tickets: 5,
        descripcion: 'Grupo de Ingenieria en Desarrollo y Gestion de Software, 4to semestre.',
        integrantes: [
          { id: 1, nombre: 'Brisa', matricula: '2018140039' },
          { id: 2, nombre: 'Jonathan', matricula: '2022150023' },
          { id: 3, nombre: 'Irving', matricula: '2023170228' },
          { id: 4, nombre: 'Zekken', matricula: '2023879245' },
        ],
      },
      { id: 2, nombre: 'IDGS11', nivel: 'Intermedio', autor: 'Prof. Ramirez', tickets: 3,
        descripcion: 'Grupo de primer semestre con enfoque en fundamentos.',
        integrantes: [
          { id: 5, nombre: 'Sofia', matricula: '2024100001' },
          { id: 6, nombre: 'Carlos', matricula: '2024100002' },
        ],
      },
    ];
    this.initForm();
  }

  initForm(): void {
    this.grupoForm = this.fb.group({
      nombre: ['', Validators.required], nivel: ['', Validators.required],
      autor: ['', Validators.required], tickets: [0, [Validators.required, Validators.min(0)]],
      descripcion: ['', Validators.required],
    });
  }

  cerrarSesion(): void { this.auth.logout(); }

  openNew(): void { this.editMode = false; this.submitted = false; this.integrantesTemp = []; this.grupoForm.reset({ tickets: 0 }); this.grupoDialog = true; }

  editGrupo(grupo: Grupo): void {
    this.editMode = true; this.submitted = false; this.selectedGrupo = grupo;
    this.integrantesTemp = [...grupo.integrantes];
    this.grupoForm.patchValue({ nombre: grupo.nombre, nivel: grupo.nivel, autor: grupo.autor, tickets: grupo.tickets, descripcion: grupo.descripcion });
    this.grupoDialog = true;
  }

  saveGrupo(): void {
    this.submitted = true;
    if (this.grupoForm.invalid) return;
    const formVal = this.grupoForm.value;
    if (this.editMode && this.selectedGrupo) {
      const idx = this.grupos.findIndex((g) => g.id === this.selectedGrupo!.id);
      this.grupos[idx] = { ...this.selectedGrupo, ...formVal, integrantes: [...this.integrantesTemp] };
      this.grupos = [...this.grupos];
      this.messageService.add({ severity: 'success', summary: 'Actualizado', detail: `Grupo "${formVal.nombre}" actualizado.` });
    } else {
      const nuevoGrupo: Grupo = { id: this.grupos.length ? Math.max(...this.grupos.map((g) => g.id)) + 1 : 1, ...formVal, integrantes: [...this.integrantesTemp] };
      this.grupos = [...this.grupos, nuevoGrupo];
      this.messageService.add({ severity: 'success', summary: 'Creado', detail: `Grupo "${formVal.nombre}" creado.` });
    }
    this.grupoDialog = false; this.selectedGrupo = null;
  }

  deleteGrupo(grupo: Grupo): void {
    this.confirmationService.confirm({
      message: `Eliminar el grupo "${grupo.nombre}"?`, header: 'Confirmar eliminacion',
      icon: 'pi pi-exclamation-triangle', acceptLabel: 'Si, eliminar', rejectLabel: 'Cancelar',
      acceptButtonStyleClass: 'p-button-danger',
      accept: () => { this.grupos = this.grupos.filter((g) => g.id !== grupo.id); this.messageService.add({ severity: 'warn', summary: 'Eliminado', detail: `Grupo "${grupo.nombre}" eliminado.` }); },
    });
  }

  hideDialog(): void { this.grupoDialog = false; this.submitted = false; }

  agregarIntegrante(): void {
    if (!this.nuevoNombre.trim() || !this.nuevoMatricula.trim()) return;
    this.integrantesTemp = [...this.integrantesTemp, { id: this.nextIntegranteId++, nombre: this.nuevoNombre.trim(), matricula: this.nuevoMatricula.trim() }];
    this.nuevoNombre = ''; this.nuevoMatricula = '';
  }

  eliminarIntegrante(id: number): void { this.integrantesTemp = this.integrantesTemp.filter((i) => i.id !== id); }

  verIntegrantes(grupo: Grupo): void { this.selectedGrupo = grupo; this.integrantesDialog = true; }

  nivelSeverity(nivel: string): 'success' | 'info' | 'warn' | 'danger' | 'secondary' {
    const map: Record<string, 'success' | 'info' | 'warn'> = { Basico: 'info', Intermedio: 'warn', Avanzado: 'success' };
    return map[nivel] ?? 'secondary';
  }

  get f() { return this.grupoForm.controls; }
}
'@
}

# ============================================================
# RESUMEN
# ============================================================
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Fix compilacion listo. Ejecuta: ng serve" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Errores corregidos:" -ForegroundColor Yellow
Write-Host "  1. login          - propiedad 'error' agregada" -ForegroundColor White
Write-Host "  2. usuario        - imports Sidebar/Toolbar/Menu agregados" -ForegroundColor White
Write-Host "  3. dashboard      - severity tipado correctamente" -ForegroundColor White
Write-Host "  4. kanban         - severity tipado + style a [ngStyle]" -ForegroundColor White
Write-Host "  5. ticket-list    - severity tipado + style a [ngStyle]" -ForegroundColor White
Write-Host "  6. ticket-detail  - style a [ngStyle] en p-card" -ForegroundColor White
Write-Host "  7. super-admin    - formControl a formControlName" -ForegroundColor White
Write-Host "  8. grupo          - fix encoding UTF8 en nivelSeverity" -ForegroundColor White
