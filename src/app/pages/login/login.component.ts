import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { ButtonModule } from 'primeng/button';
import { InputTextModule } from 'primeng/inputtext';
import { CardModule } from 'primeng/card';
import { ToastModule } from 'primeng/toast';
import { MessageService } from 'primeng/api';
import { AuthService } from '../../core/services/auth.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    RouterModule,
    ButtonModule,
    InputTextModule,
    CardModule,
    ToastModule,
  ],
  providers: [MessageService],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
})
export class LoginComponent {
  correo = '';
  password = '';
  error = false;

  usuariosMock = [
    {
      correo: 'admin@erp.com',
      password: '123456',
      nombre: 'superAdmin',
      rol: 'superAdmin',
      permisos: [
        'group:add',
        'group:edit',
        'group:delete',
        'user:add',
        'user:edit',
        'user:delete',
        'ticket:add',
        'ticket:edit',
        'ticket:delete',
      ],
    },

    {
      correo: 'zkn@gmail.com',
      password: '123456',
      nombre: 'Ana',
      rol: 'admin',
      permisos: ['group:add', 'group:edit', 'group:delete', 'user:add'],
    },
    {
      correo: 'irving@gmail.com',
      password: '123456',
      nombre: 'Irving',
      rol: 'dev',
      permisos: ['ticket:add', 'ticket:edit'],
    },
    {
      correo: 'guest@erp.com',
      password: '123456',
      nombre: 'Guest',
      rol: 'guest',
      permisos: [],
    },
  ];

  constructor(
    private router: Router,
    private messageService: MessageService,
    private auth: AuthService,
  ) {}

  login(): void {
    const found = this.usuariosMock.find(
      (u) => u.correo === this.correo && u.password === this.password,
    );
    if (found) {
      this.error = false;
      this.auth.login(found.nombre, found.permisos);
      this.router.navigate(['/principal']);
    } else {
      this.error = true;
    }
  }
}
