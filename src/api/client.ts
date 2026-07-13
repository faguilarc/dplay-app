import axios from 'axios';
import * as SecureStore from 'expo-secure-store';

const BASE_URL = 'https://srv53118-206152.vps.etecsa.cu/api';

export const api = axios.create({
  baseURL: BASE_URL,
  timeout: 15000,
  headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
});

// Interceptor: agregar token Bearer
api.interceptors.request.use(async (config) => {
  const token = await SecureStore.getItemAsync('auth_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Interceptor: log de errores
api.interceptors.response.use(
  (res) => res,
  (err) => {
    console.log(`API Error: ${err.response?.status} ${err.config?.url}`, err.response?.data);
    return Promise.reject(err);
  }
);

// Helpers para guardar/leer token
export const storage = {
  setToken: (t: string) => SecureStore.setItemAsync('auth_token', t),
  getToken: () => SecureStore.getItemAsync('auth_token'),
  removeToken: () => SecureStore.deleteItemAsync('auth_token'),
  setUser: (u: string) => SecureStore.setItemAsync('user_data', u),
  getUser: async () => {
    const raw = await SecureStore.getItemAsync('user_data');
    return raw ? JSON.parse(raw) : null;
  },
  removeUser: () => SecureStore.deleteItemAsync('user_data'),
};