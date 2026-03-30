import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  ScrollView,
  StyleSheet,
  KeyboardAvoidingView,
  Platform,
  ActivityIndicator,
} from 'react-native';
import { useState } from 'react';
import { router } from 'expo-router';
import { LinearGradient } from 'expo-linear-gradient';
import { Ionicons } from '@expo/vector-icons';
import { Colors } from '@/constants/Colors';
import { IdeaTemplates } from '@/constants/IdeaTemplates';
import { useProjectStore } from '@/store/projectStore';
import { generateApp } from '@/lib/ai';

export default function BuildScreen() {
  const [prompt, setPrompt] = useState('');
  const [isGenerating, setIsGenerating] = useState(false);
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null);
  const { addProject } = useProjectStore();

  const categories = Object.keys(IdeaTemplates);

  async function handleGenerate() {
    if (!prompt.trim() || isGenerating) return;
    setIsGenerating(true);
    try {
      const project = await generateApp(prompt.trim());
      addProject(project);
      router.push(`/preview/${project.id}`);
    } catch (e) {
      console.error(e);
    } finally {
      setIsGenerating(false);
    }
  }

  function handleTemplate(idea: string) {
    setPrompt(idea);
  }

  return (
    <KeyboardAvoidingView
      style={styles.container}
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
    >
      <ScrollView
        style={styles.scroll}
        contentContainerStyle={styles.scrollContent}
        keyboardShouldPersistTaps="handled"
      >
        {/* Header */}
        <LinearGradient
          colors={['#1a0533', '#0A0A0F']}
          style={styles.header}
        >
          <Text style={styles.logo}>VidCoder</Text>
          <Text style={styles.tagline}>Describe your app. We'll build it.</Text>
        </LinearGradient>

        {/* Prompt Input */}
        <View style={styles.inputSection}>
          <View style={styles.inputWrapper}>
            <TextInput
              style={styles.input}
              value={prompt}
              onChangeText={setPrompt}
              placeholder="Describe the app you want to build..."
              placeholderTextColor={Colors.dark.textMuted}
              multiline
              numberOfLines={4}
              maxLength={1000}
              returnKeyType="done"
            />
            <View style={styles.inputFooter}>
              <Text style={styles.charCount}>{prompt.length}/1000</Text>
              <TouchableOpacity
                style={[styles.generateBtn, (!prompt.trim() || isGenerating) && styles.generateBtnDisabled]}
                onPress={handleGenerate}
                disabled={!prompt.trim() || isGenerating}
              >
                {isGenerating ? (
                  <ActivityIndicator color="#fff" size="small" />
                ) : (
                  <>
                    <Ionicons name="flash" size={18} color="#fff" />
                    <Text style={styles.generateBtnText}>Build App</Text>
                  </>
                )}
              </TouchableOpacity>
            </View>
          </View>
        </View>

        {/* Idea Starters */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Need inspiration?</Text>

          {/* Category Filter */}
          <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.categoryScroll}>
            {categories.map((cat) => (
              <TouchableOpacity
                key={cat}
                style={[styles.categoryChip, selectedCategory === cat && styles.categoryChipActive]}
                onPress={() => setSelectedCategory(selectedCategory === cat ? null : cat)}
              >
                <Text style={[styles.categoryChipText, selectedCategory === cat && styles.categoryChipTextActive]}>
                  {cat}
                </Text>
              </TouchableOpacity>
            ))}
          </ScrollView>

          {/* Templates */}
          <View style={styles.templateGrid}>
            {(selectedCategory ? IdeaTemplates[selectedCategory] : Object.values(IdeaTemplates).flat().slice(0, 6)).map(
              (template) => (
                <TouchableOpacity
                  key={template.title}
                  style={styles.templateCard}
                  onPress={() => handleTemplate(template.prompt)}
                >
                  <Text style={styles.templateEmoji}>{template.emoji}</Text>
                  <Text style={styles.templateTitle}>{template.title}</Text>
                  <Text style={styles.templateDesc} numberOfLines={2}>
                    {template.description}
                  </Text>
                </TouchableOpacity>
              )
            )}
          </View>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.dark.background,
  },
  scroll: { flex: 1 },
  scrollContent: { paddingBottom: 40 },

  header: {
    paddingTop: 64,
    paddingBottom: 32,
    paddingHorizontal: 20,
  },
  logo: {
    fontSize: 32,
    fontWeight: '800',
    color: '#fff',
    letterSpacing: -0.5,
  },
  tagline: {
    fontSize: 16,
    color: Colors.dark.textMuted,
    marginTop: 4,
  },

  inputSection: {
    paddingHorizontal: 20,
    marginTop: -8,
  },
  inputWrapper: {
    backgroundColor: Colors.dark.card,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: Colors.dark.border,
    overflow: 'hidden',
  },
  input: {
    color: Colors.dark.text,
    fontSize: 16,
    padding: 16,
    minHeight: 100,
    textAlignVertical: 'top',
  },
  inputFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingBottom: 12,
  },
  charCount: {
    color: Colors.dark.textMuted,
    fontSize: 12,
  },
  generateBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: Colors.dark.tint,
    paddingHorizontal: 20,
    paddingVertical: 10,
    borderRadius: 12,
  },
  generateBtnDisabled: {
    opacity: 0.4,
  },
  generateBtnText: {
    color: '#fff',
    fontWeight: '700',
    fontSize: 15,
  },

  section: {
    marginTop: 32,
    paddingHorizontal: 20,
  },
  sectionTitle: {
    color: Colors.dark.text,
    fontSize: 18,
    fontWeight: '700',
    marginBottom: 12,
  },

  categoryScroll: {
    marginBottom: 16,
  },
  categoryChip: {
    paddingHorizontal: 16,
    paddingVertical: 8,
    borderRadius: 20,
    backgroundColor: Colors.dark.card,
    borderWidth: 1,
    borderColor: Colors.dark.border,
    marginRight: 8,
  },
  categoryChipActive: {
    backgroundColor: Colors.dark.tint,
    borderColor: Colors.dark.tint,
  },
  categoryChipText: {
    color: Colors.dark.textMuted,
    fontSize: 13,
    fontWeight: '600',
  },
  categoryChipTextActive: {
    color: '#fff',
  },

  templateGrid: {
    gap: 12,
  },
  templateCard: {
    backgroundColor: Colors.dark.card,
    borderRadius: 14,
    borderWidth: 1,
    borderColor: Colors.dark.border,
    padding: 16,
  },
  templateEmoji: {
    fontSize: 28,
    marginBottom: 8,
  },
  templateTitle: {
    color: Colors.dark.text,
    fontSize: 15,
    fontWeight: '700',
    marginBottom: 4,
  },
  templateDesc: {
    color: Colors.dark.textMuted,
    fontSize: 13,
    lineHeight: 18,
  },
});
