export const LOCATIONS = {
  village: {
    name: 'Деревня Аврора',
    emoji: '🏘️',
    desc: 'Живая деревня с центральной площадью, ремесленными дворами и двумя порталами.',
    enemies: [],
    safe: true,
    shop: true,
    theme: 'village',
    mapCols: 24,
    mapRows: 18,
    spawnX: 12,
    spawnY: 11.5,
    npcs: [
      { id: 'cat', emoji: '🐈', name: 'Кошка', x: 2.2, y: 2.2, ambient: true, wanderRadius: 28 },
      { id: 'kids', emoji: '👦', name: 'Дети', x: 21.5, y: 2.3, ambient: true, wanderRadius: 28 },
      { id: 'villager-1', emoji: '🧑', name: 'Житель Авроры', x: 8, y: 5.2, ambient: true, wanderRadius: 30 },
      { id: 'villager-2', emoji: '🧑‍🌾', name: 'Садовник', x: 16, y: 5.2, ambient: true, wanderRadius: 30 },
      { id: 'villager-3', emoji: '🧕', name: 'Торговка', x: 2.2, y: 11.5, ambient: true, wanderRadius: 30 },
      { id: 'villager-4', emoji: '🧑‍🌾', name: 'Помощник кузнеца', x: 7.5, y: 15.8, ambient: true, wanderRadius: 26 },
      { id: 'villager-5', emoji: '🧔', name: 'Плотник', x: 21.5, y: 15.8, ambient: true, wanderRadius: 26 }
    ],
    statics: [
      { id: 'hall', name: 'Ратуша Авроры', x: 12, y: 2.8, buildingStyle: 'hall', decorative: true },
      { id: 'forge', name: 'Кузница', x: 4, y: 4.5, buildingStyle: 'forge', decorative: true },
      { id: 'healer-house', name: 'Дом лекаря', x: 20, y: 4.5, buildingStyle: 'healer', decorative: true },
      { id: 'alchemy-house', name: 'Лаборатория алхимика', x: 4, y: 12, buildingStyle: 'alchemy', decorative: true },
      { id: 'market-house', name: 'Торговые ряды', x: 20, y: 12, buildingStyle: 'market', decorative: true },

      { id: 'elder', emoji: '👴', name: 'Старейшина Эдвин', x: 12, y: 4.7, interactionRadius: 34 },
      { id: 'questBoard', emoji: '📋', name: 'Доска объявлений', x: 12, y: 6.7, interactionRadius: 34 },
      { id: 'herald', emoji: '📢', name: 'Глашатай', x: 10, y: 10.8, interactionRadius: 34 },
      { id: 'bard', emoji: '🎵', name: 'Бард', x: 14, y: 10.8, interactionRadius: 34 },
      { id: 'blacksmith', emoji: '⚒️', name: 'Кузнец Борин', x: 4, y: 6.2, interactionRadius: 34 },
      { id: 'healer', emoji: '💚', name: 'Лекарь Мирра', x: 20, y: 6.2, interactionRadius: 34 },
      { id: 'alchemist', emoji: '⚗️', name: 'Алхимик Кир', x: 4, y: 13.7, interactionRadius: 34 },
      { id: 'merchant', emoji: '🛒', name: 'Торговец', x: 20, y: 13.7, interactionRadius: 34 },
      { id: 'guard', emoji: '🛡️', name: 'Страж южных ворот', x: 12, y: 16.4, interactionRadius: 34 },

      { id: 'world-portal', name: 'Врата миров', x: 10, y: 8, propStyle: 'world-portal', interactionRadius: 48, decorative: false },
      { id: 'tower-portal', name: 'Врата Башни', x: 14, y: 8, propStyle: 'tower-gate', interactionRadius: 48, decorative: false },

      { id: 'square-fountain', name: 'Фонтан площади', x: 12, y: 12.8, propStyle: 'fountain', decorative: true },
      { id: 'lantern-nw', name: 'Фонарь площади', x: 8, y: 7, propStyle: 'lantern', decorative: true },
      { id: 'lantern-ne', name: 'Фонарь площади', x: 16, y: 7, propStyle: 'lantern', decorative: true },
      { id: 'lantern-sw', name: 'Фонарь площади', x: 8, y: 12, propStyle: 'lantern', decorative: true },
      { id: 'lantern-se', name: 'Фонарь площади', x: 16, y: 12, propStyle: 'lantern', decorative: true },
      { id: 'banner-west', name: 'Знамя Авроры', x: 8, y: 9, propStyle: 'banner', decorative: true },
      { id: 'banner-east', name: 'Знамя Авроры', x: 16, y: 9, propStyle: 'banner', decorative: true },
      { id: 'forge-anvil', name: 'Наковальня', x: 6, y: 6.5, propStyle: 'anvil', decorative: true },
      { id: 'forge-wood', name: 'Поленница', x: 2, y: 6.5, propStyle: 'woodpile', decorative: true },
      { id: 'market-stall', name: 'Прилавок', x: 22, y: 6.5, propStyle: 'stall', decorative: true },
      { id: 'herb-rack', name: 'Стойка с травами', x: 2, y: 13.7, propStyle: 'herb-rack', decorative: true },
      { id: 'market-cart', name: 'Торговая телега', x: 22, y: 13.7, propStyle: 'cart', decorative: true },
      { id: 'garden-planter-west', name: 'Цветник', x: 7, y: 14.8, propStyle: 'planter', decorative: true },
      { id: 'garden-planter-east', name: 'Цветник', x: 17, y: 14.8, propStyle: 'planter', decorative: true },

      { id: 'oak-nw', name: 'Дуб', x: 1.2, y: 1.2, natureStyle: 'oak', decorative: true },
      { id: 'pine-ne', name: 'Ель', x: 22.5, y: 1.2, natureStyle: 'pine', decorative: true },
      { id: 'oak-sw', name: 'Дуб', x: 1.2, y: 16.8, natureStyle: 'oak', decorative: true },
      { id: 'pine-se', name: 'Ель', x: 22.5, y: 16.8, natureStyle: 'pine', decorative: true },
      { id: 'hedge-west', name: 'Живая изгородь', x: 2.2, y: 9.2, natureStyle: 'hedge', decorative: true },
      { id: 'hedge-east', name: 'Живая изгородь', x: 21.8, y: 9.2, natureStyle: 'hedge', decorative: true },
      { id: 'fence-west', name: 'Ограда сада', x: 2.2, y: 15.2, natureStyle: 'fence', decorative: true },
      { id: 'fence-east', name: 'Ограда сада', x: 21.8, y: 15.2, natureStyle: 'fence', decorative: true },
      { id: 'flowerbed-west', name: 'Цветник', x: 7.2, y: 3.2, natureStyle: 'flowerbed', decorative: true },
      { id: 'flowerbed-east', name: 'Цветник', x: 16.8, y: 3.2, natureStyle: 'flowerbed', decorative: true },
      { id: 'bush-west', name: 'Куст', x: 6.5, y: 16.3, natureStyle: 'bush', decorative: true },
      { id: 'bush-east', name: 'Куст', x: 17.5, y: 16.3, natureStyle: 'bush', decorative: true }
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