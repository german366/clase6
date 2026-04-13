-- Verificar que los datos no tengan más de 24 horas
SELECT
    MAX(loaded_at)     AS last_load,
    CURRENT_TIMESTAMP  AS now,
    DATEDIFF('hour',
             MAX(loaded_at),
             CURRENT_TIMESTAMP) AS hours_old
FROM {{ ref('stg_pokemon') }}
HAVING DATEDIFF('hour',
                MAX(loaded_at),
                CURRENT_TIMESTAMP) > 24