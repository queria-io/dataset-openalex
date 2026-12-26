{# 研究機関。ID を URL から取り出し、場所と外部の ID を列に開く #}

select
    {{ openalex_id('id') }} as institution_id,
    display_name as name,
    display_name_alternatives as alternate_names,
    display_name_acronyms as acronyms,
    type as institution_type,
    -- 国の名前だけがあってコードの無い機関がある。同じ名前の国のほかの機関のコードで埋める
    coalesce(country_code, case when geo.country <> '' then max(country_code) over (partition by geo.country) end) as country_code,
    geo.region as region,
    geo.city as city,
    geo.latitude as latitude,
    geo.longitude as longitude,
    {{ openalex_id('ror') }} as ror_id,
    nullif({{ openalex_id('ids.wikidata') }}, '') as wikidata_id,
    -- lineage は自分自身を含む、親をたどった一覧
    list_filter(
        list_transform(lineage, lambda i: {{ openalex_id('i') }}),
        lambda i: i <> {{ openalex_id('id') }}
    ) as parent_institution_ids,
    status = 'active' as is_active,
    works_count,
    cited_by_count,
    summary_stats.h_index as h_index,
    homepage_url,
    id as source_url,
    topics,
    counts_by_year
from {{ ref('raw_institutions') }}
