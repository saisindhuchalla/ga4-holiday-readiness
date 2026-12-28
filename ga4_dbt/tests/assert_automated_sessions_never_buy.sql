-- Safety check on the automated-session rule: it must not catch anyone who reached payment or bought.
-- If this fails, the rule is too loose and is removing real shoppers.
select session_key
from {{ ref('fct_sessions') }}
where is_automated
  and (reached_add_payment_info or has_order)
