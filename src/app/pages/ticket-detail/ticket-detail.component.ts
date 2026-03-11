import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, RouterModule } from '@angular/router';
import { CardModule } from 'primeng/card';
import { ButtonModule } from 'primeng/button';
import { TagModule } from 'primeng/tag';
import { SelectModule } from 'primeng/select';
import { TextareaModule } from 'primeng/textarea';
import { ToolbarModule } from 'primeng/toolbar';
import { AvatarModule } from 'primeng/avatar';
import { MenuModule } from 'primeng/menu';
import { ToastModule } from 'primeng/toast';
import { DividerModule } from 'primeng/divider';
import { MessageService, MenuItem } from 'primeng/api';
import { SlidebarComponent } from '../../shared/components/sidebar/sidebar.component';

@Component({
  selector: 'app-ticket-detail',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, CardModule, ButtonModule, TagModule,
    SelectModule, TextareaModule, ToolbarModule, AvatarModule, MenuModule,
    ToastModule, DividerModule, SlidebarComponent],
  providers: [MessageService],
  templateUrl: './ticket-detail.component.html',
  styleUrls: ['./ticket-detail.component.css'],
})
export class TicketDetailComponent implements OnInit {
  sidebarVisible = false;
  usuario = localStorage.getItem('usuarioActual') || 'Usuario';
  ticketId: string | null = null;
  nuevoComentario = '';

  userMenuItems: MenuItem[] = [
    { label: 'Perfil', icon: 'pi pi-user', routerLink: ['/usuario'] },
    { separator: true },
    { label: 'Cerrar SesiÃ³n', icon: 'pi pi-sign-out', routerLink: ['/login'] },
  ];

  // Prioridades en chino (7 opciones)
  prioridades = [
    { label: 'æœ€é«˜ (CrÃ­tica)',     value: 'æœ€é«˜' },
    { label: 'éžå¸¸é«˜ (Muy Alta)',   value: 'éžå¸¸é«˜' },
    { label: 'é«˜ (Alta)',          value: 'é«˜' },
    { label: 'ä¸­ (Media)',         value: 'ä¸­' },
    { label: 'ä½Ž (Baja)',          value: 'ä½Ž' },
    { label: 'éžå¸¸ä½Ž (Muy Baja)',   value: 'éžå¸¸ä½Ž' },
    { label: 'æœ€ä½Ž (MÃ­nima)',      value: 'æœ€ä½Ž' },
  ];

  estados = [
    { label: 'Pendiente',   value: 'Pendiente' },
    { label: 'En Progreso', value: 'En Progreso' },
    { label: 'RevisiÃ³n',    value: 'RevisiÃ³n' },
    { label: 'Hecho',       value: 'Hecho' },
  ];

  ticket = {
    id: 1, titulo: 'Error en login', descripcion: 'El usuario no puede iniciar sesiÃ³n con credenciales correctas.',
    estado: 'En Progreso', asignado: 'Irving', prioridad: 'é«˜', fechacreacion: '2025-07-01', fechaLimite: '2025-07-10',
    creadoPor: 'Admin',
  };

  comentarios = [
    { usuario: 'Admin',  texto: 'Ticket creado.',           fecha: '2025-07-01' },
    { usuario: 'Irving', texto: 'Revisando el problema.',   fecha: '2025-07-02' },
  ];

  historial = [
    { campo: 'Estado', de: 'Pendiente', a: 'En Progreso', fecha: '2025-07-02', usuario: 'Irving' },
  ];

  constructor(private route: ActivatedRoute, private messageService: MessageService) {}

  ngOnInit(): void {
    this.ticketId = this.route.snapshot.paramMap.get('id');
  }

  agregarComentario(): void {
    if (!this.nuevoComentario.trim()) return;
    this.comentarios.push({ usuario: this.usuario, texto: this.nuevoComentario.trim(), fecha: new Date().toISOString().split('T')[0] });
    this.nuevoComentario = '';
    this.messageService.add({ severity: 'success', summary: 'Comentario agregado' });
  }

  get esCreador(): boolean { return this.usuario === this.ticket.creadoPor || this.usuario === 'Admin'; }
}
