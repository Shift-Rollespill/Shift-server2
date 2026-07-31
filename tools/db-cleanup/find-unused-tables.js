#!/usr/bin/env node
/*
 * find-unused-tables.js
 *
 * Går gjennom MySQL/MariaDB-databasen til FiveM-serveren og krysjekker hver
 * tabell mot kildekoden i resources/ (og eventuelt _backups / _resource_backups)
 * for å finne tabeller som sannsynligvis ikke brukes lenger.
 *
 * Bruk:
 *   cd tools/db-cleanup
 *   npm install
 *   node find-unused-tables.js
 *
 * Valgfrie flagg:
 *   --connection="mysql://user:pass@host:port/db"   overstyr tilkoblingsstreng
 *   --server-cfg=../../server.cfg                    hvor mysql_connection_string skal leses fra
 *   --root=../..                                      rot for kildekode-søket
 *   --no-backups                                       ikke søk i _backups/_resource_backups
 *   --json                                             skriv resultatet som JSON i stedet for tekst
 *
 * Scriptet er READ-ONLY: det kjører aldri DROP/DELETE. Det foreslår kun
 * DROP TABLE-setninger i output som du kan kjøre selv etter å ha sett gjennom listen.
 */

'use strict';

const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');

const args = process.argv.slice(2).reduce((acc, arg) => {
  const m = arg.match(/^--([^=]+)(?:=(.*))?$/);
  if (m) acc[m[1]] = m[2] === undefined ? true : m[2];
  return acc;
}, {});

const ROOT = path.resolve(__dirname, args.root || '../..');
const SERVER_CFG = path.resolve(__dirname, args['server-cfg'] || path.join(ROOT, 'server.cfg'));
const INCLUDE_BACKUPS = !args['no-backups'];
const AS_JSON = !!args.json;

const TEXT_EXTENSIONS = new Set([
  '.lua', '.js', '.ts', '.json', '.sql', '.cfg', '.yml', '.yaml',
  '.meta', '.ini', '.txt', '.md', '.xml', '.env',
]);

const SKIP_DIR_NAMES = new Set([
  '.git', 'node_modules', 'cache', 'db', 'tmp', '.vscode',
]);

// -------------------------------------------------------------------------
// 1. Finn tilkoblingsstreng
// -------------------------------------------------------------------------

function resolveConnectionString() {
  if (args.connection) return args.connection;

  if (!fs.existsSync(SERVER_CFG)) {
    throw new Error(`Fant ikke server.cfg på "${SERVER_CFG}". Bruk --server-cfg=... eller --connection=...`);
  }

  const cfg = fs.readFileSync(SERVER_CFG, 'utf8');
  const match = cfg.match(/set\s+mysql_connection_string\s+"([^"]+)"/i);
  if (!match) {
    throw new Error(`Fant ikke "set mysql_connection_string" i ${SERVER_CFG}. Bruk --connection=... for å overstyre.`);
  }
  return match[1];
}

// -------------------------------------------------------------------------
// 2. Gå gjennom kildekoden og tell referanser til hvert tabellnavn
// -------------------------------------------------------------------------

function walk(dir, files) {
  let entries;
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true });
  } catch {
    return;
  }
  for (const entry of entries) {
    if (entry.name.startsWith('.')) continue;
    if (SKIP_DIR_NAMES.has(entry.name)) continue;

    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walk(full, files);
    } else if (entry.isFile()) {
      if (TEXT_EXTENSIONS.has(path.extname(entry.name).toLowerCase())) {
        files.push(full);
      }
    }
  }
}

function collectSourceFiles(rootDirs) {
  const files = [];
  for (const dir of rootDirs) {
    if (fs.existsSync(dir)) walk(dir, files);
  }
  return files;
}

function buildFileCorpus(files) {
  // Leser alle filer én gang og lagrer (path, lowercased content) slik at
  // vi ikke leser filsystemet på nytt for hver eneste tabell.
  const corpus = [];
  for (const file of files) {
    try {
      const content = fs.readFileSync(file, 'utf8');
      corpus.push({ file, content });
    } catch {
      // binærfil el.l. med kjent tekst-endelse, hopp over
    }
  }
  return corpus;
}

function findReferences(tableName, corpus) {
  const re = new RegExp(`\\b${tableName.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}\\b`, 'i');
  const hits = [];
  for (const { file, content } of corpus) {
    if (re.test(content)) hits.push(file);
  }
  return hits;
}

// -------------------------------------------------------------------------
// 3. Hoved­logikk
// -------------------------------------------------------------------------

async function main() {
  const connectionString = resolveConnectionString();
  const conn = await mysql.createConnection(connectionString);

  const [dbRows] = await conn.query('SELECT DATABASE() AS db');
  const dbName = dbRows[0].db;

  const [tables] = await conn.query(
    `SELECT TABLE_NAME AS name,
            TABLE_ROWS AS approxRows,
            DATA_LENGTH AS dataLength,
            INDEX_LENGTH AS indexLength,
            UPDATE_TIME AS updateTime,
            CREATE_TIME AS createTime
     FROM information_schema.tables
     WHERE TABLE_SCHEMA = ?
     ORDER BY name`,
    [dbName]
  );

  console.error(`Koblet til database "${dbName}" - fant ${tables.length} tabeller. Skanner kildekode...`);

  const activeDirs = [path.join(ROOT, 'resources')];
  const backupDirs = INCLUDE_BACKUPS
    ? [path.join(ROOT, '_backups'), path.join(ROOT, '_resource_backups')]
    : [];

  const activeFiles = collectSourceFiles(activeDirs);
  const backupFiles = collectSourceFiles(backupDirs);
  const activeCorpus = buildFileCorpus(activeFiles);
  const backupCorpus = buildFileCorpus(backupFiles);

  console.error(`Fant ${activeFiles.length} kildefiler i resources/ og ${backupFiles.length} i backup-mapper.`);

  const results = [];
  for (const t of tables) {
    const activeHits = findReferences(t.name, activeCorpus);
    const backupHits = INCLUDE_BACKUPS ? findReferences(t.name, backupCorpus) : [];

    let exactRows = null;
    // Bare tell eksakt for tabeller som er kandidater (ingen treff i aktiv kode,
    // eller information_schema sier den er tom) - unngår tunge COUNT(*) på store tabeller.
    const looksEmpty = t.approxRows === null || Number(t.approxRows) === 0;
    if (activeHits.length === 0 || looksEmpty) {
      try {
        const [[{ c }]] = await conn.query(
          `SELECT COUNT(*) AS c FROM \`${t.name}\``
        );
        exactRows = c;
      } catch {
        exactRows = null;
      }
    }

    const rows = exactRows !== null ? exactRows : Number(t.approxRows || 0);
    const sizeMB = ((Number(t.dataLength || 0) + Number(t.indexLength || 0)) / 1024 / 1024);

    let tier;
    if (activeHits.length > 0) {
      tier = 'active';
    } else if (rows === 0 && backupHits.length > 0) {
      tier = 'empty-backup-only';
    } else if (rows === 0 && backupHits.length === 0) {
      tier = 'empty-no-references';
    } else if (backupHits.length > 0) {
      tier = 'has-data-backup-only';
    } else {
      tier = 'has-data-no-references';
    }

    results.push({
      name: t.name,
      rows,
      rowsExact: exactRows !== null,
      sizeMB: Math.round(sizeMB * 100) / 100,
      updateTime: t.updateTime,
      createTime: t.createTime,
      activeRefs: activeHits.map((f) => path.relative(ROOT, f)),
      backupRefs: backupHits.map((f) => path.relative(ROOT, f)),
      tier,
    });
  }

  await conn.end();

  if (AS_JSON) {
    console.log(JSON.stringify(results, null, 2));
    return;
  }

  printReport(results);
}

// -------------------------------------------------------------------------
// 4. Rapport
// -------------------------------------------------------------------------

const TIER_ORDER = [
  ['empty-no-references', 'TRYGGEST Å SLETTE - tom, ingen referanser i det hele tatt'],
  ['empty-backup-only', 'TOM, men fra en arkivert/fjernet ressurs (_backups)'],
  ['has-data-no-references', 'HAR DATA, men ingen aktiv ressurs bruker den - eksporter før sletting'],
  ['has-data-backup-only', 'HAR DATA og hører til en arkivert/fjernet ressurs'],
];

function printReport(results) {
  const byTier = Object.fromEntries(TIER_ORDER.map(([tier]) => [tier, []]));
  let activeCount = 0;

  for (const r of results) {
    if (r.tier === 'active') activeCount++;
    else byTier[r.tier].push(r);
  }

  console.log('='.repeat(78));
  console.log('RAPPORT: potensielt ubrukte databasetabeller');
  console.log('='.repeat(78));

  for (const [tier, label] of TIER_ORDER) {
    const rows = byTier[tier];
    console.log(`\n--- ${label} (${rows.length}) ---`);
    if (rows.length === 0) {
      console.log('  (ingen)');
      continue;
    }
    for (const r of rows) {
      const approx = r.rowsExact ? '' : ' (estimat)';
      console.log(`  - ${r.name}  |  ${r.rows} rader${approx}  |  ${r.sizeMB} MB  |  sist endret: ${r.updateTime || 'ukjent'}`);
      if (r.backupRefs.length) {
        console.log(`      referert i backup: ${r.backupRefs.slice(0, 3).join(', ')}${r.backupRefs.length > 3 ? ` (+${r.backupRefs.length - 3} til)` : ''}`);
      }
    }
  }

  console.log(`\n--- Aktivt i bruk (${activeCount}) ---`);
  console.log('  (referert i resources/, ikke listet i detalj - disse er trygge)');

  const dropCandidates = byTier['empty-no-references'];
  if (dropCandidates.length) {
    console.log('\n' + '='.repeat(78));
    console.log('Forslag til opprydding (se over listen selv før du kjører noe!):');
    console.log('='.repeat(78));
    for (const r of dropCandidates) {
      console.log(`DROP TABLE IF EXISTS \`${r.name}\`;`);
    }
  }

  console.log(`\nMerk: scriptet ser kun etter tabellnavn som bokstavelig tekst i koden.`);
  console.log(`Tabeller som bygges dynamisk (f.eks. "prefix_" .. jobName) kan bli feilmerket`);
  console.log(`som ubrukte selv om de er i bruk - dobbeltsjekk før du sletter noe.`);
}

main().catch((err) => {
  console.error('Feil:', err.message);
  process.exit(1);
});
