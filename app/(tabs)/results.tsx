import { View, Text, ScrollView, RefreshControl, TouchableOpacity } from 'react-native';
import { useState, useEffect, useCallback } from 'react';
import { api } from '../../src/api/client';
import { Ionicons } from '@expo/vector-icons';

interface JugadaDiaria {
  id?: number;
  jugadadia?: string;
  jugadanoche?: string;
  fecha?: string;
}

export default function ResultsScreen() {
  const [jugadas, setJugadas] = useState<JugadaDiaria[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  const load = useCallback(async () => {
    try {
      const resp = await api.get('/dplay/getJugadaDiaria', {
        params: { anno: new Date().getFullYear(), start: 0, limit: 100 },
      });
      const data = resp.data?.data ?? resp.data;
      if (Array.isArray(data)) setJugadas(data);
      else if (data?.items) setJugadas(data.items);
      else if (data) setJugadas([data]);
    } catch (e) { console.log(e); }
    setLoading(false);
    setRefreshing(false);
  }, []);

  useEffect(() => { load(); }, [load]);

  const fmt = (j?: string) => {
    if (!j) return '--:--';
    if (j.length === 4 && !j.includes('-')) return `${j.slice(0, 2)}-${j.slice(2)}`;
    return j;
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#0F0F23' }}>
      <View style={{ paddingHorizontal: 20, paddingTop: 16, paddingBottom: 8, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
        <Text style={{ color: '#fff', fontSize: 24, fontWeight: 'bold' }}>Resultados</Text>
        <TouchableOpacity onPress={load}><Ionicons name="refresh" size={24} color="#fff" /></TouchableOpacity>
      </View>

      {loading ? (
        <View style={{ flex: 1, justifyContent: 'center' }}><Text style={{ color: '#E94560', textAlign: 'center' }}>Cargando...</Text></View>
      ) : jugadas.length === 0 ? (
        <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
          <Ionicons name="trophy-outline" size={60} color="rgba(255,255,255,0.2)" />
          <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 16, marginTop: 16 }}>No hay resultados disponibles</Text>
        </View>
      ) : (
        <ScrollView
          showsVerticalScrollIndicator={false}
          refreshControl={<RefreshControl refreshing={refreshing} onRefresh={() => { setRefreshing(true); load(); }} tintColor="#E94560" />}
          contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 24 }}
        >
          {jugadas.map((j, i) => (
            <View
              key={j.id ?? i}
              style={{
                marginTop: 12, padding: 16, borderRadius: 16,
                backgroundColor: i === 0 ? 'rgba(233,69,96,0.1)' : 'rgba(255,255,255,0.06)',
                borderWidth: 1, borderColor: i === 0 ? 'rgba(233,69,96,0.3)' : 'rgba(255,255,255,0.08)',
              }}
            >
              <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
                {i === 0 ? (
                  <View style={{ backgroundColor: '#E94560', borderRadius: 8, paddingHorizontal: 8, paddingVertical: 2 }}>
                    <Text style={{ color: '#fff', fontSize: 10, fontWeight: '700' }}>ULTIMO</Text>
                  </View>
                ) : <View />}
                <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 13 }}>{j.fecha || ''}</Text>
              </View>
              <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                <View style={{ flex: 1, alignItems: 'center' }}>
                  <Text style={{ color: '#f97316', fontSize: 11, fontWeight: '700', marginBottom: 6 }}>DIA</Text>
                  <Text style={{ color: '#fff', fontSize: 30, fontWeight: 'bold', letterSpacing: 4 }}>{fmt(j.jugadadia)}</Text>
                </View>
                <View style={{ width: 1, height: 40, backgroundColor: 'rgba(255,255,255,0.1)', marginHorizontal: 20 }} />
                <View style={{ flex: 1, alignItems: 'center' }}>
                  <Text style={{ color: '#BB86FC', fontSize: 11, fontWeight: '700', marginBottom: 6 }}>NOCHE</Text>
                  <Text style={{ color: '#BB86FC', fontSize: 30, fontWeight: 'bold', letterSpacing: 4 }}>{fmt(j.jugadanoche)}</Text>
                </View>
              </View>
            </View>
          ))}
        </ScrollView>
      )}
    </View>
  );
}