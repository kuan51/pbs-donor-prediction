# Business Problem Statement

Ian Christiansen, Helen He, Phan Chung, Rex Linder

IS 6813-001 Group 4

20 September 2026

## Business Problem

PBS Utah relies on donor support to help fund its programming and community services, but fundraising resources are limited. Historically, the Corporation for Public Broadcasting (CPB) was a private non-profit established by the US Federal government to promote the growth and adoption of non-commercial broadcasting in the country. In January 2026, an executive order that US President Trump signed ceased funding for the corporation. This resulted in a severe shortfall for the PBS affiliates around the country as they received large sums of funding from the CPB. PBS Utah is one of the afflicted affiliates losing on average ~\$230,000 in annual funding. As constituents differ in their likelihood of donating, **PBS Utah needs a systematic way to identify and prioritize high-potential donor prospects**. They have gathered historical data across multiple sources, including **donations, campaign participation, memberships, engagement scores, acquisition scores,** etc. The University of Utah works closely with PBS and consistently identifies donors in the \$ 25,000-plus range. PBS also receives a lot of small individual donations. However, they struggle to identify and court donors in the \$1,200 to \$25,000 range.

## Benefits of the Solution

The objective of this project is to identify those donors in the \$1,200 to \$25,000 range. These individuals have the potential to help cover the immediate shortfall and shore up funding for PBS Utah moving into the future. This empowers PBS by removing potential undue political influence in the form of holding funding hostage and shields it from attempts to censor. PBS seeks a model that accurately predicts who to contact and the trends that drive their donations. This enables the firm to optimize its limited resources on the highest value targets. It will also provide insight into what media content they offer that drives engagement. Through more personalized targeting and increased engagement, PBS will have the tools at its disposal to fulfill its mission to provide the citizens of Utah and its surrounding areas with diverse productions from local community engagement to K-12 educational programming.

## Success Metrics

Stakeholders will judge the project on two levels: whether the model finds the right people, and whether it helps PBS Utah raise more money. For this project a major donor is a household whose total donations in a fiscal year falls in the \$1,200 to \$25,000 range. The model's primary purpose is to expand the number of donors in this range. We will train on earlier fiscal years and test on the most recent fiscal year, which the model will never see during the training.

We will judge it by the ROC-AUC measurement with a target of 0.75 or higher. We will also measure PR-AUC; which matters because major donors are rare and means that measuring accuracy alone can be misleading. Most importantly, we will look at the households ranked highest by the model and ask the following questions: how many of them actually became major donors, how many of the real major donors made the list, and how much better that is than picking the same number of households at random. The model will be considered successful if the model's list of recommended households contains three times as many actual major donors compared to a list of the same size chosen at random. It must also outperform the common and low hanging fruit a fundraiser might already target today. Beating a random selection is a low bar. Outperforming the existing fundraising team will prove the model's business value.

The true business value of the model can only be proven once PBS Utah puts it to use. Using historical campaign records, we will estimate the untapped pool: a list of major donors whose households are not being courted for donations. PBS will then be able to compare the conversion rate of model selected prospects against their existing efforts. The cost per acquisition can be measured and returned as a metric for the marketing team to make informed decisions.

## Analytics Approach

The primary objective of this project is to identify and capture new major donors for PBS Utah that otherwise would not have been approached. PBS Utah has provided a synthetic dataset that is a statistical representation of the real raw data they are collecting. This is the dataset that will be used to build the model.

This is a supervised classification problem. Each household in a given fiscal year is labelled as either a major donor or is not. Feature engineering relies on data available prior to that start of a fiscal year so the model never sees the future it is asked to predict. We will utilize a logistic regression model. It is easy to interpret and explain to the marketing and fundraising teams. From there, a random forest model can capture non-linear relations between donation history, campaign engagement, and the probability of becoming a new major donor. ROC-AUC, PR-AUC, and precision for the highest ranked households in the model to evaluate performance.

As major donors are rare, the model’s cutoff will balance the cost of a false positive (outreach spent on a household that does not translate into a donation) against the cost of a false negative (missing a household who would have donated), in order to maximize expected revenue.

## Scope

This project will deliver a model for PBS Utah to identify households to approach for a major donation. What PBS Utah will receive:

- A ranked list of households most likely to become major donors.

- Reasons for each ranking sized realistically to actions the outreach team can take.

- A report on what the data shows about major donors, how they differ from small donors, and what drives a small donor to become a major donor.

- Recommendations on how to utilize this information in quarterly outreach cycles.

- A dashboard that enables PBS Utah to see the ranked list, filter by a donation level, program interest, how many prospects there are, how many have been contacted, and total funds raised.

## Details

Ian Christensen, Helen He, Phan Chung, and Rex Linder are graduate students in the University of Utah’s Master of Science in Business Analytics program. This project runs from August to December 2026 with results delivered to PBS Utah at the end.

### Major milestones include:

- Sept 20: Delivery of the Business Problem Statement.

- Oct 11: Exploratory Data Analysis. A first look at the data and exploring underlying relationships.

- Nov 8: A working model tested against the most recent fiscal year.

- Dec 2: Final presentation of the model, findings, and recommendations for outreach. Presentation of the dashboard and relevant documentation.
