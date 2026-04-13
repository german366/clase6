-- Test: ningún commit debe tener una fecha futura (dato corrupto o error de zona horaria).
-- Falla si encuentra commits con committed_at posterior a la fecha actual.
SELECT
    commit_sha,
    author_name,
    committed_at
FROM {{ ref('stg_github__commits') }}
WHERE committed_at > CURRENT_TIMESTAMP
