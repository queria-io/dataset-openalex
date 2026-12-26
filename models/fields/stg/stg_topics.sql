{# 研究分野のトピック。上の段（小分野・分野・領域）の ID と名前を列に開く #}

select
    {{ openalex_id('id') }} as topic_id,
    display_name as name,
    description,
    list_filter(list_transform(keywords, lambda k: k.display_name), lambda k: k is not null) as keywords,
    {{ openalex_id('subfield.id') }} as subfield_id,
    subfield.display_name as subfield,
    {{ openalex_id('field.id') }} as field_id,
    field.display_name as field,
    {{ openalex_id('domain.id') }} as domain_id,
    domain.display_name as domain,
    works_count,
    cited_by_count,
    nullif(ids.wikipedia, '') as wikipedia_url,
    id as source_url
from {{ ref('raw_topics') }}
