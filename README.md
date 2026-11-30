# GA4 funnel analysis (BigQuery)

Analysis of the public, obfuscated GA4 sample of an e-commerce site: data quality checks and a purchase funnel.

**Status: work in progress.**

## Data

- Table: `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
- Period: 1 November 2020 to 31 January 2021
- The data is obfuscated and has limited internal consistency, so the numbers do not describe the real store.
- A user is a `user_pseudo_id` (roughly a browser or device), not necessarily a person.

## How to run

Open the BigQuery sandbox and run the files in [`sql/`](sql/) one by one.

## 1. Events overview

17 event types. Users who triggered each funnel event at least once during the period:

| Event | Users | Compared with the row above |
|---|---|---|
| view_item | 61,252 | |
| add_to_cart | 12,545 | 20.5% |
| begin_checkout | 9,715 | 77.4% |
| purchase | 4,419 | 45.5% |

These are independent counts per event, not a funnel: the query does not check that they are the same users, the same visit or the right order.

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
- Devices behave similarly. No statistical test has been run yet.

### What the definition changes

- **Users vs sessions:** cart to checkout is 77.4% when counting users over three months and 35.7% within one ordered session. The two answer different questions: whether people ever continue, and whether they do it in a single visit.
- **Order of steps:** requiring the order lowers checkout sessions from 5,959 to 5,416 (down 543, 9.1%) and purchase sessions from 2,848 to 2,834. The reason has not been investigated.

## Limitations and open questions

- The strict funnel only sees sessions that contain every step. It has 2,834 purchase sessions, while there are 4,466 cleaned orders with an ID. The units differ, and the gap has not been analysed yet.
- `first_visit` has 148 more events than users.
- At least 2,676 users have a `page_view` but no `session_start`.

## Next steps

Traffic sources, a statistical test of device differences (with effect size), audiences such as "began checkout, did not purchase", and a dashboard with recommendations.
