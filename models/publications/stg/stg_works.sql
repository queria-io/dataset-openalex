{# 論文。ID と DOI を URL から取り出す #}

select
    {{ openalex_id('id') }} as work_id,
    nullif(replace(doi, 'https://doi.org/', ''), '') as doi,
    display_name as title,
    type as work_type,
    language,
    publication_date,
    publication_year,
    {{ openalex_id('topic_id') }} as topic_id,
    source_name,
    issn_l,
    source_type,
    oa_status as open_access_status,
    cited_by_count,
    is_retracted,
    id as source_url,
    author_institution_ids
from {{ ref('raw_works') }}
