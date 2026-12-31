# Customer Concentration and Market Risk Analysis

## Executive Summary

This report looks at how much the retailer's sales in different countries depend on a small number of customers. It compares six markets, highlights where sales rely heavily on particular customers, and suggests practical steps the business could take to reduce that dependence.

The Tableau dashboard gives an overview of **19 active markets**. This report takes a closer look at six of them: the Netherlands, Australia, EIRE, the United Kingdom, Germany and France. These markets show different sales sizes and levels of customer concentration. The report is a focused comparison, not a full assessment or ranking of all 19 markets.

The transaction data covers **1 December 2009 to 9 December 2011**. The 2010 figures cover a full calendar year, while the 2011 figures cover only 1 January to 9 December. Differences between the two years should therefore be treated as comparisons of the recorded periods, not as confirmed full-year growth or decline.

### Key Findings

- **Netherlands:** Sales depended very heavily on one customer. That customer accounted for 93.07% of sales linked to identified customers in 2010 and 98.34% in the available 2011 data.
- **Australia:** One customer accounted for 63.92% of identified sales in 2010 and 90.83% in the available 2011 data. Six large invoices made up approximately 82.7% of that customer's recorded 2011 sales.
- **EIRE (the dataset's label for Ireland):** Two customers together accounted for 97.60% of identified sales in 2010 and 98.56% in the available 2011 data.
- **United Kingdom:** The UK was the largest of the six markets and had a more spread-out customer base among customers that could be identified. However, Customer IDs were missing for 13.88% of gross market sales in 2010 and 15.84% in the available 2011 data.
- **Germany and France:** Both markets had lower customer concentration than the Netherlands, Australia and EIRE. More customers with an identifiable Customer ID appeared in the available 2011 records than in 2010, but the periods are not equal in length.

### What These Findings Mean for the Business

A large market is not automatically a low-risk market. A smaller market can be exposed if most of its sales come from one or two customers. If one of those customers buys substantially less or stops buying, the effect on that market could be significant.

The UK shows a different issue. Its sales are spread across many identified customers, but some transactions do not have a Customer ID. This makes it harder to understand how sales are distributed across all customers.

### Recommended Priorities

1. **Netherlands and Australia:** Maintain important customer relationships while looking for ways to attract more customers.
2. **EIRE:** Broaden the customer base so that sales are not so dependent on two customers.
3. **United Kingdom:** Improve the recording of Customer IDs so more sales can be linked to the right customer.
4. **Germany and France:** Continue monitoring sales and customer concentration, and investigate opportunities for further development.

### Overall Assessment

The six markets have different risk profiles. The main message is that the business should look not only at how much each market sells, but also at how many customers generate those sales and how much the business depends on its largest buyers.

These findings describe patterns in historical transaction data. They do not show that a customer will leave, explain why buying patterns changed, or predict future sales.

---

## 1. Purpose and Scope

The purpose of this analysis is to understand how strongly each selected market depends on individual customers. It uses sales records grouped by country and year to identify markets where a large share of sales comes from only a few customers.

The Tableau dashboard reports **19 active markets**. This report examines six selected markets in more detail: the Netherlands, Australia, EIRE, the United Kingdom, Germany and France. They provide a focused comparison of markets with different sales sizes and customer concentration patterns. They are not a random sample, and the findings should not automatically be applied to the other 13 markets.

The analysis uses transaction records from the **Online Retail II** dataset and focuses on **gross positive merchandise sales**. In everyday terms, this is the value of qualifying product sales before subtracting credit notes. Credit notes and non-merchandise transactions are not included in the sales figures or customer concentration calculations in this report.

## 2. Market Comparison

All sales amounts are shown in **British pounds (£)**. The largest-customer and top-five percentages are calculated from sales with a recorded Customer ID. The missing-customer percentage is calculated from all gross market sales.

| Country | Year | Gross market sales (£) | Largest identified customer share | Top five identified customers share | Missing-customer sales share |
|---|---:|---:|---:|---:|---:|
| Netherlands | 2010 | £259,594 | 93.07% | 96.43% | 0.00% |
| Netherlands | 2011 | £275,135 | 98.34% | 99.72% | 0.00% |
| Australia | 2010 | £30,458 | 63.92% | 87.98% | 0.00% |
| Australia | 2011 | £137,138 | 90.83% | 98.75% | 0.00% |
| EIRE | 2010 | £343,368 | 54.80% | 100.00% | 6.51% |
| EIRE | 2011 | £261,474 | 51.77% | 100.00% | 4.86% |
| United Kingdom | 2010 | £8,087,538 | 4.42% | 9.46% | 13.88% |
| United Kingdom | 2011 | £8,039,524 | 3.43% | 11.15% | 15.84% |
| Germany | 2010 | £182,522 | 11.00% | 38.50% | 0.00% |
| Germany | 2011 | £192,291 | 7.35% | 29.17% | 0.00% |
| France | 2010 | £129,362 | 12.71% | 48.29% | 0.77% |
| France | 2011 | £176,045 | 10.16% | 35.06% | 0.39% |

**How to read the table:** The Netherlands' 2011 largest-customer share of 98.34% means that one customer generated 98.34% of the Netherlands' sales that could be linked to an identified customer in the available 2011 data. It does not include sales with a missing Customer ID in that percentage.

EIRE's top-five share is 100.00% because only three customers were identified in each period. When fewer than five customers are identified, the calculation includes all available identified customers.

## 3. Key Findings by Market

### 3.1 Netherlands: Almost All Identified Sales Came from One Customer

Customer 14646 accounted for 93.07% of identified gross merchandise sales in 2010 and 98.34% in the available 2011 data.

The same customer was recorded in both periods. This shows that the market relied heavily on one continuing customer relationship. If that customer bought substantially less or stopped buying, the effect on the market could be significant.

### 3.2 Australia: One Customer Accounted for Most Identified Sales

The largest identified customer's share was 63.92% in 2010 and 90.83% in the available 2011 data.

Customer 12415 accounted for 90.83% of identified sales in the available 2011 period. Six large invoices represented approximately 82.7% of this customer's recorded 2011 sales.

This means that most identified sales in the 2011 records came from one customer, and a large part of that customer's sales came from six invoices. The figures describe the recorded periods; they should not be treated as a like-for-like measure of annual market growth because 2011 is incomplete.

### 3.3 EIRE: Two Customers Accounted for Almost All Identified Sales

EIRE had three identified customers in both reporting periods. The two largest customers together represented:

- 97.60% of identified sales in 2010.
- 98.56% of identified sales in the available 2011 data.

The largest customer was different in the two periods: customer 14156 was the largest in 2010, while customer 14911 was the largest in the available 2011 data.

Gross market sales were approximately £343,368 in 2010 and £261,474 in the available 2011 period. Because the 2011 period is incomplete, this difference should not be described as a full-year decline.

The main concern in EIRE is not one single dominant customer alone. It is that almost all identified sales came from just two customers.

### 3.4 United Kingdom: The Largest Market, with More Spread-Out Identified Sales

The UK was the largest of the six selected markets. Gross market sales were approximately £8,087,538 in 2010 and £8,039,524 in the available 2011 period.

The largest identified customer's share was relatively low:

- 4.42% in 2010.
- 3.43% in the available 2011 data.

This indicates that sales with a recorded Customer ID were spread across many customers rather than being dominated by one buyer.

However, 13.88% of gross market sales in 2010 and 15.84% in the available 2011 period had no Customer ID. These sales are included in the market totals, but they cannot be assigned to individual customers. The true customer picture is therefore less complete than the concentration percentages alone might suggest.

### 3.5 Germany and France: Lower Customer Concentration

Germany's largest identified customer accounted for 11.00% of identified sales in 2010 and 7.35% in the available 2011 data. The number of customers with a recorded Customer ID was 69 in 2010 and 93 in the available 2011 data.

France's largest identified customer accounted for 12.71% of identified sales in 2010 and 10.16% in the available 2011 data. The number of customers with a recorded Customer ID was 45 in 2010 and 84 in the available 2011 data.

Both markets had lower customer concentration than the Netherlands, Australia and EIRE. The higher customer counts in the available 2011 data are observations from the records, not proof of full-year customer-base growth, because the 2011 period is shorter.

## 4. Business Recommendations

The recommendations below respond to the patterns found in the transaction data. They are actions the business could consider; the dataset alone cannot show which action will produce the best commercial result.

### 4.1 Netherlands and Australia: Protect Important Customers and Find More Buyers

A very large share of identified sales in these markets came from one customer.

The business could:

- Keep regular contact with the largest customers and understand whether their buying needs have changed.
- Monitor how often they order, how much they buy and whether their order sizes are changing.
- Look for other potential customers so that the market does not depend so heavily on one buyer.
- Review the large invoices in Australia to understand whether they reflect regular demand or a small number of exceptional orders.

The aim is not to reduce sales from important customers. It is to keep those relationships healthy while building other sources of sales.

### 4.2 EIRE: Reduce Dependence on Two Customers

Almost all identified sales in EIRE came from two customers. The business could look for additional buyers and track whether new customers make repeat purchases.

It should also monitor the share of sales generated by the two largest customers. This would help show whether the market is becoming less dependent on them over time.

### 4.3 United Kingdom: Improve Customer ID Recording

A meaningful share of UK sales had no Customer ID. The business should review where and why customer details are missing and improve the process for recording them when an order is placed.

A useful measure to monitor is the **percentage of gross market sales with no Customer ID**. If this percentage falls, more sales can be included in customer-level analysis. The business should still follow its data-protection requirements when collecting and storing customer information.

### 4.4 Germany and France: Continue Monitoring the Markets

Germany and France had lower customer concentration in the periods analysed. The business could continue monitoring sales and customer concentration while investigating customer repeat purchases and product demand.

The recorded customer counts are a reason to explore these markets further, but they are not enough on their own to prove that the customer base grew. Any decision to invest more in these markets should be supported by additional information, such as repeat orders, sales by product and customer retention.

## 5. Overall Conclusion

The analysis shows that the six selected markets have different levels of dependence on their largest customers. The Netherlands and Australia were especially dependent on one customer. EIRE relied heavily on two customers. The UK, Germany and France had more spread-out sales among customers with recorded Customer IDs, although missing Customer IDs make the UK analysis less complete.

The main business lesson is simple: sales totals do not tell the whole story. A market may generate substantial sales but still be exposed if most of those sales come from one or two customers. Businesses should therefore monitor both how much each market sells and how dependent those sales are on particular customers.

## 6. Analytical Limitations

The findings should be read with the following limits in mind:

- **2011 covers only part of the year:** The dataset ends on 9 December 2011. The 2010 figures cover a full calendar year, but the 2011 figures cover only 1 January to 9 December. The two periods are not equal in length, so differences in total sales or customer counts should not be described as confirmed full-year growth or decline.
- **Only six of the 19 markets are analysed:** The Tableau dashboard shows 19 active markets, but this report examines six selected markets. The findings do not describe the other 13 markets.
- **Some transactions have no Customer ID:** These sales are included in gross market sales but cannot be linked to an individual customer. Customer concentration percentages therefore describe only sales with a recorded Customer ID.
- **Customer IDs are anonymized:** The IDs distinguish customers in the dataset, but they do not reveal what type of businesses those customers are or provide other business details.
- **The data does not explain why buying patterns changed:** The transactions show what was purchased and recorded, but not why a customer bought more or less.
- **Country is based on the transaction record:** The country field does not necessarily identify the customer's registered headquarters.
- **Sales are not profit:** The sales figures do not subtract operating costs and should not be treated as profit. This report also excludes credit notes from its gross positive merchandise sales measure.
- **Concentration does not predict customer loss:** A high percentage shows dependence on a customer. It does not calculate the chance that the customer will leave or stop buying.

---

# Technical Appendix

*This section provides the implementation details for readers who want to understand or reproduce the calculations. The main report above can be read without this technical background.*

## A.1 Data Source and Processing Flow

The analysis uses the **Online Retail II** transaction dataset. The project processes the source workbook and prepares the data for analysis using the following flow:

1. **Source data:** The original Online Retail II Excel workbook contains transaction records across two worksheets.
2. **Ingestion:** Python and pandas read the worksheets and combine the records.
3. **Raw storage:** The ingested records are loaded into the DuckDB table `retail_raw`. The raw layer preserves source records before business-level filtering.
4. **Transformation:** dbt models transform the raw records into structured transaction data.
5. **Analysis-ready table:** The country-level analysis reads from `main.fct_retail_transactions`.
6. **Business analysis:** SQL queries aggregate the prepared transaction data into country and customer metrics used in this report.

This separation is important: the raw layer preserves the source data, while downstream models apply documented business rules for analysis.

## A.2 Transaction Filters

The customer concentration analysis uses the following conditions from `analytics/11_customer_concentration_by_country_year.sql`:

```sql
WHERE line_category = 'merchandise_candidate'
  AND transaction_type = 'positive_sale'
  AND quantity > 0
```

In plain language, the analysis includes positive-quantity merchandise sales. It excludes credit notes and transactions that are not treated as merchandise. Transactions without a Customer ID remain part of total market sales, but they cannot be assigned to an individual customer.

## A.3 Metric Definitions and Calculations

The report uses two different sales totals. Keeping them separate is essential because the customer concentration percentages and missing-customer percentage answer different questions.

| Metric | Calculation | What it tells the reader |
|---|---|---|
| Gross market sales | Sum of qualifying positive merchandise sales for the country and year, including records with and without a Customer ID. | The total value of qualifying sales recorded for the market. |
| Identified gross sales | Sum of qualifying positive merchandise sales where `customer_id` is not null. | The part of the market's sales that can be linked to a customer. |
| Largest identified customer share | Largest customer's qualifying sales divided by identified gross sales, multiplied by 100. | How much identified sales depend on the biggest customer. |
| Top five identified customers share | Combined qualifying sales of the five largest identified customers divided by identified gross sales, multiplied by 100. | How much identified sales depend on the five biggest customers. If fewer than five customers are identified, all available identified customers are included. |
| Missing-customer sales share | Qualifying sales with a null `customer_id` divided by gross market sales, multiplied by 100. | How much of the market's sales cannot be linked to an identified customer. |

The largest-customer and top-five shares use **identified gross sales** as the denominator. The missing-customer sales share uses **total gross market sales** as the denominator. The percentages should not be compared as though they use the same base.

## A.4 SQL Implementation and Lineage

The report relies primarily on two SQL analyses, which calculate different measures:

| SQL file | Calculation | Role in this report |
|---|---|---|
| `analytics/11_customer_concentration_by_country_year.sql` | Gross positive merchandise sales, identified customer sales, largest-customer share, top-five share and missing-customer sales share by country and year. | Main source for the market comparison and customer concentration findings. |
| `analytics/04_country_revenue.sql` | Merchandise revenue by country using both `positive_sale` and `credit_note` transaction types. | A separate net merchandise revenue view. Its results are not substituted for gross market sales in this report. |

**Important distinction:** SQL 04 includes credit notes, while SQL 11 excludes them for the customer concentration analysis. As a result, the two queries produce different sales measures. The values in the market comparison table are gross positive merchandise sales, not the net merchandise revenue calculated by SQL 04.

## A.5 Interpretation and Validation Notes

The following checks are important when reviewing or updating this report:

- Compare the market comparison figures with the output of SQL 11, using the same country, year and transaction filters.
- Confirm that largest-customer and top-five percentages use identified gross sales as their denominator.
- Confirm that missing-customer sales share uses total gross market sales as its denominator.
- Do not replace the comparison table's gross market sales with the net merchandise revenue from SQL 04.
- Treat 2011 as a partial reporting period ending on 9 December 2011.
- Interpret customer concentration as a measure of sales dependence, not as a prediction that a customer will leave.

The six markets shown in this report all have identified customer sales in the reviewed analysis. If the analysis is later expanded to all 19 markets, the SQL should also be checked to ensure that country-year groups with sales but no identified customers are retained in the output and clearly reported.

## A.6 Further Analysis That Could Strengthen the Business View

The current analysis measures how concentrated recorded sales are. Further work could help explain whether the observed patterns are temporary or persistent. Useful follow-up analyses include:

- **Repeat purchasing:** Check whether major customers place orders regularly or whether their sales come from isolated purchases.
- **Customer retention:** Measure how many customers continue purchasing from one period to the next, using comparable time windows.
- **Invoice dependence:** Track how much sales value comes from a small number of large invoices, especially in Australia.
- **Product mix:** Identify which products account for the largest share of sales to major customers.
- **Time trends:** Compare customer concentration over consistent monthly or quarterly periods rather than comparing a full year with a partial year.

These are proposed extensions, not results claimed by the current report.