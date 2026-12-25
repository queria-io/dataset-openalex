-- 同じ論文が 2 行以上あれば返す
select work_id
from {{ ref('publications_works') }}
group by work_id
having count(*) > 1
