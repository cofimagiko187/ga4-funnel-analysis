# GA4 funnel analysis (BigQuery)

Analysis of the public, obfuscated GA4 sample of an e-commerce site: data quality checks, a purchase funnel, traffic sources, a device comparison and audiences.

**Dashboard:** [Data Studio report](https://datastudio.google.com/reporting/fa88c773-7900-4507-a168-03cc2a9f3f59)

## Recommendations

1. **Product pages:** 80% of sessions with a product view stop before adding to cart. Review price, shipping information and the add-to-cart button, and A/B test the changes.
2. **Start with abandoned checkout:** 5,296 users began checkout and did not buy. Send them a reminder and compare with a holdout group to measure the effect.
3. **Fix tracking:** 15.9% of purchase events have no transaction ID and some are repeated; 41.8% of checkout users have no `add_to_cart` event; the store's own domain appears as a referral.

The causes behind these findings have not been established; the recommendations say what to check and test.

## Data

- Table: `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
- Period: 1 November 2020 to 31 January 2021
- The data is obfuscated and has limited internal consistency, so the numbers do not describe the real store.
- A user is a `user_pseudo_id` (roughly a browser or device), not necessarily a person.

## How to run

Open the BigQuery sandbox and run the files in [`sql/`](sql/) one by one. The statistical test runs with `python3 analysis/device_test.py`. The dashboard uses query results saved to Google Sheets: `12_audiences.sql`, `13_funnel_long.sql`, and `10_first_source.sql` limited to groups of at least 100 users (`HAVING COUNT(*) >= 100`).

## 1. Events overview

17 event types. Users who triggered each funnel event at least once during the period:

| Event | Users | Ratio to the row above |
|---|---|---|
| view_item | 61,252 | |
| add_to_cart | 12,545 | 20.5% |
| begin_checkout | 9,715 | 77.4% |
| purchase | 4,419 | 45.5% |

These are independent counts per event, not a funnel: the query does not check that they are the same users, the same visit or the right order. The ratios are therefore not conversion rates: 4,058 of the 9,715 users with `begin_checkout` have no `add_to_cart` event (see section 6).

## 2. Purchase data quality

| | Count |
|---|---|
| `purchase` events | 5,692 |
| Without a transaction ID | 906 (15.9%) |
| With a transaction ID | 4,786 |
| Unique transaction IDs | 4,451 |
| Extra repeats of an ID | 335 (7.0%) |

326 IDs appear more than once:

| Pattern | IDs | Extra events |
|---|---|---|
| Same user and amount, within 60 seconds | 288 | 290 |
| Same user and amount, more than 60 seconds apart | 23 | 27 |
| Different users and amounts | 15 | 18 |

**Cleaning rule:** same user and same transaction ID = one order. IDs shared by different users are kept as separate orders.

**Result:** 4,466 orders with an ID (320 repeated events removed, 6.7%). The 906 events without an ID cannot be checked and are reported separately.

The repeats are probably the same purchase event sent more than once, but the data does not show the cause.

## 3. Session funnel

Steps: view_item, add_to_cart, begin_checkout, purchase, all in the same session and in that order.

| Device | Viewed | Added to cart | Began checkout | Purchased |
|---|---|---|---|---|
| desktop | 44,819 | 8,776 | 3,109 | 1,601 |
| mobile | 30,501 | 6,070 | 2,194 | 1,172 |
| tablet | 1,700 | 321 | 113 | 61 |
| **total** | 77,020 | 15,167 | 5,416 | 2,834 |

| Step | Desktop | Mobile | Tablet | Total |
|---|---|---|---|---|
| View to cart | 19.6% | 19.9% | 18.9% | 19.7% |
| Cart to checkout | 35.4% | 36.1% | 35.2% | 35.7% |
| Checkout to purchase | 51.5% | 53.4% | 54.0% | 52.3% |
| **View to purchase** | 3.6% | 3.8% | 3.6% | 3.7% |

### Findings

- The largest drop is from product view to cart: 80.3% of sessions with a product view stop there.
- Next is cart to checkout (64.3% stop), then checkout to purchase (47.7% stop).
- Devices behave similarly (see section 5 for a user-level test).

### What the definition changes

- **Users vs sessions:** 5,657 of 12,545 users who added to cart (45.1%) also began checkout at some point in the period, in any order. In the ordered session funnel the share is 35.7%, where a product view is also required first.
- **Order of steps:** requiring the order lowers checkout sessions from 5,959 to 5,416 (down 543, 9.1%) and purchase sessions from 2,848 to 2,834. The reason has not been investigated.

## 4. Traffic sources

### Data quality: more than one source per user

`traffic_source` is meant to describe how a user was first acquired, so each user should have one value. In this sample, 42,260 of 270,154 users (15.6%) have more than one source / medium pair. The cause is not known; obfuscation is one possibility. Counting per event therefore puts some users in several rows (333,388 user rows in total).

**Rule:** a user gets the source of their first event in the dataset.

### Buyers by first source

| Source / medium | Users | Buyers | Buyer share, counted per event value | Buyer share, one source per user |
|---|---|---|---|---|
| google / organic | 93,041 | 1,428 | 1.19% | **1.53%** |
| (direct) / (none) | 64,109 | 1,011 | 1.39% | **1.58%** |
| &lt;Other&gt; / &lt;Other&gt; | 47,100 | 680 | 0.98% | **1.44%** |
| &lt;Other&gt; / referral | 25,256 | 414 | 1.42% | **1.64%** |
| Own store domain (`shop.googlemerchandisestore…`) / referral | 14,763 | 330 | 2.18% | **2.24%** |
| (data deleted) / (data deleted) | 2,848 | 206 | 3.79% | **7.23%** |
| google / cpc | 14,282 | 218 | 0.98% | **1.53%** |
| &lt;Other&gt; / organic | 8,701 | 129 | 0.96% | **1.48%** |

Rows with fewer than 100 users are left out. The overall buyer share is 1.64%.

- Apart from the store's own domain and deleted values, the large groups are close to each other (1.44% to 1.64%). No statistical test has been run on sources.
- The attribution rule changes the conclusion: counted per event value, `google / cpc` looked weaker than `google / organic` (0.98% vs 1.19%); with one source per user both are 1.53%.
- The store's own domain appears as a referral, which looks like a self-referral tracking problem. **Recommendation:** check the setup and exclude the own domain from referrals.
- `(data deleted)` has a high share, but it cannot be interpreted.

## 5. Do devices differ?

Each user gets the device of their first event. The test is on users because sessions of the same user are not independent. It compares the share of users who ever purchased, not the session funnel in section 3.

| Device | Users | Buyers | Buyer share |
|---|---|---|---|
| desktop | 156,905 | 2,518 | 1.60% |
| mobile | 107,175 | 1,802 | 1.68% |
| tablet | 6,074 | 99 | 1.63% |

- Mobile vs desktop, two-proportion z-test: difference 0.08 percentage points, p = 0.13, 95% confidence interval from -0.02 to 0.18 points.
- All three devices, chi-square test: p = 0.31.

There is not enough evidence that the devices differ. This does not prove they are equal; the interval suggests that any difference between mobile and desktop is small. Code: [`analysis/device_test.py`](analysis/device_test.py).

## 6. Audiences

Each user is placed in one group by the furthest step reached during the whole period ([`sql/12_audiences.sql`](sql/12_audiences.sql)).

| Audience | Events | Users | Share | Possible action |
|---|---|---|---|---|
| Buyers | purchase | 4,419 | 1.6% | Related products; no ads for items already bought |
| Abandoned checkout | begin_checkout, no purchase | 5,296 | 2.0% | Reminder to finish the order |
| Abandoned cart | add_to_cart, no checkout or purchase | 6,888 | 2.5% | Reminder about the items in the cart |
| Viewed, no cart | view_item, none of the above | 44,732 | 16.6% | Ads with viewed or similar products |
| Other visitors | none of the four events | 208,819 | 77.3% | Not targeted |

- All 4,419 buyers have at least one `begin_checkout` event.
- 4,058 of 9,715 users with `begin_checkout` (41.8%) have no `add_to_cart` event. The cause is not known; a cart filled before the dataset period or events that were not recorded are possible explanations.
- In real use the audiences need a time window (for example the last 7 days), a way to reach the user (an ad platform or a contact) and the user's consent.

## Limitations and open questions

- The strict funnel only sees sessions that contain every step. It has 2,834 purchase sessions, while there are 4,466 cleaned orders with an ID. The units differ, and the gap has not been analysed yet.
- In the first-source rule, events with the same timestamp are ordered alphabetically, which is arbitrary; how often this decides the source has not been checked.
- The first event in the dataset is not necessarily the user's first ever visit.
- `first_visit` has 148 more events than users.
- At least 2,676 users have a `page_view` but no `session_start`.
