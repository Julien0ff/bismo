.pragma library
const U = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize", "dix-sept", "dix-huit", "dix-neuf"];
const D = { 2: "vingt", 3: "trente", 4: "quarante", 5: "cinquante" };
// au féminin, comme les heures et les minutes : vingt et une
function mot(n) {
    if (n < 20) return n === 1 ? "une" : U[n];
    const d = Math.floor(n / 10), u = n % 10;
    return D[d] + (u === 0 ? "" : u === 1 ? " et une" : "-" + U[u]);
}
// l'heure en toutes lettres, coupée en lignes courtes
function lettres(h, m) {
    const min = m === 0 ? "" : mot(m);
    if (h === 0 || h === 12) return [h ? "midi" : "minuit"].concat(min ? [min] : []);
    const heure = h === 1 ? "heure" : "heures";
    if (!min) return [mot(h), heure];
    return [mot(h) + " " + heure, min]; // toujours deux lignes, la taille s'adapte
}
