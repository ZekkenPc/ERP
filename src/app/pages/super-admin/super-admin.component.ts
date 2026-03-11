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
    { label: 'Cerrar SesiÃ³n', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  todosLosPermisos = [
    'group:add', 'group:edit', 'group:delete',
    'user:add', 'user:edit', 'user:delete',
    'ticket:add', 'ticket:edit', 'ticket:delete',
  ];

  usuarios: UsuarioAdmin[] = [
    { id: 1, nombre: 'Ana GarcÃ­a',   correo: 'ana@uteq.edu.mx',     rol: 'Admin',  permisos: ['group:add', 'group:edit', 'user:add'] },
    { id: 2, nombre: 'Irving LÃ³pez', correo: 'irving@uteq.edu.mx',  rol: 'Dev',    permisos: ['ticket:add', 'ticket:edit'] },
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
      message: `Â¿Eliminar a "${u.nombre}"?`, header: 'Confirmar', icon: 'pi pi-exclamation-triangle',
      acceptLabel: 'SÃ­', rejectLabel: 'No', acceptButtonStyleClass: 'p-button-danger',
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
