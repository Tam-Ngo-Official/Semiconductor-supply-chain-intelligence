# Semiconductor Supply Chain Intelligence

**Tools:** Tableau Public · Excel · SQL
**Dashboards:**

1. [Supply Chain Map](https://public.tableau.com/views/SemiconductorSupplyChain-1_SupplyChainMap/SupplychainMap)
2. [AI Chip Market & Prices](https://public.tableau.com/views/SemiconductorSupplyChain-2_AIChipMarketPrice/AiChipMarketPrice)
3. [Capacity & Policy Risk](https://public.tableau.com/views/SemiconductorSupplyChain-3_CapacityandPolicyRisk/Dashboard1)

## The question

Semiconductor stakeholders, procurement, strategy, and investment teams need to have a single view of a supply chain that runs from equipment and EDA software through fabs to chip designers. 

So I built three Tableau dashboard projects, inspired by a Bloomberg terminal, that let stakeholders filter by supply-chain segment and year and see who leads each segment, how the AI chip market is priced, and where manufacturing capacity and policy risk sit.

## The data

The data came from a Kaggle notebook. Unfortunately, I didn't record the name or link and have since lost the original datasets. That means I can't cite or re-verify the source, thus, I don't know how its estimated fields were calculated. Everything here is based on the files as I received them.

The CSVs cover:

- Financials for 40 companies (2010–2026)
- 120 AI chip market records (2020–2026)
- Monthly chip prices (2014–2026)
- Wafer capacity by company, country and process node (2011–2026)
- 34 export control events (2018–2026)
- Monthly performance of the semiconductor (SOXX) and technology (XLK) sectors

This is a portfolio exercise. Several figures, including AI chip shipments, average selling prices (ASPs) and 2026 financials and capacity, are estimates from the source. Every dashboard have been labeled them that way.

## Data Cleaning 

I did not delete any rows or change any values from the source materials. Every field I added is documented and can be reproduced in Excel or SQL

- **Segment rollup:** I grouped 20 detailed segments into six: Foundry/Fab, Memory, IDM, Fabless design, Equipment and EDA/IP, so the stakeholders can filter at the level you actually think in. I also normalized parent companies. For example, Samsung Foundry and Samsung Memory stay separate for capacity but are rolled up for financials.
- **Derived financials:** I calculated year over year revenue growth, R&D intensity, capex intensity, and each company's revenue share within its segment group. As a check, shares add up to 100% in all 102 year and segment group combinations. Eight early startup rows have zero revenue, so their intensity values are blank and they don't appear in the scatter plot for those years.
- **AI chip market:** I added calculations for performance per watt (`fp16_tflops / tdp_watts`), each vendor's share of revenue by year, and a check that shipments times ASP matches the source revenue. The share chart leaves out 2026 because the source total drops, assuming the amount was an estimated forecast. The default view is 2025.
- **Chip prices:** A DRAM chip costs about $2–8, while an H100 costs about $19,000–34,000, so plotting raw prices together doesn't work. Instead, each product is indexed to its first observation (= 100).
- **Fab capacity:** node band added in SQL (Bigquery)

```sql
  CASE WHEN process_node_nm <= 7 THEN 'Leading (<=7nm)'
       WHEN process_node_nm <= 28 THEN 'Mature (8-28nm)'
       ELSE 'Legacy (>28nm)' END AS node_band
```

There are 38 rows with zero capacity, which I kept and flagged (`monthly_wafer_capacity = 0`). I'm assuming they're planned or ramping fabs. TSMC 3nm, for instance, shows 0 in 2022 and 38,445 wafers per month in 2023.

- **Export controls:** I labeled each event by the administrations that it occurred under

```sql
  CASE WHEN is_trump_1_0 = 1 THEN 'Trump 1.0'
       WHEN is_biden = 1 THEN 'Biden'
       WHEN is_trump_2_0 = 1 THEN 'Trump 2.0'
       ELSE 'Other' END AS administration
```

The severity score only controls marker size, since the source doesn't explain how it was scored. Tariff rate for export restrictions was also not charted, because the placeholder values would be misleading.

- **Sector performance:** The daily data is rolled up to month-end closes and indexed to 100.

## Findings

1. **Every segment has a dominant leader.** In 2026 (estimated), TSMC holds 68.7% of foundry revenue, NVIDIA 55.1% of fabless design, Synopsys 56.5% of EDA/IP, Samsung Memory 43.2% of memory. The median operating margin across the 40 companies is 26.7%, but the R&D-vs-margin scatter shows otherwise. EDA leaders spend heavily and earn heavily, while AI startups spend about 50% of revenue on R&D at low or negative margins.
2. **NVIDIA owns the AI chip market but High-bandwith memory (HBM) owns the price growth.** NVIDIA's estimated AI chip revenue share was 78.1% in 2025 (AMD 6.9%, Google 6.6%), down from about 99% in 2021. On efficiency, Google's TPU v7 leads at 5.0 TFLOPS/watt vs. NVIDIA B200's 2.25. Meanwhile, on price, HBM3 the HBM3 stack index climbed to 446 while the H100 index fell to 56.5. Pricing power has moved to memory.
3. **Capacity is still concentrated in Korea and Taiwan, and mostly isn't leading-edge.** In 2025, Korea held 37.6% of wafer capacity, Taiwan 23.4%, the US 19.9% and China 10.1%. The US and China have gained ground since 2020, from 12.1% and 2.8%, while Korea and Taiwan have slipped. Leading-edge capacity, 7nm and below, grew from 6.7% to 18.1% over the same period, but about 76% is still in the 8–28nm range.
4. **Export controls haven't stopped the sector index from rising.** There are 34 events: 26 from the US, seven from China and one from the Netherlands. The CHIPS Act and the October 2022 controls score highest on severity. I show these events on the sector chart for context, not to suggest they caused any particular move.

## Limitations

- The original source is lost, and AI chip revenue, capacity and 2026 figures are estimates. This isn't investment research.
- There's no supplier or customer data, so "competitors" just means companies in the same segment group.
- Materials and packaging and test (OSAT) companies aren't covered, and company location is only recorded by country.
- The severity score has no documented rubric, and my reading of zero capacity is an assumption.