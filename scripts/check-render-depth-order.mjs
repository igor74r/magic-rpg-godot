import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { buildDepthItems } from '../ui/overworld/depth-order.js';
import { LOCATIONS } from '../data/locations.js';
import { state } from '../systems/state.js';
import { spawnStatics } from '../systems/overworld/spawn.js';

const stat = { id: 'house', x: 10, y: 80, depthOffset: 4 };
const npc = { id: 'villager', x: 20, y: 60 };
const event = { id: 'altar', x: 30, y: 95 };
const liveEnemy = { id: 'ghoul', x: 40, y: 72 };
const deadEnemy = { id: 'fallen-ghoul', x: 50, y: 20, dead: true };
const player = { id: 'hero', x: 60, y: 84 };
const ordered = buildDepthItems({
  statics: [stat],
  npcs: [npc],
  events: [event],
  enemies: [deadEnemy, liveEnemy],
  player
});

assert.deepEqual(ordered.map(entry => entry.kind), ['npc', 'enemy', 'static', 'event', 'player']);
assert.deepEqual(ordered.map(entry => entry.footY), [60, 72, 84, 96, 95].sort((a, b) => a - b));
assert.equal(ordered.some(entry => entry.item === deadEnemy), false, 'dead enemies must not enter the draw order');
assert.equal(ordered.find(entry => entry.kind === 'player').item, player, 'player must participate in depth sorting');
assert.equal(buildDepthItems(null).length, 0, 'missing world state must produce an empty draw list');

const contactSorted = buildDepthItems({
  statics: [
    { id: 'large-prop', y: 100, depthY: 148 },
    { id: 'building', y: 130, depthY: 138 }
  ],
  player: { id: 'hero', y: 120 }
});
assert.deepEqual(contactSorted.map(entry => entry.item.id), ['hero', 'building', 'large-prop'],
  'large Aurora props and buildings must sort against their rendered ground-contact points');

const auroraStatics = spawnStatics(LOCATIONS.village, 'village');
assert.equal(auroraStatics.length, LOCATIONS.village.statics.length, 'Aurora must depth-sort all authored service NPCs, buildings, props and portals');
const auroraServiceNpcs = auroraStatics.filter(item => ['elder','questBoard','herald','bard','blacksmith','healer','alchemist','merchant','guard'].includes(item.id));
const auroraPortals = auroraStatics.filter(item => ['world-portal', 'tower-portal'].includes(item.id));
assert.equal(auroraServiceNpcs.length, 9, 'all nine service NPCs must remain in the static render layer');
assert.equal(auroraStatics.filter(item => item.buildingStyle).length, 5, 'five authored service buildings must render');
assert.ok(auroraStatics.some(item => item.natureStyle === 'hedge') && auroraStatics.some(item => item.propStyle === 'lantern'),
  'garden borders and street lights must render as authored scenery');
assert.ok(auroraStatics.every(item => Number.isFinite(item.x) && Number.isFinite(item.y)),
  'service NPCs and portals must retain valid world coordinates');
assert.ok(auroraServiceNpcs.every(item => item.depthY === undefined),
  'service NPCs use their own body position as the depth anchor');
assert.deepEqual(auroraPortals.map(item => item.id).sort(), ['tower-portal', 'world-portal'],
  'both interactive portals must be included in the static render layer');
assert.ok(auroraPortals.every(item => item.depthY === item.y + 48),
  'portal sprites must sort by their ground-contact edge');

const previousGame = state.game;
try {
  state.game = { storyDragons: { 'ash-herald': true, 'ice-grasp': true, 'blood-crown': true } };
  const storyStatics = spawnStatics(LOCATIONS.village, 'village');
  assert.equal(storyStatics.length, auroraStatics.length,
    'campaign victories must not inject duplicate village decoration');
  assert.deepEqual(storyStatics.map(item => item.id).sort(), auroraStatics.map(item => item.id).sort(),
    'campaign victories must preserve exactly the authored village layout');
} finally {
  state.game = previousGame;
}

const renderSource = readFileSync(new URL('../ui/overworld/render.js', import.meta.url), 'utf8');
assert.ok(renderSource.includes('const depthItems = buildDepthItems(ow);'), 'renderer must use the shared depth-order helper');
assert.ok(renderSource.includes('drawPlayerByClass(ctx, sx + pLungeX, sy + pLungeY, state.game.player.class, theme.shadow, heroMoving)'), 'player sprite must receive screen coordinates, class, shadow and movement in the renderer signature order');
assert.equal((renderSource.match(/drawPlayerByClass\s*\(/g) || []).length, 1,
  'player must be drawn exactly once; a later unconditional draw would cover every foreground building');

console.log('Render depth order passed: player, buildings, NPCs, events and living enemies share one sorted layer');
