{# 研究費の助成。ID を URL から取り出し、助成元の列を開く #}

select
    {{ openalex_id('id') }} as award_id,
    nullif(display_name, '') as name,
    {{ openalex_id('funder.id') }} as funder_id,
    funder.display_name as funder,
    funder_award_id as award_number,
    funder_scheme as scheme,
    funding_type,
    amount,
    currency,
    start_date,
    end_date,
    start_year,
    end_year,
    {{ openalex_id('topic_id') }} as topic_id,
    provenance,
    nullif(landing_page_url, '') as landing_page_url,
    id as source_url,
    list_distinct(list_transform(institution_awarded, lambda i: {{ openalex_id('i.id') }})) as institution_ids,
    -- 配布元の一覧は 1 件の助成につき 100 論文で切れている。数は切れていない funded_outputs_count から取る
    list_distinct(list_transform(funded_outputs, lambda w: {{ openalex_id('w') }})) as work_ids,
    coalesce(funded_outputs_count, 0) as works_count
from {{ ref('raw_awards') }}
