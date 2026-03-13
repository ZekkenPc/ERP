import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
import { DragDropModule, CdkDragDrop, moveItemInArray, transferArrayItem } from '@angular/cdk/drag-drop';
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
  id: number;
  titulo: string;
  asignado: string;
  prioridad: string;
  fechaLimite: string;
}

@Component({
  selector: 'app-kanban',
  standalone: true,
  imports: [CommonModule, RouterModule, DragDropModule, CardModule, ButtonModule, TagModule,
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
  columnaIds = ['col-0', 'col-1', 'col-2', 'col-3'];

  tickets: { [key: string]: Ticket[] } = {
    'Pendiente':   [
      { id: 1, titulo: 'Error en login',   asignado: 'Irving',   prioridad: 'Alta',  fechaLimite: '2025-07-10' },
      { id: 2, titulo: 'Diseno Kanban',    asignado: 'Brisa',    prioridad: 'Media', fechaLimite: '2025-07-15' },
    ],
    'En Progreso': [
      { id: 3, titulo: 'Fix API grupos',   asignado: 'Jonathan', prioridad: 'Baja',  fechaLimite: '2025-07-20' },
    ],
    'Revision':    [
      { id: 4, titulo: 'Revisar permisos', asignado: 'Zekken',   prioridad: 'Alta',  fechaLimite: '2025-07-12' },
    ],
    'Hecho': [],
  };

  constructor(private auth: AuthService, private messageService: MessageService) {
    this.usuario = this.auth.getSesion()?.nombre || 'Usuario';
  }

  drop(event: CdkDragDrop<Ticket[]>, columna: string): void {
    if (event.previousContainer === event.container) {
      moveItemInArray(event.container.data, event.previousIndex, event.currentIndex);
    } else {
      transferArrayItem(
        event.previousContainer.data,
        event.container.data,
        event.previousIndex,
        event.currentIndex,
      );
      this.messageService.add({ severity: 'success', summary: 'Ticket movido a ' + columna });
    }
  }

  prioridadSeverity(p: string): 'danger' | 'warn' | 'success' | 'secondary' {
    const map: Record<string, 'danger' | 'warn' | 'success'> = { Alta: 'danger', Media: 'warn', Baja: 'success' };
    return map[p] ?? 'secondary';
  }

  getColId(index: number): string {
    return this.columnaIds[index];
  }
}
