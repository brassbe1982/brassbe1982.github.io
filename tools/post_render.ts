// Post-render step of the English site (Quarto runs it from the project root).
// 1. On a full render, also renders the French site (fr/, a separate Quarto project) into docs/fr.
// 2. Adds hreflang links between each English page and its French counterpart.

const full = Deno.env.get("QUARTO_PROJECT_RENDER_ALL") === "1";

async function findQuarto(): Promise<string> {
  const fromEnv = Deno.env.get("QUARTO_BIN_PATH");
  const names = Deno.build.os === "windows" ? ["quarto.exe", "quarto.cmd"] : ["quarto"];
  const dirs: string[] = [];
  if (fromEnv) dirs.push(fromEnv);
  let p = Deno.execPath().replace(/\\/g, "/");
  for (let i = 0; i < 5; i++) { p = p.replace(/\/[^\/]*$/, ""); dirs.push(p); }
  for (const d of dirs) for (const n of names) {
    try { await Deno.stat(`${d}/${n}`); return `${d}/${n}`; } catch { /* keep looking */ }
  }
  return "quarto";
}

if (full) {
  const quarto = await findQuarto();
  const env: Record<string, string> = {};
  for (const [k, v] of Object.entries(Deno.env.toObject())) if (!k.startsWith("QUARTO_") || k === "QUARTO_R") env[k] = v;
  console.log(`post_render.ts: rendering the French site with ${quarto}`);
  const out = await new Deno.Command(quarto, { args: ["render"], cwd: "fr", env, clearEnv: true,
                                               stdout: "inherit", stderr: "inherit" }).output();
  if (!out.success) { console.error("post_render.ts: the French site failed to render"); Deno.exit(1); }
}

// hreflang links (idempotent: an earlier block is replaced)
const SITE = "https://brassbe1982.github.io/";
async function* htmlFiles(dir: string, rel = ""): AsyncGenerator<string> {
  for await (const e of Deno.readDir(dir)) {
    const r = rel ? `${rel}/${e.name}` : e.name;
    if (e.isDirectory && !["site_libs", "files"].includes(e.name)) yield* htmlFiles(`${dir}/${e.name}`, r);
    else if (e.isFile && e.name.endsWith(".html") && e.name !== "404.html" && !e.name.startsWith("google")) yield r;
  }
}
async function exists(p: string) { try { await Deno.stat(p); return true; } catch { return false; } }
function inject(html: string, block: string) {
  html = html.replace(/\n?<!-- hreflang -->[\s\S]*?<!-- \/hreflang -->/, "");
  return html.replace("</head>", `${block}\n</head>`);
}

let n = 0;
if (await exists("docs/fr")) {
  for await (const rel of htmlFiles("docs/fr")) {
    if (!(await exists(`docs/${rel}`))) continue;
    const page = rel === "index.html" ? "" : rel;
    const block = `<!-- hreflang -->\n<link rel="alternate" hreflang="en" href="${SITE}${page}">\n` +
      `<link rel="alternate" hreflang="fr" href="${SITE}fr/${page}">\n` +
      `<link rel="alternate" hreflang="x-default" href="${SITE}${page}">\n<!-- /hreflang -->`;
    for (const f of [`docs/${rel}`, `docs/fr/${rel}`]) await Deno.writeTextFile(f, inject(await Deno.readTextFile(f), block));
    n++;
  }
}
console.log(`post_render.ts: hreflang links added to ${n} page pairs`);
