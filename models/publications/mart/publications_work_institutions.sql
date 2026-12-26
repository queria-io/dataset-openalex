{# 論文と、著者の所属する研究機関の組。共著の相手の海外の機関も含む。1 行が 1 論文 × 1 機関 #}

with author as (
    -- 同じ著者が同じ機関を 2 回書いていても 1 人と数える
    select work_id, publication_year, list_distinct(unnest(author_institution_ids)) as institution_ids
    from {{ ref('stg_works') }}
),

affiliation as (
    select work_id, publication_year, unnest(institution_ids) as institution_url from author
)

select
    {{ openalex_id('institution_url') }} as institution_id,
    work_id,
    publication_year,
    count(*) as author_count
from affiliation
group by all
order by institution_id, publication_year, work_id
