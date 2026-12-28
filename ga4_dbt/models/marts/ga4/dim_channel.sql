-- One row per marketing channel (the 8 values session_channel can take).
select * from unnest([
    struct('Organic Search' as channel, 'Organic' as channel_group, 1 as sort_order),
    struct('Paid Search',  'Paid',     2),
    struct('Affiliate',    'Paid',     3),
    struct('Email',        'Owned',    4),
    struct('Referral',     'Organic',  5),
    struct('Direct',       'Direct',   6),
    struct('Internal',     'Internal', 7),
    struct('Unknown',      'Unknown',  8)
])
