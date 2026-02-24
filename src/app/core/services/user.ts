import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class UserService {
  // Simulación de base de datos
  private users = [
    {
      username: 'admin',
      email: 'admin@test.com',
      password: 'Password123!',
      fullName: 'Admin User',
    },
  ];

  constructor() {}

  // Registrar usuario en el ArrayList
  registerUser(user: any) {
    this.users.push(user);
    console.log('Usuarios registrados:', this.users);
  }

  // Validar credenciales
  login(username: string, password: string): boolean {
    return this.users.some((u) => u.username === username && u.password === password);
  }
}
