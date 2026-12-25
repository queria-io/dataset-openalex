{# 助成と、その成果の論文の組。1 行が 1 件 × 1 論文 #}

select award_id, unnest(work_ids) as work_id
from {{ ref('stg_awards') }}
order by award_id, work_id
