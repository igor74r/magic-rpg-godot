// Canonical authored layout for Aurora Village.
// Keep gameplay identifiers stable: quests, services and save data refer to them.
export const VILLAGE_LOCATION = Object.freeze({
  name: 'Деревня Аврора',
  emoji: '🏘️',
  desc: 'Живая деревня с ремесленными кварталами, центральной площадью и двумя вратами.',
  enemies: [],
  safe: true,
  shop: true,
  theme: 'village',
  mapCols: 24,
  mapRows: 18,
  spawnX: 12,
  spawnY: 11.5,
  npcs: [
    { id: 'cat', emoji: '🐈', name: 'Кошка', x: 2.2, y: 2.2, ambient: true, wanderRadius: 18 },
    { id: 'kids', emoji: '👦', name: 'Дети', x: 21.5, y: 2.3, ambient: true, wanderRadius: 18 },
    { id: 'villager-1', emoji: '🧑', name: 'Житель Авроры', x: 8, y: 5.2, ambient: true, wanderRadius: 16 },
    { id: 'villager-2', emoji: '🧑‍🌾', name: 'Садовник', x: 16, y: 5.2, ambient: true, wanderRadius: 16 },
    { id: 'villager-3', emoji: '🧕', name: 'Торговка', x: 2.2, y: 11.5, ambient: true, wanderRadius: 16 },
    { id: 'villager-4', emoji: '🧑‍🌾', name: 'Помощник кузнеца', x: 8, y: 15.8, ambient: true, wanderRadius: 16 },
    { id: 'villager-5', emoji: '🧔', name: 'Плотник', x: 16, y: 15.8, ambient: true, wanderRadius: 16 }
  ],
  statics: [
    // Northern craft and civic row.
    { id: 'forge', name: 'Кузница', x: 4, y: 3.1, buildingStyle: 'forge', decorative: true },
    { id: 'hall', name: 'Ратуша Авроры', x: 14.5, y: 3.1, buildingStyle: 'hall', decorative: true },
    { id: 'healer-house', name: 'Дом лекаря', x: 20, y: 3.1, buildingStyle: 'healer', decorative: true },
    // Southern residential and trade row.
    { id: 'alchemy-house', name: 'Лаборатория алхимика', x: 4, y: 12.8, buildingStyle: 'alchemy', decorative: true },
    { id: 'tavern-house', name: 'Таверна «У старого дуба»', x: 12, y: 12.8, buildingStyle: 'tavern', decorative: true },
    { id: 'market-house', name: 'Торговые ряды', x: 20, y: 12.8, buildingStyle: 'market', decorative: true },

    // Services retain their original stable IDs for existing gameplay handlers.
    { id: 'elder', emoji: '👴', name: 'Старейшина Эдвин', x: 14.5, y: 5.1, interactionRadius: 34 },
    { id: 'questBoard', emoji: '📋', name: 'Доска объявлений', x: 12, y: 6.4, interactionRadius: 34 },
    { id: 'herald', emoji: '📢', name: 'Глашатай', x: 10, y: 10.6, interactionRadius: 34 },
    { id: 'bard', emoji: '🎵', name: 'Бард', x: 14, y: 10.6, interactionRadius: 34 },
    { id: 'blacksmith', emoji: '⚒️', name: 'Кузнец Борин', x: 4, y: 5.2, interactionRadius: 34 },
    { id: 'healer', emoji: '💚', name: 'Лекарь Мирра', x: 20, y: 5.2, interactionRadius: 34 },
    { id: 'alchemist', emoji: '⚗️', name: 'Алхимик Кир', x: 4, y: 14.7, interactionRadius: 34 },
    { id: 'merchant', emoji: '🛒', name: 'Торговец', x: 20, y: 14.7, interactionRadius: 34 },
    { id: 'guard', emoji: '🛡️', name: 'Страж южных ворот', x: 12, y: 16.3, interactionRadius: 34 },

    // Central plaza: separate approaches prevent portals and services from stacking.
    { id: 'world-portal', name: 'Врата миров', x: 9.5, y: 8.2, propStyle: 'world-portal', interactionRadius: 48, decorative: false },
    { id: 'tower-portal', name: 'Врата Башни', x: 14.5, y: 8.2, propStyle: 'tower-gate', interactionRadius: 48, decorative: false },
    { id: 'square-fountain', name: 'Фонтан площади', x: 14, y: 9.8, propStyle: 'fountain', decorative: true },
    { id: 'lantern-nw', name: 'Фонарь площади', x: 8, y: 6.8, propStyle: 'lantern', decorative: true },
    { id: 'lantern-ne', name: 'Фонарь площади', x: 16, y: 6.8, propStyle: 'lantern', decorative: true },
    { id: 'lantern-sw', name: 'Фонарь площади', x: 8, y: 12, propStyle: 'lantern', decorative: true },
    { id: 'lantern-se', name: 'Фонарь площади', x: 16, y: 12, propStyle: 'lantern', decorative: true },
    { id: 'banner-west', name: 'Знамя Авроры', x: 7, y: 9.3, propStyle: 'banner', decorative: true },
    { id: 'banner-east', name: 'Знамя Авроры', x: 17, y: 9.3, propStyle: 'banner', decorative: true },

    // Craft-yard props are solid where their physical footprint matters.
    { id: 'forge-anvil', name: 'Наковальня', x: 6.2, y: 5.8, propStyle: 'anvil', decorative: true },
    { id: 'forge-wood', name: 'Поленница', x: 2.1, y: 5.8, propStyle: 'woodpile', decorative: true },
    { id: 'market-stall', name: 'Прилавок', x: 22, y: 5.8, propStyle: 'stall', decorative: true },
    { id: 'herb-rack', name: 'Стойка с травами', x: 2.1, y: 14.8, propStyle: 'herb-rack', decorative: true },
    { id: 'market-cart', name: 'Торговая телега', x: 22, y: 14.8, propStyle: 'cart', decorative: true },
    { id: 'garden-planter-west', name: 'Цветник', x: 7, y: 15.8, propStyle: 'planter', decorative: true },
    { id: 'garden-planter-east', name: 'Цветник', x: 17, y: 15.8, propStyle: 'planter', decorative: true },

    // Nature is placed outside the main travel lanes.
    { id: 'oak-nw', name: 'Дуб', x: 1.2, y: 1.2, natureStyle: 'oak', decorative: true },
    { id: 'pine-ne', name: 'Ель', x: 22.5, y: 1.2, natureStyle: 'pine', decorative: true },
    { id: 'oak-sw', name: 'Дуб', x: 1.2, y: 16.8, natureStyle: 'oak', decorative: true },
    { id: 'pine-se', name: 'Ель', x: 22.5, y: 16.8, natureStyle: 'pine', decorative: true },
    { id: 'hedge-west', name: 'Живая изгородь', x: 2.2, y: 9.3, natureStyle: 'hedge', decorative: true },
    { id: 'hedge-east', name: 'Живая изгородь', x: 21.8, y: 9.3, natureStyle: 'hedge', decorative: true },
    { id: 'fence-west', name: 'Ограда сада', x: 2.2, y: 13.7, natureStyle: 'fence', decorative: true },
    { id: 'fence-east', name: 'Ограда сада', x: 21.8, y: 13.7, natureStyle: 'fence', decorative: true },
    { id: 'flowerbed-west', name: 'Цветник', x: 7.2, y: 3.2, natureStyle: 'flowerbed', decorative: true },
    { id: 'flowerbed-east', name: 'Цветник', x: 16.8, y: 3.2, natureStyle: 'flowerbed', decorative: true }
  ]
});

export function generateVillageMap(cols = VILLAGE_LOCATION.mapCols, rows = VILLAGE_LOCATION.mapRows) {
  const grid = Array.from({ length: rows }, () => Array(cols).fill(0));
  const road = (x, y) => {
    if (x >= 0 && x < cols && y >= 0 && y < rows) grid[y][x] = 1;
  };
  const rect = (left, top, right, bottom) => {
    for (let y = top; y <= bottom; y++) {
      for (let x = left; x <= right; x++) road(x, y);
    }
  };

  // Two-tile main avenues connect all village exits and divide the districts.
  rect(11, 0, 12, rows - 1);
  rect(0, 8, cols - 1, 9);
  // The plaza is a broad, unobstructed paved space around the fountain.
  rect(8, 6, 15, 11);
  // Side streets lead to every service frontage and the southern gardens.
  rect(3, 4, 4, 8);
  rect(19, 4, 20, 8);
  rect(3, 10, 4, rows - 1);
  rect(19, 10, 20, rows - 1);
  rect(3, 14, 20, 15);
  return grid;
}
