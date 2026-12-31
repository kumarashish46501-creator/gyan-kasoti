import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const dartPath = path.join(__dirname, '..', 'lib', 'data', 'quiz_data.dart');
const outPath = path.join(__dirname, 'quiz_data.js');

const src = fs.readFileSync(dartPath, 'utf8');

const qRegex = /QuizQuestion\(\s*id:\s*'([^']+)',\s*categoryId:\s*'([^']+)',\s*question:\s*'([^']+)',\s*options:\s*\[([^\]]+)\],\s*correctIndex:\s*(\d+),\s*explanation:\s*'([^']+)',\s*\)/g;

const questions = [];
let m;
while ((m = qRegex.exec(src)) !== null) {
  const options = [...m[4].matchAll(/'([^']+)'/g)].map((o) => o[1]);
  questions.push({
    id: m[1],
    categoryId: m[2],
    question: m[3],
    options,
    correctIndex: Number(m[5]),
    explanation: m[6],
  });
}

if (questions.length < 150) {
  throw new Error(`Expected at least 150 questions, parsed ${questions.length}`);
}

const ids = new Set(questions.map((q) => q.id));
if (ids.size !== questions.length) {
  throw new Error(`Duplicate question IDs found: ${questions.length} total, ${ids.size} unique`);
}

for (const q of questions) {
  if (q.options.length !== 4 || q.correctIndex < 0 || q.correctIndex > 3) {
    throw new Error(`Invalid question structure: ${q.id}`);
  }
}

const out = `// Auto-extracted from lib/data/quiz_data.dart\nwindow.QUIZ_QUESTIONS = ${JSON.stringify(questions, null, 2)};\n`;
fs.writeFileSync(outPath, out, 'utf8');
console.log(`Extracted ${questions.length} questions to quiz_data.js`);
