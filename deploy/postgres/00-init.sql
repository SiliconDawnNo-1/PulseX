-- PulseX 本地 PostgreSQL 首次建卷初始化（docker-entrypoint-initdb.d，仅新卷执行一次）
-- LangGraph checkpointer 独立库：与业务库隔离，便于按设计 §8.2 清理/归档 checkpoint；
-- 属主取当前初始化用户（即 .env 的 POSTGRES_USER）。
SELECT format('CREATE DATABASE %I OWNER %I', 'pulsex_checkpoints', current_user)
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'pulsex_checkpoints')
\gexec
