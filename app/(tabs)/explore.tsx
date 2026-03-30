import {
  View,
  Text,
  ScrollView,
  TouchableOpacity,
  StyleSheet,
} from 'react-native';
import { useState } from 'react';
import { Colors } from '@/constants/Colors';
import { useProjectStore } from '@/store/projectStore';
import { CommunityApps } from '@/constants/CommunityApps';

export default function ExploreScreen() {
  const [activeTab, setActiveTab] = useState<'trending' | 'new'>('trending');
  const { addProject } = useProjectStore();

  const apps = activeTab === 'trending'
    ? [...CommunityApps].sort((a, b) => b.likes - a.likes)
    : [...CommunityApps].sort((a, b) => b.createdAt - a.createdAt);

  function handleRemix(app: typeof CommunityApps[0]) {
    // Future: open build screen with app's prompt pre-filled
  }

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>Explore</Text>
        <Text style={styles.subtitle}>Discover and remix community apps</Text>

        <View style={styles.tabs}>
          {(['trending', 'new'] as const).map((tab) => (
            <TouchableOpacity
              key={tab}
              style={[styles.tab, activeTab === tab && styles.tabActive]}
              onPress={() => setActiveTab(tab)}
            >
              <Text style={[styles.tabText, activeTab === tab && styles.tabTextActive]}>
                {tab.charAt(0).toUpperCase() + tab.slice(1)}
              </Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      <ScrollView contentContainerStyle={styles.grid}>
        {apps.map((app) => (
          <View key={app.id} style={styles.card}>
            <View style={styles.cardPreview}>
              <Text style={styles.cardEmoji}>{app.emoji}</Text>
            </View>
            <View style={styles.cardBody}>
              <Text style={styles.cardName}>{app.name}</Text>
              <Text style={styles.cardDesc} numberOfLines={2}>{app.description}</Text>
              <View style={styles.cardFooter}>
                <Text style={styles.cardMeta}>by {app.author} · {app.likes} likes</Text>
                <TouchableOpacity
                  style={styles.remixBtn}
                  onPress={() => handleRemix(app)}
                >
                  <Text style={styles.remixBtnText}>Remix</Text>
                </TouchableOpacity>
              </View>
            </View>
          </View>
        ))}
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.dark.background,
  },
  header: {
    paddingTop: 64,
    paddingBottom: 0,
    paddingHorizontal: 20,
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border,
  },
  title: {
    fontSize: 28,
    fontWeight: '800',
    color: Colors.dark.text,
  },
  subtitle: {
    fontSize: 14,
    color: Colors.dark.textMuted,
    marginTop: 4,
    marginBottom: 16,
  },
  tabs: {
    flexDirection: 'row',
    gap: 4,
    marginBottom: -1,
  },
  tab: {
    paddingHorizontal: 16,
    paddingVertical: 10,
    borderBottomWidth: 2,
    borderBottomColor: 'transparent',
  },
  tabActive: {
    borderBottomColor: Colors.dark.tint,
  },
  tabText: {
    color: Colors.dark.textMuted,
    fontSize: 15,
    fontWeight: '600',
  },
  tabTextActive: {
    color: Colors.dark.tint,
  },
  grid: {
    padding: 20,
    gap: 16,
  },
  card: {
    backgroundColor: Colors.dark.card,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: Colors.dark.border,
    overflow: 'hidden',
  },
  cardPreview: {
    height: 120,
    backgroundColor: Colors.dark.border,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cardEmoji: {
    fontSize: 56,
  },
  cardBody: {
    padding: 16,
  },
  cardName: {
    color: Colors.dark.text,
    fontSize: 16,
    fontWeight: '700',
  },
  cardDesc: {
    color: Colors.dark.textMuted,
    fontSize: 13,
    lineHeight: 18,
    marginTop: 4,
  },
  cardFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: 12,
  },
  cardMeta: {
    color: Colors.dark.textMuted,
    fontSize: 12,
  },
  remixBtn: {
    backgroundColor: Colors.dark.tint + '22',
    paddingHorizontal: 14,
    paddingVertical: 6,
    borderRadius: 8,
  },
  remixBtnText: {
    color: Colors.dark.tint,
    fontSize: 13,
    fontWeight: '700',
  },
});
