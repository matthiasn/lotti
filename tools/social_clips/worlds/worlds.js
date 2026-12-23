// The tour's order. Take a world out by deleting its line; add one by writing
// a file in scenes/ that returns the same things as these.
import { createDaylight } from './scenes/daylight.js';
import { createLivingDeep } from './scenes/living_deep.js';
import { createObservatory } from './scenes/observatory.js';
import { createTimeTunnel } from './scenes/time_tunnel.js';

export const WORLDS = [createDaylight, createTimeTunnel, createObservatory, createLivingDeep];
