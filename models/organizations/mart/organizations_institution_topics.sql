{# 研究機関ごとの、論文の多い研究分野のトピック。1 行が 1 機関 × 1 トピック #}

with topic as (
    select institution_id, country_code, unnest(topics) as t from {{ ref('stg_institutions') }}
)

select
    institution_id,
    {{ openalex_id('t.id') }} as topic_id,
    t.count as works_count
from topic
order by country_code, institution_id, works_count desc, topic_id
