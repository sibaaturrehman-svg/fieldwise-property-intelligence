import { defineConfig, loadEnv } from "vite";
import react from "@vitejs/plugin-react";
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), "VITE_");
  const serverMode = (process.env.VITE_WORKSPACE_MODE ?? env.VITE_WORKSPACE_MODE) === "server";
  return { plugins: [react()], server: serverMode ? { proxy: { "/api": { target: "http://127.0.0.1:8000", changeOrigin: false } } } : undefined };
});
