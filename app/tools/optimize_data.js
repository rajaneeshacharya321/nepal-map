// NepalMap data optimiser
// Reads data/*.geojson and writes smaller copies to data/min/*.geojson
//   - coordinates rounded to 5 decimals (about 1 metre, the same precision the app already uses for shared edges)
//   - consecutive duplicate points removed, rings kept closed
//   - feature ORDER and all properties are kept exactly, so saved colours still match
// The app loads data/min/ first and falls back to the original files if it is missing.
// Run:  node tools/optimize_data.js      (originals are never modified)

const fs = require('fs');
const path = require('path');

const dataDir = path.join(__dirname, '..', 'data');
const outDir = path.join(dataDir, 'min');
const names = ['provinces', 'districts', 'municipalities', 'wards'];
const F = 1e5;
const r = v => Math.round(v * F) / F;

function roundRing(ring) {
  const out = [];
  let px = null, py = null;
  for (const p of ring) {
    const x = r(p[0]), y = r(p[1]);
    if (x === px && y === py) continue;
    out.push([x, y]);
    px = x; py = y;
  }
  const wasClosed = ring.length > 1 && ring[0][0] === ring[ring.length - 1][0] && ring[0][1] === ring[ring.length - 1][1];
  if (wasClosed && (out[0][0] !== out[out.length - 1][0] || out[0][1] !== out[out.length - 1][1])) out.push([out[0][0], out[0][1]]);
  if (out.length < 4 && ring.length >= 4) return ring.map(p => [r(p[0]), r(p[1])]);
  return out;
}

function roundGeometry(g) {
  if (!g) return g;
  switch (g.type) {
    case 'Polygon': return { type: g.type, coordinates: g.coordinates.map(roundRing) };
    case 'MultiPolygon': return { type: g.type, coordinates: g.coordinates.map(poly => poly.map(roundRing)) };
    case 'LineString': return { type: g.type, coordinates: g.coordinates.map(p => [r(p[0]), r(p[1])]) };
    case 'MultiLineString': return { type: g.type, coordinates: g.coordinates.map(l => l.map(p => [r(p[0]), r(p[1])])) };
    case 'Point': return { type: g.type, coordinates: [r(g.coordinates[0]), r(g.coordinates[1])] };
    default: return g;
  }
}

function optimise(json) {
  if (json.type === 'GeometryCollection') {
    const out = Object.assign({}, json);
    out.geometries = json.geometries.map(roundGeometry);
    return out;
  }
  const out = {};
  for (const k of Object.keys(json)) if (k !== 'features' && k !== 'bbox') out[k] = json[k];
  out.features = json.features.map(f => ({ type: 'Feature', properties: f.properties, geometry: roundGeometry(f.geometry) }));
  return out;
}

function count(json) { return json.type === 'GeometryCollection' ? json.geometries.length : json.features.length; }

fs.mkdirSync(outDir, { recursive: true });
let totalIn = 0, totalOut = 0;

for (const n of names) {
  const src = path.join(dataDir, n + '.geojson');
  if (!fs.existsSync(src)) { console.log('skip (missing):', n); continue; }
  const t0 = Date.now();
  const text = fs.readFileSync(src, 'utf8');
  const json = JSON.parse(text);
  const small = optimise(json);
  const outText = JSON.stringify(small);
  fs.writeFileSync(path.join(outDir, n + '.geojson'), outText);

  // verification: same feature count, same geometry types, same properties
  const back = JSON.parse(outText);
  if (count(back) !== count(json)) throw new Error(n + ': feature count changed');
  if (json.type === 'FeatureCollection') {
    for (let i = 0; i < json.features.length; i++) {
      const a = json.features[i], b = back.features[i];
      if ((a.geometry && a.geometry.type) !== (b.geometry && b.geometry.type)) throw new Error(`${n}[${i}]: geometry type changed`);
      if (JSON.stringify(a.properties) !== JSON.stringify(b.properties)) throw new Error(`${n}[${i}]: properties changed`);
    }
  }
  totalIn += text.length; totalOut += outText.length;
  console.log(`${n.padEnd(15)} ${(text.length / 1e6).toFixed(1).padStart(7)} MB -> ${(outText.length / 1e6).toFixed(1).padStart(6)} MB  (${count(json)} features, ${Date.now() - t0} ms, verified)`);
}
console.log(`total ${(totalIn / 1e6).toFixed(1)} MB -> ${(totalOut / 1e6).toFixed(1)} MB`);
