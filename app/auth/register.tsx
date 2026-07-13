import { View, Text, TextInput, TouchableOpacity, KeyboardAvoidingView, Platform, Alert, ScrollView } from 'react-native';
import { useState } from 'react';
import { useRouter } from 'expo-router';
import { useAuth } from '../../src/contexts/AuthContext';
import { Ionicons } from '@expo/vector-icons';

export default function RegisterScreen() {
  const [form, setForm] = useState({ usuario: '', nombre: '', email: '', telefono: '', clave: '', clave2: '' });
  const [obscure, setObscure] = useState(true);
  const { register, loading } = useAuth();
  const router = useRouter();

  const update = (key: string, value: string) => setForm(p => ({ ...p, [key]: value }));

  const handleRegister = async () => {
    if (!form.usuario.trim() || !form.nombre.trim() || !form.clave.trim()) {
      Alert.alert('Error', 'Completa usuario, nombre y contrasena'); return;
    }
    if (!form.email.includes('@')) { Alert.alert('Error', 'Correo no valido'); return; }
    if (form.clave !== form.clave2) { Alert.alert('Error', 'Las contrasenas no coinciden'); return; }
    if (form.clave.length < 6) { Alert.alert('Error', 'Minimo 6 caracteres'); return; }

    const ok = await register({
      nombreUsuario: form.usuario.trim(),
      nombre: form.nombre.trim(),
      email: form.email.trim(),
      telefono: form.telefono.trim(),
      contrasenna: form.clave.trim(),
    });
    if (ok) {
      Alert.alert('Exito', 'Registro exitoso! Ya puedes iniciar sesion', [
        { text: 'OK', onPress: () => router.replace('/auth/login') },
      ]);
    }
  };

  const fields = [
    { key: 'usuario', placeholder: 'Usuario', icon: 'person-outline' as const },
    { key: 'nombre', placeholder: 'Nombre completo', icon: 'id-card-outline' as const },
    { key: 'email', placeholder: 'Correo electronico', icon: 'mail-outline' as const, kb: 'email-address' },
    { key: 'telefono', placeholder: 'Telefono', icon: 'call-outline' as const, kb: 'phone-pad' },
    { key: 'clave', placeholder: 'Contrasena', icon: 'lock-closed-outline' as const, secure: true },
    { key: 'clave2', placeholder: 'Confirmar contrasena', icon: 'lock-closed-outline' as const, secure: true },
  ];

  return (
    <KeyboardAvoidingView style={{ flex: 1, backgroundColor: '#0F0F23' }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 32, paddingTop: 16 }}>
        <TouchableOpacity onPress={() => router.back()} style={{ marginBottom: 16 }}>
          <Ionicons name="arrow-back" size={24} color="#fff" />
        </TouchableOpacity>
        <Text style={{ color: '#fff', fontSize: 28, fontWeight: 'bold' }}>Crear Cuenta</Text>
        <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 14, marginTop: 4 }}>Completa tus datos para registrarte</Text>

        <View style={{ marginTop: 24 }}>
          {fields.map(f => (
            <View
              key={f.key}
              style={{
                marginBottom: 12, backgroundColor: 'rgba(255,255,255,0.08)', borderRadius: 16,
                borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)', flexDirection: 'row',
                alignItems: 'center', paddingHorizontal: 16,
              }}
            >
              <Ionicons name={f.icon} size={20} color="rgba(255,255,255,0.4)" />
              <TextInput
                value={form[f.key as keyof typeof form]}
                onChangeText={(v) => update(f.key, v)}
                placeholder={f.placeholder}
                placeholderTextColor="rgba(255,255,255,0.3)"
                style={{ flex: 1, color: '#fff', paddingVertical: 16, marginLeft: 12 }}
                secureTextEntry={f.secure || false}
                keyboardType={(f as any).kb || 'default'}
              />
              {f.secure && (
                <TouchableOpacity onPress={() => setObscure(!obscure)}>
                  <Ionicons name={obscure ? 'eye-off-outline' : 'eye-outline'} size={20} color="rgba(255,255,255,0.4)" />
                </TouchableOpacity>
              )}
            </View>
          ))}

          <TouchableOpacity
            onPress={handleRegister}
            disabled={loading}
            style={{
              marginTop: 12, height: 56, borderRadius: 16, backgroundColor: '#E94560',
              alignItems: 'center', justifyContent: 'center', opacity: loading ? 0.6 : 1,
            }}
          >
            <Text style={{ color: '#fff', fontSize: 16, fontWeight: 'bold' }}>
              {loading ? 'Registrando...' : 'Registrarme'}
            </Text>
          </TouchableOpacity>

          <TouchableOpacity onPress={() => router.back()} style={{ marginTop: 16, alignItems: 'center' }}>
            <Text style={{ color: '#E94560', fontWeight: 'bold' }}>Ya tengo cuenta</Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}