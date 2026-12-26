{# 助成と、それを受けた研究機関の組。1 行が 1 件 × 1 機関 #}

select unnest(institution_ids) as institution_id, award_id
from {{ ref('stg_awards') }}
order by institution_id, award_id
