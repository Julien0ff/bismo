#version 140
// SPDX-License-Identifier: GPL-2.0-or-later
// Une fenêtre qui naît d'un cristal : sept couches emboîtées que le contenu repousse vers les bords.
// ferme = 1 : cristal entier ; ferme = 0 : fenêtre normale.
#include "colormanagement.glsl"

uniform sampler2D sampler;
uniform vec4 modulation;
uniform float ferme;
uniform vec4 marges; // ombre autour de la fenêtre : gauche, haut, droite, bas, en pixels

in vec2 texcoord0;
out vec4 fragColor;

const float PI = 3.14159265;

float carre(vec2 p, vec2 demi, float r)
{
    vec2 q = abs(p) - demi + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec2 tourne(vec2 p, float a)
{
    float c = cos(a), s = sin(a);
    return vec2(c * p.x + s * p.y, c * p.y - s * p.x);
}
void teinte(int i, out vec3 a, out vec3 b)
{
    if (i == 0 || i == 5) { a = vec3(1.0, 0.486, 0.761); b = vec3(0.941, 0.271, 0.624); }
    else if (i == 1 || i == 6) { a = vec3(1.0, 0.831, 0.541); b = vec3(1.0, 0.675, 0.286); }
    else if (i == 2) { a = vec3(0.514, 0.969, 0.847); b = vec3(0.212, 0.851, 0.678); }
    else if (i == 3) { a = vec3(0.498, 0.796, 1.0); b = vec3(0.212, 0.616, 0.961); }
    else { a = vec3(0.741, 0.608, 1.0); b = vec3(0.525, 0.325, 0.941); }
}

void main()
{
    vec4 fenetre = texture(sampler, texcoord0);
    vec2 taille = vec2(textureSize(sampler, 0));
    vec2 coin = texcoord0 * taille;
    vec2 bas = marges.xw, haut = taille - marges.zy; // l'image est lue de bas en haut
    vec2 demi = (haut - bas) * 0.5;
    vec2 p = coin - (bas + haut) * 0.5;

    vec3 couleur = vec3(0.0);
    float couvert = 0.0;
    if (ferme > 0.001) {
        // chaque couche tourne un peu plus que la précédente, au milieu du mouvement seulement
        float vrille = 0.06 * sin(PI * clamp(ferme, 0.0, 1.0));
        float flou = fwidth(p.x) * 0.75;
        couvert = 1.0;
        for (int i = 0; i < 7; ++i) {
            float reste = 1.0 - float(i) * ferme * 0.137;
            vec2 d = demi * reste;
            float a = float(i) * vrille;
            vec2 q = tourne(p, a);
            float s = i == 0 ? -1.0 : carre(q, d, min(d.x, d.y) * 0.28);
            vec3 c1, c2;
            teinte(i, c1, c2);
            float g = clamp(0.5 + 0.25 * (q.x / d.x + q.y / d.y), 0.0, 1.0);
            float ombre = i == 0 ? 0.0 : 0.16 * (1.0 - smoothstep(0.0, min(demi.x, demi.y) * 0.03, s));
            couleur = mix(couleur, vec3(0.165, 0.059, 0.333), ombre);
            couleur = mix(couleur, mix(c1, c2, g), 1.0 - smoothstep(-flou, flou, s));
        }
        // le cœur s'ouvre sur le contenu
        float ouvert = clamp((1.0 - ferme) * 1.12, 0.0, 1.0);
        float reste = 1.0 - 7.0 * ferme * 0.137;
        vec2 d = demi * mix(0.0, max(reste, 0.0), smoothstep(0.0, 0.25, ouvert));
        float s = carre(tourne(p, 7.0 * vrille), d, min(d.x, d.y) * 0.28 * min(1.0, ferme * 4.0));
        couvert = smoothstep(-flou, flou, s);
        if (d.x < 1.0) couvert = 1.0;
    }
    vec4 r = vec4(mix(fenetre.rgb, couleur * fenetre.a, couvert * step(0.0, ferme)), fenetre.a);
    // le cristal entier a de grands coins ronds ; dehors il ne reste que l'ombre, plus légère
    float rayon = mix(28.0, min(demi.x, demi.y) * 0.28, smoothstep(0.0, 1.0, ferme));
    float bord = carre(p, demi, min(rayon, min(demi.x, demi.y)));
    float dehors = smoothstep(-0.75, 0.75, bord);
    float dansCadre = 1.0 - smoothstep(-0.5, 0.5, carre(p, demi, 0.0));
    vec4 ombrePortee = fenetre * (1.0 - 0.7 * ferme) * (1.0 - dansCadre * smoothstep(0.0, 0.15, ferme));
    r = mix(r, ombrePortee, dehors);

    r = sourceEncodingToNitsInDestinationColorspace(r);
    r *= modulation;
    fragColor = nitsToDestinationEncoding(r);
}
