@fragment
fn fs_main(@builtin(position) fragCoord: vec4<f32>) -> @location(0) vec4<f32> {
    let uv = fragCoord.xy / uniforms.resolution;
    // Cercle rouge à la position de la souris
    let d = length(uv - uniforms.mouse.xy / uniforms.resolution);
    let col = vec3<f32>(step(d, 0.05), 0.0, 0.0);
    return vec4<f32>(col, 1.0);
}