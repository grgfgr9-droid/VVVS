import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  base: './',  // Ceci est important pour FiveM
  build: {
    outDir: 'dist'
  }
})