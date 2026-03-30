import {
  View,
  Text,
  ScrollView,
  TouchableOpacity,
  StyleSheet,
  Switch,
} from 'react-native';
import { useState } from 'react';
import { Ionicons } from '@expo/vector-icons';
import { Colors } from '@/constants/Colors';

type SettingRowProps = {
  icon: string;
  label: string;
  value?: string;
  toggle?: boolean;
  toggleValue?: boolean;
  onToggle?: (v: boolean) => void;
  onPress?: () => void;
  danger?: boolean;
};

function SettingRow({ icon, label, value, toggle, toggleValue, onToggle, onPress, danger }: SettingRowProps) {
  return (
    <TouchableOpacity
      style={styles.row}
      onPress={onPress}
      disabled={toggle && !onPress}
    >
      <View style={styles.rowLeft}>
        <Ionicons name={icon as any} size={20} color={danger ? Colors.dark.danger : Colors.dark.tint} />
        <Text style={[styles.rowLabel, danger && { color: Colors.dark.danger }]}>{label}</Text>
      </View>
      {toggle ? (
        <Switch
          value={toggleValue}
          onValueChange={onToggle}
          trackColor={{ false: Colors.dark.border, true: Colors.dark.tint }}
          thumbColor="#fff"
        />
      ) : value ? (
        <Text style={styles.rowValue}>{value}</Text>
      ) : (
        <Ionicons name="chevron-forward" size={16} color={Colors.dark.textMuted} />
      )}
    </TouchableOpacity>
  );
}

export default function SettingsScreen() {
  const [securityScan, setSecurityScan] = useState(true);
  const [iterativeMode, setIterativeMode] = useState(true);

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>Settings</Text>
      </View>

      <ScrollView contentContainerStyle={styles.content}>
        {/* Account */}
        <Text style={styles.sectionLabel}>ACCOUNT</Text>
        <View style={styles.group}>
          <SettingRow icon="person-circle-outline" label="Sign In / Sign Up" onPress={() => {}} />
          <SettingRow icon="card-outline" label="Plan" value="Free" onPress={() => {}} />
          <SettingRow icon="flash-outline" label="Credits" value="0" onPress={() => {}} />
        </View>

        {/* AI Settings */}
        <Text style={styles.sectionLabel}>AI SETTINGS</Text>
        <View style={styles.group}>
          <SettingRow icon="key-outline" label="API Key" value="Not set" onPress={() => {}} />
          <SettingRow
            icon="shield-checkmark-outline"
            label="Security Scan Before Export"
            toggle
            toggleValue={securityScan}
            onToggle={setSecurityScan}
          />
          <SettingRow
            icon="chatbubbles-outline"
            label="Iterative Chat Mode"
            toggle
            toggleValue={iterativeMode}
            onToggle={setIterativeMode}
          />
        </View>

        {/* About */}
        <Text style={styles.sectionLabel}>ABOUT</Text>
        <View style={styles.group}>
          <SettingRow icon="information-circle-outline" label="Version" value="1.0.0" />
          <SettingRow icon="document-text-outline" label="Privacy Policy" onPress={() => {}} />
          <SettingRow icon="shield-outline" label="Terms of Service" onPress={() => {}} />
          <SettingRow icon="star-outline" label="Rate the App" onPress={() => {}} />
        </View>

        {/* Danger Zone */}
        <Text style={styles.sectionLabel}>DANGER ZONE</Text>
        <View style={styles.group}>
          <SettingRow icon="trash-outline" label="Delete All Projects" onPress={() => {}} danger />
        </View>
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
    paddingBottom: 20,
    paddingHorizontal: 20,
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border,
  },
  title: {
    fontSize: 28,
    fontWeight: '800',
    color: Colors.dark.text,
  },
  content: {
    padding: 20,
    gap: 8,
  },
  sectionLabel: {
    fontSize: 11,
    fontWeight: '700',
    color: Colors.dark.textMuted,
    letterSpacing: 1,
    marginTop: 16,
    marginBottom: 4,
  },
  group: {
    backgroundColor: Colors.dark.card,
    borderRadius: 14,
    borderWidth: 1,
    borderColor: Colors.dark.border,
    overflow: 'hidden',
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    padding: 16,
    borderBottomWidth: 1,
    borderBottomColor: Colors.dark.border + '66',
  },
  rowLeft: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  rowLabel: {
    color: Colors.dark.text,
    fontSize: 15,
  },
  rowValue: {
    color: Colors.dark.textMuted,
    fontSize: 14,
  },
});
