-- Online hosted app updates no longer need APK download URLs.
alter table public.customer_app_updates alter column apk_url drop not null;
