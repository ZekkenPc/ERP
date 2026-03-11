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
