// STEP 1: Ray Marching Piloté par Données (Data-Driven)
// Ce shader reçoit la position et la couleur depuis le CPU (JavaScript)
@fragment
fn fs_main(@builtin(position) fragCoord: vec4<f32>) -> @location(0) vec4<f32> {
  // 1. Configuration et UV
  let uv = (fragCoord.xy - uniforms.resolution * 0.5) / min(uniforms.resolution.x, uniforms.resolution.y);
  
  // Caméra simple
  let ro = vec3<f32>(0.0, 1.0, -3.0); 
  let target = vec3<f32>(0.0, 0.0, 0.0);
  let fwd = normalize(target - ro);
  let right = normalize(cross(fwd, vec3<f32>(0.0, 1.0, 0.0)));
  let up = cross(right, fwd);
  let rd = normalize(right * uv.x + up * uv.y + fwd * 1.5); 

  // 2. Ray Marching
  let t = ray_march(ro, rd);

  // 3. Shading (Calcul de la couleur)
  var col = vec3<f32>(0.1, 0.1, 0.15); // Fond gris/bleu sombre

  if (t < MAX_DIST) {
    let p = ro + rd * t;
    let n = get_normal(p);
    let light_dir = normalize(vec3<f32>(1.0, 2.0, -1.0));
    let diff = max(dot(n, light_dir), 0.0);
    
    // --> C'EST ICI QUE LA MAGIE OPÈRE <--
    // On lit la couleur envoyée par le JavaScript (scene.sphere.color)
    let object_color = scene.sphere.color;
    
    col = object_color * (diff + 0.2); 
  }

  // Correction Gamma pour un affichage correct sur écran
  return vec4<f32>(pow(col, vec3<f32>(0.4545)), 1.0);
}

// --- Fonctions utilitaires du Ray Marching ---

const MAX_STEPS: i32 = 100;
const MAX_DIST: f32 = 100.0;
const SURF_DIST: f32 = 0.01;

fn get_dist(p: vec3<f32>) -> f32 {
  // Un plan infini au sol
  let d_plane = p.y + 1.0;
  
  // --> LECTURE DE LA POSITION DEPUIS LE CPU <--
  let s_pos = scene.sphere.pos;
  let s_rad = scene.sphere.radius;
  
  // Distance à la sphère
  let d_sphere = length(p - s_pos) - s_rad;
  
  // On retourne la distance à l'objet le plus proche
  return min(d_plane, d_sphere);
}

fn ray_march(ro: vec3<f32>, rd: vec3<f32>) -> f32 {
  var d = 0.0;
  for (var i = 0; i < MAX_STEPS; i++) {
    let p = ro + rd * d;
    let dist = get_dist(p);
    d += dist;
    if (dist < SURF_DIST || d > MAX_DIST) { break; }
  }
  return d;
}

fn get_normal(p: vec3<f32>) -> vec3<f32> {
  let e = vec2<f32>(0.01, 0.0);
  let d = get_dist(p);
  return normalize(vec3<f32>(
    d - get_dist(p - e.xyy),
    d - get_dist(p - e.yxy),
    d - get_dist(p - e.yyx)
  ));
}