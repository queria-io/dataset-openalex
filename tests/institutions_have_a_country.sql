-- 国のコードが無い研究機関が 0.1% を超えたら返す（南極など、コードを決められない機関が数件ある）
select count(*) as institutions, count(country_code) as with_country
from {{ ref('organizations_institutions') }}
having count(country_code) < 0.999 * count(*)
