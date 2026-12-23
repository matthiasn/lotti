// Clay: a distance field turned into a mesh (surface nets), coloured per
// vertex. Everything soft in the clip, Granny first of all, is made of this.
import * as THREE from 'three';

export const ball = (x, y, z, r) => Math.sqrt(x * x + y * y + z * z) - r;
export const egg = (x, y, z, a, b, c) => {
  const k0 = Math.sqrt((x * x) / (a * a) + (y * y) / (b * b) + (z * z) / (c * c));
  const k1 = Math.sqrt((x * x) / a ** 4 + (y * y) / b ** 4 + (z * z) / c ** 4);
  return k1 === 0 ? -Math.min(a, b, c) : (k0 * (k0 - 1)) / k1;
};
/** A rod from `a` to `b` whose radius goes from `r0` to `r1`. */
export const rod = (x, y, z, a, b, r0, r1 = r0) => {
  const [bx, by, bz] = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
  const [px, py, pz] = [x - a[0], y - a[1], z - a[2]];
  const h = Math.min(1, Math.max(0, (px * bx + py * by + pz * bz) / (bx * bx + by * by + bz * bz)));
  return ball(px - bx * h, py - by * h, pz - bz * h, r0 + (r1 - r0) * h);
};
export const smin = (a, b, k) => {
  const h = Math.max(k - Math.abs(a - b), 0) / k;
  return Math.min(a, b) - h * h * k * 0.25;
};
export const smax = (a, b, k) => -smin(-a, -b, k);

/**
 * @param {{min:number[], max:number[], cell:number,
 *   field:(x:number,y:number,z:number)=>number,
 *   paint?:(x:number,y:number,z:number)=>THREE.Color}} clay
 */
export function sculpt({ min, max, cell, field, paint }) {
  const n = [0, 1, 2].map((i) => Math.ceil((max[i] - min[i]) / cell) + 1);
  const [nx, ny, nz] = n;
  const v = new Float32Array(nx * ny * nz);
  const at = (i, j, k) => i + nx * (j + ny * k);
  for (let k = 0; k < nz; k++)
    for (let j = 0; j < ny; j++)
      for (let i = 0; i < nx; i++)
        v[at(i, j, k)] = field(min[0] + i * cell, min[1] + j * cell, min[2] + k * cell);

  const ids = new Int32Array(v.length).fill(-1);
  const pos = [];
  for (let k = 0; k < nz - 1; k++)
    for (let j = 0; j < ny - 1; j++)
      for (let i = 0; i < nx - 1; i++) {
        let [sx, sy, sz, hits] = [0, 0, 0, 0];
        const corner = (c) => v[at(i + (c & 1), j + ((c >> 1) & 1), k + (c >> 2))];
        for (let a = 0; a < 8; a++)
          for (let axis = 1; axis < 8; axis <<= 1) {
            if (a & axis) continue;
            const [va, vb] = [corner(a), corner(a | axis)];
            if (va < 0 === vb < 0) continue;
            const f = va / (va - vb);
            sx += (a & 1) + (axis === 1 ? f : 0);
            sy += ((a >> 1) & 1) + (axis === 2 ? f : 0);
            sz += (a >> 2) + (axis === 4 ? f : 0);
            hits++;
          }
        if (!hits) continue;
        ids[at(i, j, k)] = pos.length / 3;
        pos.push(min[0] + (i + sx / hits) * cell, min[1] + (j + sy / hits) * cell, min[2] + (k + sz / hits) * cell);
      }

  const index = [];
  const quad = (a, b, c, d, flip) => {
    if (a < 0 || b < 0 || c < 0 || d < 0) return;
    if (flip) index.push(a, c, b, a, d, c);
    else index.push(a, b, c, a, c, d);
  };
  for (let k = 1; k < nz - 1; k++)
    for (let j = 1; j < ny - 1; j++)
      for (let i = 1; i < nx - 1; i++) {
        const inside = v[at(i, j, k)] < 0;
        const g = (a, b, c) => ids[at(i - a, j - b, k - c)];
        if (inside !== v[at(i + 1, j, k)] < 0) quad(g(0, 0, 0), g(0, 1, 0), g(0, 1, 1), g(0, 0, 1), !inside);
        if (inside !== v[at(i, j + 1, k)] < 0) quad(g(0, 0, 0), g(0, 0, 1), g(1, 0, 1), g(1, 0, 0), !inside);
        if (inside !== v[at(i, j, k + 1)] < 0) quad(g(0, 0, 0), g(1, 0, 0), g(1, 1, 0), g(0, 1, 0), !inside);
      }

  const normal = new Float32Array(pos.length);
  const color = paint && new Float32Array(pos.length);
  const e = cell * 0.5;
  for (let p = 0; p < pos.length; p += 3) {
    const [x, y, z] = [pos[p], pos[p + 1], pos[p + 2]];
    const gx = field(x + e, y, z) - field(x - e, y, z);
    const gy = field(x, y + e, z) - field(x, y - e, z);
    const gz = field(x, y, z + e) - field(x, y, z - e);
    const l = Math.sqrt(gx * gx + gy * gy + gz * gz) || 1;
    normal.set([gx / l, gy / l, gz / l], p);
    if (paint) paint(x, y, z).toArray(color, p);
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('normal', new THREE.BufferAttribute(normal, 3));
  if (paint) geo.setAttribute('color', new THREE.BufferAttribute(color, 3));
  geo.setIndex(index);
  return geo;
}

/**
 * Fine surface that needs no texture coordinates: `height` is GLSL giving the
 * relief at object position `p`, applied as a bump `depth` deep. `sway` moves
 * cloth; `unit` is the scale the mesh is shown at.
 */
export function relief(material, height, { depth = 0.002, sway = null, unit = 1 } = {}) {
  material.onBeforeCompile = (shader) => {
    if (sway) shader.uniforms.uSway = sway;
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', `#include <common>\nvarying vec3 vObj;${sway ? 'uniform vec2 uSway;' : ''}`)
      .replace(
        '#include <begin_vertex>',
        `#include <begin_vertex>\nvObj=position;${
          sway
            ? `float hang=smoothstep(.72,.30,position.y);
               transformed.x+=hang*uSway.y*sin(uSway.x*1.7+position.y*9.+position.z*7.);
               transformed.z+=hang*uSway.y*cos(uSway.x*1.3+position.x*8.);`
            : ''
        }`,
      );
    shader.fragmentShader = shader.fragmentShader
      .replace(
        '#include <common>',
        `#include <common>\nvarying vec3 vObj;
         float hashR(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
         float noiseR(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);
           return mix(mix(mix(hashR(i),hashR(i+vec3(1,0,0)),f.x),mix(hashR(i+vec3(0,1,0)),hashR(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(hashR(i+vec3(0,0,1)),hashR(i+vec3(1,0,1)),f.x),mix(hashR(i+vec3(0,1,1)),hashR(i+vec3(1,1,1)),f.x),f.y),f.z);}
         float reliefAt(vec3 p){${height}}`,
      )
      // Fuzz takes the colour of what it grows on: none inside a dark mouth.
      .replace('#include <lights_physical_fragment>', `#include <lights_physical_fragment>
        #if defined(USE_SHEEN)&&defined(USE_COLOR)
        float lit=smoothstep(.02,.4,vColor.r);material.sheenColor*=lit;material.specularColor*=lit;material.specularF90*=lit;
        #endif`)
      .replace(
        '#include <normal_fragment_maps>',
        `#include <normal_fragment_maps>
         {
           // Fades out where a stitch is smaller than a pixel, else it shimmers.
           float h=reliefAt(vObj)*${(depth * unit).toFixed(6)};
           float fade=1.-smoothstep(.0012,.005,length(fwidth(vObj))*${unit.toFixed(4)});
           vec3 dx=dFdx(-vViewPosition),dy=dFdy(-vViewPosition);
           vec3 r1=cross(dy,normal),r2=cross(normal,dx);
           float det=dot(dx,r1);
           vec3 grad=sign(det)*(dFdx(h)*r1+dFdy(h)*r2)*fade;
           normal=normalize(abs(det)*normal-grad);
         }`,
      );
  };
  material.customProgramCacheKey = () => height + depth + !!sway;
  return material;
}
