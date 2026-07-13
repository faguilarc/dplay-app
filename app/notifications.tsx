import { View, Text, ScrollView, TouchableOpacity } from 'react-native';
import { useState, useEffect } from 'react';
import { api } from '../src/api/client';
import { Ionicons } from '@expo/vector-icons';
import { router } from 'expo-router';

interface Notif { id?: number; titulo?: string; mensaje?: string; fecha?: string; leida?: number; }

export default function NotificationsScreen() {
  const [notifs, setNotifs] = useState<Notif[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.post('/dplay/listarNotificacion', { start: 0, limit: 100 }).then((r: any) => {
      const d = r.data?.data ?? r.data;
      if (Array.isArray(d)) setNotifs(d);
      else if (d) setNotifs([d]);
    }).catch(() => {}).finally(() => setLoading(false));
  }, []);

  const markRead = async (n: Notif) => {
    if (n.leida === 1) return;
    try { await api.post('/dplay/notificacionLeida', { idnotificacion: n.id }); } catch {}
    setNotifs(prev => prev.map(x => x.id === n.id ? { ...x, leida: 1 } : x));
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#0F0F23' }}>
      <View style={{ paddingHorizontal: 20, paddingTop: 16, paddingBottom: 8, flexDirection: 'row', alignItems: 'center', gap: 12 }}>
        <TouchableOpacity onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={24} color="#fff" />
        </TouchableOpacity>
        <Text style={{ color: '#fff', fontSize: 24, fontWeight: 'bold' }}>Notificaciones</Text>
      </View>

      {loading ? (
        <View style={{ flex: 1, justifyContent: 'center' }}><Text style={{ color: '#E94560', textAlign: 'center' }}>Cargando...</Text></View>
      ) : notifs.length === 0 ? (
        <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
          <Ionicons name="notifications-off-outline" size={60} color="rgba(255,255,255,0.2)" />
          <Text style={{ color: 'rgba(255,255,255,0.4)', marginTop: 16 }}>No hay notificaciones</Text>
        </View>
      ) : (
        <ScrollView contentContainerStyle={{ padding: 16 }}>
          {notifs.map((n, i) => (
            <TouchableOpacity
              key={n.id ?? i}
              onPress={() => markRead(n)}
              style={{
                marginBottom: 8, padding: 16, borderRadius: 14,
                backgroundColor: n.leida === 0 ? 'rgba(233,69,96,0.08)' : 'rgba(255,255,255,0.04)',
                borderWidth: 1, borderColor: n.leida === 0 ? 'rgba(233,69,96,0.2)' : 'rgba(255,255,255,0.06)',
              }}
            >
              <View style={{ flexDirection: 'row' }}>
                {n.leida === 0 && <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: '#E94560', marginTop: 6, marginRight: 8 }} />}
                <View style={{ flex: 1 }}>
                  <Text style={{ color: '#fff', fontWeight: n.leida === 0 ? 'bold' : 'normal' }}>{n.titulo || 'Notificacion'}</Text>
                  <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 13, marginTop: 4 }} numberOfLines={2}>{n.mensaje || ''}</Text>
                  <Text style={{ color: 'rgba(255,255,255,0.25)', fontSize: 11, marginTop: 4 }}>{n.fecha || ''}</Text>
                </View>
              </View>
            </TouchableOpacity>
          ))}
        </ScrollView>
      )}
    </View>
  );
}