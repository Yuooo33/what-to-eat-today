-- ============================================================
-- 今天吃什么 · Supabase 初始化脚本
-- 使用方式：Supabase 控制台 → SQL Editor → New query → 全选粘贴 → Run
-- 可重复执行，不会重复建表报错
-- ============================================================

-- ------------------------------------------------------------
-- 1. 评论 / 点评表
--    target_type: cook(自主烹饪) | campus(一键跟随) | light(少吃点) | 暂存 place(特色餐厅)
--    target_id  : 前端数据里的菜谱/餐厅 id，例如 c01、m03、p-mo-1
-- ------------------------------------------------------------
create table if not exists public.reviews (
  id          uuid primary key default gen_random_uuid(),
  target_type text        not null check (target_type in ('cook','campus','light','place')),
  target_id   text        not null,
  author      text        not null default '匿名吃货',
  rating      smallint    check (rating between 1 and 5),
  content     text        not null check (char_length(content) between 1 and 1000),
  image_url   text,
  created_at  timestamptz not null default now()
);

comment on table public.reviews is '菜谱心得与餐厅点评';

create index if not exists reviews_target_idx
  on public.reviews (target_type, target_id, created_at desc);

-- ------------------------------------------------------------
-- 2. 行级权限（RLS）
--    这是一份公开站点：所有人都能读，所有人都能写，但只能写、不能改删。
-- ------------------------------------------------------------
alter table public.reviews enable row level security;

drop policy if exists "reviews readable by everyone" on public.reviews;
create policy "reviews readable by everyone"
  on public.reviews for select
  using (true);

drop policy if exists "anyone can post a review" on public.reviews;
create policy "anyone can post a review"
  on public.reviews for insert
  to anon, authenticated
  with check (
    char_length(content) between 1 and 1000
    and char_length(author) between 1 and 40
  );

-- 不给 update / delete 策略：匿名用户无法修改或删除已有内容。
-- 清理垃圾内容请用控制台或 service_role key。

-- ------------------------------------------------------------
-- 3. 图片存储桶（点评照片）
-- ------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('review-images', 'review-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = 5242880,
      allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "review images are public" on storage.objects;
create policy "review images are public"
  on storage.objects for select
  using (bucket_id = 'review-images');

drop policy if exists "anyone can upload a review image" on storage.objects;
create policy "anyone can upload a review image"
  on storage.objects for insert
  to anon, authenticated
  with check (bucket_id = 'review-images');

-- ------------------------------------------------------------
-- 4. 每个餐厅的评分汇总（前端可选读取）
-- ------------------------------------------------------------
create or replace view public.place_ratings as
select
  target_id,
  round(avg(rating)::numeric, 1) as avg_rating,
  count(*)                        as review_count
from public.reviews
where target_type = 'place' and rating is not null
group by target_id;

grant select on public.place_ratings to anon, authenticated;
