import { View, Text } from 'react-native';

export default function NotFoundScreen() {
  return (
    <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#0F0F23' }}>
      <Text style={{ color: '#fff', fontSize: 20 }}>Pagina no encontrada</Text>
    </View>
  );
}