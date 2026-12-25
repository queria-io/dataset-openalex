-- 同じ助成が 2 行以上あれば返す
select award_id
from {{ ref('funding_awards') }}
group by award_id
having count(*) > 1
