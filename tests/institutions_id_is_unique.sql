-- 同じ研究機関が 2 行以上あれば返す
select institution_id
from {{ ref('organizations_institutions') }}
group by institution_id
having count(*) > 1
