// À charger juste après <script src="https://cdn.tailwindcss.com"></script>
// Les couleurs pointent vers les variables CSS de themes.css : changer de thème
// ne demande que de modifier data-theme / data-mode sur <html>.
const themeColor = (name) => `rgb(var(--${name}) / <alpha-value>)`;

tailwind.config = {
  darkMode: ['selector', '[data-mode="dark"]'],
  theme: {
    extend: {
      colors: {
        bg: themeColor('bg'),
        surface: themeColor('surface'),
        surface2: themeColor('surface-2'),
        fg: themeColor('fg'),
        muted: themeColor('muted'),
        line: themeColor('line'),
        primary: themeColor('primary'),
        onprimary: themeColor('on-primary'),
        like: themeColor('like'),
        star: themeColor('star'),
      },
      fontFamily: {
        sans: ['-apple-system', 'BlinkMacSystemFont', '"Segoe UI"', 'Roboto', 'Helvetica', 'Arial', 'sans-serif'],
        brand: ['"Grand Hotel"', 'cursive'],
      },
    },
  },
};
