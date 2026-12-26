{# スナップショットのファイルの一覧を型付けする #}

select
    entity,
    url as source_url,
    cast(snapshot_date as date) as snapshot_date,
    content_length as bytes,
    record_count
from {{ ref('raw_files') }}
