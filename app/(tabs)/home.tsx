import { View, Text, TouchableOpacity, ScrollView, RefreshControl } from 'react-native';
import { router } from 'expo-router';
import { useEffect, useState, useCallback } from 'react';
import { useAuth } from '../../src/contexts/AuthContext';
import { api } from '../../src/api/client';
import { Ionicons } from '@expo/vector-icons';

interface JugadaDiaria {
  id?: number;
  jugadadia?: string;
  jugadanoche?: string;
  fecha?: string;
  mes?: string;
  anno?: number;
}

export default function HomeScreen() {
  const { user } = useAuth();
  const [jugadas, setJugadas] = useState<JugadaDiaria[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  const loadData = useCallback(async () => {
    try {
      const [annoResp, jugadasResp] = await Promise.all([
        api.get('/dplay/getAnnoActivo'),
        api.get('/dplay/getJugadaDiaria', {
          params: { anno: new Date().getFullYear() },
        }),
      ]);

      let anno = new Date().getFullYear();
      if (annoResp.data?.data?.anno) anno = annoResp.data.data.anno;
      else if (annoResp.data?.anno) anno = annoResp.data.anno;

      const jugadasResp2 = await api.get('/dplay/getJugadaDiaria', {
        params: { anno },
      });
      const data = jugadasResp2.data?.data ?? jugadasResp2.data;
      if (Array.isArray(data)) {
        setJugadas(data);
      } else if (data && typeof data === 'object') {
        setJugadas([data]);
      }
    } catch (e) {
      console.log('Error cargando home:', e);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const formatJugada = (j?: string) => {
    if (!j || j.length === 0) return '--:--';
    if (j.length === 4 && !j.includes('-')) return `${j.slice(0, 2)}-${j.slice(2)}`;
    return j;
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#0F0F23' }}>
      {/* Header */}
      <View style={{ paddingHorizontal: 20, paddingTop: 16, paddingBottom: 12 }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
          <View style={{ flexDirection: 'row', alignItems: 'center' }}>
            <Text style={{ color: '#fff', fontSize: 26, fontWeight: 'bold' }}>DPlay</Text>
            <View style={{
              marginLeft: 8, paddingHorizontal: 8, paddingVertical: 2,
              backgroundColor: 'rgba(34,197,94,0.15)', borderRadius: 8,
            }}>
              <Text style={{ color: '#22c55e', fontSize: 10, fontWeight: '700' }}>EN LINEA</Text>
            </View>
          </View>
          <TouchableOpacity onPress={() => router.push('/notifications')}>
            <Ionicons name="notifications-outline" size={24} color="#fff" />
          </TouchableOpacity>
        </View>
        <Text style={{ color: '#fff', fontSize: 22, fontWeight: 'bold', marginTop: 16 }}>
          Hola, {user?.nombreUsuario || 'Jugador'}!
        </Text>
        <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 14, marginTop: 2 }}>
          Juega y gana con DPlay
        </Text>
      </View>

      <ScrollView
        showsVerticalScrollIndicator={false}
        refreshControl={<RefreshControl refreshing={refreshing} onRefresh={() => { setRefreshing(true); loadData(); }} tintColor="#E94560" />}
        contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 24 }}
      >
        {/* Acciones rápidas */}
        <View style={{ flexDirection: 'row', gap: 12, marginTop: 8 }}>
          {[
            { icon: 'dice' as const, label: 'Jugar', color: '#E94560', route: '/(tabs)/bet' },
            { icon: 'trophy' as const, label: 'Resultados', color: '#533483', route: '/(tabs)/results' },
            { icon: 'ticket' as const, label: 'Tickets', color: '#0F3460', route: '/(tabs)/tickets' },
          ].map((item) => (
            <TouchableOpacity
              key={item.label}
              onPress={() => router.push(item.route as any)}
              style={{
                flex: 1, paddingVertical: 16, alignItems: 'center',
                backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: 16,
                borderWidth: 1, borderColor: 'rgba(255,255,255,0.08)',
              }}
            >
              <View style={{
                width: 48, height: 48, borderRadius: 14,
                backgroundColor: `${item.color}25`, alignItems: 'center', justifyContent: 'center',
              }}>
                <Ionicons name={item.icon} size={24} color={item.color} />
              </View>
              <Text style={{ color: '#fff', fontSize: 12, fontWeight: '600', marginTop: 8 }}>{item.label}</Text>
            </TouchableOpacity>
          ))}
        </View>

        {/* Resultados del día */}
        <View style={{ marginTop: 28 }}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
            <Text style={{ color: '#fff', fontSize: 18, fontWeight: 'bold' }}>Resultados del Dia</Text>
            <Text style={{ color: '#E94560', fontSize: 13, fontWeight: '600' }}>Ver todos</Text>
          </View>

          {loading ? (
            <View style={{ marginTop: 16 }}>
              {[1, 2, 3].map(i => (
                <View key={i} style={{ height: 90, backgroundColor: 'rgba(255,255,255,0.05)', borderRadius: 16, marginBottom: 12 }} />
              ))}
            </View>
          ) : jugadas.length === 0 ? (
            <View style={{ marginTop: 16, padding: 32, backgroundColor: 'rgba(255,255,255,0.05)', borderRadius: 16, alignItems: 'center' }}>
              <Ionicons name="hourglass-outline" size={40} color="rgba(255,255,255,0.3)" />
              <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 14, marginTop: 8 }}>
                Aun no hay resultados del dia
              </Text>
            </View>
          ) : (
            jugadas.map((j, i) => (
              <View
                key={j.id ?? i}
                style={{
                  marginTop: 12, padding: 16, borderRadius: 16,
                  backgroundColor: 'rgba(255,255,255,0.06)',
                  borderWidth: 1, borderColor: 'rgba(255,255,255,0.08)',
                }}
              >
                <View style={{ flexDirection: 'row', alignItems: 'center' }}>
                  <View style={{ flex: 1 }}>
                    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
                      <View style={{ backgroundColor: 'rgba(249,115,22,0.15)', borderRadius: 6, paddingHorizontal: 6, paddingVertical: 1 }}>
                        <Text style={{ color: '#f97316', fontSize: 10, fontWeight: '700' }}>DIA</Text>
                      </View>
                      <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 12 }}>{j.fecha || ''}</Text>
                    </View>
                    <Text style={{ color: '#fff', fontSize: 32, fontWeight: 'bold', letterSpacing: 4, marginTop: 8 }}>
                      {formatJugada(j.jugadadia)}
                    </Text>
                  </View>
                  <View style={{ width: 1, height: 50, backgroundColor: 'rgba(255,255,255,0.1)', marginHorizontal: 16 }} />
                  <View style={{ flex: 1, alignItems: 'flex-start' }}>
                    <View style={{ backgroundColor: 'rgba(187,134,252,0.15)', borderRadius: 6, paddingHorizontal: 6, paddingVertical: 1 }}>
                      <Text style={{ color: '#BB86FC', fontSize: 10, fontWeight: '700' }}>NOCHE</Text>
                    </View>
                    <Text style={{ color: '#BB86FC', fontSize: 32, fontWeight: 'bold', letterSpacing: 4, marginTop: 8 }}>
                      {formatJugada(j.jugadanoche)}
                    </Text>
                  </View>
                </View>
              </View>
            ))
          )}
        </View>

        {/* Banner */}
        <View
          style={{
            marginTop: 28, padding: 20, borderRadius: 20,
            backgroundColor: '#E94560',
          }}
        >
          <Text style={{ color: '#fff', fontSize: 20, fontWeight: 'bold' }}>Gana mas con DPlay</Text>
          <Text style={{ color: 'rgba(255,255,255,0.8)', fontSize: 13, marginTop: 4 }}>
            Realiza tus jugadas y gana grandes premios. Juega responsablemente.
          </Text>
          <TouchableOpacity
            onPress={() => router.push('/(tabs)/bet')}
            style={{
              marginTop: 12, backgroundColor: '#fff', paddingVertical: 10, paddingHorizontal: 24,
              borderRadius: 12, alignSelf: 'flex-start',
            }}
          >
            <Text style={{ color: '#E94560', fontWeight: 'bold' }}>Jugar Ahora</Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </View>
  );
}