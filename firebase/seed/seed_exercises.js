// F Fitness — seed da coleção `exercise`
//
// Uso:
//   node seed_exercises.js --validate   valida o exercises.json (sem acessar o Firebase)
//   node seed_exercises.js --dry-run    mostra o que seria criado/atualizado, sem gravar
//   node seed_exercises.js              grava no Firestore
//
// Credenciais: ./service-account.json ou a variável GOOGLE_APPLICATION_CREDENTIALS.
//
// Idempotente: o id de cada documento é o slug do nome (ex.: "elevacao-lateral-com-halteres").
// Se já existir um documento com o mesmo nome (mesmo com id automático), ele é atualizado
// em vez de duplicado. Documentos com o campo `mucle` (erro de digitação) são corrigidos
// para `muscle`.

import { readFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const COLLECTION = 'exercise';
const DATA_FILE = join(__dirname, 'data', 'exercises.json');
const BATCH_LIMIT = 400;

const args = new Set(process.argv.slice(2));
const VALIDATE_ONLY = args.has('--validate');
const DRY_RUN = args.has('--dry-run');

export function slugify(text) {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/°/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

function loadAndValidate() {
  const raw = JSON.parse(readFileSync(DATA_FILE, 'utf8'));
  if (!Array.isArray(raw)) throw new Error('exercises.json deve ser uma lista.');

  const errors = [];
  const seen = new Map();
  const items = raw.map((item, i) => {
    for (const field of ['name', 'muscle_group', 'muscle']) {
      if (typeof item[field] !== 'string' || item[field].trim() === '') {
        errors.push(`Item ${i}: campo "${field}" ausente ou vazio.`);
      }
    }
    const extra = Object.keys(item).filter((k) => !['name', 'muscle_group', 'muscle'].includes(k));
    if (extra.length) errors.push(`Item ${i}: campos não esperados: ${extra.join(', ')}.`);

    const id = slugify(item.name ?? '');
    if (seen.has(id)) errors.push(`Item ${i}: nome duplicado de "${seen.get(id)}" (${id}).`);
    seen.set(id, item.name);

    return {
      id,
      data: {
        name: item.name?.trim(),
        muscle_group: item.muscle_group?.trim(),
        muscle: item.muscle?.trim(),
      },
    };
  });

  if (errors.length) {
    console.error('❌ exercises.json inválido:\n - ' + errors.join('\n - '));
    process.exit(1);
  }
  return items;
}

function printSummary(items) {
  const byGroup = {};
  for (const { data } of items) byGroup[data.muscle_group] = (byGroup[data.muscle_group] ?? 0) + 1;
  console.log(`✅ ${items.length} exercícios válidos em ${Object.keys(byGroup).length} grupos musculares:`);
  for (const [group, count] of Object.entries(byGroup)) console.log(`   ${group.padEnd(20)} ${count}`);
}

async function seed(items) {
  const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS ?? join(__dirname, 'service-account.json');
  if (!existsSync(credPath)) {
    console.error(`❌ Credenciais não encontradas em ${credPath}.\n` +
      '   Baixe em Console Firebase → Configurações do projeto → Contas de serviço → Gerar nova chave privada.');
    process.exit(1);
  }

  const { initializeApp, cert } = await import('firebase-admin/app');
  const { getFirestore, FieldValue } = await import('firebase-admin/firestore');

  const serviceAccount = JSON.parse(readFileSync(credPath, 'utf8'));
  initializeApp({ credential: cert(serviceAccount) });
  const db = getFirestore();
  const col = db.collection(COLLECTION);
  console.log(`\n🔗 Projeto: ${serviceAccount.project_id} — coleção "${COLLECTION}"${DRY_RUN ? ' (DRY RUN)' : ''}`);

  // Documentos existentes indexados pelo slug do nome.
  const snapshot = await col.get();
  const existingBySlug = new Map();
  for (const doc of snapshot.docs) {
    const name = doc.get('name');
    if (typeof name === 'string') existingBySlug.set(slugify(name), doc);
  }

  const ops = [];
  const report = { created: 0, updated: 0, unchanged: 0, fixedTypo: 0 };

  for (const { id, data } of items) {
    const existing = existingBySlug.get(id);
    existingBySlug.delete(id);

    if (!existing) {
      ops.push({ ref: col.doc(id), data, merge: false });
      report.created++;
      continue;
    }

    const current = existing.data();
    const hasTypo = 'mucle' in current;
    const same = current.name === data.name && current.muscle_group === data.muscle_group &&
      current.muscle === data.muscle;
    if (same && !hasTypo) {
      report.unchanged++;
      continue;
    }

    const update = { ...data };
    if (hasTypo) { update.mucle = FieldValue.delete(); report.fixedTypo++; }
    ops.push({ ref: existing.ref, data: update, merge: true });
    report.updated++;
  }

  // Documentos que não estão no JSON, mas têm o campo com erro de digitação.
  for (const doc of existingBySlug.values()) {
    const current = doc.data();
    if ('mucle' in current) {
      ops.push({
        ref: doc.ref,
        data: { muscle: current.muscle ?? current.mucle, mucle: FieldValue.delete() },
        merge: true,
      });
      report.fixedTypo++;
    }
  }

  if (!DRY_RUN) {
    for (let i = 0; i < ops.length; i += BATCH_LIMIT) {
      const batch = db.batch();
      for (const op of ops.slice(i, i + BATCH_LIMIT)) {
        op.merge ? batch.set(op.ref, op.data, { merge: true }) : batch.set(op.ref, op.data);
      }
      await batch.commit();
    }
  }

  const total = (await col.count().get()).data().count;
  console.log(`\n📊 Resultado${DRY_RUN ? ' (simulado)' : ''}:`);
  console.log(`   Criados:          ${report.created}`);
  console.log(`   Atualizados:      ${report.updated}`);
  console.log(`   Sem alteração:    ${report.unchanged}`);
  console.log(`   "mucle" corrigido: ${report.fixedTypo}`);
  console.log(`   Outros documentos (fora do JSON): ${existingBySlug.size}`);
  console.log(`   Total na coleção agora: ${total}`);
}

const items = loadAndValidate();
printSummary(items);
if (!VALIDATE_ONLY) await seed(items);
