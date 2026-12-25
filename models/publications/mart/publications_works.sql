{# 日本の研究機関の著者がいる論文。1 行が 1 論文 #}

select * exclude (author_institution_ids)
from {{ ref('stg_works') }}
order by topic_id, publication_year, work_id
