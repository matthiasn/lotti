// Lotti's things as panes of glass: a task, a day, a voice note, a photo, a
// habit… Painted on a canvas once, then lit in the world by their own shader.
import * as THREE from 'three';
import { NOISE, rng } from './util.js';

const FONT = 'Inter, system-ui, sans-serif';
export const loadFonts = () => Promise.allSettled([500, 600, 700].map((w) => document.fonts.load(`${w} 40px Inter`)));

// ---- Little paintings, for the photos -------------------------------------
const hills = (g, w, h, y, amp, color, r) => {
  const [a, b, c] = [r() * 6, 2 + r() * 2, 5 + r() * 3];
  g.fillStyle = color;
  g.beginPath();
  g.moveTo(0, h);
  for (let x = 0; x <= w; x += 6) g.lineTo(x, y + amp * (Math.sin(a + (x / w) * b * 2) + 0.4 * Math.sin(a * 2 + (x / w) * c * 2)));
  g.lineTo(w, h);
  g.fill();
};
const sky = (g, w, h, stops) => {
  const s = g.createLinearGradient(0, 0, 0, h);
  stops.forEach((c, i) => s.addColorStop(i / (stops.length - 1), c));
  g.fillStyle = s;
  g.fillRect(0, 0, w, h);
};
const glow = (g, x, y, r, color) => {
  const s = g.createRadialGradient(x, y, 0, x, y, r);
  s.addColorStop(0, color);
  s.addColorStop(1, 'rgba(255,255,255,0)');
  g.fillStyle = s;
  g.fillRect(x - r, y - r, r * 2, r * 2);
};
const SCENES = {
  sunset(g, w, h, r) {
    sky(g, w, h, ['#33407e', '#b8587f', '#ff9a5a', '#ffd98c']);
    glow(g, w * 0.6, h * 0.56, w * 0.5, 'rgba(255,240,190,.95)');
    g.fillStyle = '#3b3566';
    g.fillRect(0, h * 0.62, w, h);
    for (let i = 0; i < 90; i++) {
      g.fillStyle = `rgba(255,${190 + r() * 50},130,${0.15 + r() * 0.4})`;
      const y = h * (0.625 + r() * 0.37);
      const s = (y / h - 0.6) * w;
      g.fillRect(w * 0.6 + (r() - 0.5) * s * 1.3, y, s * 0.3 * r() + 8, 2 + (y / h - 0.6) * 9);
    }
  },
  mountains(g, w, h, r) {
    sky(g, w, h, ['#6fa8dc', '#cfe4f3', '#fbeedb']);
    hills(g, w, h, h * 0.5, 38, '#9db4cc', r);
    hills(g, w, h, h * 0.6, 34, '#6d8fa8', r);
    hills(g, w, h, h * 0.72, 26, '#3f6a63', r);
    hills(g, w, h, h * 0.86, 20, '#24493f', r);
  },
  pond(g, w, h, r) {
    sky(g, w, h, ['#a8d8f0', '#e9f5e6', '#b9dc9a']);
    hills(g, w, h, h * 0.42, 16, '#7fb56a', r);
    g.fillStyle = '#5fa6c4';
    g.beginPath();
    g.ellipse(w * 0.5, h * 0.76, w * 0.56, h * 0.24, 0, 0, 7);
    g.fill();
    for (const [x, y, s] of [[0.32, 0.7, 1], [0.55, 0.78, 1.25], [0.76, 0.68, 0.85]]) {
      g.fillStyle = 'rgba(255,255,255,.35)';
      g.beginPath();
      g.ellipse(w * x, h * y + 20 * s, 52 * s, 9 * s, 0, 0, 7);
      g.fill();
      g.fillStyle = '#fff';
      g.beginPath();
      g.ellipse(w * x, h * y, 40 * s, 21 * s, -0.1, 0, 7);
      g.arc(w * x + 34 * s, h * y - 27 * s, 14 * s, 0, 7);
      g.fill();
      g.fillStyle = '#f39a2c';
      g.fillRect(w * x + 45 * s, h * y - 29 * s, 15 * s, 7 * s);
    }
  },
  cake(g, w, h, r) {
    sky(g, w, h, ['#3a1c2c', '#8a3f45', '#d98a56']);
    for (let i = 0; i < 26; i++) glow(g, r() * w, r() * h * 0.7, 20 + r() * 50, `rgba(255,${190 + r() * 60},120,.32)`);
    g.fillStyle = '#fff3e4';
    g.fillRect(w * 0.22, h * 0.6, w * 0.56, h * 0.26);
    g.fillStyle = '#e4708a';
    g.beginPath();
    g.ellipse(w * 0.5, h * 0.6, w * 0.28, h * 0.055, 0, 0, 7);
    g.fill();
    for (let i = 0; i < 7; i++) {
      const x = w * (0.29 + i * 0.07);
      g.fillStyle = ['#8fd3ff', '#ffd66b', '#b7f0c1'][i % 3];
      g.fillRect(x - 4, h * 0.46, 8, h * 0.13);
      glow(g, x, h * 0.43, 34, 'rgba(255,236,170,1)');
    }
  },
  garden(g, w, h, r) {
    sky(g, w, h, ['#dff0f7', '#cfe8b8', '#5f9a4d']);
    hills(g, w, h, h * 0.34, 12, '#86b97a', r);
    hills(g, w, h, h * 0.42, 10, '#4f8f4c', r);
    // Far to near, so the bed gets deeper and the blooms larger.
    for (let i = 0; i < 900; i++) {
      const k = i / 900;
      const y = h * (0.42 + k * 0.62);
      const s = 2.5 + k * k * 20 * (0.5 + r() * 0.5);
      g.fillStyle = r() < 0.6 ? ['#2f6e38', '#3f8a43', '#275c33', '#57a24d'][Math.floor(r() * 4)] : ['#e8567c', '#d93a63', '#f7a8bd', '#ffe9ef'][Math.floor(r() * 4)];
      g.beginPath();
      g.arc(r() * w, y, s, 0, 7);
      g.fill();
    }
  },
  snow(g, w, h, r) {
    sky(g, w, h, ['#1d2c52', '#5a6fa3', '#d9c3cf']);
    hills(g, w, h, h * 0.66, 22, '#c9d5ea', r);
    hills(g, w, h, h * 0.8, 16, '#f2f6fd', r);
    for (let i = 0; i < 12; i++) {
      const [x, y, s] = [r() * w, h * (0.64 + r() * 0.2), 26 + r() * 40];
      g.fillStyle = '#20384a';
      g.beginPath();
      g.moveTo(x, y - s * 2.1);
      g.lineTo(x - s * 0.6, y);
      g.lineTo(x + s * 0.6, y);
      g.fill();
    }
    for (let i = 0; i < 140; i++) {
      g.fillStyle = `rgba(255,255,255,${0.4 + r() * 0.6})`;
      g.fillRect(r() * w, r() * h, 3, 3);
    }
  },
};
export const PHOTOS = Object.keys(SCENES);

// ---- Card faces -----------------------------------------------------------
const PAD = 44;
const text = (g, s, x, y, size, color, weight = 500) => {
  g.font = `${weight} ${size}px ${FONT}`;
  g.fillStyle = color;
  g.fillText(s, x, y);
  return g.measureText(s).width;
};
const pill = (g, x, y, w, h, color) => {
  g.fillStyle = color;
  g.beginPath();
  g.roundRect(x, y, w, h, h / 2);
  g.fill();
};
const tick = (g, x, y, s, c, on, ink) => {
  g.lineWidth = 5;
  g.beginPath();
  g.roundRect(x, y, s, s, 10);
  if (on) {
    g.fillStyle = c.accent;
    g.fill();
    g.strokeStyle = c.onAccent;
    g.beginPath();
    g.moveTo(x + s * 0.24, y + s * 0.52);
    g.lineTo(x + s * 0.43, y + s * 0.7);
    g.lineTo(x + s * 0.77, y + s * 0.32);
    g.stroke();
  } else {
    g.strokeStyle = ink;
    g.stroke();
  }
};

/** name → { size: [w, h] in pixels, paint(g, w, h, palette, random, props) } */
const FACES = {
  task: {
    size: [720, 470],
    paint(g, w, h, c, r, { title = 'Plan the garden party', status = 'In progress', items = ['Invite the neighbours', 'Order the cake', 'Find the lanterns'], done = 2 }) {
      const s = 26;
      g.font = `600 ${s}px ${FONT}`;
      pill(g, PAD, 40, g.measureText(status).width + 48, 50, c.soft);
      text(g, status, PAD + 24, 74, s, c.accent, 600);
      text(g, title, PAD, 158, 48, c.ink, 700);
      items.forEach((it, i) => {
        const y = 200 + i * 76;
        tick(g, PAD, y, 42, c, i < done, c.muted);
        text(g, it, PAD + 66, y + 33, 33, i < done ? c.muted : c.ink);
      });
    },
  },
  day: {
    size: [560, 760],
    paint(g, w, h, c, r, { title = 'Today' }) {
      text(g, title, PAD, 96, 60, c.ink, 700);
      const rows = [['8:30', 'Walk to the pond', c.accent2, 90], ['10:00', 'Knitting club site', c.accent, 170], ['13:00', 'Lunch with Rosa', c.accent3, 90], ['15:00', 'Review the code', c.accent, 130]];
      let y = 138;
      for (const [time, name, color, hh] of rows) {
        text(g, time, PAD, y + 40, 26, c.muted, 600);
        g.globalAlpha = 0.24;
        g.fillStyle = color;
        g.beginPath();
        g.roundRect(PAD + 92, y, w - PAD * 2 - 92, hh, 18);
        g.fill();
        g.globalAlpha = 1;
        g.fillStyle = color;
        g.beginPath();
        g.roundRect(PAD + 92, y, 9, hh, 5);
        g.fill();
        text(g, name, PAD + 122, y + 44, 29, c.ink, 600);
        y += hh + 16;
      }
    },
  },
  habit: {
    size: [560, 480],
    paint(g, w, h, c, r, { title = 'Morning walk' }) {
      text(g, title, PAD, 88, 44, c.ink, 700);
      text(g, '23 days in a row', PAD, 134, 28, c.accent, 600);
      const s = 38;
      for (let x = 0; x < 10; x++)
        for (let y = 0; y < 6; y++) {
          g.globalAlpha = x * 6 + y > 57 ? 0.12 : r() < 0.14 ? 0.18 : 0.45 + r() * 0.55;
          g.fillStyle = c.accent;
          g.beginPath();
          g.roundRect(PAD + x * (s + 10), 168 + y * (s + 10), s, s, 9);
          g.fill();
        }
      g.globalAlpha = 1;
    },
  },
  voice: {
    size: [720, 270],
    paint(g, w, h, c, r, { title = 'Voice note', length = '0:42' }) {
      text(g, title, PAD, 84, 38, c.ink, 700);
      g.font = `600 30px ${FONT}`;
      text(g, length, w - PAD - g.measureText(length).width, 84, 30, c.muted, 600);
      pill(g, PAD, 128, 92, 92, c.accent);
      g.fillStyle = c.onAccent;
      g.beginPath();
      g.moveTo(PAD + 36, 150);
      g.lineTo(PAD + 68, 174);
      g.lineTo(PAD + 36, 198);
      g.fill();
      for (let i = 0; i < 40; i++) {
        const a = (0.2 + 0.8 * Math.abs(Math.sin(i * 0.7) * Math.sin(i * 0.23 + 1))) * (0.6 + r() * 0.4) * 88;
        pill(g, 168 + i * 12.6, 174 - a / 2, 7, Math.max(8, a), i < 17 ? c.accent : c.muted);
      }
    },
  },
  summary: {
    size: [720, 440],
    paint(g, w, h, c, r, { title = 'What matters now', lines = ['The form works on a phone.', 'Two names are on the list.', 'Next: say yes to the change.'] }) {
      g.fillStyle = c.agent;
      const [x, y] = [PAD + 26, 74];
      for (const [dx, dy, s] of [[0, 0, 28], [26, -22, 13]]) {
        g.beginPath();
        for (let i = 0; i < 8; i++) {
          const a = (i / 8) * Math.PI * 2;
          const q = i % 2 ? s * 0.3 : s;
          g.lineTo(x + dx + Math.cos(a) * q, y + dy + Math.sin(a) * q);
        }
        g.fill();
      }
      text(g, title, PAD + 74, 90, 42, c.ink, 700);
      lines.forEach((l, i) => {
        g.fillStyle = c.agent;
        g.beginPath();
        g.arc(PAD + 14, 172 + i * 82, 8, 0, 7);
        g.fill();
        text(g, l, PAD + 46, 184 + i * 82, 35, c.ink);
      });
    },
  },
  goal: {
    size: [520, 560],
    paint(g, w, h, c, r, { title = 'Learn Italian', share = 0.72 }) {
      g.lineCap = 'round';
      g.lineWidth = 38;
      g.strokeStyle = c.soft;
      g.beginPath();
      g.arc(w / 2, 238, 148, 0, 7);
      g.stroke();
      g.strokeStyle = c.accent3;
      g.beginPath();
      g.arc(w / 2, 238, 148, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * share);
      g.stroke();
      g.textAlign = 'center';
      text(g, `${Math.round(share * 100)}%`, w / 2, 264, 76, c.ink, 700);
      text(g, title, w / 2, 484, 40, c.ink, 700);
      g.textAlign = 'left';
    },
  },
  time: {
    size: [640, 440],
    paint(g, w, h, c, r, { title = 'Where the week went' }) {
      text(g, title, PAD, 84, 40, c.ink, 700);
      for (let i = 0; i < 7; i++) {
        let y = 350;
        for (const color of [c.accent, c.accent2, c.accent3]) {
          const hh = 20 + r() * 68;
          g.fillStyle = color;
          g.beginPath();
          g.roundRect(PAD + i * 80, y - hh, 52, hh - 6, 9);
          g.fill();
          y -= hh;
        }
        text(g, 'MTWTFSS'[i], PAD + 16 + i * 80, 396, 26, c.muted, 600);
      }
    },
  },
  photo: {
    size: [720, 540],
    paint(g, w, h, c, r, { scene = 'sunset', caption = '' }) {
      SCENES[scene](g, w, h, r);
      if (!caption) return;
      const s = g.createLinearGradient(0, h * 0.66, 0, h);
      s.addColorStop(0, 'rgba(0,0,0,0)');
      s.addColorStop(1, 'rgba(0,0,0,.62)');
      g.fillStyle = s;
      g.fillRect(0, h * 0.6, w, h * 0.4);
      text(g, caption, PAD, h - 40, 40, '#fff', 600);
    },
  },
  person: {
    size: [560, 250],
    paint(g, w, h, c, r, { name = 'Rosa', line = 'Tea on Thursday', color = '#f2a65a' }) {
      g.fillStyle = color;
      g.beginPath();
      g.arc(PAD + 76, h / 2, 76, 0, 7);
      g.fill();
      g.textAlign = 'center';
      text(g, name[0], PAD + 76, h / 2 + 28, 78, '#fff', 700);
      g.textAlign = 'left';
      text(g, name, PAD + 184, h / 2 - 4, 50, c.ink, 700);
      text(g, line, PAD + 184, h / 2 + 46, 31, c.muted);
    },
  },
};

const VERT = /* glsl */ `
varying vec2 vUv;varying vec3 vN,vW,vL;
void main(){vUv=uv;vL=normal;vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;vN=normalize(mat3(modelMatrix)*normal);gl_Position=projectionMatrix*viewMatrix*w;}`;
const FRAG = (skyGLSL) => /* glsl */ `
${NOISE}
uniform float uTime;uniform vec3 uGlass,uEdge;uniform float uGain,uAlpha,uEdgeGain,uLit,uReflect;uniform vec2 uSize;uniform sampler2D uMap;
varying vec2 vUv;varying vec3 vN,vW,vL;
${skyGLSL}
void main(){
  vec3 V=normalize(cameraPosition-vW),N=normalize(vN);if(dot(N,V)<0.)N=-N;
  float fres=pow(1.-clamp(dot(N,V),0.,1.),3.);
  vec3 mirror=min(sky(reflect(-V,N)),vec3(3.))*uReflect;
  if(abs(vL.z)<.5){ // the cut edge of the pane, where the light collects
    gl_FragColor=vec4(uEdge*uEdgeGain*(1.+uLit*2.)*(.7+.6*N.y*N.y)+mirror*.6,uAlpha);return;
  }
  bool back=vL.z<0.;
  vec4 t=texture2D(uMap,back?vec2(1.-vUv.x,vUv.y):vUv);if(back)t.a*=.35;
  vec2 q=abs(vUv-.5)*uSize-(uSize*.5-.045);
  float d=length(max(q,0.))+min(max(q.x,q.y),0.)-.045;
  float rim=smoothstep(-.02,0.,d);
  float line=smoothstep(-.0075,-.003,d);
  vec3 glass=uGlass*(.75+.5*vUv.y);
  vec3 col=mix(glass,t.rgb*uGain,t.a);
  float a=mix(GLASS_ALPHA,1.,t.a);
  // A slow sheen crosses the pane; a touch lights it up.
  float sweep=smoothstep(.12,0.,abs(fract(vUv.x*.6+vUv.y*.35-uTime*.09+vW.z*.13)-.5));
  col+=mirror*(.10+fres*.9)+uEdge*(line*uEdgeGain*.8+rim*.12*uEdgeGain+sweep*.05+uLit*.10);
  a=clamp(a+line*.5+fres*.35+uLit*.15,0.,1.);
  gl_FragColor=vec4(col,a*uAlpha);
}`;

/**
 * @param {{palette:object, sky:string, glass:string, edge:string, gain?:number,
 *   edgeGain?:number, alpha?:number, reflect?:number, clock:{value:number}}} look
 * @returns a maker: `card('task', { width: 0.6, props })` → mesh with `.lit` and `.fade`
 */
export function cardMaker(look) {
  const cache = new Map();
  let seed = 7;
  return function card(kind, { width = 1, props = {} } = {}) {
    const face = FACES[kind];
    const [pw, ph] = face.size;
    const key = kind + JSON.stringify(props);
    if (!cache.has(key)) {
      const canvas = document.createElement('canvas');
      canvas.width = pw;
      canvas.height = ph;
      face.paint(canvas.getContext('2d'), pw, ph, look.palette, rng((seed += 13)), props);
      const map = new THREE.CanvasTexture(canvas);
      map.colorSpace = THREE.SRGBColorSpace;
      map.anisotropy = 8;
      cache.set(key, map);
    }
    const height = (width * ph) / pw;
    const r = 0.045;
    const [x, y] = [width / 2, height / 2];
    const shape = new THREE.Shape();
    shape.moveTo(-x + r, -y);
    for (const [cx, cy, a] of [[x - r, -y + r, -Math.PI / 2], [x - r, y - r, 0], [-x + r, y - r, Math.PI / 2], [-x + r, -y + r, Math.PI]]) shape.absarc(cx, cy, r, a, a + Math.PI / 2);
    const depth = 0.014;
    const geo = new THREE.ExtrudeGeometry(shape, { depth, bevelEnabled: false, curveSegments: 8 });
    geo.translate(0, 0, -depth / 2);
    const [p, uv] = [geo.attributes.position, geo.attributes.uv];
    for (let i = 0; i < p.count; i++) uv.setXY(i, p.getX(i) / width + 0.5, p.getY(i) / height + 0.5);
    const mat = new THREE.ShaderMaterial({
      uniforms: {
        uMap: { value: cache.get(key) }, uTime: look.clock, uSize: { value: new THREE.Vector2(width, height) },
        uGlass: { value: new THREE.Color(look.glass) }, uEdge: { value: new THREE.Color(look.edge) },
        uGain: { value: look.gain ?? 1 }, uAlpha: { value: 1 }, uEdgeGain: { value: look.edgeGain ?? 1 }, uLit: { value: 0 }, uReflect: { value: look.reflect ?? 1 },
      },
      vertexShader: VERT,
      fragmentShader: FRAG(look.sky).replace('GLASS_ALPHA', (look.alpha ?? 0.4).toFixed(3)),
      transparent: true,
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.renderOrder = 1;
    mesh.userData.height = height;
    Object.defineProperty(mesh, 'lit', { set: (v) => (mat.uniforms.uLit.value = v) });
    Object.defineProperty(mesh, 'fade', {
      set: (v) => {
        mat.uniforms.uAlpha.value = v;
        mesh.visible = v > 0.01;
      },
    });
    return mesh;
  };
}
