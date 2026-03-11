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
