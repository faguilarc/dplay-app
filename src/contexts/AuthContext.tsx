import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';
import { api, storage } from '../api/client';
import axios from 'axios';

interface User {
  id?: number;
  nombre?: string;
  email?: string;
  telefono?: string;
  nombreUsuario?: string;
}

interface AuthContextType {
  token: string | null;
  user: User | null;
  loading: boolean;
  login: (usuario: string, clave: string) => Promise<boolean>;
  register: (data: { nombreUsuario: string; nombre: string; email: string; telefono: string; contrasenna: string }) => Promise<boolean>;
  logout: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType>({} as AuthContextType);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [token, setToken] = useState<string | null>(null);
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      const t = await storage.getToken();
      const u = await storage.getUser();
      if (t && u) {
        setToken(t);
        setUser(u);
      }
      setLoading(false);
    })();
  }, []);

  const login = useCallback(async (usuario: string, clave: string): Promise<boolean> => {
    try {
      // Intentar login con /login para obtener Bearer token
      const loginResp = await api.post('/login', { username: usuario, password: clave });
      let bearerToken = loginResp.data?.token || loginResp.data?.access_token || loginResp.data?.data?.token;

      // Si no vino token, verificar con /dplay/login
      if (!bearerToken) {
        const dplayResp = await api.get('/dplay/login', { params: { nombreusuario: usuario, contrasenna: clave } });
        if (dplayResp.data !== true && dplayResp.data !== 'true') {
          return false; // credenciales incorrectas
        }
        // Reintentar login
        const retry = await api.post('/login', { username: usuario, password: clave });
        bearerToken = retry.data?.token || retry.data?.access_token;
      }

      if (!bearerToken) return false;

      setToken(bearerToken);
      await storage.setToken(bearerToken);

      // Cargar perfil
      try {
        const profileResp = await api.get('/ux/obtenerPerfilUsuario');
        const profileData = profileResp.data?.data ?? profileResp.data;
        const userData: User = {
          id: profileData?.id,
          nombre: profileData?.nombre || profileData?.name,
          email: profileData?.email,
          telefono: profileData?.telefono,
          nombreUsuario: profileData?.nombreusuario || profileData?.username || usuario,
        };
        setUser(userData);
        await storage.setUser(JSON.stringify(userData));
      } catch {
        setUser({ nombreUsuario: usuario });
        await storage.setUser(JSON.stringify({ nombreUsuario: usuario }));
      }

      return true;
    } catch (e: any) {
      if (e.response?.status === 401 || e.response?.status === 403) {
        console.log('Credenciales incorrectas');
      }
      return false;
    }
  }, []);

  const register = useCallback(async (data: {
    nombreUsuario: string; nombre: string; email: string; telefono: string; contrasenna: string;
  }): Promise<boolean> => {
    try {
      await api.post('/ux/registrarUsuario', data);
      return true;
    } catch (e) {
      console.log('Error registro:', e);
      return false;
    }
  }, []);

  const logout = useCallback(async () => {
    setToken(null);
    setUser(null);
    await storage.removeToken();
    await storage.removeUser();
  }, []);

  return (
    <AuthContext.Provider value={{ token, user, loading, login, register, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);