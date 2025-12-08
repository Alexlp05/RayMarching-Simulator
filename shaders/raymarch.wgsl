// STEP 5/6: FUSION & PHYSIQUE (Version Corrigée)
// Corrections : 
// - Artefacts d'ombres (Shadow Acne) supprimés via un biais plus grand.
// - Fusion fluide (Metaballs) conservée.

const MAX_STEPS: i32 = 128;
const MAX_DIST: f32 = 100.0;
const SURF_DIST: f32 = 0.001;

fn smin(a: f32, b: f32, k: f32) -> f32 {
    let h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}


fn sdBox(p: vec3<f32>, b: vec3<f32>) -> f32 {
  let q = abs(p) - b;
  return length(max(q, vec3<f32>(0.0))) + min(max(q.x, max(q.y, q.z)), 0.0);
}

fn sdTorus(p: vec3<f32>, r1: f32, r2: f32) -> f32 {
  let q = vec2<f32>(length(p.xz) - r1, p.y);
  return length(q) - r2;
}

fn map(p: vec3<f32>) -> vec2<f32> {
  var d = p.y + 1.0;
  var id = -1.0; 
  
  let k = 0.6; 

  var dObjects = 1000.0; 
  var objId = -1.0;

  for (var i: u32 = 0u; i < scene.num_spheres; i = i + 1u) {
    let s = scene.spheres[i];
    let dSphere = length(p - s.pos) - s.radius;
    if (dSphere < dObjects) { objId = f32(i); }
    dObjects = smin(dObjects, dSphere, k);
  }

  for (var j: u32 = 0u; j < scene.num_boxes; j = j + 1u) {
    let b = scene.boxes[j];
    let dBox = sdBox(p - b.pos, b.size);
    if (dBox < dObjects) { objId = 10.0 + f32(j); }
    dObjects = smin(dObjects, dBox, k);
  }
  
  for (var k_idx: u32 = 0u; k_idx < scene.num_toruses; k_idx = k_idx + 1u) {
    let t = scene.toruses[k_idx];
    let dTorus = sdTorus(p - t.pos, t.r1, t.r2);
    if (dTorus < dObjects) { objId = 20.0 + f32(k_idx); }
    dObjects = smin(dObjects, dTorus, k);
  }

  if (dObjects < d) {
      d = dObjects;
      id = objId;
  }

  return vec2<f32>(d, id);
}

fn get_dist(p: vec3<f32>) -> f32 { return map(p).x; }

fn calcNormal(p: vec3<f32>) -> vec3<f32> {
  let e = vec2<f32>(0.001, 0.0);
  return normalize(vec3<f32>(
    map(p + e.xyy).x - map(p - e.xyy).x,
    map(p + e.yxy).x - map(p - e.yxy).x,
    map(p + e.yyx).x - map(p - e.yyx).x
  ));
}

fn rayMarch(ro: vec3<f32>, rd: vec3<f32>) -> vec2<f32> {
  var d = 0.0;
  var id = -2.0;
  for (var i = 0; i < MAX_STEPS; i++) {
    let p = ro + rd * d;
    let m = map(p);
    d += m.x;
    id = m.y;
    if (m.x < SURF_DIST || d > MAX_DIST) { break; }
  }
  return vec2<f32>(d, id);
}

fn softShadow(ro: vec3<f32>, rd: vec3<f32>, mint: f32, maxt: f32, k: f32) -> f32 {
    var res = 1.0;
    var t = mint;
    for (var i = 0; i < 24; i++) {
        let h = get_dist(ro + rd * t);
        if (h < 0.001) { return 0.0; }
        res = min(res, k * h / t);
        t += h;
        if (t > maxt) { break; }
    }
    return res;
}

@fragment
fn fs_main(@builtin(position) fragCoord: vec4<f32>) -> @location(0) vec4<f32> {
  var uv = (fragCoord.xy - uniforms.resolution * 0.5) / min(uniforms.resolution.x, uniforms.resolution.y);
  uv.y = -uv.y;

  let ro = uniforms.cameraPos; 
  let com_target = vec3<f32>(0.0, 0.0, 0.0);
  let fwd = normalize(com_target - ro);
  let right = normalize(cross(fwd, vec3<f32>(0.0, 1.0, 0.0)));
  let up = cross(right, fwd);
  let rd = normalize(right * uv.x + up * uv.y + fwd * 1.5); 

  let res = rayMarch(ro, rd);
  let t = res.x;
  let id = i32(res.y);

  var col = vec3<f32>(0.05, 0.05, 0.1); 

  if (t < MAX_DIST) {
    let p = ro + rd * t;
    let n = calcNormal(p);
    let lightDir = normalize(vec3<f32>(0.5, 1.0, -0.5));
    let diff = max(dot(n, lightDir), 0.0);
    
    let shadow = softShadow(p + n * 0.05, lightDir, 0.05, 10.0, 8.0);
    
    var objColor = vec3<f32>(1.0);
    
    if (id == -1) { 
         let f = floor(p.x) + floor(p.z);
         objColor = vec3<f32>(0.2 + 0.1 * (f % 2.0)); 
    } 
    else if (id >= 0 && id < 10) {
         objColor = scene.spheres[id].color;
    }
    else if (id >= 10 && id < 20) { 
         objColor = scene.boxes[id - 10].color;
    }
    else if (id >= 20 && id < 30) {
         objColor = scene.toruses[id - 20].color;
    }
    
    if (id == uniforms.selectedId) {
        objColor = objColor + vec3<f32>(0.3); 
    }

    col = objColor * (0.1 + diff * shadow);
    col = mix(col, vec3<f32>(0.05, 0.05, 0.1), 1.0 - exp(-t * 0.05));
  }

  return vec4<f32>(pow(col, vec3<f32>(0.4545)), 1.0);
}