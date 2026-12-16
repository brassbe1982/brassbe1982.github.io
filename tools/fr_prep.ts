// Pre-render step of the French site (Quarto runs it from fr/).
// Copies the assets shared with the English site into fr/ (they are git-ignored there),
// and makes a French copy of the publication listing template.

const SHARED_DIRS = ["html", "_extensions", "files/includes", "files/scripts", "files/images", "files/profile"];
const SHARED_FILES = ["styles.css", "index-grids.css", "pub-listing.css",
                      "chicago-intext.csl", "references.bib", "lang-toggle.html"];

async function copyDir(src: string, dst: string) {
  await Deno.mkdir(dst, { recursive: true });
  for await (const e of Deno.readDir(src)) {
    const s = `${src}/${e.name}`, d = `${dst}/${e.name}`;
    if (e.isDirectory) await copyDir(s, d);
    else if (e.isFile) await Deno.copyFile(s, d);
  }
}

for (const d of SHARED_DIRS) {
  try { await Deno.remove(d, { recursive: true }); } catch { /* not there yet */ }
  await copyDir(`../${d}`, d);
}
for (const f of SHARED_FILES) await Deno.copyFile(`../${f}`, f);
// Under another name: the English listing would otherwise also pick up fr/publications.yml
await Deno.copyFile("../publications.yml", "publications-fr.yml");
try { await Deno.remove("publications.yml"); } catch { /* not there */ }

// French labels in the publication listing template
let ejs = await Deno.readTextFile("../pub-listing.ejs");
const labels: [string, string][] = [
  ["></i> Preprint</a>", "></i> Prépublication</a>"],
  ["></i> Data</a>", "></i> Données</a>"],
  ["></i> Supplemental</a>", "></i> Annexes</a>"],
  ["</i> Award:</span>", "</i> Distinction :</span>"],
  [">Coverage:</span>", ">Couverture médiatique :</span>"],
  [">Invited presentation:</span>", ">Présentation invitée :</span>"],
  ['title="ESI Highly Cited Paper"', 'title="Article très cité (ESI)"'],
  ['title="ESI Hot Paper"', 'title="Article d\'actualité (ESI)"'],
];
for (const [a, b] of labels) ejs = ejs.split(a).join(b);
await Deno.writeTextFile("pub-listing.ejs", ejs);

console.log("fr_prep.ts: shared assets copied from the English site");
