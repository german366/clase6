
WITH source AS (
    SELECT * FROM {{ source('github', 'commits') }}
),

renamed AS (
    SELECT
        sha                                          AS commit_sha,
        commit->>'$.message'                         AS commit_message,
        commit->'$.author'->>'$.name'                AS author_name,
        commit->'$.author'->>'$.email'               AS author_email,
        TRY_CAST(commit->'$.author'->>'$.date' AS TIMESTAMP) AS committed_at,
        CAST(commit->>'$.comment_count' AS INTEGER)  AS comment_count,
        author->>'$.login'                           AS author_login,
        repository                                   AS repository_name,
        _airbyte_extracted_at                        AS loaded_at
    FROM source
    WHERE sha IS NOT NULL
)

SELECT * FROM renamed
