import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  FormsModule,
  ReactiveFormsModule,
  FormBuilder,
  FormGroup,
  Validators,
} from '@angular/forms';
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
  imports: [
    CommonModule,
    FormsModule,
    ReactiveFormsModule,
    RouterModule,
    CardModule,
    AvatarModule,
    TagModule,
    DividerModule,
    TableModule,
    ButtonModule,
    ToastModule,
    DialogModule,
    InputTextModule,
    PasswordModule,
    ConfirmDialogModule,
    ToolbarModule,
    MenuModule,
    SlidebarComponent,
  ],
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

  ticketsResumen: {
    label: string;
    count: number;
    severity: 'warn' | 'info' | 'success';
  }[] = [
    { label: 'Abiertos', count: 2, severity: 'warn' },
    { label: 'En Progreso', count: 1, severity: 'info' },
    { label: 'Hechos', count: 4, severity: 'success' },
  ];

  constructor(
    private fb: FormBuilder,
    private messageService: MessageService,
    private confirmationService: ConfirmationService,
    private auth: AuthService,
  ) {}

  ngOnInit(): void {
    const Sesion = this.auth.getSesion();
    this.usuario = {
      nombre: Sesion?.nombre || 'Usuario',
      apellido: '',
      matricula: 'IDGS001',
      correo: '',
      telefono: '',
      grupo: 'IDGS14',
      semestre: '4°',
      rol: 'usuario',
      fechaAlta: new Date().toLocaleDateString(),
    };
    this.buildTabla();
    this.initForms();
  }

  buildTabla(): void {
    this.datosTabla = [
      {
        campo: 'Nombre completo',
        valor: this.nombreCompleto,
        icon: 'pi pi-user',
      },
      {
        campo: 'Matricula',
        valor: this.usuario.matricula,
        icon: 'pi pi-id-card',
      },
      {
        campo: 'Correo',
        valor: this.usuario.correo || '-',
        icon: 'pi pi-envelope',
      },
      {
        campo: 'telefono',
        valor: this.usuario.telefono || '-',
        icon: 'pi pi-phone',
      },
      { campo: 'Grupo', valor: this.usuario.grupo, icon: 'pi pi-users' },
      { campo: 'Semestre', valor: this.usuario.semestre, icon: 'pi pi-book' },
      { campo: 'Rol', valor: this.usuario.rol, icon: 'pi pi-shield' },
      {
        campo: 'Fecha de alta',
        valor: this.usuario.fechaAlta,
        icon: 'pi pi-calendar',
      },
    ];
  }

  initForms(): void {
    this.editForm = this.fb.group({
      nombre: [this.usuario.nombre, Validators.required],
      apellido: [this.usuario.apellido],
      correo: [this.usuario.correo, [Validators.required, Validators.email]],
      telefono: [this.usuario.telefono, Validators.required],
    });
    this.passForm = this.fb.group(
      {
        actual: ['', Validators.required],
        nueva: ['', [Validators.required, Validators.minLength(6)]],
        confirmacion: ['', Validators.required],
      },
      { validators: this.passwordsMatch },
    );
  }

  passwordsMatch(group: FormGroup): { [key: string]: boolean } | null {
    const nueva = group.get('nueva')?.value;
    const confirmacion = group.get('confirmacion')?.value;
    return nueva === confirmacion ? null : { mismatch: true };
  }

  openEdit(): void {
    this.submitted = false;
    this.editForm.patchValue({
      nombre: this.usuario.nombre,
      apellido: this.usuario.apellido,
      correo: this.usuario.correo,
      telefono: this.usuario.telefono,
    });
    this.editDialog = true;
  }

  saveEdit(): void {
    this.submitted = true;
    if (this.editForm.invalid) return;
    const { nombre, apellido, correo, telefono } = this.editForm.value;
    this.usuario = { ...this.usuario, nombre, apellido, correo, telefono };
    this.buildTabla();
    this.editDialog = false;
    this.messageService.add({
      severity: 'success',
      summary: 'Perfil actualizado',
      detail: 'Tus datos han sido guardados.',
    });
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
    this.messageService.add({
      severity: 'success',
      summary: 'Contrasena actualizada',
      detail: 'Tu Contrasena ha sido cambiada.',
    });
  }

  deleteAccount(): void {
    this.confirmationService.confirm({
      message: 'Estas seguro de que deseas eliminar tu cuenta?',
      header: 'Eliminar cuenta',
      icon: 'pi pi-exclamation-triangle',
      acceptLabel: 'Si, eliminar',
      rejectLabel: 'Cancelar',
      acceptButtonStyleClass: 'p-button-danger',
      accept: () => {
        this.auth.logout();
        this.messageService.add({
          severity: 'error',
          summary: 'Cuenta eliminada',
          detail: 'Tu cuenta ha sido eliminada.',
        });
      },
    });
  }

  get initials(): string {
    return `${this.usuario.nombre[0]}${this.usuario.apellido?.[0] ?? ''}`.toUpperCase();
  }
  get nombreCompleto(): string {
    return `${this.usuario.nombre} ${this.usuario.apellido}`.trim();
  }
  get ef() {
    return this.editForm.controls;
  }
  get pf() {
    return this.passForm.controls;
  }
}
