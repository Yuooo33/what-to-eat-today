# 今天吃什么 · 答案之书

不知道吃什么的时候，点开一本书，让它替你决定。

纯静态站点（一个 `index.html`，不依赖构建工具），配 **Supabase** 存评论和点评照片，**GitHub** 存代码，**Vercel** 托管上线。

---

## 目录

```
.
├── index.html            # 整个站点（样式、交互、数据都在里面）
├── supabase/schema.sql   # 数据库表 + 权限 + 图片桶，粘贴进 SQL Editor 即可
├── vercel.json           # Vercel 配置（静态托管，无需构建）
└── README.md
```

## 功能

**四种模式**（左上角按钮切换，每个模式独立的随机池与「已翻过」记录）

| 模式 | 给谁用 | 随机结果里有什么 |
| --- | --- | --- |
| 自主烹饪 | 想自己做但不知道做什么 | 用时、热量、难度、份量、**食材清单**、**分步做法**、热量说明、**注意事项**、做过的心得 |
| 一键跟随 | 学生 / 打工人，照抄就行 | 在哪吃、人均、等待时间、热量、**怎么点**、小提醒；含「下馆子」烤肉、火锅、烧烤、川菜 |
| 尝尝特色 | 在外地 / 想找馆子 | 左上角下拉选城市（按拼音首字母排序），**背景换成该城市的地标剪影**（澳门大三巴、郑州玉米楼、香港维港…），店名、招牌、人均、片区、到店提醒、**点评 + 星级 + 上图** |
| 我少吃点 | 减脂、健身 | 千卡、蛋白质、碳水、脂肪、饱腹感、适用餐次、做法、减脂提醒 |

**配色**：四种模式四套低饱和主题——自主烹饪暖橙、一键跟随晴蓝、我少吃点鼠尾草绿；尝尝特色则随城市换主色（澳门沙金、香港海蓝、成都竹绿…），底色、光晕、按钮、分隔线一起联动。

**答案之书交互**：点中央光球 → 翻牌出结果；`换一个` 随机换，**严格排除本轮已出现过的菜**，全部翻完会提示「清空记录再来一轮」，绝不重复；结果保存在当前浏览器，刷新不丢。桌面端按 `空格 / Enter` 也能翻。

**点评**：昵称 + 星级（特色模式）+ 文字 + 图片（自动压到 900px JPEG）；写入 Supabase 后所有人可见。没配 Supabase 时自动退化为「只存在本机 localStorage」，照样能玩。

---

## 当前状态

| 环节 | 状态 | 位置 |
| --- | --- | --- |
| Supabase 项目 | ✅ 已建好，建表脚本已执行 | 项目名 `chishenme`，ref `qovjicqlrhwytdrvxqtt`，区域 Asia-Pacific |
| 数据库接口 | ✅ 已配置进 `index.html` 的 `SUPABASE_CONFIG` | 读写已用真实请求验证通过 |
| GitHub 仓库 | ✅ 已推送 | `github.com/Yuooo33/what-to-eat-today` |
| Vercel 部署 | ⏳ 待部署 | 直接导入上面的仓库，无需构建配置 |

## 上线三步（备查）

### ① Supabase（数据库）

> 本次已完成：项目 `chishenme`（ref `qovjicqlrhwytdrvxqtt`）已建，`supabase/schema.sql` 已执行，URL 与 anon key 已写入 `index.html`。以下是换项目时的做法。

1. 打开 <https://supabase.com> → `New project`，区域选 `Asia-Pacific` 延迟最低。
2. 左侧 `SQL Editor` → `New query` → 把 `supabase/schema.sql` 全文粘进去 → `Run`。
3. 左侧 `Project Settings` → `API Keys` → `View legacy API keys`，复制 `Project URL` 与 `anon` key。
4. 打开 `index.html`，找到最上面这段，填进去：

```js
const SUPABASE_CONFIG = {
  url: "https://xxxxxxxx.supabase.co",
  anonKey: "eyJhbGciOi..."
};
```

> `anon` key 是公开密钥，写在前端是正常做法；真正的权限由 `schema.sql` 里的 RLS 策略控制（匿名只能读和新增，不能改删）。

### ② GitHub（代码）

> 本次已完成：代码在 <https://github.com/Yuooo33/what-to-eat-today>，`origin` 已配置，`git push` 即可同步。

```bash
cd 本目录
git remote add origin https://github.com/<你的用户名>/what-to-eat-today.git
git branch -M main
git push -u origin main
```

### ③ Vercel（上线）

1. <https://vercel.com> → `Add New…` → `Project` → 选中上面那个仓库。
2. Framework Preset 选 **Other**，Build Command 留空，Output Directory 留空（纯静态）。
3. `Deploy`，约 20 秒拿到 `https://xxx.vercel.app`。
4. 之后每次 `git push`，Vercel 自动重新部署。

绑域名：Project → `Settings` → `Domains`。

---

## 数据怎么改

所有菜谱/餐厅都在 `index.html` 里的 `const DATA = { cook, campus, local, light }`，结构一目了然，复制一条改字段即可：

```js
// 自主烹饪
{id:"c21", n:"菜名", e:"🍳", t:"一句话推荐", time:"20 分钟", kcal:300,
 lvl:"简单", serv:"2 人份",
 ing:[["食材","用量"]], steps:["步骤 1","步骤 2"],
 notes:["注意事项"], kn:"热量怎么算的"}

// 特色餐厅（加城市就在 CITIES 里补一个名字，并在 DATA.local 下加同名数组）
{id:"p-mo-5", n:"店名", sign:["招牌 1","招牌 2"], price:"人均",
 area:"片区", tag:"为什么推荐", notes:["到店提醒"]}
```

`id` 必须唯一——「换一个」的去重、评论的归属都靠它。

## 已知边界

- 菜谱热量按常见份量估算，标注了估算口径，不是营养检测值。
- 特色餐厅是人工整理的示例数据（56 城 × 3 家）（人均、排队时间是经验值），**上线后建议按你的城市核实价格与营业状态**；点评区的内容来自用户上传，未做审核。
- 匿名写入没有限流和防刷，做正式产品建议加：Supabase Edge Function 限流、验证码、或直接用 Supabase Auth 登录后再评论。
- 城市列表目前 **56 个**（含全部省会 / 直辖市 / 港澳台与热门旅游城市），按拼音首字母排序，元信息在 `CITY_META`（拼音用于排序、地标名、主色、场景类型）。
- 11 个主打城市有**专属地标插画**（`CITY_SCENES` 内联 SVG）；其余城市由 `SCENE_GEN` 按 `sc` 类型（skyline / tower / pagoda / gate / bridge / mountain / coast / temple）自动生成同风格插画。加城市 = 补 `CITY_META` + `DATA.local`，需要专属地标时再补 `CITY_SCENES`。

## 技术栈

原生 HTML/CSS/JS（无框架、无构建）· Supabase Postgres + Storage · Vercel 静态托管。
