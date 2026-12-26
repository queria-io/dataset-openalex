{# 研究機関ごと・年ごとの論文の数と、引用された数。1 行が 1 機関 × 1 年 #}

with yearly as (
    select institution_id, country_code, unnest(counts_by_year) as y from {{ ref('stg_institutions') }}
)

select
    institution_id,
    y.year as year,
    y.works_count as works_count,
    y.oa_works_count as open_access_works_count,
    y.cited_by_count as cited_by_count
from yearly
-- 配布元の誤り（2025002 年など）を除く。出版が翌年の日付の論文は残す
where y.year <= year(current_date) + 1
order by country_code, institution_id, year
