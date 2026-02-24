import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule } from '@angular/router';
// PrimeNG
import { MenubarModule } from 'primeng/menubar';
import { ButtonModule } from 'primeng/button';
import { CardModule } from 'primeng/card';
import { DividerModule } from 'primeng/divider';
import { MenuItem } from 'primeng/api';

@Component({
  selector: 'app-landing',
  standalone: true,
  imports: [CommonModule, RouterModule, MenubarModule, ButtonModule, CardModule, DividerModule],
  templateUrl: './landing.html',
})
export class LandingComponent {
  // Configuración del menú
  items: MenuItem[] = [
    { label: 'Inicio', icon: 'pi pi-home' },
    { label: 'Características', icon: 'pi pi-star' },
    { label: 'Precios', icon: 'pi pi-tag' },
    { label: 'Contacto', icon: 'pi pi-envelope' },
  ];
}
