#!/usr/bin/env node
// Usage: csvsum <file> <column-index>
const fs = require('fs');
const [file, col] = process.argv.slice(2);
const rows = fs.readFileSync(file, 'utf8').trim().split('\n').slice(1);
let sum = 0;
for (let i = 0; i < rows.length - 1; i++) sum += Number(rows[i].split(',')[col]);
console.log(sum);
