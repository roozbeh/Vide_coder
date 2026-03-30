import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  ScrollView,
  ActivityIndicator,
  Share,
  Alert,
} from 'react-native';
import { useLocalSearchParams, router } from 'expo-router';
import { useState } from 'react';
import { Ionicons } from '@expo/vector-icons';
import * as Clipboard from 'expo-clipboard';
import { Colors } from '@/constants/Colors';
import { useProjectStore } from '@/store/projectStore';
import { iterateOnApp } from '@/lib/ai';
import { CodeBlock } from '@/components/CodeBlock';
import { ChatInput } from '@/components/ChatInput';

type Tab = 'preview' | 'code' | 'chat';

export default function PreviewScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { projects, updateProject } = useProjectStore();
  const project = projects.find((p) => p.id === id);

  const [activeTab, setActiveTab] = useState<Tab>('preview');
  const [isIterating, setIsIterating] = useState(false);

  if (!project) {
    return (
      <View style={styles.notFound}>
        <Text style={styles.notFoundText}>Project not found</Text>
        <TouchableOpacity onPress={() => router.back()}>
          <Text style={styles.backLink}>Go back</Text>
        </TouchableOpacity>
      </View>
    );
  }

  async function handleIterate(message: string) {
    if (!project || isIterating) return;
    setIsIterating(true);
    try {
      const updatedCode = await iterateOnApp(project.code, message);
      updateProject(project.id, {
        code: updatedCode,
        updatedAt: Date.now(),
        chat: [...(project.chat ?? []), { role: 'user', content: message }, { role: 'assistant', content: 'Updated the app based on your request.' }],
      });
    } catch (e) {
      Alert.alert('Error', 'Failed to update the app. Please try again.');
    } finally {
      setIsIterating(false);
    }
  }

  async function handleShare() {
    await Share.share({ message: `Check out this app I built with VidCoder!\n\n${project!.name}` });
  }

  async function handleCopyCode() {
    await Clipboard.setStringAsync(project!.code);
    Alert.alert('Copied!', 'Source code copied to clipboard.');
  }

  return (
    <View style={styles.container}>
      {/* Top Bar */}
      <View style={styles.topBar}>
        <TouchableOpacity style={styles.backBtn} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={22} color={Colors.dark.text} />
        </TouchableOpacity>
        <Text style={styles.projectName} numberOfLines={1}>{project.name}</Text>
        <TouchableOpacity style={styles.shareBtn} onPress={handleShare}>
          <Ionicons name="share-outline" size={22} color={Colors.dark.text} />
        </TouchableOpacity>
      </View>

      {/* Tab Bar */}
      <View style={styles.tabBar}>
        {(['preview', 'code', 'chat'] as Tab[]).map((tab) => (
          <TouchableOpacity
            key={tab}
            style={[styles.tabItem, activeTab === tab && styles.tabItemActive]}
            onPress={() => setActiveTab(tab)}
          >
            <Ionicons
              name={tab === 'preview' ? 'phone-portrait-outline' : tab === 'code' ? 'code-slash-outline' : 'chatbubble-outline'}
              size={16}
              color={activeTab === tab ? Colors.dark.tint : Colors.dark.textMuted}
            />
            <Text style={[styles.tabLabel, activeTab === tab && styles.tabLabelActive]}>
              {tab.charAt(0).toUpperCase() + tab.slice(1)}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      {/* Content */}
      {activeTab === 'preview' && (
        <View style={styles.previewContainer}>
          <View style={styles.phoneMockup}>
            <Text style={styles.mockupPlaceholder}>📱</Text>
            <Text style={styles.mockupText}>Live preview coming soon</Text>
            <Text style={styles.mockupSubtext}>Expo Snack integration in next release</Text>
          </View>
        </View>
      )}

      {activeTab === 'code' && (
        <View style={styles.codeContainer}>
          <View style={styles.codeHeader}>
            <Text style={styles.codeFilename}>App.tsx</Text>
            <TouchableOpacity style={styles.copyBtn} onPress={handleCopyCode}>
              <Ionicons name="copy-outline" size={16} color={Colors.dark.tint} />
              <Text style={styles.copyBtnText}>Copy</Text>
            </TouchableOpacity>
          </View>
          <ScrollView style={styles.codeScroll}>
            <CodeBlock code={project.code} />
          </ScrollView>
        </View>
      )}

      {activeTab === 'chat' && (
        <View style={styles.chatContainer}>
          <ScrollView style={styles.chatMessages} contentContainerStyle={{ padding: 16, gap: 12 }}>
            <View style={styles.systemMsg}>
              <Text style={styles.systemMsgText}>
                App generated! Describe what you want to change and I'll update it for you.
              </Text>
            </View>
            {(project.chat ?? []).map((msg, i) => (
              <View key={i} style={[styles.chatMsg, msg.role === 'user' ? styles.userMsg : styles.assistantMsg]}>
                <Text style={styles.chatMsgText}>{msg.content}</Text>
              </View>
            ))}
            {isIterating && (
              <View style={styles.assistantMsg}>
                <ActivityIndicator size="small" color={Colors.dark.tint} />
              </View>
            )}
          </ScrollView>
          <ChatInput onSend={handleIterate} disabled={isIterating} />
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: Colors.dark.background },
  notFound: { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: Colors.dark.background },
  notFoundText: { color: Colors.dark.text, fontSize: 18 },
  backLink: { color: Colors.dark.tint, marginTop: 12, fontSize: 15 },

  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingTop: 56,
    paddingHorizontal: 16,
    paddingBottom: 12,
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border,
  },
  backBtn: { padding: 4 },
  projectName: {
    flex: 1,
    color: Colors.dark.text,
    fontSize: 17,
    fontWeight: '700',
    textAlign: 'center',
  },
  shareBtn: { padding: 4 },

  tabBar: {
    flexDirection: 'row',
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border,
  },
  tabItem: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    paddingVertical: 12,
    borderBottomWidth: 2,
    borderBottomColor: 'transparent',
  },
  tabItemActive: { borderBottomColor: Colors.dark.tint },
  tabLabel: { color: Colors.dark.textMuted, fontSize: 13, fontWeight: '600' },
  tabLabelActive: { color: Colors.dark.tint },

  previewContainer: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 },
  phoneMockup: {
    width: 220,
    height: 400,
    borderRadius: 32,
    borderWidth: 2,
    borderColor: Colors.dark.border,
    backgroundColor: Colors.dark.card,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  mockupPlaceholder: { fontSize: 48 },
  mockupText: { color: Colors.dark.text, fontWeight: '600', fontSize: 15 },
  mockupSubtext: { color: Colors.dark.textMuted, fontSize: 12, textAlign: 'center', paddingHorizontal: 20 },

  codeContainer: { flex: 1 },
  codeHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 12,
    backgroundColor: Colors.dark.card,
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border,
  },
  codeFilename: { color: Colors.dark.textMuted, fontSize: 13, fontFamily: 'SpaceMono' },
  copyBtn: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  copyBtnText: { color: Colors.dark.tint, fontSize: 13, fontWeight: '600' },
  codeScroll: { flex: 1 },

  chatContainer: { flex: 1 },
  chatMessages: { flex: 1 },
  systemMsg: {
    backgroundColor: Colors.dark.card,
    borderRadius: 12,
    padding: 12,
    borderWidth: 1,
    borderColor: Colors.dark.border,
  },
  systemMsgText: { color: Colors.dark.textMuted, fontSize: 13, lineHeight: 18 },
  chatMsg: {
    maxWidth: '80%',
    borderRadius: 16,
    padding: 12,
  },
  userMsg: {
    alignSelf: 'flex-end',
    backgroundColor: Colors.dark.tint,
  },
  assistantMsg: {
    alignSelf: 'flex-start',
    backgroundColor: Colors.dark.card,
    borderWidth: 1,
    borderColor: Colors.dark.border,
  },
  chatMsgText: { color: '#fff', fontSize: 14, lineHeight: 20 },
});
