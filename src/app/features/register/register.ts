import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  ReactiveFormsModule,
  FormBuilder,
  FormGroup,
  Validators,
  AbstractControl,
  ValidationErrors,
} from '@angular/forms';
import { RouterModule, Router } from '@angular/router';
import { UserService } from '../../core/services/user';

import { CardModule } from 'primeng/card';
import { InputTextModule } from 'primeng/inputtext';
import { PasswordModule } from 'primeng/password';
import { ButtonModule } from 'primeng/button';
import { ToastModule } from 'primeng/toast';
import { CalendarModule } from 'primeng/calendar';
import { MessageService } from 'primeng/api';

@Component({
  selector: 'app-register',
  standalone: true,
  imports: [
    CommonModule,
    ReactiveFormsModule,
    RouterModule,
    CardModule,
    InputTextModule,
    PasswordModule,
    ButtonModule,
    ToastModule,
    CalendarModule,
  ],
  providers: [MessageService],
  templateUrl: './register.html',
  styleUrls: ['./register.css'],
})
export class RegisterComponent {
  registerForm: FormGroup;

  constructor(
    private fb: FormBuilder,
    private userService: UserService,
    private messageService: MessageService,
    private router: Router,
  ) {
    this.registerForm = this.fb.group(
      {
        username: ['', Validators.required],
        email: ['', [Validators.required, Validators.email]],
        fullName: ['', Validators.required],
        address: ['', Validators.required],
        phone: ['', [Validators.required, Validators.pattern('^[0-9]+$')]],
        birthDate: ['', [Validators.required, this.ageValidator]],
        password: [
          '',
          [
            Validators.required,
            Validators.minLength(10),
            Validators.pattern(/^(?=.*[@#$!%*?&])[A-Za-z\d@#$!%*?&]{10,}$/),
          ],
        ],
        confirmPassword: ['', Validators.required],
      },
      { validators: this.passwordMatchValidator },
    );
  }

  // Validador de Mayoria de Edad (18+)
  ageValidator(control: AbstractControl): ValidationErrors | null {
    if (!control.value) return null;
    const birthDate = new Date(control.value);
    const today = new Date();
    let age = today.getFullYear() - birthDate.getFullYear();
    if (age < 18) return { underage: true };
    return null;
  }

  // Validador de Confirmar Contraseña
  passwordMatchValidator(control: AbstractControl): ValidationErrors | null {
    const password = control.get('password');
    const confirm = control.get('confirmPassword');
    return password && confirm && password.value !== confirm.value ? { mismatch: true } : null;
  }

  onRegister() {
    if (this.registerForm.valid) {
      console.log('Datos capturados del formulario:', this.registerForm.value);

      this.userService.registerUser(this.registerForm.value);

      this.messageService.add({
        severity: 'success',
        summary: 'Éxito',
        detail: 'Usuario registrado localmente',
      });
      this.userService.registerUser(this.registerForm.value);
      this.messageService.add({
        severity: 'success',
        summary: 'Éxito',
        detail: 'Usuario registrado correctamente',
      });
      setTimeout(() => this.router.navigate(['/auth/login']), 2000);
    } else {
      this.messageService.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Por favor, revise los campos',
      });
    }
  }
}
