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
    { label: 'Cerrar SesiÃ³n', icon: 'pi pi-sign-out', command: () => this.cerrarSesion() },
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
