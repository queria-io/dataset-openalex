-- トピックには、小分野・分野・領域がすべて付く。欠けている行を返す
select topic_id
from {{ ref('fields_topics') }}
where subfield_id is null or field_id is null or domain_id is null
