{# 研究分野のトピック。1 行が 1 トピック #}

select * from {{ ref('stg_topics') }}
order by topic_id
