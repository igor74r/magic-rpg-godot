import assert from 'node:assert/strict';
import { LOCATIONS } from '../data/locations.js';
import { generateMap, isBlocked } from '../systems/overworld/map.js';
import { spawnNPCs, spawnStatics } from '../systems/overworld/spawn.js';

const village = LOCATIONS.village;
assert.equal(village.mapCols, 19, 'Aurora width must be exactly half of the previous 38 tiles');
assert.equal(village.mapRows, 14, 'Aurora height must be exactly half of the previous 28 tiles');
assert.equal(village.safe, true, 'Aurora remains a safe location');
assert.deepEqual(village.enemies, [], 'Aurora must not spawn enemies');
assert.equal(village.statics.length, 11, 'nine service NPCs and two portals remain in statics');
assert.equal(village.npcs.length, 7, 'all seven roaming/resident NPCs remain');
assert.equal(village.statics.filter(item => item.buildingStyle || item.natureStyle || (item.propStyle && !['world-portal', 'tower-gate'].includes(item.propStyle))).length, 0,
  'all scenery must be removed except the two requested portals');
assert.equal(village.npcs.length + village.statics.filter(item => !['world-portal', 'tower-portal'].includes(item.id)).length, 16, 'all sixteen Aurora NPCs must be preserved');
const worldPortal = village.statics.find(item => item.id === 'world-portal');
const towerPortal = village.statics.find(item => item.id === 'tower-portal');
assert.ok(worldPortal && towerPortal, 'both world and tower portals must be present');
assert.equal(worldPortal.propStyle, 'world-portal');
assert.equal(towerPortal.propStyle, 'tower-gate');
assert.equal(worldPortal.decorative, false);
assert.equal(towerPortal.decorative, false);
assert.equal(worldPortal.y, towerPortal.y, 'portals must stand side by side in one row');
assert.ok(Math.abs(worldPortal.x - towerPortal.x) <= 6, 'portals must be placed beside one another');
assert.ok([worldPortal, towerPortal].every(item => item.x > 0 && item.x < village.mapCols && item.y > 0 && item.y < village.mapRows), 'both portals must fit inside the compact village');

const allNpcs = [
  ...village.npcs.map(item => ({ ...item, source: 'npcs' })),
  ...village.statics.filter(item => !['world-portal', 'tower-portal'].includes(item.id)).map(item => ({ ...item, source: 'statics' }))
].sort((a, b) => a.y - b.y);
assert.ok(allNpcs.every(item => item.x === 9.5), 'all NPCs must share one centered vertical column');
assert.ok(allNpcs.every(item => item.x >= 0 && item.x < village.mapCols && item.y >= 0 && item.y < village.mapRows),
  'all NPCs must fit inside the reduced map');
for (let index = 1; index < allNpcs.length; index++) {
  assert.ok(allNpcs[index].y > allNpcs[index - 1].y, 'NPCs must be ordered from top to bottom');
  assert.ok((allNpcs[index].y - allNpcs[index - 1].y) * 48 >= 38,
    'NPC bodies must have enough vertical separation');
}
assert.ok(village.npcs.filter(item => item.ambient).every(item => item.wanderRadius === 0),
  'ambient villagers must remain in the authored vertical line');

const map = generateMap('village', village.mapCols, village.mapRows);
assert.equal(map.length, 14);
assert.ok(map.every(row => row.length === 19));
assert.ok(map.flat().every(tile => tile === 0), 'the reduced village ground must contain no roads, gardens or obstacles');
for (let y = 0; y < village.mapRows; y++) {
  for (let x = 0; x < village.mapCols; x++) {
    assert.equal(isBlocked(map, x, y, 'village'), false, 'every tile must be walkable');
  }
}
assert.deepEqual(spawnNPCs(village, 'village', () => 0.5).map(npc => npc.id).sort(),
  village.npcs.map(npc => npc.id).sort(), 'all regular NPCs must spawn with their original identities');
assert.deepEqual(spawnStatics(village, 'village').map(npc => npc.id).sort(),
  village.statics.map(npc => npc.id).sort(), 'all service NPCs must remain interactable static NPCs');

console.log('check-village-layout: PASS (19x14 empty ground, 16 NPCs in one vertical column, two adjacent portals)');
