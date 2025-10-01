-- RFM-анализ клиентов
-- Анализ покупательского поведения на основе Recency, Frequency, Monetary

--Сбор данных и фильтрация
with rfm_base as (
	select 
		card as client_id,
		'2022-06-10'::date - max(datetime::date) as recency,
		count(*) as frequency,
		sum(summ) as monetary
	from bonuscheques
	where 1 = 1
	and length(card) = 13
	group by card
),
-- присвоение оценок по пороговым значениям
rfm_score as (
	select
		client_id,
		recency,
		frequency,
		monetary,
	   	case
			when recency <= 30 then '1'
			when recency between 31 and 90 then '2'
			else '3'
		end as r_score,
	    case
			when frequency > 6 then '1'
			when frequency between 2 and 5 then '2'
			else '3'
		end as f_score,
		case
			when monetary >= 4088 then '1'
			when monetary between 1475 and 4087 then '2'
			else '3'
		end as m_score
	from rfm_base
),
--итоговая оцека rfm
rfm_groups as (
	select 
		client_id,
		recency,
		frequency,
		monetary,
		r_score,
		f_score,
		m_score,
		concat(r_score || f_score || m_score) as rfm
	from rfm_score)
--распределение по группам
select
	client_id,
	recency,
	r_score,
	frequency,
	f_score,
	monetary,
	m_score,
	rfm,
	case
		when rfm = '111' then 'VIP-клиенты'
		when rfm in ('112', '121', '122') then 'Лояльные постоянные'
		when rfm in ('131', '211', '212', '221', '222', '231', '232') then 'Потенциально лояльные'
		when rfm in ('123', '113', '132') then 'Перспективные'
		when rfm in ('133', '213', '223', '233') then 'На грани оттока'
		when rfm in ('311', '312', '321', '322', '331') then 'Спящие ценные'
		when rfm in ('313', '323', '332', '333') then 'Спящие неактивные'
	end as rfm_group
from rfm_groups
order by rfm