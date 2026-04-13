-- Intermediate: enriquece PRs con métricas calculadas
WITH prs AS (
    SELECT * FROM {{ ref('stg_github__pull_requests') }}
),

commits AS (
    SELECT * FROM {{ ref('stg_github__commits') }}
),

commits_por_pr AS (
    SELECT
        repository_name,
        author_login,
        DATE_TRUNC('day', committed_at) AS commit_date,
        COUNT(*) AS total_commits
    FROM commits
    GROUP BY 1, 2, 3
),

final AS (
    SELECT
        p.pr_id,
        p.pr_number,
        p.pr_title,
        p.pr_state,
        p.author_login,
        p.base_branch,
        p.repository_name,
        p.created_at,
        p.merged_at,
        p.closed_at,
        CASE WHEN p.merged_at IS NOT NULL THEN true ELSE false END  AS is_merged,
        DATE_DIFF('hour', p.created_at, COALESCE(p.merged_at, p.closed_at)) AS hours_to_close,
        COALESCE(c.total_commits, 0) AS commits_del_autor_ese_dia
    FROM prs p
    LEFT JOIN commits_por_pr c
        ON p.author_login = c.author_login
        AND p.repository_name = c.repository_name
        AND DATE_TRUNC('day', p.created_at) = c.commit_date
)

SELECT * FROM final