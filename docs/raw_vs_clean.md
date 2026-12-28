# Raw dataset against clean tables

The main question from each problem, answered twice: on Google's raw public dataset with no cleaning, and on our clean tables. Run `python analysis/run_questions.py src` to repeat it.

**Both cover every shopper in the dataset.** The clean tables are not a sample: they hold the same 4,295,584 events, 270,154 users and 360,129 sessions. Only repeated or empty purchase records are left out, and suspicious sessions are marked so that queries can skip them. (The public dataset itself is a sample that Google released from its store.)

## Where the answers differ

| Question | Raw | Clean | Which to use, and why |
|---|---|---|---|
| Revenue | $362,165 | $340,145 | **Clean.** Raw counts 324 repeated purchases twice ($22,020) |
| Orders | 5,692 | 4,918 | **Clean.** 324 repeats and 450 records with no order ID and no revenue |
| P1 Checkouts reaching payment | 61% | 75% | **Clean.** 2,004 raw sessions look automated and never pay |
| P1 Lost before payment | 4,293 | 2,157 | **Clean.** Raw makes the problem look twice as big |
| P2 First-time shoppers reaching payment | 44% | 66% | **Clean.** The automated-looking sessions all count as first-time |
| P2 First-time, sign-in page only | 34% | 77% | **Clean.** See the warning below |
| P5 Peak week against a normal week | 1.6 times | 1.9 times | **Clean.** Raw includes bulk orders, gift cards and repeats |
| P5 Units in the four peak weeks | 11,988 | 10,678 | **Clean** for planning normal stock; quote bulk orders separately |
| P6 Units in the week of 21 December | 1,024 | 893 | **Clean**, for the same reasons |
| Cart adds | 667,426 | 37,257 | **Clean.** A raw cart event lists about 12 products from the page, not the one added |

## Where they agree

| Question | Raw | Clean |
|---|---|---|
| P2 Returning shoppers reaching payment | 82% | 82% |
| P2 First-time shoppers who created an account | 54% | 55% |
| P3 Payment sessions with no purchase | 29% | 29% |
| P4 Orders of $100 or more | 16% | 17% |
| P7 Products bringing 80% of peak revenue | 108 | 105 |

## Warning: raw data reverses the P2 finding

On raw data, shoppers who only saw the sign-in page look **worse** (34%) than those who created an account (54%). On clean data they look better (77% against 55%). The recommendation to test guest checkout therefore depends on removing the automated-looking sessions, so that rule was tested again:

| First-time checkouts (to 25 January) | Sign-in page only | Created an account |
|---|---|---|
| Remove nothing | 33% | 55% |
| Our rule: repeated page routes | 77% | 55% |
| Remove every session that saw one cap, paid or not | 81% | 55% |

The last rule ignores whether anyone paid, so it cannot favor either answer. It supports the clean result.

**Why these sessions look automated:** in the days compared, 1,991 of the 1,999 flagged sessions viewed the same product, the YouTube Twill Sandwich Cap. Together they followed only 29 page routes, and one long route was repeated exactly 993 times. The 8,611 other checkouts followed 8,548 routes. None of the flagged sessions paid. This is strong evidence, not certainty: GA4 does not say who is a bot.

## Raw data is not simply "more accurate"

Raw is the full record, including its mistakes. Clean applies stated rules to the same record. Use raw to check that nothing was lost, and clean to answer business questions.
