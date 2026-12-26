-- 同じトピックが 2 行以上あれば返す
select topic_id
from {{ ref('fields_topics') }}
group by topic_id
having count(*) > 1
