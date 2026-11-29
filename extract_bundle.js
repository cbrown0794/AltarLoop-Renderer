const fs = require("fs");
const vm = require("vm");

const studioJs = fs.readFileSync("studio.js", "utf8");
const studioLines = studioJs.split(/\r?\n/);

function evalSlice(startLine1, endLine1, exprName) {
  const code = studioLines.slice(startLine1 - 1, endLine1).join("\n") + "\n;" + exprName + ";";
  return vm.runInNewContext(code, {});
}

// Extract top-level config constants (L6..L83)
const ctx = {
  location: { search: "", pathname: "/studio", hash: "" },
  document: { querySelectorAll: () => [], addEventListener: () => {} },
  window: {},
  atob,
  TextDecoder,
  Uint8Array,
};
// Lines 6..81 define LOOKS .. COLORS / HEXK
const cfgCode = studioLines.slice(5, 81).join("\n");
vm.runInNewContext(cfgCode, ctx);

// Extract FRAG (L180..L182)
const fragCode = studioLines.slice(179, 182).join("\n");
vm.runInNewContext(fragCode, ctx);

// Extract POST (L226..L248)
const postCode = studioLines.slice(225, 248).join("\n");
vm.runInNewContext(postCode, ctx);

// Extract FC & FC_DEF (L252)
vm.runInNewContext(studioLines[251], ctx);

// Extract UNIFORMS (L325)
vm.runInNewContext(studioLines[324], ctx);

// Extract PAINT0 & PAINTS (L474)
vm.runInNewContext(studioLines[473].replace(/,\s*ptCur\s*=\s*-1\s*;/, ";"), ctx);

// Extract TAA & LiteAA fragment shaders from L348 & L349
const prTMatch = studioLines[347].match(/gl\.FRAGMENT_SHADER,\s*("[^"]+")/);
const prLMatch = studioLines[348].match(/gl\.FRAGMENT_SHADER,\s*("[^"]+")/);

// Extract HEAVY_PX & LOOK_COST from L299 & L289
const heavyMatch = studioLines[298].match(/HEAVY_PX\s*=\s*(\{[^}]+\})/);
const costMatch = studioLines[288].match(/LOOK_COST\s*=\s*(\{[^}]+\})/);
const testLooksMatch = studioLines[1221].match(/TEST_LOOKS\s*=\s*(\{[^}]+\})/);

// Extract scripture.js FONTS, DEFAULT, BLENDS, CSS
const scrJs = fs.readFileSync("studio_src/scripture.js", "utf8");
const scrLines = scrJs.split(/\r?\n/);
const scrCtx = {};
vm.runInNewContext([scrLines[8], ...scrLines.slice(123, 189)].join("\n"), scrCtx);

const bundle = {
  LOOKS: ctx.LOOKS,
  FINISHES: ctx.FINISHES,
  DEFAULTS: ctx.DEFAULTS,
  LOOK_DEFAULTS: ctx.LOOK_DEFAULTS,
  FIN_DEFAULTS: ctx.FIN_DEFAULTS,
  MV_LOOKS: ctx.MV_LOOKS,
  COLORS: ctx.COLORS,
  HEXK: ctx.HEXK,
  PALETTES: ctx.PALETTES,
  FRAG: ctx.FRAG,
  POST: ctx.POST,
  PR_T: JSON.parse(prTMatch[1]),
  PR_L: JSON.parse(prLMatch[1]),
  FC: ctx.FC,
  FC_DEF: ctx.FC_DEF,
  UNIFORMS: ctx.UNIFORMS,
  PAINT0: ctx.PAINT0,
  PAINTS: ctx.PAINTS,
  HEAVY_PX: JSON.parse(heavyMatch[1]),
  LOOK_COST: costMatch ? JSON.parse(costMatch[1]) : {},
  TEST_LOOKS: testLooksMatch ? JSON.parse(testLooksMatch[1]) : {},
  TEXT_FONTS: scrCtx.FONTS,
  TEXT_DEFAULT: scrCtx.DEFAULT,
  TEXT_BLENDS: scrCtx.BLENDS,
  TEXT_CSS: scrCtx.CSS,
};

fs.writeFileSync("poc_bundle.json", JSON.stringify(bundle));

// Optional: extract exact mo_* slider [min, max] ranges if studio.html was saved locally
if (fs.existsSync("studio.html")) {
  const html = fs.readFileSync("studio.html", "utf8");
  const moRanges = { looks: {}, fins: {} };
  const fsRe = /<fieldset[^>]*data-(look|fin)="(\d+)"[^>]*>([\s\S]*?)<\/fieldset>/g;
  let fm;
  while ((fm = fsRe.exec(html))) {
    const bucket = fm[1] === "look" ? moRanges.looks : moRanges.fins;
    const id = fm[2];
    const map = {};
    const inRe = /<input[^>]*type=["']?range["']?[^>]*>/g;
    let im;
    while ((im = inRe.exec(fm[3]))) {
      const tag = im[0];
      const k = /data-k="([^"]+)"/.exec(tag);
      const mn = /min="([^"]+)"/.exec(tag);
      const mx = /max="([^"]+)"/.exec(tag);
      if (k && mn && mx && !k[1].startsWith("mo_")) map[k[1]] = [+mn[1], +mx[1]];
    }
    bucket[id] = map;
  }
  fs.writeFileSync("mo_ranges.json", JSON.stringify(moRanges));
  console.log("mo_ranges.json extracted from studio.html:", Object.keys(moRanges.looks).length, "looks,", Object.keys(moRanges.fins).length, "fins");
}
console.log(
  "Bundle built:",
  "LOOKS=" + bundle.LOOKS.length,
  "FINISHES=" + bundle.FINISHES.length,
  "FRAG=" + bundle.FRAG.length,
  "UNIFORMS=" + bundle.UNIFORMS.length,
  "PAINTS=" + bundle.PAINTS.length,
  "TEXT_FONTS=" + Object.keys(bundle.TEXT_FONTS).length
);
