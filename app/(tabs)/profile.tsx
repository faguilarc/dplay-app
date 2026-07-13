import { View, Text, ScrollView, TouchableOpacity, Alert, TextInput, Modal } from 'react-native';
import { useState, useEffect } from 'react';
import { useAuth } from '../../src/contexts/AuthContext';
import { api } from '../../src/api/client';
import { Ionicons } from '@expo/vector-icons';
import { router } from 'expo-router';

export default function ProfileScreen() {
  const { user, logout } = useAuth();
  const [totalTickets, setTotalTickets] = useState(0);
  const [totalApostado, setTotalApostado] = useState(0);
  const [version, setVersion] = useState('1.0.0');
  const [showEdit, setShowEdit] = useState(false);
  const [editNombre, setEditNombre] = useState('');
  const [editEmail, setEditEmail] = useState('');
  const [editTelefono, setEditTelefono] = useState('');

  useEffect(() => {
    const now = new Date();
    const mes = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
    api.post('/dplay/finalSales', {
      fechainicio: `${mes}-01`,
      fechafin: `${mes}-${String(now.getDate()).padStart(2, '0')}`,
      start: 0, limit: 1,
    }).then(r => {
      const d = r.data?.data ?? r.data;
      if (d) { setTotalTickets(d.total || d.count || 0); setTotalApostado(d.totalMonto || d.sum || 0); }
    }).catch(() => {});

    api.get('/ux/getVersionApp').then(r => {
      setVersion(r.data?.version || r.data?.data?.version || '1.0.0');
    }).catch(() => {});
  }, []);

  const openEdit = () => {
    setEditNombre(user?.nombre || '');
    setEditEmail(user?.email || '');
    setEditTelefono(user?.telefono || '');
    setShowEdit(true);
  };

  const saveProfile = async () => {
    try {
      await api.post('/ux/actualizarPerfilUsuario', {
        nombre: editNombre, email: editEmail, telefono: editTelefono,
      });
      setShowEdit(false);
      Alert.alert('Exito', 'Perfil actualizado');
    } catch (e) {
      Alert.alert('Error', 'No se pudo actualizar');
    }
  };

  const doLogout = () => {
    Alert.alert('Cerrar Sesion', 'Seguro que quieres salir?', [
      { text: 'Cancelar', style: 'cancel' },
      { text: 'Salir', style: 'destructive', onPress: () => { logout(); router.replace('/auth/login'); } },
    ]);
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#0F0F23' }}>
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 24 }}>
        <View style={{ alignItems: 'center', marginTop: 40 }}>
          <View style={{ width: 90, height: 90, borderRadius: 28, backgroundColor: '#E94560', alignItems: 'center', justifyContent: 'center' }}>
            <Ionicons name="person" size={40} color="#fff" />
          </View>
          <Text style={{ color: '#fff', fontSize: 22, fontWeight: 'bold', marginTop: 16 }}>{user?.nombre || 'Jugador'}</Text>
          <Text style={{ color: 'rgba(255,255,255,0.5)' }}>@{user?.nombreUsuario || 'usuario'}</Text>
        </View>

        {/* Stats */}
        <View style={{ flexDirection: 'row', gap: 12, marginTop: 28 }}>
          {[
            { label: 'Tickets', value: String(totalTickets), icon: 'ticket' as const },
            { label: 'Apostado', value: `$${Math.round(totalApostado)}`, icon: 'cash' as const },
          ].map(s => (
            <View key={s.label} style={{
              flex: 1, padding: 16, borderRadius: 16, backgroundColor: 'rgba(255,255,255,0.06)',
              borderWidth: 1, borderColor: 'rgba(255,255,255,0.08)', alignItems: 'center',
            }}>
              <Ionicons name={s.icon} size={24} color="#E94560" />
              <Text style={{ color: '#fff', fontSize: 20, fontWeight: 'bold', marginTop: 8 }}>{s.value}</Text>
              <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 12, marginTop: 2 }}>{s.label}</Text>
            </View>
          ))}
        </View>

        {/* Menu */}
        <View style={{ marginTop: 24 }}>
          {[
            { icon: 'person-outline' as const, title: 'Editar Perfil', sub: 'Nombre, email, telefono', onPress: openEdit },
            { icon: 'notifications-outline' as const, title: 'Notificaciones', sub: 'Configurar alertas', onPress: () => {} },
            { icon: 'information-circle-outline' as const, title: 'Version de la App', sub: `v${version}`, onPress: () => {} },
            { icon: 'shield-checkmark-outline' as const, title: 'Terminos y Condiciones', sub: 'Juega de forma responsable', onPress: () => {} },
          ].map((item, i, arr) => (
            <TouchableOpacity
              key={item.title}
              onPress={item.onPress}
              style={{
                paddingVertical: 16, paddingHorizontal: 4,
                borderBottomWidth: i < arr.length - 1 ? 1 : 0,
                borderBottomColor: 'rgba(255,255,255,0.06)',
              }}
            >
              <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                <Ionicons name={item.icon} size={22} color="rgba(255,255,255,0.5)" />
                <View style={{ marginLeft: 16, flex: 1 }}>
                  <Text style={{ color: '#fff', fontWeight: '600', fontSize: 15 }}>{item.title}</Text>
                  <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 12, marginTop: 2 }}>{item.sub}</Text>
                </View>
                <Ionicons name="chevron-forward" size={18} color="rgba(255,255,255,0.2)" />
              </View>
            </TouchableOpacity>
          ))}
        </View>

        <TouchableOpacity
          onPress={doLogout}
          style={{
            marginTop: 32, paddingVertical: 16, borderRadius: 14, alignItems: 'center',
            borderWidth: 1, borderColor: '#ef4444',
          }}
        >
          <Text style={{ color: '#ef4444', fontWeight: 'bold' }}>Cerrar Sesion</Text>
        </TouchableOpacity>
      </ScrollView>

      {/* Modal editar perfil */}
      <Modal visible={showEdit} transparent animationType="fade">
        <View style={{ flex: 1, justifyContent: 'center', backgroundColor: 'rgba(0,0,0,0.6)', padding: 24 }}>
          <View style={{ backgroundColor: '#1A1A2E', borderRadius: 20, padding: 24 }}>
            <Text style={{ color: '#fff', fontSize: 20, fontWeight: 'bold', textAlign: 'center' }}>Editar Perfil</Text>
            {[
              { label: 'Nombre', value: editNombre, set: setEditNombre, icon: 'person-outline' as const },
              { label: 'Email', value: editEmail, set: setEditEmail, icon: 'mail-outline' as const, keyboardType: 'email-address' },
              { label: 'Telefono', value: editTelefono, set: setEditTelefono, icon: 'call-outline' as const, keyboardType: 'phone-pad' },
            ].map(f => (
              <View key={f.label} style={{ marginTop: 12, flexDirection: 'row', alignItems: 'center', backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: 12, paddingHorizontal: 12 }}>
                <Ionicons name={f.icon} size={20} color="rgba(255,255,255,0.3)" />
                <TextInput
                  value={f.value} onChangeText={f.set}
                  placeholder={f.label} placeholderTextColor="rgba(255,255,255,0.3)"
                  style={{ flex: 1, color: '#fff', paddingVertical: 12, marginLeft: 8 }}
                  keyboardType={(f as any).keyboardType || 'default'}
                />
              </View>
            ))}
            <View style={{ flexDirection: 'row', gap: 12, marginTop: 24 }}>
              <TouchableOpacity onPress={() => setShowEdit(false)} style={{ flex: 1, paddingVertical: 14, borderRadius: 12, backgroundColor: 'rgba(255,255,255,0.08)', alignItems: 'center' }}>
                <Text style={{ color: 'rgba(255,255,255,0.5)' }}>Cancelar</Text>
              </TouchableOpacity>
              <TouchableOpacity onPress={saveProfile} style={{ flex: 1, paddingVertical: 14, borderRadius: 12, backgroundColor: '#E94560', alignItems: 'center' }}>
                <Text style={{ color: '#fff', fontWeight: 'bold' }}>Guardar</Text>
              </TouchableOpacity>
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}