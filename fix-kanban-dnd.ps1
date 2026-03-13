# ERP - Fix Kanban drag and drop
# Autor: emmarher
# Ejecutar desde: C:\Users\borut\Downloads\ERP\ERP

$base = "C:\Users\borut\Downloads\ERP\ERP"
Set-Location $base

Write-Host "Instalando @angular/cdk version compatible con Angular 20..." -ForegroundColor Yellow
npm install @angular/cdk@20 --save --legacy-peer-deps
Write-Host "OK @angular/cdk@20 instalado" -ForegroundColor Green

# ============================================================
# KANBAN TS
# ============================================================
Set-Content "src\app\pages\kanban\kanban.component.ts" -Encoding UTF8 -Value @'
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
'@

# ============================================================
# KANBAN HTML
# ============================================================
Set-Content "src\app\pages\kanban\kanban.component.html" -Encoding UTF8 -Value @'
<app-slidebar [(visible)]="sidebarVisible"></app-slidebar>

<p-toolbar>
  <ng-template pTemplate="start">
    <p-button icon="pi pi-bars" [text]="true" severity="secondary" (onClick)="sidebarVisible = true"></p-button>
    <span style="font-weight:600; margin-left:0.5rem;">Tablero Kanban</span>
  </ng-template>
  <ng-template pTemplate="end">
    <p-button label="Nuevo Ticket" icon="pi pi-plus" [ngStyle]="{'margin-right':'1rem'}"></p-button>
    <p-avatar [label]="usuario.charAt(0).toUpperCase()" shape="circle" style="cursor:pointer" (click)="userMenu.toggle($event)"></p-avatar>
    <p-menu #userMenu [model]="userMenuItems" [popup]="true"></p-menu>
  </ng-template>
</p-toolbar>

<div style="display:flex; gap:1rem; padding:2rem; overflow-x:auto;">
  <div *ngFor="let col of columnas; let i = index" style="min-width:260px; flex:1;">

    <div style="font-weight:600; margin-bottom:1rem; padding:0.75rem;
      background:var(--surface-card); border-radius:8px; text-align:center;
      border-top:3px solid var(--primary-color);">
      {{ col }}
      <span style="color:var(--text-color-secondary); margin-left:4px;">({{ tickets[col].length }})</span>
    </div>

    <div
      cdkDropList
      [id]="getColId(i)"
      [cdkDropListData]="tickets[col]"
      [cdkDropListConnectedTo]="columnaIds"
      (cdkDropListDropped)="drop($event, col)"
      style="min-height:200px; border-radius:8px; padding:4px;"
    >
      <div *ngFor="let ticket of tickets[col]" cdkDrag style="margin-bottom:0.75rem; cursor:grab;">
        <p-card [routerLink]="['/ticket', ticket.id]" [ngStyle]="{'cursor':'pointer'}">
          <div style="font-weight:500; margin-bottom:0.5rem;">{{ ticket.titulo }}</div>
          <div style="display:flex; justify-content:space-between; align-items:center;
            font-size:0.85rem; color:var(--text-color-secondary);">
            <span><i class="pi pi-user" style="margin-right:4px"></i>{{ ticket.asignado }}</span>
            <p-tag [value]="ticket.prioridad" [severity]="prioridadSeverity(ticket.prioridad)"></p-tag>
          </div>
          <div style="font-size:0.8rem; color:var(--text-color-secondary); margin-top:0.5rem;">
            <i class="pi pi-calendar" style="margin-right:4px"></i>{{ ticket.fechaLimite }}
          </div>
        </p-card>
        <div *cdkDragPlaceholder style="height:80px; border:2px dashed var(--primary-color);
          border-radius:8px; background:var(--surface-hover);"></div>
      </div>

      <div *ngIf="tickets[col].length === 0"
        style="text-align:center; padding:2rem; color:var(--text-color-secondary);
          border:2px dashed var(--surface-border); border-radius:8px;">
        <i class="pi pi-inbox" style="font-size:1.5rem; display:block; margin-bottom:0.5rem;"></i>
        Sin tickets
      </div>
    </div>

  </div>
</div>
<p-toast></p-toast>
'@

# ============================================================
# KANBAN CSS
# ============================================================
Set-Content "src\app\pages\kanban\kanban.component.css" -Encoding UTF8 -Value @'
:host { display: block; }

.cdk-drag-animating {
  transition: transform 250ms cubic-bezier(0, 0, 0.2, 1);
}

.cdk-drop-list-dragging .cdk-drag:not(.cdk-drag-placeholder) {
  transition: transform 250ms cubic-bezier(0, 0, 0.2, 1);
}

.cdk-drag-preview {
  box-shadow: 0 8px 24px rgba(0,0,0,0.2);
  border-radius: 8px;
  opacity: 0.95;
}
'@

Write-Host ""
Write-Host "Kanban drag and drop listo. Ejecuta: ng serve" -ForegroundColor Cyan
