-- 成果の論文が 100 以下の助成は、論文の一覧の数と配布元の数が同じ
{{ config(severity='warn') }}

select a.award_id, a.works_count, count(w.work_id) as listed
from {{ ref('funding_awards') }} as a
left join {{ ref('funding_award_works') }} as w using (award_id)
group by a.award_id, a.works_count
having count(w.work_id) <> least(a.works_count, 100)
