import assert from 'node:assert/strict';
import { LOCATIONS } from '../data/locations.js';
import { generateMap, isBlocked } from '../systems/overworld/map.js';
import { spawnNPCs, spawnStatics } from '../systems/overworld/spawn.js';
import { getVillageBuildingColliders, getVillageNatureColliders, getVillagePropColliders, isVillagePositionBlocked } from '../systems/overworld/collisions.js';

const village = LOCATIONS.village;
assert.equal(village.mapCols, 24);
assert.equal(village.mapRows, 18);
assert.equal(village.safe, true);
assert.deepEqual(village.enemies, []);
assert.deepEqual([village.spawnX, village.spawnY], [12, 11.5]);
assert.equal(village.npcs.length, 7);

const buildings = village.statics.filter(item => item.buildingStyle);
assert.equal(buildings.length, 6, 'the rebuilt village must contain six authored, static buildings');
assert.deepEqual(new Set(buildings.map(item => item.buildingStyle)),
  new Set(['forge', 'hall', 'healer', 'alchemy', 'tavern', 'market']));
assert.ok(buildings.every(item => item.decorative === true), 'building art remains static and cannot steal interaction prompts');

const portals = village.statics.filter(item => ['world-portal', 'tower-portal'].includes(item.id));
assert.equal(portals.length, 2);
assert.deepEqual(portals.map(item => item.propStyle).sort(), ['tower-gate', 'world-portal']);
assert.ok(portals.every(item => !item.decorative && item.interactionRadius === 48));
assert.notEqual(portals[0].x, portals[1].x);

const serviceIds = ['elder','questBoard','herald','bard','blacksmith','healer','alchemist','merchant','guard'];
const services = village.statics.filter(item => serviceIds.includes(item.id));
assert.equal(services.length, serviceIds.length);
assert.ok(services.every(item => item.interactionRadius === 34));
assert.equal(village.npcs.length + services.length, 16, 'all ambient residents and named services must remain available');

assert.ok(village.statics.some(item => item.propStyle === 'lantern'));
assert.ok(village.statics.some(item => item.propStyle === 'fountain'));
assert.ok(village.statics.some(item => item.natureStyle === 'hedge'));
assert.ok(village.statics.some(item => item.natureStyle === 'fence'));
assert.ok(village.statics.every(item => item.x >= 0 && item.x < village.mapCols && item.y >= 0 && item.y < village.mapRows));

const map = generateMap('village', village.mapCols, village.mapRows);
assert.equal(map.length, village.mapRows);
assert.ok(map.every(row => row.length === village.mapCols));
assert.ok(map[8].every(tile => tile === 1), 'the main east-west street must connect both edges');
assert.ok(map.every(row => row[11] === 1 && row[12] === 1), 'the two-tile north-south avenue must remain continuous');
assert.ok(map.slice(6, 12).every(row => row.slice(8, 16).every(tile => tile === 1)), 'the central plaza must be a clear paved area');
assert.ok(map.flat().every(tile => tile === 0 || tile === 1));
assert.ok(map.every((row,y) => row.every((tile,x) => !isBlocked(map,x,y,'village'))));
assert.deepEqual(generateMap('village', village.mapCols, village.mapRows), map, 'village generation must be deterministic');

const spawned = spawnStatics(village, 'village');
assert.equal(spawned.length, village.statics.length);
assert.equal(spawned.filter(item => item.buildingStyle).length, buildings.length);
assert.ok(spawned.filter(item => item.buildingStyle).every(item => item.interactionRadius === 0));
const ambient = spawnNPCs(village, 'village', () => 0.5);
assert.equal(ambient.length, village.npcs.length);
assert.ok(ambient.every(npc => npc.interactionRadius === 0 && npc.wanderRadius > 0));

const spawnX = village.spawnX * 48 + 24;
const spawnY = village.spawnY * 48 + 24;
assert.equal(isVillagePositionBlocked(spawnX, spawnY, 9, village.statics), false,
  'player spawn must be outside all building, prop and nature colliders');
for (let y = spawnY; y >= 12; y -= 12) {
  assert.equal(isVillagePositionBlocked(spawnX, y, 9, village.statics), false,
    'the central northbound lane must remain clear of houses, props and nature');
}

const buildingColliders = getVillageBuildingColliders(village.statics);
const natureColliders = getVillageNatureColliders(village.statics);
const propColliders = getVillagePropColliders(village.statics);
assert.equal(buildingColliders.length, buildings.length, 'each house must have one continuous solid body collider');
assert.ok(natureColliders.length >= 8);
assert.ok(propColliders.length >= 4);
for (const building of buildings) {
  const centerX = building.x * 48 + 24;
  const centerY = building.y * 48 + 24;
  assert.equal(isVillagePositionBlocked(centerX, centerY, 9, village.statics), true,
    `${building.id}: player must not pass through the house body`);
  assert.equal(isVillagePositionBlocked(centerX, centerY + 12, 9, village.statics), true,
    `${building.id}: the visible front door must remain solid until an explicit entrance interaction exists`);
}
for (const service of services) {
  const x = service.x * 48 + 24;
  const y = service.y * 48 + 24;
  assert.equal(isVillagePositionBlocked(x, y, 8, village.statics), false,
    `${service.id}: the service interaction point must remain physically accessible`);
}
assert.ok(!propColliders.some(item => ['world-portal','tower-portal'].includes(item.id)));

console.log('check-village-layout: PASS (rebuilt Aurora layout, six solid buildings, preserved services, portals, paths and static scenery)');
