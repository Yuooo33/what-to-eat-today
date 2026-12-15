// 把 Supabase 的 url / anonKey 写进 index.html
// 用法：SUPABASE_URL=... SUPABASE_ANON_KEY=... node scripts/inject-config.mjs
import { readFileSync, writeFileSync } from "node:fs";

const url = process.env.SUPABASE_URL || "";
const key = process.env.SUPABASE_ANON_KEY || "";
if (!url || !key) {
  console.error("缺少 SUPABASE_URL / SUPABASE_ANON_KEY");
  process.exit(1);
}
const file = new URL("../index.html", import.meta.url);
let html = readFileSync(file, "utf8");
const next = html.replace(
  /const SUPABASE_CONFIG = \{[\s\S]*?\};/,
  `const SUPABASE_CONFIG = {\n  url: "${url}",\n  anonKey: "${key}"\n};`
);
if (next === html) {
  console.error("没找到 SUPABASE_CONFIG，检查 index.html");
  process.exit(1);
}
writeFileSync(file, next);
console.log("已写入 Supabase 配置：", url);
