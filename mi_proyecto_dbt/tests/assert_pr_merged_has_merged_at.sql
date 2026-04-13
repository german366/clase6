-- Test: todo PR con state = 'closed' que fue mergeado debe tener merged_at no nulo.
-- Falla si encuentra PRs cerrados con título que indica merge pero sin fecha de merge.
-- En la práctica: si merged_at es NULL y closed_at no es NULL, el PR fue cerrado sin mergear,
-- lo cual es válido. Pero si merged_at tiene valor, closed_at también debe tenerlo.
SELECT
    pr_id,
    pr_number,
    pr_title,
    pr_state,
    merged_at,
    closed_at
FROM {{ ref('stg_github__pull_requests') }}
WHERE merged_at IS NOT NULL
  AND closed_at IS NULL
