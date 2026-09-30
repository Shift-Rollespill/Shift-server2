module.exports = {
  content: ['./index.html', './src/**/*.{ts,html}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'system-ui', 'Segoe UI', 'Arial', 'sans-serif'],
      },
      colors: {
        panel: '#111317',
        surface: '#181b20',
        line: 'rgba(238, 240, 242, 0.14)',
      },
    },
  },
  plugins: [],
};
