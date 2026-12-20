 Problem Statement
Management needed clear visibility into IT support ticket performance and Service Level Agreement (SLA) compliance across multiple operational sites (`KND01`, `LTB01`, `MWP01`). Specifically, they wanted to answer:
- Are we meeting our SLA compliance targets month over month (October vs. November 2026)?
- How many tickets are being resolved, how long do they take on average, and how many are breaching SLA?
- Which sites are driving performance, and how reliable is the underlying ticket data?

 Task & Approach
To turn raw ticket logs into an executive-ready report, I:
1. Prepared & Validated Data (SQL): Extracted and cleaned synthetic ticket records, separating valid tickets (`20`) from records with data quality issues (`6`) so reporting stays accurate.
2. Modeled Data (Power BI): Built a clean relational model connecting the `Cleaned` fact table with `tblSLA_Targets` and `tblSites`.
3. Engineered Metrics (DAX): Created reusable measures for `SLA Compliance %`, `October compliance`, `November compliance`, `SLA breached`, `SLA TARGET %`, and resolution hours.
4. Designed the Dashboard: Built an interactive executive summary featuring KPI cards, a monthly compliance vs. target chart, and a site-level slicer (`Site_Code`) for quick filtering.
