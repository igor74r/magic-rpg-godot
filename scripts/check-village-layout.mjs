import assert from 'node:assert/strict';
import { LOCATIONS } from '../data/locations.js';
import { generateMap, isBlocked } from '../systems/overworld/map.js';
import { spawnNPCs, spawnStatics } from '../systems/overworld/spawn.js';
import { getVillageBuildingColliders, getVillageNatureColliders, getVillagePropColliders } from '../systems/overworld/collisions.js';

const village = LOCATIONS.village;
assert.equal(village.mapCols, 24, 'Aurora must be moderately expanded to 24 tiles wide');
assert.equal(village.mapRows, 18, 'Aurora must be moderately expanded to 18 tiles high');
assert.equal(village.safe, true);
assert.deepEqual(village.enemies, []);
assert.deepEqual([village.spawnX, village.spawnY], [12, 11.5], 'player spawn must be on the open southern edge of the square');
assert.equal(village.npcs.length, 7);
const portals = village.statics.filter(item => ['world-portal', 'tower-portal'].includes(item.id));
assert.equal(portals.length, 2);
assert.deepEqual(portals.map(item => item.propStyle).sort(), ['tower-gate', 'world-portal']);
assert.ok(portals.every(item => !item.decorative && item.interactionRadius === 48));
assert.equal(portals[0].y, portals[1].y);
assert.ok(Math.abs(portals[0].x - portals[1].x) <= 4, 'the two portals must sit together beside the central square');
const service = village.statics.filter(item => ['elder','questBoard','herald','bard','blacksmith','healer','alchemist','merchant','guard'].includes(item.id));
assert.equal(service.length, 9);
assert.ok(service.every(item => item.interactionRadius === 34), 'service interaction radii must be short and consistent');
assert.equal(village.npcs.length + service.length, 16, 'all sixteen named village residents/services must remain');
assert.deepEqual(new Set(village.statics.filter(item => item.buildingStyle).map(item => item.buildingStyle)),
  new Set(['hall','forge','healer','alchemy','market']), 'service buildings must use the authored Aurora architecture');
assert.ok(village.statics.some(item => item.natureStyle === 'hedge') && village.statics.some(item => item.natureStyle === 'fence'),
  'village must include green yards and garden fences');
assert.ok(village.statics.some(item => item.propStyle === 'lantern'), 'village must include street lighting');
assert.ok(village.statics.some(item => item.propStyle === 'fountain'), 'central square must have a fountain');
assert.ok(village.statics.every(item => item.x >= 0 && item.x < village.mapCols && item.y >= 0 && item.y < village.mapRows),
  'all buildings, residents, portals and decorations must fit within the village bounds');

const map = generateMap('village', village.mapCols, village.mapRows);
assert.equal(map.length, 18);
assert.ok(map.every(row => row.length === 24));
assert.ok(map.flat().includes(1), 'the village must contain authored road tiles');
assert.ok(map[8].every(tile => tile === 1), 'the east-west avenue must connect both sides of the village');
assert.ok(map.every(row => row[11] === 1 && row[12] === 1), 'the north-south avenue must remain continuous');
assert.ok(map.slice(6, 12).every(row => row.slice(9, 15).every(tile => tile === 1)), 'the central square must be a clear paved plaza');
assert.ok(map.flat().every(tile => tile === 0 || tile === 1), 'village terrain must use only walkable grass and road tiles');
assert.ok(map.every((row,y) => row.every((tile,x) => !isBlocked(map,x,y,'village'))), 'roads and grass must remain walkable');

const spawned = spawnStatics(village, 'village');
assert.equal(spawned.length, village.statics.length, 'all authored buildings, services and decor must spawn');
assert.equal(spawned.filter(item => item.buildingStyle).length, 5);
assert.equal(spawned.filter(item => item.propStyle === 'world-portal' || item.propStyle === 'tower-gate').length, 2);
assert.ok(spawned.filter(item => item.decorative).every(item => item.interactionRadius === 0),
  'decoration must never compete for the interaction prompt');
assert.ok(spawned.filter(item => service.some(npc => npc.id === item.id)).every(item => item.interactionRadius === 34),
  'each service NPC must retain its short, dedicated interaction radius');
assert.equal(spawnNPCs(village, 'village', () => 0.5).length, 7);
assert.ok(spawnNPCs(village, 'village', () => 0.5).every(npc => npc.interactionRadius === 0 && npc.wanderRadius > 0),
  'ambient residents wander locally but do not compete for service interaction');

const buildingColliders = getVillageBuildingColliders(village.statics);
const natureColliders = getVillageNatureColliders(village.statics);
const propColliders = getVillagePropColliders(village.statics);
assert.equal(buildingColliders.length, 15, 'each of five buildings must retain three doorway-aware wall colliders');
assert.ok(natureColliders.length >= 8, 'trees, hedges and fences must have ground-contact colliders');
assert.ok(propColliders.length >= 4, 'solid yard props must retain physical footprints');
assert.ok(!propColliders.some(item => ['world-portal','tower-portal'].includes(item.id)),
  'the portals must not block their approach lanes');

console.log('check-village-layout: PASS (24x18 Aurora, paved square and lanes, five service buildings, gardens, lighting, two portals, 16 NPCs)');
