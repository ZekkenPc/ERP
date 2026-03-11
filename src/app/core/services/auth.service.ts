import { Injectable } from '@angular/core';

export interface UsuarioSesion {
  nombre: string;
  permisos: string[];
}

@Injectable({ providedIn: 'root' })
export class AuthService {

  login(nombre: string, permisos: string[]): void {
    const sesion: UsuarioSesion = { nombre, permisos };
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
    return sesion.permisos.includes(permiso);
  }
}
