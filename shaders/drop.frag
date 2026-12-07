#version 460 core

// The onboarding drop: the app icon as a drop of water. It bends what lies
// under it (the captured scene), shows the icon through the "water", and
// adds the glass: highlights, a coloured rim and a soft shadow.
// Drawn over the whole screen; coordinates are logical pixels.

#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uSize;      // the canvas
uniform vec2 uCenter;    // the drop's centre
uniform float uRadius;   // its radius at rest
uniform vec2 uDir;       // unit vector the drop is stretched along
uniform float uStretch;  // 0 = round; stretched along uDir, thinner across
uniform float uTime;     // seconds, for the rim's colour drift
uniform float uIcon;     // how much of the icon shows, 0..1
uniform float uScene;    // how much of the captured scene shows, 0..1
uniform vec4 uBg;        // the plain background (rgb), a unused
uniform vec4 uGlow;      // rim colour (rgb) and strength (a)
uniform sampler2D uSceneTex;
uniform sampler2D uIconTex;

out vec4 fragColor;

vec3 sceneAt(vec2 pos) {
  vec2 uv = clamp(pos / uSize, vec2(0.0), vec2(1.0));
  return mix(uBg.rgb, texture(uSceneTex, uv).rgb, uScene);
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 p = pos - uCenter;
  vec2 perp = vec2(-uDir.y, uDir.x);
  float k = 1.0 + uStretch;

  // The drop as a unit circle: q (in its own frame) and qs (screen axes,
  // for light that does not turn with the drop).
  vec2 q = vec2(dot(p, uDir) / k, dot(p, perp) * k) / uRadius;
  vec2 qs = q.x * uDir + q.y * perp;
  float r = length(q);
  float aa = 1.5 / uRadius;
  float inside = 1.0 - smoothstep(1.0 - aa, 1.0, r);

  // The rim's colour: the accent drifting into violet and blue around it.
  float ang = atan(qs.y, qs.x);
  float drift = 0.5 + 0.5 * sin(ang * 1.5 + uTime * 1.3);
  vec3 violet = vec3(0.47, 0.36, 1.0);
  vec3 blue = vec3(0.16, 0.45, 1.0);
  vec3 glowCol = mix(mix(uGlow.rgb, blue, drift), violet,
                     0.5 + 0.5 * sin(ang * 0.7 - uTime * 0.9));

  // Outside: a soft shadow below and a faint halo.
  vec2 sp = p - vec2(0.0, uRadius * 0.16);
  vec2 sq = vec2(dot(sp, uDir) / k, dot(sp, perp) * k) / uRadius;
  float shadow = (1.0 - smoothstep(0.8, 1.32, length(sq))) * 0.16;
  float halo = exp(-max(r - 1.0, 0.0) * 9.0) * 0.28 * uGlow.a;
  vec4 outside = vec4(glowCol * halo, halo);
  outside += vec4(0.0, 0.0, 0.0, shadow) * (1.0 - outside.a);

  if (inside <= 0.0) {
    fragColor = outside;
    return;
  }

  // The dome's height: 1 in the middle, 0 at the edge.
  float h = sqrt(max(1.0 - r * r, 0.0));

  // Refraction: the middle magnifies, the edge pulls from beyond the drop,
  // a little more for red than for blue.
  float f = mix(0.58, 1.22, pow(r, 2.4));
  float ca = 0.05 * pow(r, 4.0);
  vec3 bg = vec3(sceneAt(uCenter + p * f * (1.0 + ca)).r,
                 sceneAt(uCenter + p * f).g,
                 sceneAt(uCenter + p * f * (1.0 - ca)).b);

  // The icon, seen through the water: bulged in the middle, upright
  // whichever way the drop stretches (screen axes, not the drop's own).
  vec2 qi = qs * (0.86 + 0.14 * r);
  vec4 ic = texture(uIconTex, 0.5 + 0.5 * qi);
  vec3 icRgb = ic.a > 0.0 ? ic.rgb / ic.a : vec3(0.0);
  vec3 col = mix(bg, icRgb, uIcon * ic.a * 0.88);

  // Glass: shade toward the bottom, colour the rim, add the highlights.
  float rim = pow(1.0 - h, 2.5);
  col *= 1.0 - 0.14 * smoothstep(0.4, 1.0, r) * clamp(qs.y + 0.3, 0.0, 1.0);
  col = mix(col, glowCol, rim * (0.25 + 0.35 * uGlow.a));
  float band = smoothstep(0.62, 1.0, r) * (0.35 + 0.65 * clamp(qs.y, 0.0, 1.0));
  col += glowCol * band * 0.55 * uGlow.a;

  vec2 d1 = (qs - vec2(-0.34, -0.44)) * vec2(2.5, 3.4);
  float spec = pow(max(1.0 - length(d1), 0.0), 1.6) * 0.9;
  vec2 d2 = (qs - vec2(0.42, 0.52)) * vec2(5.0, 6.0);
  float spec2 = pow(max(1.0 - length(d2), 0.0), 2.0) * 0.45;
  float rimLine = smoothstep(0.88, 0.975, r) * (1.0 - smoothstep(0.975, 1.0, r))
                  * clamp(-qs.y * 1.2, 0.0, 1.0) * 0.7;
  col = mix(col, vec3(1.0), clamp(spec + spec2 + rimLine, 0.0, 1.0));

  fragColor = mix(outside, vec4(col, 1.0), inside);
}
