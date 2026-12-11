// Données fictives partagées par les maquettes.
//
// MODÈLE (v2) :
//   Spot  = un LIEU (café, parc…) : nom, catégorie, adresse, position, tags, note moyenne.
//   Post  = une PUBLICATION (photos et/ou vidéos courtes + légende) rattachée à UN spot.
//           Un spot regroupe donc tous les posts publiés à cet endroit.
//   Créer un post = choisir le spot existant (proche / recherche) OU créer le spot s'il n'existe pas.
//   J'aime  -> sur un POST.     Favori (signet) -> sur un SPOT.     Note 1-5 -> sur un SPOT (une par utilisateur).
//   Commentaires -> sur un POST.
//   Modifier un spot : l'auteur du spot ou un modérateur modifie directement ;
//   les autres utilisateurs PROPOSENT une modification, validée dans le back-office.
window.SpotShare = window.SpotShare || {};

(() => {
  const photo = (seed, w = 1080, h = 1350) => `https://picsum.photos/seed/${seed}/${w}/${h}`;
  const avatar = (n) => `https://i.pravatar.cc/150?img=${n}`;
  // Vidéos courtes libres de droits (CC0 MDN + samplelib), poster = image affichée avant lecture
  const video = (url, posterSeed, duration) => ({ type: 'video', url, poster: photo(posterSeed), duration });
  const img = (seed) => ({ type: 'image', url: photo(seed) });
  const V = {
    flower: 'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
    friday: 'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/friday.mp4',
    s5: 'https://samplelib.com/lib/preview/mp4/sample-5s.mp4',
    s10: 'https://samplelib.com/lib/preview/mp4/sample-10s.mp4',
    s15: 'https://samplelib.com/lib/preview/mp4/sample-15s.mp4',
    s20: 'https://samplelib.com/lib/preview/mp4/sample-20s.mp4',
  };

  SpotShare.MEDIA_RULES = { maxItems: 10, maxVideoSeconds: 60, maxImageMb: 5, maxVideoMb: 50 };

  SpotShare.CATEGORIES = {
    cafe:       { icon: 'cafe-outline',          fr: 'Café',         en: 'Café' },
    viewpoint:  { icon: 'telescope-outline',     fr: 'Point de vue', en: 'Viewpoint' },
    street_art: { icon: 'color-palette-outline', fr: 'Street art',   en: 'Street art' },
    restaurant: { icon: 'restaurant-outline',    fr: 'Restaurant',   en: 'Restaurant' },
    park:       { icon: 'leaf-outline',          fr: 'Parc',         en: 'Park' },
    other:      { icon: 'sparkles-outline',      fr: 'Autre',        en: 'Other' },
  };

  // role : user | moderator | admin   — status : active | suspended
  SpotShare.USERS = {
    me:    { uid: 'me',    displayName: 'Elias',      handle: 'elias',       avatarUrl: avatar(12), bio: 'Chasseur de cafés et de rooftops ☕🌆', role: 'admin',     status: 'active', createdAt: '2026-09-01T10:00:00Z' },
    lea:   { uid: 'lea',   displayName: 'Léa Martin', handle: 'lea.explore', avatarUrl: avatar(47), bio: 'Street art & balades',                  role: 'moderator', status: 'active', createdAt: '2026-09-12T10:00:00Z' },
    yanis: { uid: 'yanis', displayName: 'Yanis B.',   handle: 'yanis.spots', avatarUrl: avatar(33), bio: 'Paris by night',                        role: 'user',      status: 'active', createdAt: '2026-10-02T10:00:00Z' },
    sarah: { uid: 'sarah', displayName: 'Sarah K.',   handle: 'sarahk',      avatarUrl: avatar(45), bio: 'Foodie',                                role: 'user',      status: 'active', createdAt: '2026-10-15T10:00:00Z' },
    tom:   { uid: 'tom',   displayName: 'Tom Leroy',  handle: 'tom.leroy',   avatarUrl: avatar(68), bio: 'Parcs & vélo',                          role: 'user',      status: 'active', createdAt: '2026-10-20T10:00:00Z' },
    nina:  { uid: 'nina',  displayName: 'Nina',       handle: 'nina.nomad',  avatarUrl: avatar(25), bio: 'Toujours en vadrouille',                role: 'user',      status: 'active', createdAt: '2026-11-03T10:00:00Z' },
    spam:  { uid: 'spam',  displayName: 'PromoDeals', handle: 'promo.deals', avatarUrl: avatar(60), bio: 'Les meilleures promos !!!',             role: 'user',      status: 'suspended', createdAt: '2026-12-01T10:00:00Z' },
  };

  SpotShare.CURRENT_USER_ID = 'me';
  // Position simulée de l'utilisateur (Paris, place de la République)
  SpotShare.USER_POSITION = { lat: 48.8674, lng: 2.3636 };

  // ---------- SPOTS (lieux) ----------
  // coverUrl = photo de couverture (celle du post le plus aimé). postCount / ratingX sont des compteurs dénormalisés.
  SpotShare.SPOTS = [
    { id: 's1',  title: 'Rooftop du Perchoir',          category: 'viewpoint',  address: '14 Rue Crespin du Gast, 75011 Paris',        location: { lat: 48.8656, lng: 2.3803 }, tags: ['rooftop', 'sunset', 'cocktails'], description: 'Vue à 360° sur les toits de Paris. Idéal au coucher du soleil.', createdBy: 'lea',   ratingSum: 602,  ratingCount: 128, createdAt: '2026-10-09T18:20:00Z' },
    { id: 's2',  title: 'Café Loustic',                 category: 'cafe',       address: '40 Rue Chapon, 75003 Paris',                 location: { lat: 48.8640, lng: 2.3570 }, tags: ['specialty', 'work-friendly'],   description: 'Café de spécialité, latte art impeccable et cookies maison.',  createdBy: 'sarah', ratingSum: 288,  ratingCount: 64,  createdAt: '2026-10-19T09:05:00Z' },
    { id: 's3',  title: 'Rue Dénoyez',                  category: 'street_art', address: 'Rue Dénoyez, 75020 Paris',                   location: { lat: 48.8722, lng: 2.3770 }, tags: ['graffiti', 'belleville'],       description: 'La rue la plus colorée de Belleville, les fresques changent chaque semaine.', createdBy: 'yanis', ratingSum: 1013, ratingCount: 211, createdAt: '2026-10-08T15:40:00Z' },
    { id: 's4',  title: 'Parc des Buttes-Chaumont',     category: 'park',       address: '1 Rue Botzaris, 75019 Paris',                location: { lat: 48.8809, lng: 2.3828 }, tags: ['nature', 'picnic', 'running'],  description: 'Temple de la Sibylle, cascades et pelouses en pente.',         createdBy: 'tom',   ratingSum: 1970, ratingCount: 402, createdAt: '2026-10-07T11:00:00Z' },
    { id: 's5',  title: 'Le Train Bleu',                category: 'restaurant', address: 'Place Louis-Armand, 75012 Paris',            location: { lat: 48.8443, lng: 2.3740 }, tags: ['historic', 'brunch'],           description: 'Restaurant Belle Époque dans la gare de Lyon.',                createdBy: 'nina',  ratingSum: 427,  ratingCount: 97,  createdAt: '2026-10-06T20:15:00Z' },
    { id: 's6',  title: 'Canal Saint-Martin',           category: 'viewpoint',  address: 'Quai de Valmy, 75010 Paris',                 location: { lat: 48.8710, lng: 2.3650 }, tags: ['canal', 'apero'],               description: 'Passerelles en fer, péniches et écluses.',                     createdBy: 'me',    ratingSum: 727,  ratingCount: 158, createdAt: '2026-10-05T17:30:00Z' },
    { id: 's7',  title: 'Ten Belles',                   category: 'cafe',       address: '10 Rue de la Grange aux Belles, 75010 Paris', location: { lat: 48.8722, lng: 2.3654 }, tags: ['specialty', 'pastry'],          description: 'Torréfaction maison et pâtisseries.',                          createdBy: 'me',    ratingSum: 176,  ratingCount: 41,  createdAt: '2026-10-03T08:45:00Z' },
    { id: 's8',  title: 'Sacré-Cœur, marches ouest',    category: 'viewpoint',  address: '35 Rue du Chevalier de la Barre, 75018 Paris', location: { lat: 48.8867, lng: 2.3431 }, tags: ['montmartre', 'sunset'],        description: 'Moins de monde que le parvis, même vue.',                      createdBy: 'lea',   ratingSum: 1504, ratingCount: 320, createdAt: '2026-10-02T19:10:00Z' },
    { id: 's9',  title: 'Jardin du Luxembourg',         category: 'park',       address: '75006 Paris',                                location: { lat: 48.8462, lng: 2.3372 }, tags: ['garden', 'classic'],            description: 'Chaises vertes, bassin et voiliers.',                          createdBy: 'tom',   ratingSum: 2458, ratingCount: 512, createdAt: '2026-09-30T13:00:00Z' },
    { id: 's10', title: 'Place de la République',       category: 'street_art', address: 'Place de la République, 75003 Paris',        location: { lat: 48.8676, lng: 2.3631 }, tags: ['invader', 'skate'],             description: 'Mosaïques Invader, skateurs et manifs.',                       createdBy: 'yanis', ratingSum: 244,  ratingCount: 58,  createdAt: '2026-09-28T10:20:00Z' },
    { id: 's11', title: 'Pont Alexandre III',           category: 'viewpoint',  address: 'Pont Alexandre III, 75008 Paris',            location: { lat: 48.8639, lng: 2.3136 }, tags: ['seine', 'golden-hour'],         description: 'Le pont le plus doré de Paris, vue sur la tour Eiffel.',       createdBy: 'nina',  ratingSum: 870,  ratingCount: 180, createdAt: '2026-11-10T16:00:00Z' },
    { id: 's12', title: 'Marché des Enfants Rouges',    category: 'restaurant', address: '39 Rue de Bretagne, 75003 Paris',            location: { lat: 48.8627, lng: 2.3619 }, tags: ['market', 'street-food'],        description: 'Le plus vieux marché couvert de Paris, cuisines du monde.',    createdBy: 'sarah', ratingSum: 690,  ratingCount: 150, createdAt: '2026-11-12T12:00:00Z' },
  ];

  // ---------- POSTS (publications rattachées à un spot) ----------
  SpotShare.POSTS = [
    { id: 'p1',  spotId: 's1',  authorId: 'lea',   media: [img('roof1'), video(V.flower, 'roof2', 5), img('roof3')], caption: 'Coucher de soleil incroyable ce soir 🌅', likeCount: 842,  commentCount: 3, createdAt: '2026-12-09T18:20:00Z' },
    { id: 'p2',  spotId: 's2',  authorId: 'sarah', media: [img('coffee1'), img('coffee2')], caption: 'Le meilleur flat white du Marais ☕', likeCount: 391, commentCount: 2, createdAt: '2026-12-09T09:05:00Z' },
    { id: 'p3',  spotId: 's3',  authorId: 'yanis', media: [video(V.s10, 'graff1', 10)], caption: 'Nouvelle fresque en cours, ça bombe 🎨', likeCount: 1520, commentCount: 4, createdAt: '2026-12-08T15:40:00Z' },
    { id: 'p4',  spotId: 's4',  authorId: 'tom',   media: [img('park1'), img('park2')], caption: 'Pique-nique au temple de la Sibylle', likeCount: 2304, commentCount: 2, createdAt: '2026-12-07T11:00:00Z' },
    { id: 'p5',  spotId: 's5',  authorId: 'nina',  media: [img('resto1'), img('resto2'), img('resto3')], caption: 'Ce plafond… brunch du dimanche ✨', likeCount: 655, commentCount: 1, createdAt: '2026-12-06T20:15:00Z' },
    { id: 'p6',  spotId: 's6',  authorId: 'me',    media: [video(V.friday, 'canal1', 8), img('canal2')], caption: 'Apéro au bord du canal 🍹', likeCount: 980, commentCount: 2, createdAt: '2026-12-05T17:30:00Z' },
    { id: 'p7',  spotId: 's7',  authorId: 'me',    media: [img('coffee3')], caption: 'Croissant + filtre, combo parfait', likeCount: 214, commentCount: 0, createdAt: '2026-12-03T08:45:00Z' },
    { id: 'p8',  spotId: 's8',  authorId: 'lea',   media: [video(V.s15, 'sacre1', 15)], caption: 'Musiciens au coucher du soleil 🎸', likeCount: 1890, commentCount: 1, createdAt: '2026-12-02T19:10:00Z' },
    { id: 'p9',  spotId: 's9',  authorId: 'tom',   media: [img('lux1'), img('lux2')], caption: 'Les voiliers du bassin ⛵', likeCount: 2750, commentCount: 0, createdAt: '2026-11-30T13:00:00Z' },
    { id: 'p10', spotId: 's10', authorId: 'yanis', media: [img('invader1'), img('invader2')], caption: '12 Invaders trouvés en 1 km 👾', likeCount: 430, commentCount: 0, createdAt: '2026-11-28T10:20:00Z' },
    { id: 'p11', spotId: 's3',  authorId: 'lea',   media: [img('graff2'), img('graff3')], caption: 'Belleville a encore changé de couleurs', likeCount: 702, commentCount: 1, createdAt: '2026-12-10T08:15:00Z' },
    { id: 'p12', spotId: 's1',  authorId: 'sarah', media: [video(V.s5, 'roof4', 5)], caption: 'Timelapse du rooftop', likeCount: 512, commentCount: 0, createdAt: '2026-12-10T07:40:00Z' },
    { id: 'p13', spotId: 's11', authorId: 'nina',  media: [video(V.s20, 'bridge1', 20), img('bridge2')], caption: 'Golden hour sur la Seine', likeCount: 1340, commentCount: 1, createdAt: '2026-12-10T06:30:00Z' },
    { id: 'p14', spotId: 's12', authorId: 'sarah', media: [img('market1'), img('market2'), img('market3')], caption: 'Tour du monde en 3 stands 🌮🍜🥙', likeCount: 610, commentCount: 1, createdAt: '2026-12-09T13:10:00Z' },
    { id: 'p15', spotId: 's4',  authorId: 'yanis', media: [video(V.s10, 'park3', 10)], caption: 'Footing du matin 🏃', likeCount: 288, commentCount: 0, createdAt: '2026-12-08T07:00:00Z' },
    { id: 'p16', spotId: 's6',  authorId: 'tom',   media: [img('canal3')], caption: 'Écluse ouverte, péniche qui passe', likeCount: 199, commentCount: 0, createdAt: '2026-12-04T15:00:00Z' },
    { id: 'p17', spotId: 's2',  authorId: 'spam',  media: [img('promo1')], caption: '-90% CLIQUEZ ICI !!! lien en bio', likeCount: 2, commentCount: 0, createdAt: '2026-12-10T09:00:00Z', hidden: true },
  ];

  // ---------- Commentaires (par post) ----------
  SpotShare.COMMENTS = {
    p1:  [{ id: 'c1', authorId: 'yanis', text: 'Le meilleur coucher de soleil de Paris 🔥', createdAt: '2026-12-09T19:00:00Z' },
          { id: 'c2', authorId: 'sarah', text: 'Les cocktails sont chers mais la vue vaut le coup', createdAt: '2026-12-09T20:12:00Z' },
          { id: 'c3', authorId: 'me',    text: 'On y va samedi !', createdAt: '2026-12-10T08:30:00Z' }],
    p2:  [{ id: 'c4', authorId: 'lea', text: 'Leur flat white ☕😍', createdAt: '2026-12-09T10:00:00Z' },
          { id: 'c5', authorId: 'tom', text: 'Prises dispo partout, top pour bosser', createdAt: '2026-12-09T11:30:00Z' }],
    p3:  [{ id: 'c6', authorId: 'nina', text: 'Ça change tout le temps, j\'adore', createdAt: '2026-12-08T16:00:00Z' },
          { id: 'c7', authorId: 'me',   text: 'Spot validé 👌', createdAt: '2026-12-08T17:20:00Z' },
          { id: 'c8', authorId: 'tom',  text: 'Allez-y le dimanche matin, personne', createdAt: '2026-12-08T18:00:00Z' },
          { id: 'c9', authorId: 'lea',  text: 'Nouvelle fresque depuis hier !', createdAt: '2026-12-09T09:00:00Z' }],
    p4:  [{ id: 'c10', authorId: 'sarah', text: 'Pique-nique parfait', createdAt: '2026-12-07T13:00:00Z' },
          { id: 'c11', authorId: 'yanis', text: 'Le temple au lever du soleil 😮', createdAt: '2026-12-07T14:00:00Z' }],
    p5:  [{ id: 'c12', authorId: 'lea', text: 'Ce plafond !!', createdAt: '2026-12-06T21:00:00Z' }],
    p6:  [{ id: 'c13', authorId: 'tom',  text: 'Mon coin préféré', createdAt: '2026-12-05T18:00:00Z' },
          { id: 'c14', authorId: 'nina', text: 'Ambiance au top l\'été', createdAt: '2026-12-05T19:00:00Z' }],
    p8:  [{ id: 'c15', authorId: 'sarah', text: 'Les musiciens le soir ❤️', createdAt: '2026-12-02T20:00:00Z' }],
    p11: [{ id: 'c16', authorId: 'me', text: 'Faut que j\'y retourne', createdAt: '2026-12-10T09:00:00Z' }],
    p13: [{ id: 'c17', authorId: 'lea', text: 'Magnifique 😍', createdAt: '2026-12-10T07:00:00Z' }],
    p14: [{ id: 'c18', authorId: 'tom', text: 'Le stand marocain 🤤', createdAt: '2026-12-09T14:00:00Z' }],
  };

  // ---------- État de l'utilisateur courant ----------
  SpotShare.MY_LIKES = new Set(['p3', 'p4', 'p13']);       // posts aimés
  SpotShare.MY_FAVORITES = new Set(['s3', 's4', 's11']);    // spots enregistrés (signet)
  SpotShare.MY_RATINGS = { s3: 5, s4: 5, s1: 4 };          // notes données aux spots
  SpotShare.FOLLOWING = new Set(['lea', 'yanis', 'nina']);

  // ---------- Messagerie ----------
  // Un message peut contenir du texte, un spot partagé (spotId) ou un post partagé (postId).
  SpotShare.CONVERSATIONS = [
    { id: 'm1', participants: ['me', 'lea'],   lastReadAt: { me: '2026-12-10T09:00:00Z', lea: '2026-12-10T09:10:00Z' } },
    { id: 'm2', participants: ['me', 'yanis'], lastReadAt: { me: '2026-12-09T20:00:00Z', yanis: '2026-12-10T08:00:00Z' } },
    { id: 'm3', participants: ['me', 'sarah', 'tom'], name: 'Brunch du dimanche 🥐', lastReadAt: { me: '2026-12-08T12:00:00Z' } },
    { id: 'm4', participants: ['me', 'nina'],  lastReadAt: { me: '2026-12-01T12:00:00Z', nina: '2026-12-01T12:00:00Z' } },
  ];
  SpotShare.MESSAGES = {
    m1: [{ id: 'x1', from: 'lea', text: 'Tu as vu le nouveau rooftop ?', createdAt: '2026-12-10T08:50:00Z' },
         { id: 'x2', from: 'lea', postId: 'p1', createdAt: '2026-12-10T08:51:00Z' },
         { id: 'x3', from: 'me',  text: 'Trop beau ! On y va samedi ?', createdAt: '2026-12-10T09:00:00Z' },
         { id: 'x4', from: 'lea', text: 'Carrément, 18h là-bas 🌅', createdAt: '2026-12-10T09:10:00Z' }],
    m2: [{ id: 'x5', from: 'me',    spotId: 's3', createdAt: '2026-12-09T19:55:00Z' },
         { id: 'x6', from: 'yanis', text: 'Je connais, j\'y étais hier pour filmer 🎥', createdAt: '2026-12-09T20:10:00Z' },
         { id: 'x7', from: 'yanis', text: 'Je poste la vidéo demain', createdAt: '2026-12-10T08:00:00Z' }],
    m3: [{ id: 'x8', from: 'sarah', text: 'Dimanche brunch au Train Bleu ?', createdAt: '2026-12-08T11:00:00Z' },
         { id: 'x9', from: 'tom',   text: 'Partant !', createdAt: '2026-12-08T11:30:00Z' },
         { id: 'x10', from: 'sarah', spotId: 's5', createdAt: '2026-12-08T11:31:00Z' },
         { id: 'x11', from: 'sarah', text: 'J\'ai réservé pour 4 à 11h30', createdAt: '2026-12-10T10:00:00Z' }],
    m4: [{ id: 'x12', from: 'nina', text: 'Merci pour le conseil du Luxembourg !', createdAt: '2026-12-01T11:00:00Z' },
         { id: 'x13', from: 'me',   text: 'Avec plaisir 😊', createdAt: '2026-12-01T12:00:00Z' }],
  };

  // ---------- Notifications ----------
  // type : like | comment | follow | rating | mention | edit_approved | edit_rejected | report_resolved
  SpotShare.NOTIFICATIONS = [
    { id: 'n1', type: 'like',          actorId: 'lea',   postId: 'p6', createdAt: '2026-12-10T10:30:00Z', read: false },
    { id: 'n2', type: 'comment',       actorId: 'nina',  postId: 'p6', text: 'Ambiance au top l\'été', createdAt: '2026-12-10T09:40:00Z', read: false },
    { id: 'n3', type: 'follow',        actorId: 'sarah', createdAt: '2026-12-10T08:00:00Z', read: false },
    { id: 'n4', type: 'edit_approved', actorId: 'lea',   spotId: 's2', createdAt: '2026-12-09T18:00:00Z', read: true },
    { id: 'n5', type: 'rating',        actorId: 'tom',   spotId: 's6', value: 5, createdAt: '2026-12-09T12:00:00Z', read: true },
    { id: 'n6', type: 'mention',       actorId: 'yanis', postId: 'p3', text: '@elias regarde ça', createdAt: '2026-12-08T16:30:00Z', read: true },
    { id: 'n7', type: 'like',          actorId: 'yanis', postId: 'p7', createdAt: '2026-12-07T09:00:00Z', read: true },
    { id: 'n8', type: 'report_resolved', spotId: 's2', createdAt: '2026-12-06T10:00:00Z', read: true },
  ];

  // ---------- Modération : propositions de modification de spot ----------
  // status : pending | approved | rejected
  SpotShare.EDIT_SUGGESTIONS = [
    { id: 'e1', spotId: 's2', authorId: 'tom',   changes: { address: { from: '40 Rue Chapon, 75003 Paris', to: '40 Rue Chapon, 75003 Paris (entrée cour)' } }, reason: 'L\'entrée est dans la cour', status: 'pending', createdAt: '2026-12-10T08:00:00Z' },
    { id: 'e2', spotId: 's3', authorId: 'nina',  changes: { title: { from: 'Rue Dénoyez', to: 'Rue Dénoyez (street art)' }, tags: { from: ['graffiti', 'belleville'], to: ['graffiti', 'belleville', 'fresque'] } }, reason: 'Plus clair', status: 'pending', createdAt: '2026-12-09T15:00:00Z' },
    { id: 'e3', spotId: 's9', authorId: 'sarah', changes: { location: { from: { lat: 48.8462, lng: 2.3372 }, to: { lat: 48.8467, lng: 2.3370 } } }, reason: 'Le pin est décalé', status: 'pending', createdAt: '2026-12-09T10:00:00Z' },
    { id: 'e4', spotId: 's2', authorId: 'lea',   changes: { category: { from: 'restaurant', to: 'cafe' } }, reason: 'C\'est un café', status: 'approved', reviewedBy: 'me', createdAt: '2026-12-08T10:00:00Z' },
    { id: 'e5', spotId: 's5', authorId: 'spam',  changes: { title: { from: 'Le Train Bleu', to: 'PROMO -90%' } }, reason: '', status: 'rejected', reviewedBy: 'lea', createdAt: '2026-12-07T10:00:00Z' },
  ];

  // ---------- Modération : signalements ----------
  // targetType : post | comment | spot | user — reason : spam | inappropriate | wrong_info | duplicate | other
  SpotShare.REPORTS = [
    { id: 'r1', targetType: 'post', targetId: 'p17', reporterId: 'sarah', reason: 'spam', details: 'Pub déguisée', status: 'open', createdAt: '2026-12-10T09:30:00Z' },
    { id: 'r2', targetType: 'post', targetId: 'p17', reporterId: 'tom',   reason: 'spam', details: '', status: 'open', createdAt: '2026-12-10T09:45:00Z' },
    { id: 'r3', targetType: 'spot', targetId: 's10', reporterId: 'nina',  reason: 'duplicate', details: 'Doublon possible avec un autre spot République', status: 'open', createdAt: '2026-12-09T17:00:00Z' },
    { id: 'r4', targetType: 'comment', targetId: 'c8', reporterId: 'yanis', reason: 'other', details: 'Hors sujet', status: 'dismissed', createdAt: '2026-12-08T19:00:00Z' },
    { id: 'r5', targetType: 'user', targetId: 'spam', reporterId: 'lea', reason: 'spam', details: 'Compte qui poste des promos', status: 'resolved', createdAt: '2026-12-02T10:00:00Z' },
  ];

  // Journal des actions de modération (back-office)
  SpotShare.AUDIT_LOG = [
    { id: 'a1', actorId: 'lea', action: 'suspend_user', targetType: 'user', targetId: 'spam', createdAt: '2026-12-02T10:05:00Z' },
    { id: 'a2', actorId: 'me',  action: 'approve_edit', targetType: 'spot', targetId: 's2', createdAt: '2026-12-08T10:30:00Z' },
    { id: 'a3', actorId: 'lea', action: 'reject_edit',  targetType: 'spot', targetId: 's5', createdAt: '2026-12-07T10:10:00Z' },
    { id: 'a4', actorId: 'me',  action: 'hide_post',    targetType: 'post', targetId: 'p17', createdAt: '2026-12-10T09:50:00Z' },
  ];

  // ---------- Helpers ----------
  SpotShare.user = (uid) => SpotShare.USERS[uid];
  SpotShare.spot = (id) => SpotShare.SPOTS.find((s) => s.id === id);
  SpotShare.post = (id) => SpotShare.POSTS.find((p) => p.id === id);
  SpotShare.postsOfSpot = (spotId) => SpotShare.POSTS.filter((p) => p.spotId === spotId && !p.hidden)
    .sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  SpotShare.ratingAverage = (s) => (s.ratingCount ? Math.round((s.ratingSum / s.ratingCount) * 10) / 10 : 0);
  SpotShare.spotCover = (s) => {
    const best = SpotShare.postsOfSpot(s.id).sort((a, b) => b.likeCount - a.likeCount)[0];
    const m = best?.media[0];
    return m ? (m.type === 'video' ? m.poster : m.url) : null;
  };
  SpotShare.isModerator = (uid) => ['moderator', 'admin'].includes(SpotShare.USERS[uid]?.role);
  // Un utilisateur peut modifier directement un spot s'il l'a créé ou s'il est modérateur ; sinon il propose.
  SpotShare.canEditSpot = (uid, s) => s.createdBy === uid || SpotShare.isModerator(uid);

  // Distance en km entre deux positions (formule de Haversine)
  SpotShare.distanceKm = (a, b) => {
    const R = 6371, rad = (d) => (d * Math.PI) / 180;
    const dLat = rad(b.lat - a.lat), dLng = rad(b.lng - a.lng);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
    return 2 * R * Math.asin(Math.sqrt(h));
  };
  // Spots dans un rayon autour d'un point (signet posé sur la carte), triés par distance
  SpotShare.spotsAround = (center, radiusKm) => SpotShare.SPOTS
    .map((s) => ({ spot: s, distance: SpotShare.distanceKm(center, s.location) }))
    .filter((x) => x.distance <= radiusKm)
    .sort((a, b) => a.distance - b.distance);
  // Doublons probables à la création : spot existant à moins de 50 m
  SpotShare.nearbyDuplicates = (location, maxMeters = 50) => SpotShare.SPOTS
    .filter((s) => SpotShare.distanceKm(location, s.location) * 1000 <= maxMeters);
})();
