# Business question results

Run: 2026-12-26 20:07 UTC

## P6a_the_drop_by_day

**On which day does demand fall away?**

| order_date | weekday | units | apparel | lifestyle | campus_collection | stationery |
|---|---|---|---|---|---|---|
| 2020-12-14 | Monday | 443 | 143 | 164 | 57 | 79 |
| 2020-12-15 | Tuesday | 445 | 140 | 156 | 78 | 71 |
| 2020-12-16 | Wednesday | 646 | 216 | 192 | 92 | 146 |
| 2020-12-17 | Thursday | 398 | 128 | 145 | 50 | 75 |
| 2020-12-18 | Friday | 396 | 112 | 106 | 52 | 126 |
| 2020-12-19 | Saturday | 139 | 52 | 51 | 17 | 19 |
| 2020-12-20 | Sunday | 75 | 21 | 37 | 4 | 13 |
| 2020-12-21 | Monday | 209 | 56 | 59 | 45 | 49 |
| 2020-12-22 | Tuesday | 205 | 53 | 65 | 23 | 64 |
| 2020-12-23 | Wednesday | 204 | 67 | 65 | 36 | 36 |
| 2020-12-24 | Thursday | 69 | 18 | 22 | 8 | 21 |
| 2020-12-25 | Friday | 40 | 10 | 6 | 5 | 19 |
| 2020-12-26 | Saturday | 70 | 12 | 21 | 4 | 33 |
| 2020-12-27 | Sunday | 96 | 20 | 16 | 34 | 26 |

## P6b_last_useful_order_date

**If an order takes 4 weeks to arrive, how much of the peak is left when it gets here?**

| order_placed | stock_arrives | last_week_vs_normal_when_ordering | peak_units_still_to_sell | pct_of_peak_left |
|---|---|---|---|---|
| 2020-10-26 | 2020-11-23 |  | 10678 | 100 |
| 2020-11-02 | 2020-11-30 |  | 8279 | 77.5 |
| 2020-11-09 | 2020-12-07 | 0.88 | 5895 | 55.2 |
| 2020-11-16 | 2020-12-14 | 0.98 | 2542 | 23.8 |
| 2020-11-23 | 2020-12-21 | 1.15 | 0 | 0 |
| 2020-11-30 | 2020-12-28 | 1.7 | 0 | 0 |

## P6c_looks_sold_out

**Which products look sold out, and how many sales might that have cost?**

| product | products | periods_starting_in_peak | first_day | last_day_out | days_out | cart_adds | checkouts | units_missed_in_peak_upper | revenue_missed_in_peak_upper_usd | revenue_missed_total_upper_usd | units_per_cart_add_used |
|---|---|---|---|---|---|---|---|---|---|---|---|
| ALL PRODUCTS | 55 | 48 | 2020-11-26 | 2021-01-25 | 1889 | 4038 | 22 | 1115 | 13584 | 22629 | 0.47 |
| Google Leather Strap Hat Black | 1 | 1 | 2020-11-26 | 2021-01-25 | 61 | 337 | 0 | 108 | 1561 | 2298 | 0.47 |
| Google Small Standard Journal Navy | 1 | 1 | 2020-11-27 | 2021-01-13 | 48 | 289 | 2 | 102 | 597 | 798 | 0.47 |
| Google Infant Charcoal Onesie | 1 | 1 | 2020-12-01 | 2021-01-17 | 48 | 236 | 0 | 100 | 2081 | 2306 | 0.47 |
| YouTube Small Sticker Sheet | 1 | 1 | 2020-11-26 | 2021-01-25 | 61 | 217 | 0 | 55 | 138 | 255 | 0.47 |
| Google Leather Strap Hat Blue | 1 | 1 | 2020-12-10 | 2021-01-25 | 47 | 217 | 0 | 59 | 858 | 1478 | 0.47 |
| Google Phone Stand Bamboo | 1 | 2 | 2020-11-26 | 2021-01-07 | 42 | 167 | 0 | 59 | 248 | 328 | 0.47 |
| Google Decal | 1 | 1 | 2020-12-12 | 2021-01-25 | 45 | 160 | 0 | 32 | 22 | 51 | 0.47 |
| Google Land & Sea Mug | 1 | 1 | 2020-11-26 | 2021-01-21 | 45 | 135 | 0 | 44 | 636 | 913 | 0.47 |
| Google Mural Bottle | 1 | 1 | 2020-11-26 | 2021-01-09 | 45 | 123 | 2 | 47 | 917 | 1129 | 0.47 |
| YouTube Leather Strap Hat Black | 1 | 1 | 2020-12-11 | 2021-01-11 | 31 | 111 | 1 | 24 | 255 | 545 | 0.47 |
| Google Clear Pen 4-Pack | 1 | 1 | 2020-12-17 | 2021-01-25 | 40 | 109 | 0 | 14 | 42 | 159 | 0.47 |
| Google Mountain View Campus Sticker | 1 | 1 | 2020-11-26 | 2021-01-13 | 49 | 96 | 1 | 39 | 45 | 52 | 0.47 |
| Android Large Trace Journal Black | 1 | 1 | 2020-12-05 | 2021-01-15 | 42 | 88 | 1 | 23 | 153 | 281 | 0.47 |
| Google Jotter Task Pad | 1 | 1 | 2020-11-26 | 2021-01-05 | 41 | 81 | 0 | 32 | 89 | 106 | 0.47 |
| YouTube Crew Socks | 1 | 1 | 2020-12-15 | 2021-01-25 | 42 | 80 | 0 | 14 | 184 | 507 | 0.47 |
| YouTube Play Mug | 1 | 1 | 2020-12-19 | 2021-01-25 | 38 | 75 | 0 | 3 | 36 | 383 | 0.47 |
| Google Camp Mug Ivory | 1 | 1 | 2020-12-17 | 2021-01-13 | 28 | 75 | 0 | 10 | 106 | 377 | 0.47 |
| Google Speckled Beanie Navy | 1 | 1 | 2020-12-18 | 2021-01-14 | 28 | 65 | 0 | 7 | 120 | 522 | 0.47 |
| Android Iconic Mug Gray | 1 | 1 | 2020-12-16 | 2021-01-25 | 41 | 64 | 0 | 9 | 131 | 441 | 0.47 |
| Google Cork Base Tumbler | 1 | 1 | 2020-12-10 | 2021-01-12 | 34 | 62 | 0 | 19 | 434 | 656 | 0.47 |
| Google Woodtop Bottle Black | 1 | 1 | 2020-12-16 | 2021-01-11 | 27 | 58 | 1 | 13 | 322 | 668 | 0.47 |
| Google Speckled Beanie Grey | 1 | 1 | 2020-12-15 | 2021-01-18 | 35 | 56 | 2 | 6 | 100 | 432 | 0.47 |
| Google Crewneck Sweatshirt Green | 1 | 1 | 2020-12-17 | 2021-01-05 | 20 | 56 | 1 | 16 | 729 | 1200 | 0.47 |
| Google Women's Tech Fleece Vest Charcoal | 1 | 1 | 2020-11-26 | 2021-01-13 | 49 | 55 | 0 | 24 | 1118 | 1182 | 0.47 |
| YouTube Jotter Task Pad | 1 | 0 | 2020-12-31 | 2021-01-25 | 26 | 55 | 0 | 0 | 0 | 69 | 0.47 |
| Google PNW Campus Sticker | 1 | 1 | 2020-11-26 | 2021-01-09 | 45 | 53 | 0 | 21 | 22 | 26 | 0.47 |
| Google Sunnyvale Campus Sticker | 1 | 1 | 2020-11-26 | 2020-12-15 | 20 | 52 | 0 | 24 | 27 | 27 | 0.47 |
| YouTube Transmission Journal Red | 1 | 1 | 2020-12-14 | 2021-01-25 | 43 | 50 | 0 | 4 | 59 | 325 | 0.47 |
| Google Youth FC Tee Charcoal | 1 | 1 | 2020-12-14 | 2021-01-05 | 23 | 48 | 0 | 12 | 255 | 471 | 0.47 |
| Google Mouse Pad Navy | 1 | 1 | 2020-12-18 | 2021-01-22 | 36 | 46 | 1 | 1 | 6 | 89 | 0.47 |
| Google Color Block Notebook | 1 | 1 | 2020-11-26 | 2021-01-06 | 42 | 44 | 1 | 18 | 187 | 216 | 0.47 |
| Google Striped Penny Pouch | 1 | 1 | 2020-11-26 | 2021-01-06 | 42 | 42 | 0 | 16 | 38 | 46 | 0.47 |
| Google Mural Mug | 1 | 1 | 2020-11-26 | 2020-12-07 | 12 | 38 | 0 | 18 | 257 | 257 | 0.47 |
| Google Navy Speckled Tee | 1 | 0 | 2020-12-27 | 2021-01-08 | 13 | 38 | 0 | 0 | 0 | 446 | 0.47 |
| Google Confetti Slim Task Pad | 1 | 1 | 2020-12-11 | 2021-01-22 | 43 | 38 | 0 | 7 | 23 | 62 | 0.47 |
| Google Youth Badge Tee Navy | 1 | 1 | 2020-12-10 | 2021-01-15 | 37 | 37 | 0 | 12 | 163 | 242 | 0.47 |
| Stainless Bent Straw/Cleaner | 1 | 1 | 2020-11-26 | 2020-12-10 | 15 | 35 | 1 | 16 | 34 | 34 | 0.47 |
| Android Jotter Task Pad | 1 | 1 | 2020-11-26 | 2021-01-06 | 42 | 35 | 1 | 14 | 32 | 39 | 0.47 |
| Google Tech Taco | 1 | 1 | 2020-12-05 | 2021-01-19 | 46 | 31 | 1 | 9 | 29 | 47 | 0.47 |

_16 more rows in the CSV._

## P6d_after_the_peak_by_product

**Which popular products kept selling in January, and which slowed while still in stock?**

| status | item_name | department | peak_week_units | january_week_units | january_pct_of_peak | january_cart_adds |
|---|---|---|---|---|---|---|
| 1 Looked sold out for part of January | Google Men's Tech Fleece Grey | Apparel | 18.3 | 3.8 | 21 | 19 |
| 1 Looked sold out for part of January | Google Navy Speckled Tee | Apparel | 18.5 | 3.8 | 20 | 66 |
| 1 Looked sold out for part of January | Google NYC Campus Mug | Campus Collection | 19.8 | 3.8 | 19 | 34 |
| 1 Looked sold out for part of January | Google Thermal Tumbler Navy | Lifestyle | 20.5 | 3.5 | 17 | 11 |
| 1 Looked sold out for part of January | YouTube Jotter Task Pad | Stationery | 18 | 3 | 17 | 63 |
| 1 Looked sold out for part of January | Google Speckled Beanie Navy | Apparel | 21 | 2.3 | 11 | 38 |
| 1 Looked sold out for part of January | Google Camp Mug Ivory | Lifestyle | 52 | 3 | 6 | 46 |
| 1 Looked sold out for part of January | Google Perk Thermal Tumbler | Lifestyle | 24.8 | 1.3 | 5 | 18 |
| 1 Looked sold out for part of January | Google Decal | Stationery | 18 | 0 | 0 | 59 |
| 1 Looked sold out for part of January | Google Clear Pen 4-Pack | Stationery | 48.3 | 0 | 0 | 56 |
| 1 Looked sold out for part of January | YouTube Play Mug | Lifestyle | 15 | 0 | 0 | 49 |
| 1 Looked sold out for part of January | Google Leather Strap Hat Blue | Apparel | 25.5 | 0 | 0 | 62 |
| 2 Kept selling | Google Pen White | Stationery | 26.5 | 16.8 | 63 | 74 |
| 2 Kept selling | Google Laptop and Cell Phone Stickers | Stationery | 18.5 | 10.5 | 57 | 124 |
| 2 Kept selling | Google Campus Bike | Lifestyle | 15.5 | 8.8 | 56 | 13 |
| 2 Kept selling | Android SM S/F18 Sticker Sheet | Stationery | 16.5 | 7.8 | 47 | 52 |
| 2 Kept selling | Google Metallic Notebook Set | Stationery | 36.5 | 16.8 | 46 | 114 |
| 2 Kept selling | Google Magnet | Lifestyle | 15.5 | 7 | 45 | 14 |
| 2 Kept selling | Noogler Android Figure | Lifestyle | 16.5 | 7.5 | 45 | 50 |
| 2 Kept selling | Android Iconic Crewneck Sweatshirt | Apparel | 15.5 | 5.3 | 34 | 38 |
| 2 Kept selling | Google Canteen Bottle Black | Lifestyle | 36.3 | 12.5 | 34 | 22 |
| 3 Slowed while still for sale | Keyboard DOT Sticker | Stationery | 16.8 | 5.5 | 33 | 47 |
| 3 Slowed while still for sale | Google Black Cork Journal | Stationery | 15.3 | 5 | 33 | 22 |
| 3 Slowed while still for sale | Google Zip Hoodie F/C | Apparel | 31.3 | 9 | 29 | 198 |
| 3 Slowed while still for sale | Google Large Tote White | Lifestyle | 15 | 4.3 | 28 | 35 |
| 3 Slowed while still for sale | Google Flat Front Bag Grey | Lifestyle | 15.5 | 3.5 | 23 | 38 |
| 3 Slowed while still for sale | Google Austin Campus Mug | Campus Collection | 21 | 4.8 | 23 | 13 |
| 3 Slowed while still for sale | Google Red Speckled Tee | Apparel | 30.3 | 6 | 20 | 87 |
| 3 Slowed while still for sale | YouTube Twill Sandwich Cap Black | Apparel | 16.3 | 3.3 | 20 | 89 |
| 3 Slowed while still for sale | Google Crew Socks | Apparel | 28.3 | 5 | 18 | 45 |
| 3 Slowed while still for sale | Google Sunglasses | Lifestyle | 39.5 | 7 | 18 | 20 |
| 3 Slowed while still for sale | Google Heathered Pom Beanie | Apparel | 42 | 7 | 17 | 64 |
| 3 Slowed while still for sale | Super G Unisex Joggers | Apparel | 46.3 | 7 | 15 | 273 |
| 3 Slowed while still for sale | Google Badge Heavyweight Pullover Black | Apparel | 28.5 | 3.8 | 13 | 68 |
| 3 Slowed while still for sale | Google Camp Mug Gray | Lifestyle | 27.8 | 2.5 | 9 | 25 |
| 3 Slowed while still for sale | Google Crewneck Sweatshirt Navy | Apparel | 40.5 | 3.3 | 8 | 146 |
| 3 Slowed while still for sale | Google Crew Striped Athletic Sock | Apparel | 15 | 1 | 7 | 13 |
| 3 Slowed while still for sale | Google Crew Combed Cotton Sock | Apparel | 21.5 | 1.5 | 7 | 19 |
| 3 Slowed while still for sale | Google Land & Sea Cotton Cap | Apparel | 29.8 | 1 | 3 | 39 |
| 3 Slowed while still for sale | Maze Pen | Stationery | 25 | 0 | 0 | 26 |

_2 more rows in the CSV._

## P6e_how_fast_do_leftovers_clear

**After the peak, how many weeks would it take to sell stock left over from the holiday buy?**

| department | peak_units | units_per_week_after_peak | weeks_to_clear_10_pct_extra | weeks_to_clear_25_pct_extra |
|---|---|---|---|---|
| Apparel | 3809 | 256 | 1.5 | 3.7 |
| Lifestyle | 3436 | 271 | 1.3 | 3.2 |
| Stationery | 2126 | 211 | 1 | 2.5 |
| Campus Collection | 1307 | 104 | 1.3 | 3.1 |
