-- 論文には日本の研究機関の著者がいる。機関が 1 つも結べない論文が 1 割を超えたら返す
select count(*) as works, count(i.work_id) as linked
from {{ ref('publications_works') }} as w
left join (select distinct work_id from {{ ref('publications_work_institutions') }}) as i using (work_id)
having count(i.work_id) < 0.9 * count(*)
