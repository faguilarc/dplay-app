import { View, Text, ScrollView, RefreshControl, TouchableOpacity, Modal } from 'react-native';
import { useState, useEffect, useCallback } from 'react';
import { api } from '../../src/api/client';
import { Ionicons } from '@expo/vector-icons';

interface Ticket {
  id?: number;
  numeroticket?: string;
  numeros?: string;
  monto?: number;
  fecha?: string;
  estado?: string;
  tipo?: string;
}

const parseEstado = (e?: string) => {
  if (!e) return 'Pendiente';
  const l = e.toLowerCase();
  if (l.includes('ganad') || l.includes('win') || e === '1') return 'Ganador';
  if (l.includes('perdid') || l.includes('lose') || e === '2') return 'Perdedor';
  return 'Pendiente';
};

const estadoColor = (e: string) => {
  if (e === 'Ganador') return '#22c55e';
  if (e === 'Perdedor') return '#ef4444';
  return '#f97316';
};

export default function TicketsScreen() {
  const [tickets, setTickets] = useState<Ticket[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [detail, setDetail] = useState<Ticket | null>(null);

  const now = new Date();
  const mes = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;

  const load = useCallback(async () => {
    try {
      const resp = await api.post('/dplay/finalSales', {
        fechainicio: `${mes}-01`,
        fechafin: `${mes}-${String(now.getDate()).padStart(2, '0')}`,
        start: 0, limit: 100,
      });
      const data = resp.data?.data ?? resp.data;
      if (Array.isArray(data)) setTickets(data);
      else if (data?.items) setTickets(data.items);
      else if (data) setTickets([data]);
    } catch (e) { console.log(e); }
    setLoading(false);
    setRefreshing(false);
  }, [mes]);

  useEffect(() => { load(); }, [load]);

  return (
    <View style={{ flex: 1, backgroundColor: '#0F0F23' }}>
      <View style={{ paddingHorizontal: 20, paddingTop: 16, paddingBottom: 8, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
        <Text style={{ color: '#fff', fontSize: 24, fontWeight: 'bold' }}>Mis Tickets</Text>
        <TouchableOpacity onPress={load}><Ionicons name="refresh" size={24} color="#fff" /></TouchableOpacity>
      </View>

      {loading ? (
        <View style={{ flex: 1, justifyContent: 'center' }}><Text style={{ color: '#E94560', textAlign: 'center' }}>Cargando...</Text></View>
      ) : tickets.length === 0 ? (
        <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
          <Ionicons name="ticket-outline" size={60} color="rgba(255,255,255,0.2)" />
          <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 16, marginTop: 16 }}>No tienes tickets todavia</Text>
          <Text style={{ color: 'rgba(233,69,96,0.7)', fontSize: 14, marginTop: 8 }}>Haz tu primera jugada!</Text>
        </View>
      ) : (
        <ScrollView
          showsVerticalScrollIndicator={false}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={() => { setRefreshing(true); load(); }} tintColor="#E94560" />}
          contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 24 }}
        >
          {tickets.map((t, i) => {
            const estado = parseEstado(t.estado);
            return (
              <TouchableOpacity
                key={t.id ?? i}
                onPress={() => setDetail(t)}
                style={{
                  marginTop: 12, padding: 16, borderRadius: 16, flexDirection: 'row', alignItems: 'center',
                  backgroundColor: 'rgba(255,255,255,0.06)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.08)',
                }}
              >
                <View style={{ width: 48, height: 48, borderRadius: 12, backgroundColor: 'rgba(233,69,96,0.15)', alignItems: 'center', justifyContent: 'center' }}>
                  <Ionicons name="ticket" size={22} color="#E94560" />
                </View>
                <View style={{ flex: 1, marginLeft: 12 }}>
                  <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
                    <Text style={{ color: '#fff', fontWeight: 'bold', fontSize: 15 }}>#{t.numeroticket || t.id || '--'}</Text>
                    <View style={{ backgroundColor: `${estadoColor(estado)}20`, borderRadius: 8, paddingHorizontal: 8, paddingVertical: 2 }}>
                      <Text style={{ color: estadoColor(estado), fontSize: 11, fontWeight: '700' }}>{estado}</Text>
                    </View>
                  </View>
                  <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 13, marginTop: 4 }}>
                    {t.numeros || '--'} | {(t.tipo || 'mini').toUpperCase()}
                  </Text>
                </View>
                <View style={{ alignItems: 'flex-end' }}>
                  <Text style={{ color: '#fff', fontWeight: 'bold', fontSize: 16 }}>${(t.monto || 0).toFixed(2)}</Text>
                  <Text style={{ color: 'rgba(255,255,255,0.3)', fontSize: 11 }}>{t.fecha || ''}</Text>
                </View>
              </TouchableOpacity>
            );
          })}
        </ScrollView>
      )}

      {/* Modal detalle */}
      <Modal visible={!!detail} transparent animationType="slide">
        {detail && (
          <View style={{ flex: 1, justifyContent: 'flex-end', backgroundColor: 'rgba(0,0,0,0.5)' }}>
            <View style={{ backgroundColor: '#1A1A2E', borderTopLeftRadius: 20, borderTopRightRadius: 20, padding: 24 }}>
              <View style={{ width: 40, height: 4, backgroundColor: 'rgba(255,255,255,0.2)', borderRadius: 2, alignSelf: 'center' }} />
              <Text style={{ color: '#fff', fontSize: 20, fontWeight: 'bold', marginTop: 20, textAlign: 'center' }}>
                Ticket #{detail.numeroticket || detail.id}
              </Text>
              {[
                ['Tipo', (detail.tipo || 'mini').toUpperCase()],
                ['Numeros', detail.numeros || '--'],
                ['Monto', `$${(detail.monto || 0).toFixed(2)}`],
                ['Fecha', detail.fecha || '--'],
                ['Estado', parseEstado(detail.estado)],
              ].map(([label, value]) => (
                <View key={label} style={{ flexDirection: 'row', justifyContent: 'space-between', paddingVertical: 12, borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.06)' }}>
                  <Text style={{ color: 'rgba(255,255,255,0.5)' }}>{label}</Text>
                  <Text style={{ color: '#fff', fontWeight: '600' }}>{value}</Text>
                </View>
              ))}
              <TouchableOpacity
                onPress={() => setDetail(null)}
                style={{ marginTop: 24, paddingVertical: 14, borderRadius: 14, backgroundColor: 'rgba(255,255,255,0.08)', alignItems: 'center' }}
              >
                <Text style={{ color: '#fff' }}>Cerrar</Text>
              </TouchableOpacity>
            </View>
          </View>
        )}
      </Modal>
    </View>
  );
}