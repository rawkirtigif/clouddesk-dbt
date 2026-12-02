with source as (
    select * from {{ source('clouddesk', 'accounts') }}
)

select
    try_to_number(account_id)                     as account_id,
    trim(company_name)                            as company_name,
    coalesce(nullif(trim(industry), ''), 'Unknown')   as industry,
    case when trim(region) = 'NA' then 'NAMER'   -- 'NA' means North America, not missing; renamed so tools don't read it as null
      else coalesce(nullif(trim(region), ''), 'Unassigned') end as region,
    try_to_date(signup_date)                      as signup_date,
    try_to_timestamp_ntz(updated_at)              as updated_at
from source
