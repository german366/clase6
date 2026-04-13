-- OBT: tabla analítica de actividad GitHub (PRs + commits por autor)
WITH pr_summary AS (
    SELECT * FROM {{ ref('int_github__pr_summary') }}
),

commits AS (
    SELECT * FROM {{ ref('stg_github__commits') }}
),

actividad_commits AS (
    SELECT
        author_login,
        repository_name,
        COUNT(*)                                   AS total_commits,
        MIN(committed_at)                          AS primer_commit,
        MAX(committed_at)                          AS ultimo_commit
    FROM commits
    GROUP BY 1, 2
),

actividad_prs AS (
    SELECT
        author_login,
        repository_name,
        COUNT(*)                                   AS total_prs,
        SUM(CASE WHEN is_merged THEN 1 ELSE 0 END) AS prs_mergeados,
        AVG(hours_to_close)                        AS promedio_horas_cierre
    FROM pr_summary
    GROUP BY 1, 2
),

final AS (
    SELECT
        COALESCE(c.author_login, p.author_login)     AS author_login,
        COALESCE(c.repository_name, p.repository_name) AS repository_name,
        COALESCE(c.total_commits, 0)                 AS total_commits,
        COALESCE(p.total_prs, 0)                     AS total_prs,
        COALESCE(p.prs_mergeados, 0)                 AS prs_mergeados,
        ROUND(COALESCE(p.promedio_horas_cierre, 0), 1) AS promedio_horas_cierre,
        c.primer_commit,
        c.ultimo_commit,
        CASE
            WHEN COALESCE(c.total_commits, 0) >= 50 THEN 'Muy activo'
            WHEN COALESCE(c.total_commits, 0) >= 20 THEN 'Activo'
            WHEN COALESCE(c.total_commits, 0) >= 5  THEN 'Moderado'
            ELSE 'Bajo'
        END AS nivel_actividad
    FROM actividad_commits c
    FULL OUTER JOIN actividad_prs p
        ON c.author_login = p.author_login
        AND c.repository_name = p.repository_name
)

SELECT * FROM final