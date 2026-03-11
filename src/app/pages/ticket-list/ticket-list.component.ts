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
