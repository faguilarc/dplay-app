import { View, Text, TextInput, TouchableOpacity, KeyboardAvoidingView, Platform, Alert } from 'react-native';
import { useState } from 'react';
import { useRouter } from 'expo-router';
import { useAuth } from '../../src/contexts/AuthContext';
import { Ionicons } from '@expo/vector-icons';

export default function LoginScreen() {
  const [usuario, setUsuario] = useState('');
  const [clave, setClave] = useState('');
  const [obscure, setObscure] = useState(true);
  const { login, loading } = useAuth();
  const router = useRouter();

  const handleLogin = async () => {
    if (!usuario.trim() || !clave.trim()) {
      Alert.alert('Error', 'Completa todos los campos');
      return;
    }
    const ok = await login(usuario.trim(), clave.trim());
    if (ok) {
      router.replace('/(tabs)/home');
    }
  };

  return (
    <KeyboardAvoidingView style={{ flex: 1, backgroundColor: '#0F0F23' }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
      <View style={{ flex: 1, justifyContent: 'center', paddingHorizontal: 32 }}>
        {/* Logo */}
        <View style={{
          width: 100, height: 100, borderRadius: 24, alignSelf: 'center',
          backgroundColor: '#E94560', alignItems: 'center', justifyContent: 'center',
          shadowColor: 'rgba(233,69,96,0.3)', shadowOffset: { width: 0, height: 8 }, shadowRadius: 20, shadowOpacity: 1,
        }}>
          <Ionicons name="dice" size={50} color="#fff" />
        </View>
        <Text style={{ color: '#fff', fontSize: 36, fontWeight: 'bold', textAlign: 'center', letterSpacing: 2, marginTop: 24 }}>DPlay</Text>
        <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 14, textAlign: 'center' }}>Tu suerte, tu juego</Text>

        <View style={{ marginTop: 48 }}>
          {/* Usuario */}
          <View style={{ backgroundColor: 'rgba(255,255,255,0.08)', borderRadius: 16, borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)', flexDirection: 'row', alignItems: 'center', paddingHorizontal: 16 }}>
            <Ionicons name="person-outline" size={20} color="rgba(255,255,255,0.4)" />
            <TextInput
              value={usuario} onChangeText={setUsuario}
              placeholder="Usuario" placeholderTextColor="rgba(255,255,255,0.3)"
              style={{ flex: 1, color: '#fff', paddingVertical: 18, marginLeft: 12 }}
              autoCapitalize="none" autoCorrect={false}
            />
          </View>

          {/* Clave */}
          <View style={{ backgroundColor: 'rgba(255,255,255,0.08)', borderRadius: 16, borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)', flexDirection: 'row', alignItems: 'center', paddingHorizontal: 16, marginTop: 16 }}>
            <Ionicons name="lock-closed-outline" size={20} color="rgba(255,255,255,0.4)" />
            <TextInput
              value={clave} onChangeText={setClave}
              placeholder="Contrasena" placeholderTextColor="rgba(255,255,255,0.3)"
              style={{ flex: 1, color: '#fff', paddingVertical: 18, marginLeft: 12 }}
              secureTextEntry={obscure}
              onSubmitEditing={handleLogin}
            />
            <TouchableOpacity onPress={() => setObscure(!obscure)}>
              <Ionicons name={obscure ? 'eye-off-outline' : 'eye-outline'} size={20} color="rgba(255,255,255,0.4)" />
            </TouchableOpacity>
          </View>

          {/* Botón login */}
          <TouchableOpacity
            onPress={handleLogin}
            disabled={loading}
            style={{
              marginTop: 32, height: 56, borderRadius: 16, backgroundColor: '#E94560',
              alignItems: 'center', justifyContent: 'center', opacity: loading ? 0.6 : 1,
            }}
          >
            <Text style={{ color: '#fff', fontSize: 16, fontWeight: 'bold' }}>
              {loading ? 'Ingresando...' : 'Iniciar Sesion'}
            </Text>
          </TouchableOpacity>

          {/* Registro */}
          <TouchableOpacity onPress={() => router.push('/auth/register')} style={{ marginTop: 24, alignItems: 'center' }}>
            <Text style={{ color: 'rgba(255,255,255,0.5)' }}>
              No tienes cuenta? <Text style={{ color: '#E94560', fontWeight: 'bold' }}>Registrate</Text>
            </Text>
          </TouchableOpacity>
        </View>
      </View>
    </KeyboardAvoidingView>
  );
}