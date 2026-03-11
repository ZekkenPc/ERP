import { Routes } from '@angular/router';
import { HomeComponent } from './pages/home/home.component';
import { LoginComponent } from '../app/pages/login/login.component';
import { RegisterComponent } from '../app/pages/register/register.component';
import { PrincipalComponent } from './pages/principal/principal.component';
import { GrupoComponent } from './pages/grupo/grupo.component';
import { UsuarioComponent } from './pages/usuario/usuario.component';

export const routes: Routes = [
  { path: '', component: HomeComponent },
  { path: 'login', component: LoginComponent },
  { path: 'register', component: RegisterComponent },
  { path: 'principal', component: PrincipalComponent },
  { path: 'grupo', component: GrupoComponent },
  { path: 'usuario', component: UsuarioComponent },
];
