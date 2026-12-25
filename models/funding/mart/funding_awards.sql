{# 日本の研究費の助成。1 行が 1 件 #}

select
    * exclude (landing_page_url, source_url, institution_ids, work_ids),
    coalesce(len(work_ids), 0) as works_count,
    landing_page_url,
    source_url
from {{ ref('stg_awards') }}
order by funder_id, start_year, award_id
