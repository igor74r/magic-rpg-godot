export const LOCATIONS = {
  village: {
    name: 'Деревня Аврора',
    emoji: '🏘️',
    desc: 'Компактная безопасная площадка: все жители и службы выстроены одной вертикальной линией.',
    enemies: [],
    safe: true,
    shop: true,
    theme: 'village',
    mapCols: 19,
    mapRows: 14,
    npcs: [
      { id: 'cat', emoji: '🐈', name: 'Кошка', x: 9.5, y: 0.5 },
      { id: 'kids', emoji: '👦', name: 'Дети', x: 9.5, y: 1.35 },
      { id: 'villager-1', emoji: '🧑', name: 'Житель Авроры', x: 9.5, y: 2.2, ambient: true, wanderRadius: 0 },
      { id: 'villager-2', emoji: '🧑‍🌾', name: 'Садовник', x: 9.5, y: 3.05, ambient: true, wanderRadius: 0 },
      { id: 'villager-3', emoji: '🧕', name: 'Торговка', x: 9.5, y: 3.9, ambient: true, wanderRadius: 0 },
      { id: 'villager-4', emoji: '🧑‍🌾', name: 'Помощник кузнеца', x: 9.5, y: 4.75, ambient: true, wanderRadius: 0 },
      { id: 'villager-5', emoji: '🧔', name: 'Плотник', x: 9.5, y: 5.6, ambient: true, wanderRadius: 0 }
    ],
    statics: [
      { id: 'elder', emoji: '👴', name: 'Старейшина Эдвин', x: 9.5, y: 6.45 },
      { id: 'questBoard', emoji: '📋', name: 'Доска объявлений', x: 9.5, y: 7.3 },
      { id: 'herald', emoji: '📢', name: 'Глашатай', x: 9.5, y: 8.15 },
      { id: 'bard', emoji: '🎵', name: 'Бард', x: 9.5, y: 9.0 },
      { id: 'blacksmith', emoji: '⚒️', name: 'Кузнец Борин', x: 9.5, y: 9.85 },
      { id: 'healer', emoji: '💚', name: 'Лекарь Мирра', x: 9.5, y: 10.7 },
      { id: 'alchemist', emoji: '⚗️', name: 'Алхимик Кир', x: 9.5, y: 11.55 },
      { id: 'merchant', emoji: '🛒', name: 'Торговец', x: 9.5, y: 12.4 },
      { id: 'guard', emoji: '🛡️', name: 'Страж южных ворот', x: 9.5, y: 13.25 },
      { id: 'world-portal', name: 'Врата миров', x: 6.5, y: 7.3, propStyle: 'world-portal', interactionRadius: 78, decorative: false },
      { id: 'tower-portal', name: 'Врата Башни', x: 12.5, y: 7.3, propStyle: 'tower-gate', interactionRadius: 78, decorative: false }
    ]
  },

  forest: {
    name: 'Тёмный лес',
    emoji: '🌲',
    desc: 'Древний лес, кишащий гоблинами. Под корнями сохранились следы первой печати.',
    theme: 'forest',
    enemies: ['goblin', 'goblin', 'skeleton', 'thorn-stalker'],
  },

  ruins: {
    name: 'Руины павшего храма',
    emoji: '🏛️',
    desc: 'Древние руины, где обитает нежить и сохранились записи первых хранителей.',
    theme: 'ruins',
    enemies: ['skeleton', 'skeleton', 'dark-knight', 'grave-scout'],
  },

  shadow: {
    name: 'Пещера теней',
    emoji: '🕳️',
    desc: 'Здесь царит вечная тьма. Теневой маг охраняет древний знак на границе мира.',
    theme: 'shadow',
    enemies: ['dark-knight', 'shadow-mage'],
  },

  swamp: {
    name: 'Кровавая топь',
    emoji: '🩸',
    desc: 'Гиблые топи на краю мира.',
    enemies: ['wolf', 'skeleton-archer', 'ghost', 'spore-shaman'],
    theme: 'swamp',
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  graveyard: {
    name: 'Проклятое кладбище',
    emoji: '🪦',
    desc: 'Забытые могилы, над которыми висит туман.',
    enemies: ['skeleton', 'skeleton-archer', 'ghost', 'wraith', 'grave-scout', 'crypt-hound', 'grave-king'],
    theme: 'graveyard',
    chestsCount: 4,
    mapCols: 42,
    mapRows: 32
  },

  volcano: {
    name: 'Огненный разлом',
    emoji: '🌋',
    desc: 'Раскалённые скалы и реки лавы.',
    enemies: ['fire-elemental', 'magma-golem', 'ash-harpy', 'obsidian-guard', 'flame-lord'],
    theme: 'volcano',
    chestsCount: 4,
    mapCols: 42,
    mapRows: 32
  },

  'ice-peaks': {
    name: 'Ледяные пики',
    emoji: '❄️',
    desc: 'Вечная мерзлота и метель.',
    enemies: ['frost-wolf', 'ice-elemental', 'rime-witch', 'frost-giant', 'ice-queen'],
    theme: 'ice',
    chestsCount: 4,
    mapCols: 42,
    mapRows: 32
  },

  wasteland: {
    name: 'Пустошь',
    emoji: '🏜️',
    desc: 'Выжженная земля под палящим солнцем.',
    enemies: ['sand-worm', 'dust-wraith', 'sand-worm', 'sand-king'],
    theme: 'desert',
    chestsCount: 4,
    mapCols: 42,
    mapRows: 32
  },

  library: {
    name: 'Забытая библиотека',
    emoji: '📚',
    desc: 'Древние фолианты хранят забытые знания.',
    enemies: ['flying-tome', 'book-guardian', 'archmage'],
    theme: 'library',
    chestsCount: 5,
    mapCols: 42,
    mapRows: 32
  },

  'dragon-lair': {
    name: 'Логово дракона',
    emoji: '🐉',
    desc: 'Финальное испытание. Древний дракон охраняет сокровища.',
    enemies: ['dragonling', 'fire-drake', 'dragon-guardian', 'ancient-dragon'],
    theme: 'dragon',
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  // ---------- ПЯТЬ НОВЫХ РЕГИОНОВ КАМПАНИИ ----------
  'briar-hollow': {
    name: 'Глухая чаща',
    emoji: '🌳',
    desc: 'Запутанные корни, грибные круги и святилище, в котором проснулся Древний энт.',
    theme: 'briar-hollow',
    enemies: ['thorn-stalker', 'spore-shaman', 'moss-troll', 'rootbound-sentinel', 'goblin', 'elder-treant', 'root-court-executioner'],
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  'sunken-necropolis': {
    name: 'Затонувший некрополь',
    emoji: '⚰️',
    desc: 'Подземный город мёртвых. Затопленные крипты ведут к трону Костяного тирана.',
    theme: 'sunken-necropolis',
    enemies: ['grave-scout', 'crypt-hound', 'drowned-scribe', 'bone-colossus', 'grave-king', 'bone-tyrant', 'drowned-queen'],
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  'obsidian-fields': {
    name: 'Обсидиановые поля',
    emoji: '🌋',
    desc: 'Застывшие лавовые реки, чёрные башни и гарпии, кружащие над жерлом.',
    theme: 'obsidian-fields',
    enemies: ['fire-elemental', 'ash-harpy', 'ashbound-renegade', 'obsidian-guard', 'magma-golem', 'flame-lord', 'oath-forge-warden'],
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  'frost-citadel': {
    name: 'Крепость вечного льда',
    emoji: '🏔️',
    desc: 'Старая цитадель погребена в леднике. В её залах не тает даже пламя.',
    theme: 'frost-citadel',
    enemies: ['frost-wolf', 'rime-witch', 'mirror-revenant', 'ice-elemental', 'frost-giant', 'ice-queen', 'mirror-icekeeper'],
    chestsCount: 5,
    mapCols: 44,
    mapRows: 34
  },

  'void-crater': {
    name: 'Кратер Бездны',
    emoji: '🌀',
    desc: 'Разлом между мирами. Пространство искажено, а древние драконы стерегут сердце тьмы.',
    theme: 'void-crater',
    enemies: ['dragonling', 'fire-drake', 'dragon-guardian', 'riftstalker', 'void-harbinger', 'ancient-dragon', 'echo-devourer'],
    chestsCount: 6,
    mapCols: 46,
    mapRows: 36
  },

  rift: {
    name: 'Разлом',
    emoji: '🌀',
    desc: 'Рана между мирами. Три осколка стабилизируют её края, но за гранью ещё остаётся неизвестное.',
    theme: 'void-crater',
    safe: true,
    enemies: []
  }
};