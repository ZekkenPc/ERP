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
