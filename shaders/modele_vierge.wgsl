// --- NOUVEAU MODÈLE PÉRENNE ---
// Note : Les structures 'Uniforms' et 'SceneData' sont DÉJÀ incluses.
// Ne les redéfinissez pas. Utilisez directement 'uniforms.time', 'scene.spheres[i]', etc.

const MAX_STEPS: i32 = 100;
const MAX_DIST: f32 = 100.0;
const SURF_DIST: f32 = 0.001;

// Votre fonction de distance
fn get_dist(p: vec3<f32>) -> f32 {
// Exemple : Sphère 0 de la scène
let s = scene.spheres[0];
return length(p - s.pos) - s.radius;
}

// Fonction de normale standard
fn get_normal(p: vec3<f32>) -> vec3<f32> {
let e = vec2<f32>(0.001, 0.0);
let d = get_dist(p);
return normalize(vec3<f32>(d - get_dist(p - e.xyy), d - get_dist(p - e.yxy), d - get_dist(p - e.yyx)));
}

@fragment
fn fs_main(@builtin(position) fragCoord: vec4<f32>) -> @location(0) vec4<f32> {
// 1. Setup UV (Correction aspect ratio incluse)
var uv = (fragCoord.xy - uniforms.resolution * 0.5) / min(uniforms.resolution.x, uniforms.resolution.y);
uv.y = -uv.y;

// 2. Caméra (Depuis les uniforms JS)
let ro = uniforms.cameraPos;
let cam_target = vec3<f32>(0.0, 0.0, 0.0);
let fwd = normalize(cam_target - ro);
let right = normalize(cross(fwd, vec3<f32>(0.0, 1.0, 0.0)));
let up = cross(right, fwd);
let rd = normalize(right * uv.x + up * uv.y + fwd * 1.5);

// 3. Raymarching
var d = 0.0;
var t = 0.0;
for(var i=0; i<MAX_STEPS; i++) {
    let p = ro + rd * d;
    t = get_dist(p);
    d += t;
    if(t < SURF_DIST || d > MAX_DIST) { break; }
}

// 4. Couleur
var col = vec3<f32>(0.1); // Fond
if(d < MAX_DIST) {
    let p = ro + rd * d;
    let n = get_normal(p);
    let diff = max(dot(n, normalize(vec3<f32>(1.0, 2.0, -1.0))), 0.0);
    
    // Couleur de la sphère 0 définie dans l'UI JS
    col = scene.spheres[0].color * (diff + 0.1);
}

return vec4<f32>(pow(col, vec3<f32>(0.4545)), 1.0);


}