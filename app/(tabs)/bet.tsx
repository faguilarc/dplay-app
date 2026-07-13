import { View, Text, ScrollView, TouchableOpacity, TextInput, Alert, KeyboardAvoidingView, Platform } from 'react-native';
import { useState, useEffect } from 'react';
import { api } from '../../src/api/client';

type BetType = 'mini' | 'grande' | 'parlet';

const BET_TYPES: { id: BetType; label: string; desc: string }[] = [
  { id: 'mini', label: 'MINI', desc: '2 digitos' },
  { id: 'grande', label: 'GRANDE', desc: '4 digitos' },
  { id: 'parlet', label: 'PARLET', desc: 'Combinacion' },
];

export default function BetScreen() {
  const [betType, setBetType] = useState<BetType>('mini');
  const [selectedNumbers, setSelectedNumbers] = useState<string[]>([]);
  const [monto, setMonto] = useState('1');
  const [parletFijo, setParletFijo] = useState('');
  const [rango, setRango] = useState<{ mini: number; grande: number }>({ mini: 99, grande: 9999 });
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [montoDisp, setMontoDisp] = useState<number | null>(null);

  useEffect(() => {
    loadRango();
  }, []);

  const loadRango = async () => {
    setLoading(true);
    try {
      const resp = await api.post('/dplay/getRango', {});
      const data = resp.data?.data ?? resp.data;
      if (data) {
        setRango({ mini: data.mini ?? data.rangoMini ?? 99, grande: data.grande ?? data.rangoGrande ?? 9999 });
      }
    } catch (e) { /* usar defaults */ }
    setLoading(false);
  };

  const maxNumber = betType === 'mini' ? rango.mini : betType === 'grande' ? rango.grande : 99;
  const digitCount = betType === 'grande' ? 4 : 2;
  const displayCount = Math.min(maxNumber + 1, betType === 'grande' ? 100 : maxNumber + 1);

  const toggleNumber = (num: string) => {
    if (betType === 'parlet') return;
    setSelectedNumbers(prev =>
      prev.includes(num) ? prev.filter(n => n !== num) : [...prev, num]
    );
    setMontoDisp(null);
  };

  const checkMonto = async () => {
    if (selectedNumbers.length === 0 && betType !== 'parlet') return;
    setSubmitting(true);
    try {
      const resp = await api.post('/dplay/getMontoDisponible', {
        numeros: betType === 'parlet' ? parletFijo : selectedNumbers.join(','),
        tipo: betType,
      });
      const data = resp.data?.data ?? resp.data;
      setMontoDisp(data?.monto ?? data?.disponible ?? null);
    } catch (e) { setMontoDisp(null); }
    setSubmitting(false);
  };

  const hacerJugada = async () => {
    const nums = betType === 'parlet' ? parletFijo : selectedNumbers.join(',');
    if (!nums || (!nums && betType !== 'parlet')) {
      Alert.alert('Error', 'Selecciona al menos un numero');
      return;
    }
    if (!parseFloat(monto) || parseFloat(monto) <= 0) {
      Alert.alert('Error', 'Ingresa un monto valido');
      return;
    }

    setSubmitting(true);
    try {
      await api.post('/dplay/insertarJugada', {
        numeros: nums,
        tipo: betType,
        monto: parseFloat(monto),
        session: { rolsession: 0, usession: '', psession: '' },
      });

      const ticketResp = await api.post('/dplay/getTicket', {
        numeros: nums, tipo: betType, monto: parseFloat(monto),
      });
      const ticketNum = ticketResp.data?.data?.numeroticket ?? ticketResp.data?.data?.ticket ?? 'N/A';

      Alert.alert(
        'Jugada Realizada!',
        `Ticket: ${ticketNum}\n${nums} - ${betType.toUpperCase()}\nMonto: $${monto}`,
        [{ text: 'Nueva Jugada', onPress: () => { setSelectedNumbers([]); setMonto('1'); setMontoDisp(null); } }]
      );
    } catch (e: any) {
      Alert.alert('Error', e.response?.data?.message || 'Error al realizar la jugada');
    }
    setSubmitting(false);
  };

  const quickMontos = ['1', '5', '10', '20'];

  if (loading) {
    return <View style={{ flex: 1, backgroundColor: '#0F0F23', justifyContent: 'center', alignItems: 'center' }}>
      <Text style={{ color: '#E94560' }}>Cargando...</Text>
    </View>;
  }

  return (
    <KeyboardAvoidingView style={{ flex: 1, backgroundColor: '#0F0F23' }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
      {/* Header */}
      <View style={{ paddingHorizontal: 20, paddingTop: 16, paddingBottom: 8 }}>
        <Text style={{ color: '#fff', fontSize: 24, fontWeight: 'bold' }}>Hacer Jugada</Text>
      </View>

      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 24 }}>
        {/* Tipo de jugada */}
        <View style={{ flexDirection: 'row', gap: 8 }}>
          {BET_TYPES.map(t => {
            const active = t.id === betType;
            return (
              <TouchableOpacity
                key={t.id}
                onPress={() => { setBetType(t.id); setSelectedNumbers([]); setMontoDisp(null); }}
                style={{
                  flex: 1, paddingVertical: 14, alignItems: 'center', borderRadius: 14,
                  backgroundColor: active ? '#E94560' : 'rgba(255,255,255,0.06)',
                  borderWidth: active ? 0 : 1, borderColor: 'rgba(255,255,255,0.08)',
                }}
              >
                <Text style={{ color: active ? '#fff' : 'rgba(255,255,255,0.5)', fontSize: 16, fontWeight: 'bold' }}>{t.label}</Text>
                <Text style={{ color: active ? 'rgba(255,255,255,0.8)' : 'rgba(255,255,255,0.3)', fontSize: 11, marginTop: 2 }}>{t.desc}</Text>
              </TouchableOpacity>
            );
          })}
        </View>

        {/* Input Parlet */}
        {betType === 'parlet' && (
          <View style={{
            marginTop: 24, backgroundColor: 'rgba(255,255,255,0.08)', borderRadius: 16,
            borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)', paddingHorizontal: 16,
          }}>
            <TextInput
              value={parletFijo}
              onChangeText={setParletFijo}
              placeholder="Fijo (2 digitos)"
              placeholderTextColor="rgba(255,255,255,0.3)"
              style={{ color: '#fff', fontSize: 28, letterSpacing: 6, paddingVertical: 14, textAlign: 'center' }}
              keyboardType="numeric"
              maxLength={2}
            />
          </View>
        )}

        {/* Grid de números */}
        {betType !== 'parlet' && (
          <View style={{ marginTop: 24 }}>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 6 }}>
              {Array.from({ length: displayCount }, (_, i) => {
                const num = i.toString().padStart(digitCount, '0');
                const selected = selectedNumbers.includes(num);
                return (
                  <TouchableOpacity
                    key={num}
                    onPress={() => toggleNumber(num)}
                    style={{
                      width: '18%', aspectRatio: 1.3, borderRadius: 12,
                      backgroundColor: selected ? '#E94560' : 'rgba(255,255,255,0.06)',
                      borderWidth: 1, borderColor: selected ? '#E94560' : 'rgba(255,255,255,0.08)',
                      alignItems: 'center', justifyContent: 'center',
                    }}
                  >
                    <Text style={{
                      color: selected ? '#fff' : 'rgba(255,255,255,0.7)',
                      fontSize: displayCount <= 100 ? 20 : 16,
                      fontWeight: selected ? 'bold' : '600', letterSpacing: 2,
                    }}>
                      {num}
                    </Text>
                  </TouchableOpacity>
                );
              })}
            </View>
          </View>
        )}

        {/* Monto disponible */}
        {montoDisp !== null && (
          <View style={{
            marginTop: 20, padding: 16, borderRadius: 16,
            backgroundColor: 'rgba(34,197,94,0.1)', borderWidth: 1, borderColor: 'rgba(34,197,94,0.3)',
            flexDirection: 'row', justifyContent: 'space-between',
          }}>
            <Text style={{ color: 'rgba(255,255,255,0.7)' }}>Monto Disponible</Text>
            <Text style={{ color: '#22c55e', fontSize: 18, fontWeight: 'bold' }}>${montoDisp?.toFixed(2)}</Text>
          </View>
        )}

        {/* Monto a apostar */}
        <Text style={{ color: 'rgba(255,255,255,0.5)', fontSize: 13, marginTop: 24 }}>Monto a apostar</Text>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 8 }}>
          {quickMontos.map(v => (
            <TouchableOpacity
              key={v}
              onPress={() => setMonto(v)}
              style={{
                width: 50, height: 44, borderRadius: 10, alignItems: 'center', justifyContent: 'center',
                backgroundColor: 'rgba(255,255,255,0.08)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)',
              }}
            >
              <Text style={{ color: '#fff', fontWeight: 'bold' }}>${v}</Text>
            </TouchableOpacity>
          ))}
          <View style={{
            flex: 1, height: 44, borderRadius: 10, backgroundColor: 'rgba(255,255,255,0.08)',
            borderWidth: 1, borderColor: 'rgba(255,255,255,0.1)', justifyContent: 'center', paddingHorizontal: 12,
          }}>
            <TextInput
              value={monto}
              onChangeText={setMonto}
              keyboardType="numeric"
              style={{ color: '#fff', fontSize: 18, fontWeight: 'bold', textAlign: 'center' }}
            />
          </View>
        </View>

        {/* Números seleccionados */}
        {selectedNumbers.length > 0 && (
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginTop: 16, padding: 12, backgroundColor: 'rgba(255,255,255,0.06)', borderRadius: 12 }}>
            {selectedNumbers.map(n => (
              <View key={n} style={{ backgroundColor: 'rgba(233,69,96,0.2)', borderRadius: 8, paddingHorizontal: 10, paddingVertical: 4 }}>
                <Text style={{ color: '#E94560', fontWeight: 'bold' }}>{n}</Text>
              </View>
            ))}
          </View>
        )}

        {/* Botones */}
        <View style={{ flexDirection: 'row', gap: 12, marginTop: 20 }}>
          <TouchableOpacity
            onPress={checkMonto}
            disabled={submitting}
            style={{
              flex: 1, paddingVertical: 16, borderRadius: 14, alignItems: 'center',
              borderWidth: 1, borderColor: 'rgba(255,255,255,0.24)',
            }}
          >
            <Text style={{ color: '#fff' }}>Consultar</Text>
          </TouchableOpacity>
          <TouchableOpacity
            onPress={hacerJugada}
            disabled={submitting}
            style={{
              flex: 2, paddingVertical: 16, borderRadius: 14, alignItems: 'center', backgroundColor: '#E94560',
            }}
          >
            <Text style={{ color: '#fff', fontSize: 16, fontWeight: 'bold' }}>
              {submitting ? 'Procesando...' : 'Jugar'}
            </Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}