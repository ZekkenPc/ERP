import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  FormsModule,
  ReactiveFormsModule,
  FormBuilder,
  FormGroup,
  Validators,
} from '@angular/forms';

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
  ],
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

  constructor(
    private fb: FormBuilder,
    private messageService: MessageService,
    private confirmationService: ConfirmationService,
  ) {}

  ngOnInit(): void {
    this.usuario = {
      nombre: 'Ana',
      apellido: 'García López',
      matricula: 'IDGS001',
      correo: 'ana.garcia@uteq.edu.mx',
      telefono: '+52 442 123 4567',
      grupo: 'IDGS14',
      semestre: '4°',
      rol: 'Administrador',
      fechaAlta: '01/08/2023',
    };

    this.buildTabla();
    this.initForms();
  }

  buildTabla(): void {
    this.datosTabla = [
      {
        campo: 'Nombre completo',
        valor: `${this.usuario.nombre} ${this.usuario.apellido}`,
        icon: 'pi pi-user',
      },
      { campo: 'Matrícula', valor: this.usuario.matricula, icon: 'pi pi-id-card' },
      { campo: 'Correo', valor: this.usuario.correo, icon: 'pi pi-envelope' },
      { campo: 'Teléfono', valor: this.usuario.telefono, icon: 'pi pi-phone' },
      { campo: 'Grupo', valor: this.usuario.grupo, icon: 'pi pi-users' },
      { campo: 'Semestre', valor: this.usuario.semestre, icon: 'pi pi-book' },
      { campo: 'Rol', valor: this.usuario.rol, icon: 'pi pi-shield' },
      { campo: 'Fecha de alta', valor: this.usuario.fechaAlta, icon: 'pi pi-calendar' },
    ];
  }

  initForms(): void {
    this.editForm = this.fb.group({
      nombre: [this.usuario.nombre, Validators.required],
      apellido: [this.usuario.apellido, Validators.required],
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

  // ── Editar perfil ──────────────────────────────────────────────────────────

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

  // ── Cambiar contraseña ─────────────────────────────────────────────────────

  openPassDialog(): void {
    this.passSubmitted = false;
    this.passForm.reset();
    this.passDialog = true;
  }

  savePassword(): void {
    this.passSubmitted = true;
    if (this.passForm.invalid) return;

    // Aquí iría la llamada al servicio
    this.passDialog = false;
    this.messageService.add({
      severity: 'success',
      summary: 'Contraseña actualizada',
      detail: 'Tu contraseña ha sido cambiada.',
    });
  }

  // ── Eliminar cuenta ────────────────────────────────────────────────────────

  deleteAccount(): void {
    this.confirmationService.confirm({
      message: '¿Estás seguro de que deseas eliminar tu cuenta? Esta acción es irreversible.',
      header: 'Eliminar cuenta',
      icon: 'pi pi-exclamation-triangle',
      acceptLabel: 'Sí, eliminar',
      rejectLabel: 'Cancelar',
      acceptButtonStyleClass: 'p-button-danger',
      accept: () => {
        this.messageService.add({
          severity: 'error',
          summary: 'Cuenta eliminada',
          detail: 'Tu cuenta ha sido eliminada.',
        });
      },
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  get initials(): string {
    return `${this.usuario.nombre[0]}${this.usuario.apellido[0]}`.toUpperCase();
  }

  get nombreCompleto(): string {
    return `${this.usuario.nombre} ${this.usuario.apellido}`;
  }

  get ef() {
    return this.editForm.controls;
  }
  get pf() {
    return this.passForm.controls;
  }
}
