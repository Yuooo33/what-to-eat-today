#!/usr/bin/env bash
# 一键上线：写入 Supabase 配置 → 推 GitHub → 部署 Vercel
set -euo pipefail
cd "$(dirname "$0")"

need(){ [ -n "${!1:-}" ] || { echo "缺少环境变量 $1（见 .env.example）"; exit 1; }; }
need SUPABASE_URL; need SUPABASE_ANON_KEY

echo "▸ 1/3 写入 Supabase 配置"
node scripts/inject-config.mjs

echo "▸ 2/3 推送 GitHub"
git add -A
git commit -m "配置 Supabase 并准备上线" || echo "（无变更，跳过提交）"
if ! git remote get-url origin >/dev/null 2>&1; then
  need GITHUB_TOKEN
  gh repo create cookbook --public --source=. --remote=origin --push \
    || gh repo create cookbook --public --source=. --remote=origin --push
fi
git push origin HEAD

echo "▸ 3/3 部署 Vercel"
if [ -n "${VERCEL_TOKEN:-}" ]; then
  npx --yes vercel@latest deploy --prod --yes --token "$VERCEL_TOKEN"
else
  npx --yes vercel@latest deploy --prod --yes
fi
