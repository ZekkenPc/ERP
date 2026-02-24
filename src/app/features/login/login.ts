import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterModule, Router } from '@angular/router'; // Importa Router para navegar
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms'; // Importa para los formularios

// Módulos de PrimeNG
import { CardModule } from 'primeng/card';
import { ButtonModule } from 'primeng/button';
import { InputTextModule } from 'primeng/inputtext';
import { PasswordModule } from 'primeng/password';
import { CheckboxModule } from 'primeng/checkbox';
import { ToastModule } from 'primeng/toast'; // Para alertas UX
import { MessageService } from 'primeng/api'; // Servicio de alertas

// Importa tu servicio de usuarios
import { UserService } from '../../core/services/user';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [
    CommonModule,
    RouterModule,
    ReactiveFormsModule, // <--- IMPORTANTE: Agregado
    CardModule,
    ButtonModule,
    InputTextModule,
    PasswordModule,
    CheckboxModule,
    ToastModule, // <--- Para las alertas
  ],
  providers: [MessageService], // <--- Necesario para usar MessageService
  templateUrl: './login.html',
  styleUrls: ['./login.css'],
})
export class LoginComponent {
  loginForm: FormGroup; // Aquí se guarda la info del formulario

  constructor(
    private fb: FormBuilder,
    private userService: UserService,
    private messageService: MessageService,
    private router: Router,
  ) {
    // Inicializamos el formulario con validaciones básicas
    this.loginForm = this.fb.group({
      username: ['', Validators.required],
      password: ['', Validators.required],
    });
  }

  // --- AQUÍ PONES LA FUNCIÓN ---
  onLogin() {
    if (this.loginForm.valid) {
      const { username, password } = this.loginForm.value;

      if (this.userService.login(username, password)) {
        this.messageService.add({
          severity: 'success',
          summary: 'Bienvenido',
          detail: 'Login correcto',
        });

        // Redirigir después de 1.5 segundos para que se vea el mensaje
        setTimeout(() => {
          this.router.navigate(['/']); // O la ruta de tu dashboard
        }, 1500);
      } else {
        this.messageService.add({
          severity: 'error',
          summary: 'Denegado',
          detail: 'Usuario o contraseña incorrectos',
        });
      }
    } else {
      this.messageService.add({
        severity: 'warn',
        summary: 'Atención',
        detail: 'Por favor, llena todos los campos',
      });
    }
  }
}
