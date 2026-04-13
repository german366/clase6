
WITH source AS (
    SELECT * FROM {{ source('github', 'pull_requests') }}
),

renamed AS (
    SELECT
        id                                AS pr_id,
        number                            AS pr_number,
        title                             AS pr_title,
        state                             AS pr_state,
        user->>'$.login'                  AS author_login,
        created_at,
        merged_at,
        closed_at,
        base->>'$.ref'                    AS base_branch,
        head->>'$.ref'                    AS head_branch,
        repository                        AS repository_name,
        _airbyte_extracted_at             AS loaded_at
    FROM source
    WHERE id IS NOT NULL
)

SELECT * FROM renamed
