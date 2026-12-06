import { router } from "expo-router";
import { ShieldCheck } from "lucide-react-native";
import { Pressable, SafeAreaView, StyleSheet, Text, View } from "react-native";

export function ProductionFeatureUnavailable({ title }: { title: string }) {
  return (
    <SafeAreaView style={styles.safe}>
      <View style={styles.card}>
        <ShieldCheck color="#087a4a" size={36} />
        <Text style={styles.title}>{title} is unavailable</Text>
        <Text style={styles.body}>
          This feature is not included in the current production release.
        </Text>
        <Pressable accessibilityRole="button" onPress={() => router.replace("/discover")} style={styles.button}>
          <Text style={styles.buttonText}>Back to Discover</Text>
        </Pressable>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: "#ffffff", alignItems: "center", justifyContent: "center", padding: 24 },
  card: { width: "100%", maxWidth: 460, alignItems: "center", borderWidth: 1, borderColor: "#e2e8e5", borderRadius: 24, padding: 28 },
  title: { marginTop: 16, color: "#111827", fontSize: 24, fontWeight: "800", textAlign: "center" },
  body: { marginTop: 10, color: "#667085", fontSize: 15, lineHeight: 22, textAlign: "center" },
  button: { marginTop: 22, minHeight: 46, borderRadius: 23, backgroundColor: "#087a4a", paddingHorizontal: 20, alignItems: "center", justifyContent: "center" },
  buttonText: { color: "#ffffff", fontSize: 14, fontWeight: "800" },
});
