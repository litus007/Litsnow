import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, relative } from "node:path";

const repoRoot = join(import.meta.dirname, "..");
const qmlSrc = join(repoRoot, "litsnow-qt", "qml");
const localesDir = join(repoRoot, "locales");
const sourceLocalePath = join(localesDir, "en.json");

function flattenKeys(value, prefix = "") {
  if (typeof value === "string") {
    return [prefix];
  }
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    return [];
  }
  return Object.entries(value).flatMap(([key, child]) => flattenKeys(child, prefix ? `${prefix}.${key}` : key));
}

function listSourceFiles(dir) {
  const entries = readdirSync(dir, { withFileTypes: true });
  return entries.flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return listSourceFiles(path);
    if (!entry.isFile() || !entry.name.endsWith(".qml")) return [];
    return [path];
  });
}

const sourceLocale = JSON.parse(readFileSync(sourceLocalePath, "utf8"));
const sourceKeys = new Set(flattenKeys(sourceLocale));
const sourceTexts = new Set([...sourceKeys].map((key) =>
  key.split(".").reduce((value, part) => value[part], sourceLocale)));
const usedKeys = new Set();
const usedTexts = new Set();
const keyPattern = /\bI18n\.text\(\s*("(?:\\.|[^"\\])*")/g;
const textPattern = /\b(?:qsTr|I18n\.source)\(\s*("(?:\\.|[^"\\])*")/g;

for (const file of listSourceFiles(qmlSrc)) {
  const source = readFileSync(file, "utf8");
  let match;
  while ((match = keyPattern.exec(source)) !== null) {
    usedKeys.add(JSON.parse(match[1]));
  }
  while ((match = textPattern.exec(source)) !== null) {
    const text = JSON.parse(match[1]);
    if (text.length > 0) usedTexts.add(text);
  }
}

const missing = [...usedKeys].filter((key) => !sourceKeys.has(key)).sort();
if (missing.length > 0) {
  console.error("Missing translation keys in locales/en.json:");
  for (const key of missing) {
    console.error(`- ${key}`);
  }
  process.exitCode = 1;
}

const missingTexts = [...usedTexts].filter((text) => !sourceTexts.has(text)).sort();
if (missingTexts.length > 0) {
  console.error("Missing QML source text in locales/en.json:");
  for (const text of missingTexts) {
    console.error(`- ${text}`);
  }
  process.exitCode = 1;
}

function flattenCatalog(value, prefix = "") {
  const entries = new Map();
  for (const [key, child] of Object.entries(value)) {
    const path = prefix ? `${prefix}.${key}` : key;
    if (typeof child === "string") entries.set(path, child);
    else if (child && typeof child === "object" && !Array.isArray(child)) {
      for (const [nested, nestedValue] of flattenCatalog(child, path)) entries.set(nested, nestedValue);
    }
  }
  return entries;
}

// %1, %L1 and {{name}} must survive translation unchanged: the same placeholders,
// ignoring their order, since a translation may reorder the sentence.
const placeholderPattern = /%(?:L?\d+)|\{\{[^{}]*\}\}/g;
const placeholders = (text) => (text.match(placeholderPattern) ?? []).sort().join(" ");
const sourceCatalog = flattenCatalog(sourceLocale);
const maxReported = 25;
const printProblems = (write, heading, problems) => {
  write(heading);
  for (const problem of problems.slice(0, maxReported)) write(problem);
  if (problems.length > maxReported) write(`- … and ${problems.length - maxReported} more`);
};
const report = (heading, problems) => {
  if (problems.length === 0) return;
  printProblems(console.error, heading, problems);
  process.exitCode = 1;
};
// Stale keys are harmless at runtime (the app only asks for keys en.json defines),
// so they are reported without failing the build.
const warn = (heading, problems) => {
  if (problems.length === 0) return 0;
  printProblems(console.warn, `warning: ${heading}`, problems);
  return problems.length;
};

// Two keys holding the same source text both resolve at runtime, but the copy is
// stored twice: a repeated text is reported so it can be merged into one key.
const keysByText = new Map();
for (const [key, text] of sourceCatalog) {
  if (text.trim().length === 0) continue;
  if (!keysByText.has(text)) keysByText.set(text, []);
  keysByText.get(text).push(key);
}
const duplicateSourceTexts = [...keysByText]
  .filter(([, keys]) => keys.length > 1)
  .sort(([left], [right]) => left.localeCompare(right));
const duplicateCount = warn(
  "duplicate source texts in locales/en.json (the same copy is stored under several keys):",
  duplicateSourceTexts.map(([text, keys]) => `- "${text}" in ${keys.sort().join(", ")}`),
);

let staleKeyCount = 0;

let localeCount = 0;
for (const fileName of readdirSync(localesDir).sort()) {
  if (!fileName.endsWith(".json") || fileName === "en.json") continue;
  const path = join(localesDir, fileName);
  if (!statSync(path).isFile()) continue;
  const raw = readFileSync(path, "utf8");
  if (raw.trim().length === 0) continue;
  let catalog;
  try {
    catalog = JSON.parse(raw);
  } catch (error) {
    console.error(`${relative(repoRoot, path)} is not valid JSON:`, error);
    process.exitCode = 1;
    continue;
  }
  if (!catalog || typeof catalog !== "object" || Array.isArray(catalog)) {
    console.error(`${relative(repoRoot, path)} is not a JSON object of translations`);
    process.exitCode = 1;
    continue;
  }
  localeCount += 1;
  const relativePath = relative(repoRoot, path);
  const entries = flattenCatalog(catalog);
  const unknownKeys = [...entries.keys()].filter((key) => !sourceKeys.has(key)).sort();
  staleKeyCount += warn(
    `translation keys missing from locales/en.json in ${relativePath}:`,
    unknownKeys.map((key) => `- ${key}`),
  );
  const mismatches = [];
  for (const [key, value] of entries) {
    if (!sourceCatalog.has(key)) continue;
    const expected = placeholders(sourceCatalog.get(key));
    const translated = placeholders(value);
    if (expected !== translated) {
      mismatches.push(`- ${key}: expected "${expected}" but found "${translated}"`);
    }
  }
  report(`Placeholder mismatch in ${relativePath}:`, mismatches.sort());
}

if (!process.exitCode) {
  const notes = [];
  if (staleKeyCount > 0) notes.push(`${staleKeyCount} stale keys`);
  if (duplicateCount > 0) notes.push(`${duplicateCount} duplicate source texts`);
  const note = notes.length === 0 ? "" : `, ${notes.join(" and ")} reported`;
  console.log(
    `Translations ok (${usedTexts.size} QML source texts, ${usedKeys.size} keys, and ${localeCount} translated catalogs checked${note}).`,
  );
}
