import { Injectable } from '@angular/core';

export interface UsuarioSesion {
  nombre: string;
  rol: string;
  permisos: string[];
}

@Injectable({ providedIn: 'root' })
export class AuthService {

  login(nombre: string, rol: string, permisos: string[]): void {
    const sesion: UsuarioSesion = { nombre, rol, permisos };
    localStorage.setItem('usuarioActual', nombre);
    localStorage.setItem('sesion', JSON.stringify(sesion));
  }

  logout(): void {
    localStorage.removeItem('usuarioActual');
    localStorage.removeItem('sesion');
  }

  isLoggedIn(): boolean {
    return !!localStorage.getItem('sesion');
  }

  getSesion(): UsuarioSesion | null {
    const raw = localStorage.getItem('sesion');
    return raw ? JSON.parse(raw) : null;
  }

  hasPermiso(permiso: string): boolean {
    const sesion = this.getSesion();
    if (!sesion) return false;
    if (sesion.rol === 'superAdmin') return true;
    return sesion.permisos.includes(permiso);
  }

  isSuperAdmin(): boolean {
    return this.getSesion()?.rol === 'superAdmin';
  }
}
