# ============================================================
# ERP - Fix pendientes completo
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
# 1. LOGIN - sincronizar html con ts (campo correo)
# ============================================================
Write-F "src\app\pages\login\login.component.html" @'
<div class="container">
  <div class="card">
    <h2>Inicio de Sesión</h2>

    <div class="error-box" *ngIf="error">
      Usuario o contraseña incorrectos
    </div>

    <div class="campo">
      <label>Correo</label>
      <input type="text" [(ngModel)]="correo" placeholder="Ingresa tu correo" />
    </div>

    <div class="campo">
      <label>Contraseña</label>
      <input type="password" [(ngModel)]="password" placeholder="Ingresa tu contraseña" />
    </div>

    <button class="btn-azul" (click)="login()">Iniciar Sesión</button>

    <p class="link">¿No tienes cuenta? <a routerLink="/register">Regístrate</a></p>
  </div>
</div>
<p-toast></p-toast>
'@

# ============================================================
# 2. PRINCIPAL - usar AuthService en cerrarSesion + routerLink perfil
# ============================================================
Write-F "src\app\pages\principal\principal.component.ts" @'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterModule } from '@angular/router';
import { MenuItem, MessageService } from 'primeng/api';
import { ToolbarModule } from 'primeng/toolbar';
import { ButtonModule } from 'primeng/button';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { CardModule } from 'primeng/card';
import { TagModule } from 'primeng/tag';
import { DividerModule } from 'primeng/divider';
import { ToastModule } from 'primeng/toast';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';
import { AuthService } from '../../core/services/auth.service';

@Component({
  selector: 'app-principal',
  standalone: true,
  imports: [CommonModule, RouterModule, ToolbarModule, ButtonModule, AvatarModule,
    MenuModule, CardModule, TagModule, DividerModule, ToastModule, SlidebarComponent],
  providers: [MessageService],
  templateUrl: './principal.component.html',
  styleUrls: ['./principal.component.css'],
})
export class PrincipalComponent implements OnInit {
  usuario = '';
  sidebarVisible = false;

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', command: () => this.cerrarSesion() },
  ];

  constructor(private router: Router, private messageService: MessageService, private auth: AuthService) {}

  ngOnInit() {
    this.usuario = this.auth.getSesion()?.nombre || localStorage.getItem('usuarioActual') || 'Usuario';
    this.messageService.add({ severity: 'success', summary: 'Bienvenido', detail: `Hola, ${this.usuario}!` });
  }

  cerrarSesion() {
    this.auth.logout();
    this.router.navigate(['/login']);
  }
}
'@

# ============================================================
# 3. USUARIO - leer datos desde AuthService
# ============================================================
Write-F "src\app\pages\usuario\usuario.component.ts" @'
import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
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
import { MessageService, ConfirmationService } from 'primeng/api';
import { AuthService } from '../../core/services/auth.service';

export interface Usuario {
  nombre: string;
  apellido: string;
  matricula: string;
  correo: string;
  telefono: string;
  grupo: string;
  semestre: string;
  rol: string;
  fechaAlta: string;
}

@Component({
  selector: 'app-usuario',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, CardModule, AvatarModule,
    TagModule, DividerModule, TableModule, ButtonModule, ToastModule, DialogModule,
    InputTextModule, PasswordModule, ConfirmDialogModule],
  templateUrl: './usuario.component.html',
  styleUrls: ['./usuario.component.css'],
  providers: [MessageService, ConfirmationService],
})
export class UsuarioComponent implements OnInit {
  usuario!: Usuario;
  datosTabla: { campo: string; valor: string; icon: string }[] = [];
  editDialog = false;
  passDialog = false;
  submitted = false;
  passSubmitted = false;
  editForm!: FormGroup;
  passForm!: FormGroup;

  // Resumen de tickets asignados
  ticketsResumen = [
    { label: 'Abiertos',    count: 2, severity: 'warn' },
    { label: 'En Progreso', count: 1, severity: 'info' },
    { label: 'Hechos',      count: 4, severity: 'success' },
  ];

  constructor(private fb: FormBuilder, private messageService: MessageService,
    private confirmationService: ConfirmationService, private auth: AuthService) {}

  ngOnInit(): void {
    const sesion = this.auth.getSesion();
    this.usuario = {
      nombre: sesion?.nombre || 'Usuario',
      apellido: '',
      matricula: 'IDGS001',
      correo: '',
      telefono: '',
      grupo: 'IDGS14',
      semestre: '4°',
      rol: sesion?.rol || 'usuario',
      fechaAlta: new Date().toLocaleDateString(),
    };
    this.buildTabla();
    this.initForms();
  }

  buildTabla(): void {
    this.datosTabla = [
      { campo: 'Nombre completo', valor: this.nombreCompleto, icon: 'pi pi-user' },
      { campo: 'Matrícula', valor: this.usuario.matricula, icon: 'pi pi-id-card' },
      { campo: 'Correo', valor: this.usuario.correo || '—', icon: 'pi pi-envelope' },
      { campo: 'Teléfono', valor: this.usuario.telefono || '—', icon: 'pi pi-phone' },
      { campo: 'Grupo', valor: this.usuario.grupo, icon: 'pi pi-users' },
      { campo: 'Semestre', valor: this.usuario.semestre, icon: 'pi pi-book' },
      { campo: 'Rol', valor: this.usuario.rol, icon: 'pi pi-shield' },
      { campo: 'Fecha de alta', valor: this.usuario.fechaAlta, icon: 'pi pi-calendar' },
    ];
  }

  initForms(): void {
    this.editForm = this.fb.group({
      nombre: [this.usuario.nombre, Validators.required],
      apellido: [this.usuario.apellido],
      correo: [this.usuario.correo, [Validators.required, Validators.email]],
      telefono: [this.usuario.telefono, Validators.required],
    });
    this.passForm = this.fb.group({
      actual: ['', Validators.required],
      nueva: ['', [Validators.required, Validators.minLength(6)]],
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

  openPassDialog(): void {
    this.passSubmitted = false;
    this.passForm.reset();
    this.passDialog = true;
  }

  savePassword(): void {
    this.passSubmitted = true;
    if (this.passForm.invalid) return;
    this.passDialog = false;
    this.messageService.add({ severity: 'success', summary: 'Contraseña actualizada', detail: 'Tu contraseña ha sido cambiada.' });
  }

  deleteAccount(): void {
    this.confirmationService.confirm({
      message: '¿Estás seguro de que deseas eliminar tu cuenta? Esta acción es irreversible.',
      header: 'Eliminar cuenta', icon: 'pi pi-exclamation-triangle',
      acceptLabel: 'Sí, eliminar', rejectLabel: 'Cancelar', acceptButtonStyleClass: 'p-button-danger',
      accept: () => {
        this.auth.logout();
        this.messageService.add({ severity: 'error', summary: 'Cuenta eliminada', detail: 'Tu cuenta ha sido eliminada.' });
      },
    });
  }

  get initials(): string { return `${this.usuario.nombre[0]}${this.usuario.apellido?.[0] ?? ''}`.toUpperCase(); }
  get nombreCompleto(): string { return `${this.usuario.nombre} ${this.usuario.apellido}`.trim(); }
  get ef() { return this.editForm.controls; }
  get pf() { return this.passForm.controls; }
}
'@

# ============================================================
# 4. USUARIO HTML - agregar seccion resumen de tickets
# ============================================================
Write-F "src\app\pages\usuario\usuario.component.html" @'
<div class="page-container">
  <div class="page-header">
    <div class="header-left">
      <i class="pi pi-id-card header-icon"></i>
      <div>
        <h1 class="page-title">Mi Perfil</h1>
        <p class="page-subtitle">Información de tu cuenta</p>
      </div>
    </div>
  </div>

  <p-card styleClass="profile-card">
    <ng-template pTemplate="header">
      <div class="profile-header">
        <p-avatar [label]="initials" shape="circle" size="xlarge" styleClass="profile-avatar"></p-avatar>
        <div class="profile-info">
          <h2 class="profile-name">{{ nombreCompleto }}</h2>
          <p class="profile-matricula">{{ usuario.matricula }}</p>
          <p-tag [value]="usuario.rol" severity="info" icon="pi pi-shield"></p-tag>
        </div>
      </div>
    </ng-template>

    <p-divider align="left">
      <span class="section-label"><i class="pi pi-info-circle"></i> Información de registro</span>
    </p-divider>

    <p-table [value]="datosTabla" styleClass="p-datatable-sm p-datatable-striped">
      <ng-template pTemplate="body" let-dato>
        <tr>
          <td class="field-label"><i [class]="dato.icon" style="margin-right:0.5rem;color:var(--primary-color)"></i>{{ dato.campo }}</td>
          <td>{{ dato.valor }}</td>
        </tr>
      </ng-template>
    </p-table>

    <p-divider align="left">
      <span class="section-label"><i class="pi pi-ticket"></i> Mis Tickets</span>
    </p-divider>

    <div style="display:flex; gap:1rem; flex-wrap:wrap; margin-bottom:1rem;">
      <p-card *ngFor="let t of ticketsResumen" style="flex:1; text-align:center; min-width:120px;">
        <h3 style="margin:0;">{{ t.count }}</h3>
        <p-tag [value]="t.label" [severity]="t.severity"></p-tag>
      </p-card>
    </div>

    <p-divider align="left">
      <span class="section-label"><i class="pi pi-cog"></i> Acciones</span>
    </p-divider>

    <div class="actions-row">
      <p-button label="Editar perfil" icon="pi pi-pencil" severity="primary" (onClick)="openEdit()"></p-button>
      <p-button label="Cambiar contraseña" icon="pi pi-lock" severity="warn" [outlined]="true" (onClick)="openPassDialog()"></p-button>
      <p-button label="Eliminar cuenta" icon="pi pi-trash" severity="danger" [outlined]="true" (onClick)="deleteAccount()"></p-button>
    </div>
  </p-card>
</div>

<p-dialog [(visible)]="editDialog" header="Editar perfil" [modal]="true" [style]="{ width: '36rem' }" [draggable]="false">
  <ng-template pTemplate="content">
    <form [formGroup]="editForm" class="dialog-form">
      <div class="field-row">
        <div class="field flex-1">
          <label>Nombre <span class="required">*</span></label>
          <input pInputText formControlName="nombre" class="w-full" [class.ng-invalid]="submitted && ef['nombre'].errors" />
          <small *ngIf="submitted && ef['nombre'].errors" class="p-error">Campo obligatorio.</small>
        </div>
        <div class="field flex-1">
          <label>Apellido(s)</label>
          <input pInputText formControlName="apellido" class="w-full" />
        </div>
      </div>
      <div class="field">
        <label>Correo electrónico <span class="required">*</span></label>
        <input pInputText formControlName="correo" type="email" class="w-full" [class.ng-invalid]="submitted && ef['correo'].errors" />
        <small *ngIf="submitted && ef['correo'].errors?.['required']" class="p-error">Campo obligatorio.</small>
        <small *ngIf="submitted && ef['correo'].errors?.['email']" class="p-error">Correo inválido.</small>
      </div>
      <div class="field">
        <label>Teléfono <span class="required">*</span></label>
        <input pInputText formControlName="telefono" class="w-full" [class.ng-invalid]="submitted && ef['telefono'].errors" />
        <small *ngIf="submitted && ef['telefono'].errors" class="p-error">Campo obligatorio.</small>
      </div>
    </form>
  </ng-template>
  <ng-template pTemplate="footer">
    <p-button label="Cancelar" icon="pi pi-times" severity="secondary" [outlined]="true" (onClick)="editDialog = false"></p-button>
    <p-button label="Guardar cambios" icon="pi pi-check" severity="primary" (onClick)="saveEdit()"></p-button>
  </ng-template>
</p-dialog>

<p-dialog [(visible)]="passDialog" header="Cambiar contraseña" [modal]="true" [style]="{ width: '32rem' }" [draggable]="false">
  <ng-template pTemplate="content">
    <form [formGroup]="passForm" class="dialog-form">
      <div class="field">
        <label>Contraseña actual <span class="required">*</span></label>
        <p-password formControlName="actual" [feedback]="false" [toggleMask]="true" styleClass="w-full" [inputStyle]="{ width: '100%' }"></p-password>
        <small *ngIf="passSubmitted && pf['actual'].errors" class="p-error">Campo obligatorio.</small>
      </div>
      <div class="field">
        <label>Nueva contraseña <span class="required">*</span></label>
        <p-password formControlName="nueva" [toggleMask]="true" styleClass="w-full" [inputStyle]="{ width: '100%' }"></p-password>
        <small *ngIf="passSubmitted && pf['nueva'].errors?.['minlength']" class="p-error">Mínimo 6 caracteres.</small>
      </div>
      <div class="field">
        <label>Confirmar contraseña <span class="required">*</span></label>
        <p-password formControlName="confirmacion" [feedback]="false" [toggleMask]="true" styleClass="w-full" [inputStyle]="{ width: '100%' }"></p-password>
        <small *ngIf="passSubmitted && passForm.errors?.['mismatch']" class="p-error">Las contraseñas no coinciden.</small>
      </div>
    </form>
  </ng-template>
  <ng-template pTemplate="footer">
    <p-button label="Cancelar" icon="pi pi-times" severity="secondary" [outlined]="true" (onClick)="passDialog = false"></p-button>
    <p-button label="Actualizar contraseña" icon="pi pi-lock" severity="warn" (onClick)="savePassword()"></p-button>
  </ng-template>
</p-dialog>

<p-confirmDialog></p-confirmDialog>
<p-toast></p-toast>
'@

# ============================================================
# 5. SIDEBAR - items dinamicos segun permisos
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
    const sesion = this.auth.getSesion();
    const items: MenuItem[] = [
      { label: 'Inicio',          icon: 'pi pi-home',      routerLink: ['/principal'] },
      { label: 'Dashboard',       icon: 'pi pi-chart-bar', routerLink: ['/dashboard'] },
      { separator: true },
      { label: 'Tablero Kanban',  icon: 'pi pi-table',     routerLink: ['/kanban'] },
      { label: 'Lista de Tickets',icon: 'pi pi-list',      routerLink: ['/ticket-list'] },
      { separator: true },
      { label: 'Mi Perfil',       icon: 'pi pi-id-card',   routerLink: ['/usuario'] },
    ];

    if (sesion && this.auth.hasPermiso('group:add')) {
      items.push({ label: 'Grupos', icon: 'pi pi-users', routerLink: ['/grupo'] });
    }

    if (sesion && this.auth.isSuperAdmin()) {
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
# 6. GRUPO - agregar toolbar con sidebar
# ============================================================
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
    { label: 'Cerrar Sesión', icon: 'pi pi-sign-out', command: () => this.cerrarSesion() },
  ];

  niveles = [
    { label: 'Básico', value: 'Básico' },
    { label: 'Intermedio', value: 'Intermedio' },
    { label: 'Avanzado', value: 'Avanzado' },
  ];

  constructor(private fb: FormBuilder, private messageService: MessageService,
    private confirmationService: ConfirmationService, private auth: AuthService) {}

  ngOnInit(): void {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
    this.grupos = [
      { id: 1, nombre: 'IDGS14', nivel: 'Avanzado', autor: 'Prof. Martínez', tickets: 5,
        descripcion: 'Grupo de Ingeniería en Desarrollo y Gestión de Software, 4to semestre.',
        integrantes: [
          { id: 1, nombre: 'Brisa', matricula: '2018140039' },
          { id: 2, nombre: 'Jonathan', matricula: '2022150023' },
          { id: 3, nombre: 'Irving', matricula: '2023170228' },
          { id: 4, nombre: 'Zekken', matricula: '2023879245' },
        ],
      },
      { id: 2, nombre: 'IDGS11', nivel: 'Intermedio', autor: 'Prof. Ramírez', tickets: 3,
        descripcion: 'Grupo de primer semestre con enfoque en fundamentos.',
        integrantes: [
          { id: 5, nombre: 'Sofía', matricula: '2024100001' },
          { id: 6, nombre: 'Carlos', matricula: '2024100002' },
        ],
      },
    ];
    this.initForm();
  }

  initForm(): void {
    this.grupoForm = this.fb.group({
      nombre: ['', Validators.required],
      nivel: ['', Validators.required],
      autor: ['', Validators.required],
      tickets: [0, [Validators.required, Validators.min(0)]],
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
      message: `¿Eliminar el grupo "${grupo.nombre}"?`, header: 'Confirmar eliminación',
      icon: 'pi pi-exclamation-triangle', acceptLabel: 'Sí, eliminar', rejectLabel: 'Cancelar',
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
    const map: Record<string, 'success' | 'info' | 'warn'> = { Básico: 'info', Intermedio: 'warn', Avanzado: 'success' };
    return map[nivel] ?? 'secondary';
  }

  get f() { return this.grupoForm.controls; }
}
'@

# Agregar navbar al html de grupo (solo al inicio del archivo)
$grupoHtml = Get-Content "src\app\pages\grupo\grupo.component.html" -Raw
if ($grupoHtml -notmatch 'app-slidebar') {
    $navbar = @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>
<p-toolbar style="margin-bottom:0;">
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Grupos</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

'@
    Set-Content "src\app\pages\grupo\grupo.component.html" ($navbar + $grupoHtml) -Encoding UTF8
    Write-Host "OK src\app\pages\grupo\grupo.component.html (navbar agregado)" -ForegroundColor Green
} else {
    Write-Host "SKIP grupo.component.html (ya tiene sidebar)" -ForegroundColor Yellow
}

# Agregar navbar al html de usuario (solo al inicio del archivo)
$usuarioHtml = Get-Content "src\app\pages\usuario\usuario.component.html" -Raw
if ($usuarioHtml -notmatch 'app-slidebar') {
    $navbarU = @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>
<p-toolbar style="margin-bottom:0;">
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Mi Perfil</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-avatar [label]="initials" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

'@
    Set-Content "src\app\pages\usuario\usuario.component.html" ($navbarU + $usuarioHtml) -Encoding UTF8
    Write-Host "OK src\app\pages\usuario\usuario.component.html (navbar agregado)" -ForegroundColor Green
} else {
    Write-Host "SKIP usuario.component.html (ya tiene sidebar)" -ForegroundColor Yellow
}

# ============================================================
# 7. USUARIO TS - agregar sidebarVisible y userMenuItems
# ============================================================
# Ya incluido en el usuario.component.ts del paso 3, agregar propiedades faltantes
$usuarioTs = Get-Content "src\app\pages\usuario\usuario.component.ts" -Raw
if ($usuarioTs -notmatch 'sidebarVisible') {
    $usuarioTs = $usuarioTs -replace 'ticketsResumen =', 'sidebarVisible = false;
  userMenuItems: any[] = [
    { label: ''Perfil'', icon: ''pi pi-user'', routerLink: [''/usuario''] },
    { separator: true },
    { label: ''Cerrar Sesion'', icon: ''pi pi-sign-out'', routerLink: [''/login''] },
  ];

  ticketsResumen ='
    Set-Content "src\app\pages\usuario\usuario.component.ts" $usuarioTs -Encoding UTF8
    Write-Host "OK usuario.component.ts (sidebarVisible agregado)" -ForegroundColor Green
}

# ============================================================
# RESUMEN
# ============================================================
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Fix completo. Ejecuta: ng serve" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Cambios aplicados:" -ForegroundColor Yellow
Write-Host "  1. login.component.html     - campo corregido a 'correo'" -ForegroundColor White
Write-Host "  2. principal.component.ts   - cerrarSesion usa AuthService" -ForegroundColor White
Write-Host "  3. usuario.component.ts     - lee sesion desde AuthService" -ForegroundColor White
Write-Host "  4. usuario.component.html   - seccion resumen de tickets" -ForegroundColor White
Write-Host "  5. sidebar.component.ts     - items dinamicos por permisos" -ForegroundColor White
Write-Host "  6. grupo.component.ts/.html - navbar + sidebar agregados" -ForegroundColor White
Write-Host "  7. usuario.component.html   - navbar + sidebar agregados" -ForegroundColor White
