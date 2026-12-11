// Préférences (thème, mode, langue) persistées + traductions FR/EN.
// Reproduit le comportement attendu de l'app : le choix de l'utilisateur est mémorisé.
window.SpotShare = window.SpotShare || {};

SpotShare.THEMES = {
  sunset: { fr: 'Sunset',  en: 'Sunset',  hint: { fr: 'Dégradé orange-rose, bleu d\'action', en: 'Orange-pink gradient, blue actions' }, swatch: ['#f09433', '#dc2743', '#0095f6'] },
  vinyl:  { fr: 'Vinyl',   en: 'Vinyl',   hint: { fr: 'Vert vif sur noir profond', en: 'Bright green on deep black' }, swatch: ['#1ed760', '#121212', '#ffffff'] },
  ghost:  { fr: 'Ghost',   en: 'Ghost',   hint: { fr: 'Jaune électrique contrasté', en: 'High-contrast electric yellow' }, swatch: ['#fffc00', '#000000', '#ff9f00'] },
  ocean:  { fr: 'Ocean',   en: 'Ocean',   hint: { fr: 'Bleu ciel apaisant', en: 'Calm sky blue' }, swatch: ['#1d9bf0', '#15202b', '#6ad8ff'] },
  grape:  { fr: 'Grape',   en: 'Grape',   hint: { fr: 'Violet et rose', en: 'Purple and pink' }, swatch: ['#8b5cf6', '#d946ef', '#f472b6'] },
};

SpotShare.STORAGE_KEY = 'spotshare.prefs';
SpotShare.DEFAULT_PREFS = { theme: 'sunset', mode: 'system', lang: 'fr' };
const { STORAGE_KEY, DEFAULT_PREFS } = SpotShare; // eslint-disable-line

SpotShare.prefs = {
  get() {
    try { return { ...DEFAULT_PREFS, ...JSON.parse(localStorage.getItem(STORAGE_KEY) || '{}') }; }
    catch { return { ...DEFAULT_PREFS }; }
  },
  set(patch) {
    const next = { ...this.get(), ...patch };
    localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
    this.apply();
    document.dispatchEvent(new CustomEvent('prefs-changed', { detail: next }));
    return next;
  },
  // mode "system" suit le réglage clair/sombre du téléphone/ordinateur
  resolvedMode() {
    const { mode } = this.get();
    if (mode !== 'system') return mode;
    return matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  },
  apply() {
    const { theme, lang } = this.get();
    const root = document.documentElement;
    root.dataset.theme = SpotShare.THEMES[theme] ? theme : DEFAULT_PREFS.theme;
    root.dataset.mode = this.resolvedMode();
    root.lang = lang;
    SpotShare.i18n.apply();
  },
};
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => SpotShare.prefs.apply());

// ---------- Traductions ----------
SpotShare.i18n = {
  dict: {
    fr: {
      'nav.feed': 'Accueil', 'nav.search': 'Rechercher', 'nav.map': 'Carte', 'nav.create': 'Créer', 'nav.profile': 'Profil', 'nav.settings': 'Paramètres',
      'nav.immersive': 'Immersif', 'nav.messages': 'Messages', 'nav.notifications': 'Notifications', 'nav.admin': 'Back-office',
      'action.like': 'J\'aime', 'action.comment': 'Commenter', 'action.share': 'Partager', 'action.save': 'Enregistrer', 'action.rate': 'Noter',
      'action.publish': 'Publier', 'action.cancel': 'Annuler', 'action.next': 'Suivant', 'action.back': 'Retour', 'action.send': 'Envoyer',
      'action.edit_profile': 'Modifier le profil', 'action.logout': 'Se déconnecter', 'action.directions': 'Itinéraire',
      'spot.reviews': 'avis', 'spot.comments': 'commentaires', 'spot.view_all_comments': 'Voir les {n} commentaires',
      'spot.add_comment': 'Ajouter un commentaire…', 'spot.likes': '{n} J\'aime', 'spot.km': 'à {d} km',
      'profile.spots': 'spots', 'profile.favorites': 'favoris', 'profile.reviews': 'avis', 'profile.tab_spots': 'Mes spots', 'profile.tab_favorites': 'Favoris',
      'settings.title': 'Paramètres', 'settings.appearance': 'Apparence', 'settings.mode': 'Mode', 'settings.mode.system': 'Système',
      'settings.mode.light': 'Clair', 'settings.mode.dark': 'Sombre', 'settings.theme': 'Thème de couleurs', 'settings.language': 'Langue',
      'settings.account': 'Compte', 'settings.preview': 'Aperçu',
      'create.title': 'Nouveau spot', 'create.photo': 'Photo', 'create.take_photo': 'Prendre une photo', 'create.gallery': 'Galerie',
      'create.annotate': 'Annoter', 'create.field_title': 'Titre', 'create.field_description': 'Description', 'create.field_category': 'Catégorie',
      'create.field_tags': 'Tags', 'create.field_location': 'Lieu', 'create.use_gps': 'Ma position', 'create.search_address': 'Rechercher une adresse',
      'map.nearby': 'Autour de moi', 'map.radius': 'Rayon', 'map.all': 'Tout',
      'offline.banner': 'Hors ligne — vos spots seront envoyés au retour du réseau', 'offline.pending': '{n} en attente',
      'search.placeholder': 'Rechercher un spot, un tag…', 'time.now': 'à l\'instant', 'time.min': 'il y a {n} min', 'time.h': 'il y a {n} h', 'time.d': 'il y a {n} j',
    },
    en: {
      'nav.feed': 'Home', 'nav.search': 'Search', 'nav.map': 'Map', 'nav.create': 'Create', 'nav.profile': 'Profile', 'nav.settings': 'Settings',
      'nav.immersive': 'Immersive', 'nav.messages': 'Messages', 'nav.notifications': 'Notifications', 'nav.admin': 'Back office',
      'action.like': 'Like', 'action.comment': 'Comment', 'action.share': 'Share', 'action.save': 'Save', 'action.rate': 'Rate',
      'action.publish': 'Publish', 'action.cancel': 'Cancel', 'action.next': 'Next', 'action.back': 'Back', 'action.send': 'Send',
      'action.edit_profile': 'Edit profile', 'action.logout': 'Log out', 'action.directions': 'Directions',
      'spot.reviews': 'reviews', 'spot.comments': 'comments', 'spot.view_all_comments': 'View all {n} comments',
      'spot.add_comment': 'Add a comment…', 'spot.likes': '{n} likes', 'spot.km': '{d} km away',
      'profile.spots': 'spots', 'profile.favorites': 'favorites', 'profile.reviews': 'reviews', 'profile.tab_spots': 'My spots', 'profile.tab_favorites': 'Favorites',
      'settings.title': 'Settings', 'settings.appearance': 'Appearance', 'settings.mode': 'Mode', 'settings.mode.system': 'System',
      'settings.mode.light': 'Light', 'settings.mode.dark': 'Dark', 'settings.theme': 'Color theme', 'settings.language': 'Language',
      'settings.account': 'Account', 'settings.preview': 'Preview',
      'create.title': 'New spot', 'create.photo': 'Photo', 'create.take_photo': 'Take a photo', 'create.gallery': 'Gallery',
      'create.annotate': 'Annotate', 'create.field_title': 'Title', 'create.field_description': 'Description', 'create.field_category': 'Category',
      'create.field_tags': 'Tags', 'create.field_location': 'Location', 'create.use_gps': 'My location', 'create.search_address': 'Search an address',
      'map.nearby': 'Near me', 'map.radius': 'Radius', 'map.all': 'All',
      'offline.banner': 'Offline — your spots will be sent when you\'re back online', 'offline.pending': '{n} pending',
      'search.placeholder': 'Search a spot, a tag…', 'time.now': 'just now', 'time.min': '{n} min ago', 'time.h': '{n} h ago', 'time.d': '{n} d ago',
    },
  },
  // Chaque page peut ajouter ses propres clés : SpotShare.i18n.extend({ fr: {...}, en: {...} })
  extend(extra) {
    for (const lang of Object.keys(extra)) Object.assign(this.dict[lang] ||= {}, extra[lang]);
  },
  t(key, params = {}) {
    const { lang } = SpotShare.prefs.get();
    const text = this.dict[lang]?.[key] ?? this.dict.fr[key] ?? key;
    return text.replace(/\{(\w+)\}/g, (_, k) => params[k] ?? '');
  },
  // Remplit les éléments <x data-i18n="clé"> et <input data-i18n-placeholder="clé">
  apply(root = document) {
    root.querySelectorAll('[data-i18n]').forEach((el) => { el.textContent = this.t(el.dataset.i18n); });
    root.querySelectorAll('[data-i18n-placeholder]').forEach((el) => { el.placeholder = this.t(el.dataset.i18nPlaceholder); });
    root.querySelectorAll('[data-i18n-aria]').forEach((el) => { el.setAttribute('aria-label', this.t(el.dataset.i18nAria)); });
  },
};
SpotShare.t = (key, params) => SpotShare.i18n.t(key, params);

// "il y a 3 h" à partir d'une date ISO (référence : 10/12/2026 12:00 pour des maquettes stables)
SpotShare.timeAgo = (iso, now = new Date('2026-12-10T12:00:00Z')) => {
  const min = Math.max(0, Math.round((now - new Date(iso)) / 60000));
  if (min < 1) return SpotShare.t('time.now');
  if (min < 60) return SpotShare.t('time.min', { n: min });
  if (min < 1440) return SpotShare.t('time.h', { n: Math.round(min / 60) });
  return SpotShare.t('time.d', { n: Math.round(min / 1440) });
};

// 1520 -> "1 520" (fr) / "1,520" (en)
SpotShare.formatNumber = (n) => n.toLocaleString(SpotShare.prefs.get().lang === 'fr' ? 'fr-FR' : 'en-US');

// Applique les préférences dès le chargement du script (évite un flash de mauvais thème)
SpotShare.prefs.apply();
