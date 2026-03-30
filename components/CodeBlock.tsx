import { ScrollView, Text, StyleSheet } from 'react-native';
import { Colors } from '@/constants/Colors';

type Props = { code: string };

export function CodeBlock({ code }: Props) {
  return (
    <ScrollView horizontal style={styles.container} contentContainerStyle={styles.content}>
      <Text style={styles.code} selectable>
        {code}
      </Text>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#0D0D14',
  },
  content: {
    padding: 16,
  },
  code: {
    fontFamily: 'SpaceMono',
    fontSize: 12,
    lineHeight: 20,
    color: '#A9B1D6',
  },
});
