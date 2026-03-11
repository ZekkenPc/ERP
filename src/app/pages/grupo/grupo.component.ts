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
        descripcion: 'Grupo de Ingenieria en Desarrollo y gestion de Software, 4to semestre.',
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
