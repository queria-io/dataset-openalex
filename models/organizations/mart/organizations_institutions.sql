{# 研究機関。1 行が 1 機関 #}

select * exclude (topics, counts_by_year)
from {{ ref('stg_institutions') }}
order by country_code, institution_id
