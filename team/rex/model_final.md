# From Giving Trends to a Contact List


- [Summary](#summary)
- [Part 1. The trends and the data](#part-1-the-trends-and-the-data)
  - [The business question](#the-business-question)
  - [Who gives, and how rare the band
    is](#who-gives-and-how-rare-the-band-is)
  - [Where band givers come from](#where-band-givers-come-from)
  - [Crossers and the officer trial](#crossers-and-the-officer-trial)
- [Part 2. The two models](#part-2-the-two-models)
  - [Model 1: who will reach the band next
    year](#model-1-who-will-reach-the-band-next-year)
  - [Model 2: what officer contact
    adds](#model-2-what-officer-contact-adds)
  - [The two models together: the FY2027
    list](#the-two-models-together-the-fy2027-list)
  - [Giving levels for each prospect](#giving-levels-for-each-prospect)
- [Part 3. Business value and
  conclusion](#part-3-business-value-and-conclusion)
  - [Business value](#business-value)
  - [Limits and the next trial](#limits-and-the-next-trial)
  - [Recommendations and conclusion](#recommendations-and-conclusion)
- [Appendix](#appendix)
  - [A. Concepts glossary](#a-concepts-glossary)
  - [B. Methods at a glance](#b-methods-at-a-glance)
  - [C. Reproducibility](#c-reproducibility)
  - [D. Claude Code use note](#d-claude-code-use-note)

*Two models and their business value for PBS Utah’s \$1,200 to \$25,000
donors, shown on synthetic data. This is the GitHub Markdown copy of
`model_final.qmd`, with the code left out.*

# Summary

<div id="exec-summary">

**The method is useful for one decision, which people get next year’s
limited officer contacts and in what order, and its value in these
synthetic data is partial and provisional.**

The data are synthetic and the trial tables were invented for teaching,
so every figure must be re-estimated on PBS Utah’s own records before
anyone acts on it.

PBS Utah wants more band givers, people whose yearly giving is in the
band of \$1,200 to \$25,000. Model 1 gives each person who gave under
\$1,200 a base chance of reaching the band next year with no contact.
Model 2 compares contacted nominees with nominees a random draw held out
of contact, a [randomized holdout](#concept-randomized-holdout).
Together the two models give each person a [gain](#concept-uplift), the
chance that contact is expected to add on the condition given below, and
the FY2027 list is ranked by it.

<div id="fig-summary">

<img src="model_final_figures/fig-summary-1.png"
data-fig-alt="Three small charts stacked. Top: three bars, two long and one a sliver. Middle: four rows of paired points, with the widest distance between the points in the second row. Bottom: two bars that stop far short of the right edge, each with a shorter grey bar under it."
alt="Three small charts stacked. Top: three bars, two long and one a sliver. Middle: four rows of paired points, with the widest distance between the points in the second row. Bottom: two bars that stop far short of the right edge, each with a shorter grey bar under it." />

Figure 1: The three results of this document in one figure. The counts
in the top two panels have no range. The gaps in the middle panel have
ranges, which the Model 2 section draws, and the ranges of the two lower
rows include zero. Synthetic data. The officer trial was invented for
teaching. What contact adds assumes the trial’s gap is crossing added,
not crossing moved.

</div>

- **The list beats simple chance many times over, and so does a rule a
  fundraiser can run by hand.** In 15 test years, the model’s top 149
  names a year found 272 of the 438 crossers, people who gave under
  \$1,200 and reached the band the next year, and the rule’s found 260.
  A random list would have found about 3. That is 88 and 84 times a
  random list. The model’s edge over the rule is small, 12 more crossers
  in 15 years. Its job is the base chance
  (<a href="#fig-hits-curve" class="quarto-xref">Figure 19</a>).
- **Contacted nominees reached the band more often than held-out
  nominees, and the gap was largest for nominees who gave \$600 to
  \$1,199.** Among all nominees, 85 of 1,128 contacted nominees reached
  the band, against 8 of 372 held out, a gap of 5.4 points. At \$600 to
  \$1,199 it was 56 of 198 against 5 of 57, a gap of 19.5 points. Under
  \$250 it was 5 of 550 against 0 of 177, a gap of 0.9 points. The
  ranges of the gaps under \$600 include zero. As one number, the odds
  of reaching the band were about 4.12 times as high, with a range of
  1.92 to 8.81. These results rest on only 8 held-out band givers. The
  gap is what contact adds only if it is crossing added and not crossing
  moved. Crossing added means contact made more people reach the band.
  Crossing moved means about the same number reached it, and contact
  changed who they were. If it is crossing moved, the figures below for
  what contact adds do not apply. The data dictionary’s note on how the
  synthetic trial was built puts the first reading in doubt
  (<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a>,
  <a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
- **If the trial’s gap is crossing added, contacting the top 149 names
  is expected to add about 34 band givers next year, with a range of 13
  to 58.** Wider lists are expected to add more, at more contacts for
  each (<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>,
  <a href="#fig-contact-buys" class="quarto-xref">Figure 36</a>).
- **On the same condition, one year of that is expected to add about
  \$48,800 counting all credit and \$14,400 in own money, against no
  contact at all and before any cost.** With next year’s totals capped
  at \$2,500, that is 21% and 6% of the \$230,000 yearly shortfall. The
  ranges, which cover the odds ratio alone, are 8% to 36% and 2% to 11%.
  The same 149 contacts at the trial’s average effect would add about
  \$11,500 counting all credit and \$3,400 in own money. So part of the
  figure is what contacts bring wherever they go. Most band givers reach
  the band through a credit, so read neither figure as new money. The
  list helps and does not close the shortfall
  (<a href="#fig-value-shortfall" class="quarto-xref">Figure 35</a>).
- **A level layer gives each person a chance of \$2,000 or more, and
  only small chances and list totals at \$5,000 and \$10,000 or more**
  (<a href="#fig-level-totals" class="quarto-xref">Figure 33</a>).

What to do first:

1.  Check PBS Utah’s own records for randomly held-out nominees and
    re-estimate both models on them. If none exist, start a holdout.
    Holding out more nominees each round would narrow the ranges faster,
    at a cost in contacts not made that the station must weigh.
2.  Settle whether a credit that follows a contact is money PBS Utah
    would not otherwise have received, what a contact costs, and how
    many contacts officers can make.
3.  Start with the fundraiser’s hand rule on PBS Utah’s own records,
    which needs no model. Then rebuild the list on those records, add
    the gain ranking once it is re-estimated, and work it from the top.
    Once those records show the same pattern, stop contacts where the
    gain is almost nil, as it is under \$250 in these data.

</div>

> [!IMPORTANT]
>
> ### How sure are we
>
> <div id="exec-summary-sure">
>
> - **Measured.** Computed in this data and confirmed by R: 85 of 1,128
>   contacted nominees and 8 of 372 held-out nominees reached the band,
>   with the largest gap at \$600 to \$1,199. The model’s top 149 lists
>   found 12 more crossers than the rule’s in 15 test years, and both
>   beat a random list many times over.
> - **Inferred.** Reasoned from measured results: the direction is
>   firmer than the size, so if the gap is crossing added, contacts add
>   most near the band and least far from it. Every figure for FY2027 is
>   a projection and not a count seen. The value must be earned again
>   each year. The list is not shown to find prospects officers missed.
> - **Assumed.** Taken without evidence here: that a credit that follows
>   a contact is money PBS Utah would not otherwise have received, and
>   that the trial’s odds ratio carries over to people never nominated.
>   That the gap between contacted and held-out nominees is crossing
>   added, and not crossing moved from one group to the other.
>
> </div>

# Part 1. The trends and the data

This part shows what the giving record looks like before any model. Each
figure is one fact the models rest on. The officer trial comes last,
because it changes how the recent years must be read.

## The business question

**The document asks which people PBS Utah should contact next to win
more donors who give \$1,200 to \$25,000 a year.**

**The funding loss is why the choice matters.** Executive Order 14290,
signed on May 1, 2025, directed the Corporation for Public Broadcasting
(CPB) to stop funding PBS and NPR. PBS Utah loses about \$230,000 a year
in funding, the yearly shortfall in the business problem statement. Its
fundraising resources are limited.

<div id="fig-givers-2026">

<img src="model_final_figures/fig-givers-2026-1.png"
data-fig-alt="Horizontal bar chart of FY2026 givers by giving level, five bars, each labelled with its count and share. The bar for the lowest level, $1 to $249, is very long. The bar for the band, the only blue one, is barely visible, and the bar for above $25,000 cannot be seen at all."
alt="Horizontal bar chart of FY2026 givers by giving level, five bars, each labelled with its count and share. The bar for the lowest level, $1 to $249, is very long. The bar for the band, the only blue one, is barely visible, and the bar for above $25,000 cannot be seen at all." />

Figure 2: FY2026 givers by giving level. The band givers include
nominees an officer contacted in the invented trial. The counts have no
range. Synthetic data. The officer trial was invented for teaching.

</div>

**The people PBS Utah struggles to reach give between \$1,200 and
\$25,000 a year.** PBS Utah receives many small gifts, and the
University of Utah finds donors above \$25,000. The station struggles to
find and court the people in between. A band giver is a person whose
total in one fiscal year (FY) is in that band. In FY2026, 127 of 38,350
givers were band givers, which is 0.33%
(<a href="#fig-givers-2026" class="quarto-xref">Figure 2</a>).

**PBS’s own slide on success calls this a rare event.** The slide says
99% of donors will not be major donors. In these data, 99.7% of FY2026
givers were outside the band. Most gave little: 35,139 people, 92% of
givers, gave \$1 to \$249. Only 482 gave \$600 to \$1,199, the level
just under the band.

**Model 1 asks who is likely to reach the band next year with no
contact, and Model 2 asks what a gift officer’s contact adds.** Model 1
gives each person who gave under \$1,200 a base chance. Model 2 uses a
randomized trial to turn each base chance into a gain, the added chance
that contact brings if the trial’s gap is crossing added
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
Sorting by gain gives the FY2027 list, and a level layer adds each
person’s chance of each giving level.

**The document is judged by the business problem statement and by PBS’s
own slide.** The business problem statement set three tests. The first
is a receiver operating characteristic area under the curve
([ROC-AUC](#concept-roc-auc)) of 0.75 or higher, a score of how well a
ranking puts the people who cross above everyone else. The second is a
top list with three times as many band givers as a random list of the
same size. The third is doing better than what a fundraiser would
already do. That is the harder test. The slide asks for a table of the
most promising prospects and the giving level each could reach, such as
\$1,000 and up, \$5,000 and up and \$10,000 and up. It also asks for a
model that picks out the rare event and beats simple chance.

**The data are synthetic, so the document shows a method, and every
figure needs re-estimating on PBS Utah’s own records before anyone acts
on it.** The trial behind Model 2 was invented for teaching. From FY2022
the data include an invented officer trial. Each year officers nominate
people, and a random draw decides who is contacted and who is held out.
The data dictionary says the invented trial moves crossing toward
contacted nominees, and
<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a> shows
what that does to the results. The last section of this part describes
the trial. Until that section, “with no contact” means people no officer
contacted that year. In a rate or an expected count with no contact,
each nominee the draw held out counts as 125/31 people, so that the
held-out nominees stand for all nominees. A plain count of people does
not use that weight.

**The document has three parts.**

- Part 1, the trends and the data, shows the giving record and the
  officer trial before any model.
- Part 2, the two models, builds Model 1 and Model 2 and puts them
  together as the FY2027 list and the giving levels.
- Part 3, business value and conclusion, says what the list is worth,
  what limits it, and what PBS Utah should do first.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: in FY2026,
>   127 of 38,350 givers were in the band, 0.33%. Of the rest, 35,139
>   gave \$1 to \$249, 2,600 gave \$250 to \$599, 482 gave \$600 to
>   \$1,199 and 2 gave more than \$25,000.
> - **Inferred.** Reasoned from measured results: none.
> - **Assumed.** Taken without evidence here: the funding loss, the band
>   as the hard part to reach, and the tests and slide as PBS Utah’s
>   standards for success. They come from the project’s own documents,
>   and the data can’t test them. The project also reads the slide’s
>   major donor level as the band, and its table of prospects as the
>   ranked list with the level layer.

## Who gives, and how rare the band is

**The number of givers has more than doubled since FY2016, the band
stays a small group, and since FY2021 a band year is mostly a
soft-credit year.**

**The unit is a person in a fiscal year, and a year’s total is what the
person paid plus the soft credits recorded to them.** A fiscal year runs
July to June, so FY2026 is July 2025 to June 2026. The unit is not a
household. The earlier data exploration found that couples gave about
like strangers, so it chose the person.

**Two recording systems feed the table, and each gift is counted once,
on the person.** The legacy system, the old donor database, records
gifts through FY2020. Unite, the current system, records them from
FY2021. Yearly totals continue across the switch. Payment counts don’t,
so the models use totals and history counts, never payment counts or a
monthly-giver flag. A hard credit is what an organization gives. A soft
credit is that same gift, credited to the person who brought the
organization to PBS, and soft credits exist only from FY2021. The models
use the soft credit and never the organization’s hard credit. The two
organization payers are a donor-advised fund (DAF) sponsor and other
sponsors. The code drops their payments and keeps each credit on the
person. On date and amount, the organization payments and the soft
credits match one to one. This document counts a soft credit toward the
\$1,200 level, and PBS Utah should confirm that it counts credits the
same way.

### Givers and dollars by year

<div id="fig-givers-dollars">

<img src="model_final_figures/fig-givers-dollars-1.png"
data-fig-alt="Two column charts by fiscal year, FY1999 to FY2026, with a dashed line between FY2020 and FY2021. Top: the number of givers dips in the early years, then rises, with a step in the last year. Seven columns carry their count, written upward inside the column. Bottom: dollars rise the same way, and from FY2021 each column has a thin light top slice of soft credit, with a note on FY2026 at the upper left."
alt="Two column charts by fiscal year, FY1999 to FY2026, with a dashed line between FY2020 and FY2021. Top: the number of givers dips in the early years, then rises, with a step in the last year. Seven columns carry their count, written upward inside the column. Bottom: dollars rise the same way, and from FY2021 each column has a thin light top slice of soft credit, with a note on FY2026 at the upper left." />

Figure 3: Givers and dollars by fiscal year across the two recording
systems. The data give no cause for the FY2026 step. The counts and
dollars have no range. Synthetic data.

</div>

**The number of givers carries on across the change of system.** In
FY2020, the last legacy year, 28,069 people gave. In FY2021, the first
Unite year, 30,961 gave
(<a href="#fig-givers-dollars" class="quarto-xref">Figure 3</a>).
Payment counts don’t carry across the switch, which is why the models
use yearly totals and history counts. Over the long run, givers went
from 17,280 in FY1999 down to 13,713 in FY2010. They then went from
16,327 in FY2016 to 38,350 in FY2026, more than double.

**FY2026 is a step up, and the data give no cause.** Givers went from
32,972 in FY2025 to 38,350 in FY2026, and dollars reached \$4.2 million
counting all credit. The project’s exploration found the same step in
every month of the year, which looks like a setting of the synthetic
data.

**Soft credits are a thin slice of all dollars.** Of FY2026’s \$4.2
million, \$3.7 million was the givers’ own money and 10.7% was soft
credit.

### Band givers by year

<div id="fig-band-by-year">

<img src="model_final_figures/fig-band-by-year-1.png"
data-fig-alt="Thirteen columns of uneven height, one for each fiscal year from FY2014 to FY2026, each with its count and, under it, its share of that year&#39;s givers. The tallest column is in the middle of the run, and a dashed line marks the change of recording system."
alt="Thirteen columns of uneven height, one for each fiscal year from FY2014 to FY2026, each with its count and, under it, its share of that year&#39;s givers. The tallest column is in the middle of the run, and a dashed line marks the change of recording system." />

Figure 4: Band givers by fiscal year. From FY2023 the counts include
nominees an officer contacted in the invented trial. The counts have no
range. Synthetic data. The officer trial was invented for teaching.

</div>

**The band is small in every year.** Success is giving \$1,200 to
\$25,000 in the next fiscal year, and it is rare. Since FY2014 the band
has had 74 to 139 people a year, 0.25% to 0.63% of that year’s givers
(<a href="#fig-band-by-year" class="quarto-xref">Figure 4</a>). In
FY2026 it had 127 people, 0.33% of givers.

### Soft credits in the band

<div id="fig-band-credit">

<img src="model_final_figures/fig-band-credit-1.png"
data-fig-alt="Left: stacked columns of band givers by year that are all one colour to FY2020 and almost all the lighter colour from FY2021, with a count above each column from FY2021 and a bracket over the last six years. Right: one column of FY2026 dollars, a large light segment of soft credit on top of a smaller dark segment of own money, each labelled in dollars and as a share."
alt="Left: stacked columns of band givers by year that are all one colour to FY2020 and almost all the lighter colour from FY2021, with a count above each column from FY2021 and a bracket over the last six years. Right: one column of FY2026 dollars, a large light segment of soft credit on top of a smaller dark segment of own money, each labelled in dollars and as a share." />

Figure 5: How band givers reach the band. Before FY2021 the data have no
soft credits, so the change at the dashed line is a change in what was
recorded. From FY2023 the counts include nominees an officer contacted
in the invented trial. The counts and dollars have no range. Synthetic
data. The officer trial was invented for teaching.

</div>

**Most band givers reach the band through a credit.** In FY2026, 120 of
the 127 band givers would have been under \$1,200 on their own payments
alone (<a href="#fig-band-credit" class="quarto-xref">Figure 5</a>).
Soft credits were 79.2% of the band’s \$268,160, and the people’s own
money was \$55,905. So an added band giver is not the same as added own
money. Every dollar figure in this document gives the all-credit figure
first and own money beside it, and calls neither one new money. Whether
PBS Utah counts a credit toward \$1,200 is for PBS Utah to confirm.

**The make-up of the outcome changed in FY2021.** Before it, a band
giver reached \$1,200 on own payments, because the legacy system records
no soft credits. Since then almost every band giver reaches it through a
credit: 572 of 625 band-giver years from FY2021 to FY2026. The change is
in what was recorded, so it can’t be read as a change in donors.

### Yearly totals on fixed amounts

<div id="fig-totals-comb">

<img src="model_final_figures/fig-totals-comb-1.png"
data-fig-alt="A comb of thin stems on two log axes, each stem with a dot at its top. The tallest stems are at the low amounts. A shaded band marks $1,200 to $25,000, and inside it a few clear stems stand at round amounts. Eight stems are labelled with their amount."
alt="A comb of thin stems on two log axes, each stem with a dot at its top. The tallest stems are at the low amounts. A shaded band marks $1,200 to $25,000, and inside it a few clear stems stand at round amounts. Eight stems are labelled with their amount." />

Figure 6: Every yearly total in the file and how many person-years have
it. Real donors probably do not give on a fixed menu, which is inferred.
The counts have no range. Synthetic data.

</div>

**Yearly totals pile up on a few fixed amounts.** The 572,487
person-years in the file take only 395 different yearly totals, and
18.1% of them are exactly \$60
(<a href="#fig-totals-comb" class="quarto-xref">Figure 6</a>). So people
in the same giving level often gave exactly the same total. The
fundraiser’s rule in Part 2 sorts last by this year’s total, so that key
orders few people, and every score in this document needs a rule for
ties. The level layer uses \$2,000, \$5,000 and \$10,000 because the
totals pile up there. Real donors probably don’t give on a fixed menu,
so ranking scores on real records will probably be lower. That is
inferred.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: givers went
>   from 16,327 in FY2016 to 38,350 in FY2026. The band had 74 to 139
>   people a year from FY2014 on. In FY2026, 120 of 127 band givers
>   reached the band only through a soft credit, and soft credits were
>   79.2% of the band’s dollars. On date and amount, the organization
>   payments and the soft credits match one to one.
> - **Inferred.** Reasoned from measured results: the FY2026 step looks
>   like a setting of the synthetic data. Ranking scores on real records
>   will probably be lower than here, because real totals are probably
>   not on a fixed menu.
> - **Assumed.** Taken without evidence here: that these tables resemble
>   PBS Utah’s real systems. That a soft credit is the same money as the
>   organization’s hard credit, and that PBS Utah counts it toward its
>   \$1,200 level. That the person, not the household, is the right
>   unit, which is the earlier exploration’s finding.

## Where band givers come from

**Giving level is the doorway to the band: since FY2022 about half of
band givers gave under \$1,200 the year before, and most of those came
from the level just below.**

**The pool is every person-year under \$1,200, and a crosser is a pool
row whose person is in the band the next year.** The working table has
one row per person per starting year, with next year’s total attached. A
row needs a known next year, so FY2025 is the last starting year. The
pool is who the models can rank. A row with no officer contact that year
is untreated.

> [!TIP]
>
> ### For analysts: pool rows and crossers by outcome year
>
> The first row pools the outcome years before the trial. Each later row
> is one trial year, with the held-out crossers and the crossers no
> officer nominated counted apart.
>
> | outcome_years | rows | crossers | untreated_crossers | heldout_rows | heldout_crossers | not_selected_crossers |
> |:---|---:|---:|---:|---:|---:|---:|
> | FY2001 to FY2022 | 384,559 | 563 | 563 | 0 | 0 | 563 |
> | FY2023 | 31,198 | 53 | 20 | 248 | 5 | 15 |
> | FY2024 | 33,208 | 37 | 10 | 248 | 4 | 6 |
> | FY2025 | 32,784 | 42 | 8 | 248 | 4 | 4 |
> | FY2026 | 32,886 | 78 | 24 | 248 | 9 | 15 |
>
> Pool rows and crossers by outcome year

**Some people and fields are left out on purpose.**

- **People already in the band.** Model 1 ranks people under \$1,200.
- **Lapsed people.** They gave in an earlier year but nothing the year
  before. A year with no gift has no row. The last subsection of this
  section shows how rarely they reach the band.
- **Snapshot fields.** The constituent file has one value per person as
  of the end of FY2026, such as donor class. These fields restate the
  answer. That is leakage: a field built from the thing being predicted.
  The code never reads that file.
- **Same-year fields.** Campaign lists and responses, Passport viewing
  and the year’s officer selection follow that year’s giving. Inputs
  stop at the starting year. A soft credit in the outcome year is part
  of the outcome, never an input.

### The year before a band year

> [!TIP]
>
> ### For analysts: next year’s band givers by this year’s status, and band givers with a first gift
>
> These tables count starting years FY2021 to FY2025 and include
> contacted people, so their rates are on a different basis from the
> figures here.
>
> | status         | person_years | band_next_year | rate_pct |
> |:---------------|-------------:|---------------:|---------:|
> | \$1,200-25,000 |          498 |            214 |   42.972 |
> | \$600-1,199    |        1,327 |            167 |   12.585 |
> | \$250-599      |        8,778 |             63 |    0.718 |
> | \$1-249        |      150,814 |             35 |    0.023 |
> | Lapsed         |      470,190 |             24 |    0.005 |
> | above \$25,000 |            5 |              1 |   20.000 |
>
> Next year’s band givers by this year’s status, starting years FY2021
> to FY2025
>
> | fiscal_year | band_givers | first_gift_that_year |
> |:------------|------------:|---------------------:|
> | 2022        |         102 |                    2 |
> | 2023        |         114 |                    3 |
> | 2024        |          82 |                    0 |
> | 2025        |          84 |                    0 |
> | 2026        |         127 |                    0 |
>
> Band givers by outcome year, and those whose first gift came that year

<div id="fig-band-origin">

<img src="model_final_figures/fig-band-origin-1.png"
data-fig-alt="Left: twelve stacked columns of band givers by year, FY2015 to FY2026, split by what each person gave the year before, with counts inside the last column. Right: one pooled column for FY2022 to FY2026 with a note above it. In the recent years the grey bottom segment and the blue middle segments are about the same height."
alt="Left: twelve stacked columns of band givers by year, FY2015 to FY2026, split by what each person gave the year before, with counts inside the last column. Right: one pooled column for FY2022 to FY2026 with a note above it. In the recent years the grey bottom segment and the blue middle segments are about the same height." />

Figure 7: Where each year’s band givers were the year before. The two
recording systems differ at the dashed line, so the change in the
make-up there can’t be read as a change in donors. From FY2023 the
counts include contacted nominees. The counts have no range. Synthetic
data. The officer trial was invented for teaching.

</div>

**Since FY2022 about half of band givers gave under \$1,200 the year
before.** Of the 509 band-giver years from FY2022 to FY2026, 265
belonged to people who gave under \$1,200 the year before
(<a href="#fig-band-origin" class="quarto-xref">Figure 7</a>). Most of
those, 167, gave \$600 to \$1,199, the level just under the band. In
FY2026 alone, 78 of 127 band givers came from under \$1,200. This is why
the pool is people under \$1,200.

**Few people enter the band with a first gift or after a year with no
gift.** Over the same years, 5 band givers gave their first gift in the
band year, and 24 gave nothing the year before. A first-time giver has
no row the year before, so no ranking can name them in advance.

### The chance of crossing by giving level and band history

<div id="fig-crossing-cells">

<img src="model_final_figures/fig-crossing-cells-1.png"
data-fig-alt="Three aligned bar panels over the same six rows, one row for each giving level split by band history. Left: the share of person-years, almost all in the bottom row. Middle: the share who crossed, highest in the top row, with the count behind each rate. Right: the crossers. The top two rows have almost no people, the highest rates and most of the crossers."
alt="Three aligned bar panels over the same six rows, one row for each giving level split by band history. Left: the share of person-years, almost all in the bottom row. Middle: the share who crossed, highest in the top row, with the count behind each rate. Right: the crossers. The top two rows have almost no people, the highest rates and most of the crossers." />

Figure 8: Where the people are, how often they cross, and where the
crossers came from, by giving level and band history, with no contact.
Each rate counts a held-out nominee as 125/31 people, so it is not the
plain count under it divided out. The counts have no range. Synthetic
data. The officer trial was invented for teaching.

</div>

**Most of the difference in the chance of crossing goes with giving
level, and band history splits each level again.** With no contact,
people who gave \$600 to \$1,199 and had been in the band before crossed
at 27.6%. People at the same level who had never been in the band
crossed at 6.8%
(<a href="#fig-crossing-cells" class="quarto-xref">Figure 8</a>). People
who gave \$1 to \$249 and were never in the band crossed at 0.020%. The
two groups at \$600 to \$1,199 are 0.6% of the person-years and 63% of
the crossings. This order is the sort order of the fundraiser’s rule in
Part 2, and it gives Model 1 its main inputs. It also shows where a
short list will be blind: 95 crossings came from people who gave \$1 to
\$249 and were never in the band.

### Turnover in the band

> [!TIP]
>
> ### For analysts: the band’s flow and people’s moves, as tables
>
> The first table counts, by outcome year, the people in the band the
> year before and how many stayed, left and entered. The second counts
> people by how many times they moved in or out of the band.
>
> | outcome_fy | in_band_year_before | stayed | left | entered | in_band_outcome_year |
> |:-----------|--------------------:|-------:|-----:|--------:|---------------------:|
> | 2022       |                 116 |     44 |   72 |      58 |                  102 |
> | 2023       |                 102 |     52 |   50 |      62 |                  114 |
> | 2024       |                 114 |     40 |   74 |      42 |                   82 |
> | 2025       |                  82 |     37 |   45 |      47 |                   84 |
> | 2026       |                  84 |     41 |   43 |      86 |                  127 |
>
> People in the band by outcome year: how many stayed, left and entered
>
> | moves | people | moves_made |
> |------:|-------:|-----------:|
> |     0 |     10 |          0 |
> |     1 |    128 |        128 |
> |     2 |    139 |        278 |
> |     3 |     43 |        129 |
> |     4 |     11 |         44 |
>
> People in the band at least once from FY2021 to FY2026, by how many
> times they moved in or out

<div id="fig-band-flow">

<img src="model_final_figures/fig-band-flow-1.png"
data-fig-alt="Left: for each outcome year from FY2015 to FY2026, a column above a line for people who stayed and people who entered, with the band&#39;s size on top, and a shorter column below the line for people who left, with a bracket under the last five years. Right: five bars for people who moved zero to four times, of which the middle ones are tallest."
alt="Left: for each outcome year from FY2015 to FY2026, a column above a line for people who stayed and people who entered, with the band&#39;s size on top, and a shorter column below the line for people who left, with a bracket under the last five years. Right: five bars for people who moved zero to four times, of which the middle ones are tallest." />

Figure 9: The band’s turnover. The two recording systems differ at the
dashed line, so the drop in the share who stay can’t be read as a change
in donors. A person who goes above \$25,000 counts as left. From FY2023
the counts include contacted nominees. The counts have no range.
Synthetic data. The officer trial was invented for teaching.

</div>

**From FY2022 to FY2026 the band lost about as many people as it
gained.** Of the 498 band-giver years that started in FY2021 to FY2025,
214 (43%) were followed by another band year, and 284 were not
(<a href="#fig-band-flow" class="quarto-xref">Figure 9</a>). Over the
same years there were 295 entries into the band. The band ended at 127
people in FY2026.

**Most people who cross the band line cross it more than once.** Of the
321 people who moved into or out of the band from FY2021 to FY2026, 193
moved twice or more. Neither model covers who stays in the band or who
leaves it. No nominee of the officer trial was in the band when
nominated, as the next section says.

### People who stopped giving

> [!TIP]
>
> ### For analysts: lapsed people by last gift, and by campaign list and year
>
> The first table splits the lapsed people going into FY2026 by the year
> of their last gift. The second gives, for each year, the share on a
> campaign list and the share who came back on and off it.
>
> | last_gift         |  people | came_back | came_back_pct | median_gift | reached_band |
> |:------------------|--------:|----------:|--------------:|------------:|-------------:|
> | Before FY2010     |  26,532 |       803 |           3.0 |          60 |            2 |
> | FY2010 to FY2018  |  36,491 |     1,188 |           3.3 |          60 |            0 |
> | FY2019 to FY2022  |  25,621 |       859 |           3.4 |          60 |            1 |
> | FY2023 to FY2024  |  14,253 |       473 |           3.3 |          60 |            5 |
> | All lapsed people | 102,897 |     3,323 |           3.2 |          60 |            8 |
>
> Lapsed people going into FY2026 by the last year they gave, and how
> many gave again that year
>
> | list | fiscal_year | on_list_pct | came_back_pct | back_if_on_list | back_if_off_list |
> |:---|:---|---:|---:|---:|---:|
> | That year’s list | 2021 | 13.9 | 3.1 | 19.2 | 0.5 |
> | That year’s list | 2022 | 20.8 | 3.2 | 14.1 | 0.3 |
> | That year’s list | 2023 | 37.2 | 3.3 | 8.9 | 0.1 |
> | That year’s list | 2024 | 43.2 | 2.8 | 6.4 | 0.1 |
> | That year’s list | 2025 | 30.8 | 2.7 | 8.5 | 0.0 |
> | That year’s list | 2026 | 42.4 | 3.2 | 7.5 | 0.1 |
> | The list of the year before | 2022 | 11.6 | 3.2 | 3.2 | 3.2 |
> | The list of the year before | 2023 | 18.5 | 3.3 | 3.2 | 3.4 |
> | The list of the year before | 2024 | 35.1 | 2.8 | 2.9 | 2.8 |
> | The list of the year before | 2025 | 41.5 | 2.7 | 2.7 | 2.6 |
> | The list of the year before | 2026 | 28.9 | 3.2 | 3.3 | 3.2 |
>
> Lapsed people by year: the share on a campaign list, and the share who
> came back on and off it

<div id="fig-lapsed">

<img src="model_final_figures/fig-lapsed-1.png"
data-fig-alt="Left: four bars of about the same length, one for each period of the last gift, each labelled with its share and count, with a black line at the share for all lapsed people. Right: two small panels of two bars each. For the list of the same year the two bars are far apart, and for the list of the year before they are nearly equal."
alt="Left: four bars of about the same length, one for each period of the last gift, each labelled with its share and count, with a black line at the share for all lapsed people. Right: two small panels of two bars each. For the list of the same year the two bars are far apart, and for the list of the year before they are nearly equal." />

Figure 10: Lapsed people who gave again in FY2026, by the year of their
last gift and by campaign list. The lists follow giving, so the
difference on the same year’s list is not an effect of an appeal. The
counts have no range. Synthetic data.

</div>

**Lapsed people came back at about 3.2% in FY2026 however long ago they
last gave, and almost none reached the band.** A lapsed person gave in
an earlier year and nothing the year before. Going into FY2026 there
were 102,897 of them, and 3,323 gave again
(<a href="#fig-lapsed" class="quarto-xref">Figure 10</a>). People who
last gave before FY2010 came back at 3.0%, and those who last gave in
FY2023 or FY2024 at 3.3%. Only 8 reached the band. The FY2027 list ranks
people who gave in FY2026, so it leaves out anyone who gave nothing that
year.

**The campaign lists follow giving, so they can’t show that an appeal
brings lapsed people back.** In FY2026, 7.5% of lapsed people on that
year’s list gave again, against 0.1% of those on no list. That
difference shows who is on the lists, not what a list does. A lapsed
person gave nothing the year before, so the list of the year before
can’t follow a gift. Lapsed people on that list came back at 3.3%, and
those not on it at 3.2%. No difference shows.

**Only a test with a random holdout can size an appeal to lapsed
people.** A [randomized holdout](#concept-randomized-holdout) would show
what an appeal brings. To detect a one-point rise in the share who come
back, with 80% power, a test needs about 5,635 people in each group.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: of 509
>   band-giver years from FY2022 to FY2026, 265 came from people who
>   gave under \$1,200 the year before, 24 from people who gave nothing
>   and 5 from first gifts. With no contact, people at \$600 to \$1,199
>   who had been in the band crossed at 27.6%. People at \$1 to \$249
>   who never had crossed at 0.020%. Of 498 band-giver years that
>   started in FY2021 to FY2025, 214 were followed by another. Lapsed
>   people came back at 3.2%, and 8 of 102,897 reached the band.
> - **Inferred.** Reasoned from measured results: lapsed people and
>   first-time givers can be left out of the ranking, because they
>   rarely reach the band. The drop in the share who stay at the change
>   of system can’t be read as a change in behaviour.
> - **Assumed.** Taken without evidence here: that the future behaves
>   like the years before it.

## Crossers and the officer trial

**A year has few crossers, and from FY2023 most of them were nominees an
officer contacted, in a trial that was invented for teaching.**

### The officer trial

> [!TIP]
>
> ### For analysts: nominations in the trial, and adopted years by portfolio
>
> The first table counts all nominations next to those of portfolios
> that had adopted the cultivation program. The second lists the
> selection years in which each portfolio had adopted it.
>
> | nominations | rows | strata | people | contacted | held_out | largest_selection_total | gave_nothing_in_selection_year |
> |:---|---:|---:|---:|---:|---:|---:|---:|
> | All nominations | 4,000 | 32 | 2,398 | 3,008 | 992 | 1,080 | 1 |
> | Adopted portfolios | 1,500 | 12 | 1,133 | 1,128 | 372 | 600 | 1 |
>
> Nominations in the trial, and in portfolios that had adopted the
> program
>
> | portfolio_id | adopted_selection_years |
> |:-------------|:------------------------|
> | P01          | FY2023, FY2024, FY2025  |
> | P02          | FY2023, FY2024, FY2025  |
> | P03          | FY2024, FY2025          |
> | P04          | FY2024, FY2025          |
> | P05          | FY2025                  |
> | P06          | FY2025                  |
> | P07          | none                    |
> | P08          | none                    |
>
> Adopted selection years by portfolio

<div id="fig-trial-grid">

<img src="model_final_figures/fig-trial-grid-1.png"
data-fig-alt="A grid of eight rows, one for each portfolio, and four columns, one for each selection year, FY2022 to FY2025. Every cell reads 94 contacted, 31 held out. A staircase of green cells that widens toward the later years marks the strata of portfolios that had adopted the cultivation program, and the other cells are grey."
alt="A grid of eight rows, one for each portfolio, and four columns, one for each selection year, FY2022 to FY2025. Every cell reads 94 contacted, 31 held out. A staircase of green cells that widens toward the later years marks the strata of portfolios that had adopted the cultivation program, and the other cells are grey." />

Figure 11: The design of the officer trial. Synthetic data. The officer
trial was invented for teaching.

</div>

**The trial is a set of nominations, and contact was drawn at random
inside each portfolio and year.** From FY2022, each of eight portfolios,
an officer’s list of people, named 125 nominees a year. A portfolio in
one year is a stratum. In every stratum, chance chose 94 nominees to
contact and 31 to hold out. These are the trial’s two arms, contacted
and held out. The trial has 4,000 nominations in 32 strata
(<a href="#fig-trial-grid" class="quarto-xref">Figure 11</a>).

**Effects are estimated only in portfolios that had adopted the
cultivation program.** The data dictionary names that program and marks
the years each portfolio had adopted it. It doesn’t say what adopting
changed. What a contact meant in a portfolio that had not adopted the
program is unknown, so those strata are left out of the estimates. That
leaves 1,500 nominations in 12 strata. Of these, 1,128 were contacted
and 372 were held out.

**No nominee was in the band when nominated.** Every nominee gave under
\$1,200 in the selection year, which the code checks. The outcome is a
total of \$1,200 to \$25,000 in the next fiscal year, counting soft
credits. So the trial says nothing about whether contact keeps a current
band giver.

**The trial was invented for teaching.** The data dictionary’s known
issues say the officer tables have no counterpart in the PBS Utah source
tables. Their assignments, portfolios, rollout and effects were invented
for teaching, and they don’t describe PBS Utah’s operations or measured
results. Model 2’s evidence is a randomized holdout. A randomized
holdout is a group of people an officer named, kept out of contact by a
random draw, so that they stand for everyone the officer named.

> [!NOTE]
>
> ### Concept: randomized holdout
>
> <a id="concept-randomized-holdout"></a>
>
> **What it is.** Each year an officer named a list of nominees. A
> random draw inside each portfolio and year chose some of them to
> contact and some to hold out with no contact. Chance alone decided who
> was held out, so on average the two groups are alike in everything
> else, seen and unseen. Only contact differs.
>
> **Why it is used here.** Officers pick prospects they expect to give.
> A plain comparison of contacted and uncontacted donors would mix the
> effect of contact with that choice. The draw removes the choice, so a
> gap in next year’s giving can be read as the effect of contact.
>
> **Main assumption.** The draw was random inside each stratum, and
> held-out nominees got no contact. The estimate also assumes that
> contacting one person doesn’t change what another person gives. The
> second reading of the synthetic trial, at the end of this section, is
> a case where this assumption fails: there, contacting some people
> changes the chances of others.
>
> **What would break it.** Officers who contacted held-out nominees
> anyway would shrink the gap. A draw that wasn’t random would bring the
> officers’ choice back. Too few held-out band givers leave the size of
> the gap uncertain, though they don’t change what caused it.

### Officers’ picks at the same giving level

<div id="fig-officer-picks">

<img src="model_final_figures/fig-officer-picks-1.png"
data-fig-alt="Two horizontal bars, each labelled with its share and count. The upper bar, for held-out nominees, is several times as long as the lower bar, for people not on an officer&#39;s list."
alt="Two horizontal bars, each labelled with its share and count. The upper bar, for held-out nominees, is several times as long as the lower bar, for people not on an officer&#39;s list." />

Figure 12: Crossing with no contact at the same giving level, for
held-out nominees and for people no officer nominated. Neither group was
contacted, so the difference is about whom officers pick and not about
contact. The counts have no range. Synthetic data. The officer trial was
invented for teaching.

</div>

**Officers’ picks carry information the giving level does not, or
nominees just have stronger histories.** Among people who gave \$600 to
\$1,199 and were not contacted, 15 of 171 held-out nominees crossed the
next year, which is 8.8%. Of the people no officer nominated, 7 of 366
crossed, which is 1.9%
(<a href="#fig-officer-picks" class="quarto-xref">Figure 12</a>).
Neither group was contacted, so the difference is about whom officers
pick and not about contact. This test can’t tell the two readings apart,
which is inferred. It is why Model 2 compares only inside the random
draw, and why a held-out nominee counts as 125/31 people in Model 1.

### Crossers by year, with and without contact

<div id="fig-crossers-by-year">

<img src="model_final_figures/fig-crossers-by-year-1.png"
data-fig-alt="Twenty-six stacked columns of crossers by outcome year, FY2001 to FY2026, each with its total on top. The columns are low in the early years. The last four are mostly the green contacted colour, with small held-out and not-selected segments, and a short black bar marks the expectation in each: just above the column in FY2023, well above it in FY2024 and FY2025, and across it in FY2026. Notes at the upper left name the expected counts and the split by arm, and a bracket spans the years before the trial."
alt="Twenty-six stacked columns of crossers by outcome year, FY2001 to FY2026, each with its total on top. The columns are low in the early years. The last four are mostly the green contacted colour, with small held-out and not-selected segments, and a short black bar marks the expectation in each: just above the column in FY2023, well above it in FY2024 and FY2025, and across it in FY2026. Notes at the upper left name the expected counts and the split by arm, and a bracket spans the years before the trial." />

Figure 13: Crossers by year and by arm, against a no-contact
expectation. Over the four trial years the total is close to the
expectation, so the gap between the arms may be crossing moved and not
crossing added. FY2026 is above the expectation and FY2024 and FY2025
are below it. The counts have no range, and the expectation is a simple
one with no range. Other ways of taking the earlier rate move it by
several crossers a year or more. Synthetic data. The officer trial was
invented for teaching.

</div>

**A year has few crossers.** From outcome years FY2001 to FY2026 the
pool has 514,635 person-years and 773 crossings
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>). Of
these, 563 (73%) came in the years before the trial. The pool goes back
to starting year FY2000, because the years before the trial have most of
the crossers. With no contact, the pool has 625 crossings
(<a href="#fig-crossing-cells" class="quarto-xref">Figure 8</a>).

**From FY2023 most crossers were contacted nominees.** In the four trial
years there were 53, 37, 42 and 78 crossers. Of the 210 together, 148
were contacted nominees, 22 were held-out nominees and 40 were people no
officer selected. In FY2026 alone, 54 crossers were contacted nominees.

#### Crossing added or crossing moved

**The synthetic trial was built to move crossing toward contacted
nominees, so the gap between the arms may be crossing moved and not
crossing added.** The data dictionary says the officer tables were
invented for teaching. It says yearly crossing rates were calibrated to
PBS Utah’s records, and that the totals that come out vary. It says
simulated contact shifts the chance of crossing toward contacted
nominees from FY2023, more strongly in the later years. It says the
calibration also adjusts the chances of held-out nominees and of people
not selected. It asks for crossing results with and without the
contacted indicator, and separately for people not selected. This
document reads the first request as two counts of crossers, one with
contacted people counted and one with them left out. It gives both, and
the count for people not selected.

**Over the four trial years, the total was close to what the earlier
years’ rates give with nobody contacted.** The pool had 210 crossers in
those years, contacted people included, against about 212 expected with
nobody contacted
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>). By
year the counts were 53, 37, 42 and 78, against about 54, 54, 52 and 52
expected. FY2023 is at the expectation, FY2024 and FY2025 are below it,
and FY2026 is above it.

**The first reading is that contact added band givers in years that were
otherwise low.** The gap between the arms in Model 2 fits this reading.
It fits the second reading as well, because both leave the draw random.

**The second reading is that contact changed who crossed more than how
many.** The four-year total fits this. Single years differ: FY2024 and
FY2025 are below the expectation, which the first reading does not
predict, and FY2026 is well above it, which the second does not predict.

**Four years are too few to settle it.** This document claims no cause
beyond the dictionary’s words. Model 2 is still the right method. From
here on, every statement of what contact “adds” is true only if the gap
between the arms is crossing added and not crossing moved.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: the trial
>   has 4,000 nominations in 32 strata, and Model 2 uses 1,500 of them
>   in 12 strata, 1,128 contacted and 372 held out. At \$600 to \$1,199
>   with no contact, 8.8% of held-out nominees crossed against 1.9% of
>   people no officer nominated. The trial years had 210 crossers: 148
>   contacted, 22 held out and 40 not selected.
> - **Inferred.** Reasoned from measured results: the expectation of
>   about 212 crossers with nobody contacted. It is a figure at the
>   earlier years’ rates, and other reasonable bases move it by several
>   crossers a year or more. Officers’ picks may carry information the
>   giving level lacks. The drop in crossing with no contact is at least
>   partly built into the synthetic trial.
> - **Assumed.** Taken without evidence here: that the draw was random
>   and held-out nominees got no contact. That the gap between the arms
>   is crossing added and not crossing moved.

# Part 2. The two models

Model 1 gives each person who gave under \$1,200 a base chance of
reaching the band next year with no contact. Model 2 gives what officer
contact adds to that chance, if the trial’s gap is crossing added and
not crossing moved
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
Together the two models give a ranked list and a giving level for each
prospect. Only Model 2’s evidence supports causal words in this
document, and they are used only about officer contact in this trial.

## Model 1: who will reach the band next year

**Model 1 turns giving history into a base chance for each person who
gave under \$1,200. Its list beats a random list many times over, and so
does a rule a fundraiser can run by hand.** The ranking is a small step
beyond the rule, and the base chance is the part the rule can’t supply.
Model 2 needs that base chance, and the rule gives an order with no
chances.

### The inputs behind the base chance

**Model 1 is a logistic regression on what the giving record says about
a person in one year.** A logistic regression turns a person’s history
into a chance between 0 and 1. The inputs are this year’s giving level,
this year’s total, last year’s total, the largest yearly total before
this year, the years in the band so far, the years since the last band
year, the years with a soft credit, a flag for the trial years, and the
fiscal years given so far. Every input stops at the starting year, and
the outcome is the next year. The model is fit on untreated pool rows,
and contacted rows are left out. A held-out nominee counts as 125/31
people, so the 31 held-out nominees of a stratum stand for all 125.

> [!NOTE]
>
> ### Concept: logistic regression
>
> <a id="concept-logistic-regression"></a>
>
> **What it is.** A model that gives each input a weight, adds the
> weighted inputs on the log-odds scale, and converts the sum into a
> chance between 0 and 1. The weights are fitted so that the chances
> match the crossers in the training rows.
>
> **Why it is used here.** It gives a chance for each person, and Model
> 2 needs that chance. It is easy to explain to fundraisers, and the
> business problem statement chose it. Earlier checks on older row sets
> found that random forests and gradient boosting tied it or did worse.
> They were not re-run on the current pool.
>
> **Main assumption.** Each input moves the log-odds by a fixed amount,
> the same for everyone, and the past carries forward to the next year.
>
> **What would break it.** A pattern that works only for some groups, a
> shift in how giving behaves from one year to the next, or an input
> built from the outcome. The trial years show the second kind of shift.

**The rule is the real bar.** The rule sorts people by giving level
first, with \$600 to \$1,199 on top. People at one level are then sorted
by whether they were ever in the band, and then by this year’s total. A
fundraiser can run it by hand, and it needs no fitting. The business
problem statement sets two targets: a ROC-AUC of 0.75, and a top list
with three times as many band givers as a random list of the same size.
It also says the model must beat what a fundraiser might already do.
PBS’s own success slide asks only for better than simple chance.

> [!TIP]
>
> ### For analysts: how a ranking is scored, and the rule
>
> The code defines ROC-AUC, PR-AUC and hits in the top names, with tied
> scores shared, and checks the tie rule on rows worked by hand. It then
> adds the rule to the pool. The table shows the order of the giving
> levels in the rule.
>
> | level       | level_rank |
> |:------------|-----------:|
> | \$1-249     |          1 |
> | \$250-599   |          2 |
> | \$600-1,199 |          3 |
>
> The rule ranks people by giving level first

> [!TIP]
>
> ### For analysts: the forward test in the trial years with three check models, and the model’s coefficients
>
> The first table scores the rule, the model and three check versions of
> the model in each trial test year. The second gives the training rows
> behind each year’s fit. The last gives every input of the model as an
> odds ratio with its 95% range, clustered by person.
>
> | scorer | outcome_fy | rows | crossers | roc_auc | pr_auc | hits_149 | hits_658 | hits_875 |
> |:---|:---|---:|---:|---:|---:|---:|---:|---:|
> | rule | 2024 | 32,456 | 10 | 0.866 | 0.027 | 3.984 | 6.231 | 6.413 |
> | model | 2024 | 32,456 | 10 | 0.849 | 0.050 | 4.000 | 4.000 | 5.000 |
> | without_years_given | 2024 | 32,456 | 10 | 0.823 | 0.054 | 4.000 | 4.405 | 5.000 |
> | unite_years_model | 2024 | 32,456 | 10 | 0.795 | 0.025 | 4.000 | 5.000 | 5.000 |
> | old_model | 2024 | 32,456 | 10 | 0.823 | 0.048 | 4.000 | 4.336 | 5.000 |
> | rule | 2025 | 32,032 | 8 | 0.850 | 0.070 | 4.308 | 5.000 | 5.000 |
> | model | 2025 | 32,032 | 8 | 0.854 | 0.064 | 4.000 | 5.000 | 5.000 |
> | without_years_given | 2025 | 32,032 | 8 | 0.848 | 0.080 | 4.000 | 5.000 | 5.000 |
> | unite_years_model | 2025 | 32,032 | 8 | 0.812 | 0.085 | 5.000 | 5.000 | 5.000 |
> | old_model | 2025 | 32,032 | 8 | 0.855 | 0.076 | 5.000 | 5.000 | 5.000 |
> | rule | 2026 | 32,135 | 24 | 0.809 | 0.048 | 8.968 | 13.209 | 14.048 |
> | model | 2026 | 32,135 | 24 | 0.886 | 0.080 | 9.000 | 13.000 | 15.000 |
> | without_years_given | 2026 | 32,135 | 24 | 0.836 | 0.062 | 9.000 | 12.291 | 15.000 |
> | unite_years_model | 2026 | 32,135 | 24 | 0.858 | 0.067 | 9.000 | 13.000 | 15.000 |
> | old_model | 2026 | 32,135 | 24 | 0.832 | 0.064 | 9.000 | 12.311 | 15.000 |
>
> Forward test on untreated pool rows: the rule, the model, the model
> without years given, the Unite-years model and the older model
>
> | test_year | training_rows | training_crossers | unite_years_rows | unite_years_crossers |
> |:---|---:|---:|---:|---:|
> | FY2024 | 415,005 | 583 | 61,289 | 75 |
> | FY2025 | 447,461 | 593 | 93,745 | 85 |
> | FY2026 | 479,493 | 601 | 125,777 | 93 |
>
> Training rows and crossers behind each test year’s fit, for the model
> and the Unite-years model
>
> | input              | odds_ratio |     low |    high |      p |
> |:-------------------|-----------:|--------:|--------:|-------:|
> | level\$250-599     |     19.102 |  12.190 |  29.933 | 0.0000 |
> | level\$600-1,199   |    218.247 | 123.076 | 387.010 | 0.0000 |
> | log1p(total)       |      1.035 |   0.872 |   1.228 | 0.6959 |
> | log1p(total_prev)  |      1.050 |   0.977 |   1.129 | 0.1820 |
> | log1p(max_before)  |      1.016 |   0.924 |   1.118 | 0.7444 |
> | yrs_band           |      0.958 |   0.923 |   0.995 | 0.0269 |
> | yrs_since_band     |      0.827 |   0.794 |   0.861 | 0.0000 |
> | credit_years       |      1.091 |   0.795 |   1.496 | 0.5912 |
> | trial_eraTRUE      |      0.494 |   0.327 |   0.744 | 0.0007 |
> | log1p(years_given) |      1.813 |   1.489 |   2.207 | 0.0000 |
>
> Model 1 inputs as odds ratios, with 95% intervals clustered by person

<div id="fig-m1-inputs">

<img src="model_final_figures/fig-m1-inputs-1.png"
data-fig-alt="A forest plot of ten rows on a log axis, each a point with its range. Two rows, the two higher giving levels, are far to the right. Most rows are near the line at 1, and one row, the trial years, is well to the left of it. The value and range of each row are printed in a column at the right."
alt="A forest plot of ten rows on a log axis, each a point with its range. Two rows, the two higher giving levels, are far to the right. Most rows are near the line at 1, and one row, the trial years, is well to the left of it. The value and range of each row are printed in a column at the right." />

Figure 14: Model 1’s inputs as odds ratios. One row is the trial era.
Synthetic data. The officer trial was invented for teaching.

</div>

> [!TIP]
>
> ### For analysts: ROC-AUC by band history
>
> The table scores the forward test of FY2024 to FY2026 together, for
> people who were in the band in an earlier year and for people never in
> it.
>
> | history           |   rows | crossers | rule_roc_auc | model_roc_auc |
> |:------------------|-------:|---------:|-------------:|--------------:|
> | Ever in the band  |    390 |       12 |        0.854 |         0.851 |
> | Never in the band | 96,233 |       30 |        0.767 |         0.812 |
>
> Forward-test ROC-AUC by band history, outcome years FY2024 to FY2026

**Giving level carries most of the model**
(<a href="#fig-m1-inputs" class="quarto-xref">Figure 14</a>). Odds are
the chance of a band gift divided by the chance of none. An odds ratio
compares the odds of two people who differ by one step on an input and
match on the others. For a rare outcome like crossing, an odds ratio is
close to how many times as likely.

> [!NOTE]
>
> ### Concept: odds and odds ratios
>
> <a id="concept-odds-ratio"></a>
>
> **What it is.** Odds are the chance of yes divided by the chance of
> no. A chance of one in five is odds of one to four. An odds ratio is
> the odds for one group divided by the odds for another, with the other
> inputs held fixed. A ratio of one means no difference.
>
> **Why it is used here.** It is the natural output of a logistic
> regression, and it shows how each input shifts the ranking. For rare
> outcomes it is close to a risk ratio.
>
> **Main assumption.** The ratio is the same for everyone, and it is
> read holding the other inputs fixed.
>
> **What would break it.** Inputs that move together make a single ratio
> unstable. For common outcomes an odds ratio overstates how many times
> as likely. And a ratio from observed data is an association, never a
> cause.

Compared with a person who gave \$1 to \$249, a person who gave \$600 to
\$1,199 had 218 times the odds of crossing (95% range 123 to 387). A
person who gave \$250 to \$599 had 19 times the odds (12 to 30). The
other clear rows are years given, the years since the band and the trial
years. Years given so far enters on a log scale, and its ratio is 1.81
(1.49 to 2.21), so longer givers rank higher. Each year since the last
band year multiplies the odds by 0.83 (0.79 to 0.86). The trial years
carry 0.49 times the odds of the earlier years (0.33 to 0.74). The range
for each earlier year in the band only just stays below 1. The ranges of
the other rows include 1.

**These ratios describe how the model sorts people, and they are not
causes.** Nothing in Model 1 was assigned at random. A ratio says what
the model does when two people differ on one input and match on the
rest. It doesn’t say that changing an input would change anyone’s
giving. The ranges are clustered by person, because one person has many
rows.

> [!NOTE]
>
> ### Concept: cluster-robust standard errors, clustered by person
>
> <a id="concept-clustered-se"></a>
>
> **What it is.** A standard error says how much an estimate would move
> in a new sample. Plain standard errors treat every row as new
> information. A person can have many rows, and the rows of one person
> move together. Clustering by person widens the intervals to allow for
> that. The code uses the HC1 form.
>
> **Why it is used here.** One person has many rows. Plain intervals
> would be too narrow.
>
> **Main assumption.** People are independent of one another, and there
> are enough people for the correction to work.
>
> **What would break it.** Links between people that make them move
> together, such as a shared household or campaign. One person with two
> ids would count as two.

### The forward test against the rule

**A forward test scores a later year with a fit on the earlier years.**
It copies how PBS Utah would use the model: fit on what is known, rank
people for next year, and see who gave. The same person can be in both
the fit and the test year, so a forward test hides the future from the
fit, not the people. Model 1 is tested this way in the trial years
FY2024 to FY2026 and in the years before the trial, FY2011 to FY2022.
FY2023 has no forward test, because no earlier year could set the input
for the trial years.

> [!NOTE]
>
> ### Concept: forward test
>
> <a id="concept-forward-test"></a>
>
> **What it is.** A forward test fits the model on the years before a
> test year, then scores that year. It copies how PBS Utah would use the
> model: fit on what is known, rank people for next year, and see who
> gave.
>
> **Why it is used here.** A random split of rows would let the fit see
> years later than the test year. That flatters the score. A forward
> test still lets the fit see a person’s earlier years. Only
> cross-validation keeps every person out of the fit that scores them.
> Giving also shifts over time, and only a forward test can show it.
>
> **Main assumption.** The link between a person’s past giving and next
> year’s giving stays close to what it was in the years before.
>
> **What would break it.** A change in how giving behaves, such as a
> drop or rebound in the crossing rate, or a change in how gifts are
> recorded. One test year also has few crossers, so a single year’s
> score is noisy. Cross-validation adds a test that uses every untreated
> crosser.

Receiver operating characteristic area under the curve (ROC-AUC) is the
chance that a random crosser scores above a random non-crosser. A coin
flip scores 0.5 and a perfect ranking scores 1.

> [!NOTE]
>
> ### Concept: ROC-AUC
>
> <a id="concept-roc-auc"></a>
>
> **What it is.** Pick one crosser and one non-crosser at random.
> ROC-AUC is the chance that the ranking scores the crosser higher. A
> tied pair counts as one half. This is the mid-rank, or Mann-Whitney,
> form of the score.
>
> **Why it is used here.** It judges the whole ranking in one number,
> and the business problem statement set a target of 0.75 or higher for
> it. Ties matter, because giving comes in a few set amounts and many
> people share one score.
>
> **Main assumption.** The crossers and non-crossers in a test are a
> fair sample of the people PBS Utah would rank next year.
>
> **What would break it.** It also counts the great majority of people
> nobody would ever call, so it can look strong when the top of the list
> is ordinary. It is noisy when crossers are few.

Hits in the top k names counts the crossers among the first k names of a
year’s list. It matches how officers work, because they can call only so
many people. This document reads results off at a short list of 149
names, and at 658 and 875 names. Where scores tie at the cut, the tied
group counts in proportion, so some hit counts are fractions.

> [!NOTE]
>
> ### Concept: hits in the top k names
>
> <a id="concept-top-k"></a>
>
> **What it is.** Sort the people by score and take the first k. The
> hits are the crossers among them. Precision at k is the hits divided
> by k.
>
> **Why it is used here.** An officer’s call list has a fixed length, so
> what counts is how many crossers the first names contain. It is also
> the measure the business problem statement uses, set against a random
> list of the same size.
>
> **Main assumption.** The test names stand for the names PBS Utah would
> call.
>
> **What would break it.** With few crossers, a hit count moves by a
> name or two and a small gap means little. Ties at the cut also matter,
> because many people share a score.

> [!TIP]
>
> ### For analysts: the earlier test years, by year and together
>
> The tables give the forward test of FY2011 to FY2022 for the rule and
> the model, year by year and with the years together. Nobody was
> contacted in those years, so every pool row is in the test.
>
> | outcome_fy | crossers | rule_roc_auc | model_roc_auc | rule_pr_auc | model_pr_auc | rule_hits_149 | model_hits_149 | rule_hits_658 | model_hits_658 |
> |:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
> | 2011 | 10 | 0.977 | 0.981 | 0.114 | 0.142 | 6.0 | 6.0 | 7.5 | 9 |
> | 2012 | 13 | 0.995 | 0.994 | 0.258 | 0.434 | 11.5 | 11.0 | 12.5 | 13 |
> | 2013 | 20 | 0.917 | 0.904 | 0.210 | 0.313 | 13.0 | 13.0 | 14.5 | 17 |
> | 2014 | 24 | 0.893 | 0.922 | 0.128 | 0.219 | 16.0 | 16.0 | 17.3 | 19 |
> | 2015 | 23 | 0.979 | 0.961 | 0.178 | 0.243 | 17.0 | 17.0 | 19.0 | 19 |
> | 2016 | 16 | 0.985 | 0.989 | 0.079 | 0.112 | 11.0 | 11.0 | 13.3 | 15 |
> | 2017 | 28 | 0.926 | 0.913 | 0.144 | 0.193 | 18.5 | 19.0 | 21.1 | 21 |
> | 2018 | 66 | 0.918 | 0.951 | 0.258 | 0.362 | 37.2 | 38.0 | 49.3 | 55 |
> | 2019 | 41 | 0.993 | 0.995 | 0.188 | 0.221 | 24.5 | 28.9 | 38.1 | 40 |
> | 2020 | 55 | 0.957 | 0.959 | 0.279 | 0.374 | 37.2 | 38.0 | 48.5 | 50 |
> | 2021 | 45 | 0.954 | 0.943 | 0.139 | 0.188 | 22.1 | 25.0 | 31.4 | 32 |
> | 2022 | 55 | 0.918 | 0.937 | 0.181 | 0.243 | 28.7 | 32.0 | 41.5 | 42 |
>
> Forward test before the trial: the rule and the model by test year
>
> | scorer | years | crossers | hits_149 | hits_658 | hits_875 | mean_roc_auc | mean_pr_auc |
> |:---|---:|---:|---:|---:|---:|---:|---:|
> | rule | 12 | 396 | 242.7 | 314.0 | 326.7 | 0.951 | 0.180 |
> | model | 12 | 396 | 254.9 | 332.0 | 339.1 | 0.954 | 0.254 |
> | without_years_given | 12 | 396 | 249.9 | 326.5 | 338.7 | 0.954 | 0.230 |
>
> The twelve test years before the trial together

<div id="fig-test-years">

<img src="model_final_figures/fig-test-years-1.png"
data-fig-alt="Two stacked panels over the test years FY2011 to FY2026, with FY2023 empty. Above, two lines of ROC-AUC, the model and the rule, track each other well above a flat target line. Below, a grey bar for each year&#39;s crossers, and inside each grey bar two narrow bars of nearly equal height, the model&#39;s and the rule&#39;s crossers in the top 149 names."
alt="Two stacked panels over the test years FY2011 to FY2026, with FY2023 empty. Above, two lines of ROC-AUC, the model and the rule, track each other well above a flat target line. Below, a grey bar for each year&#39;s crossers, and inside each grey bar two narrow bars of nearly equal height, the model&#39;s and the rule&#39;s crossers in the top 149 names." />

Figure 15: The model and the rule in the forward-test years. Hits are
shared in proportion where scores tie, so some are fractions. The counts
have no range. Synthetic data. The officer trial was invented for
teaching.

</div>

**In the FY2026 test, the model’s top 149 names include as many crossers
as the rule’s, and the model’s ROC-AUC is higher**
(<a href="#fig-test-years" class="quarto-xref">Figure 15</a>). FY2026
had 24 crossers among the people with no contact. The model’s ROC-AUC
was 0.886 and the rule’s was 0.809. The model’s top 149 names included 9
crossers, and the rule’s included 9.

**The rule alone passes both targets.** The rule’s FY2026 score is the
lowest of either ranking in any test year, and it is still above 0.75.
The model’s lowest was 0.849, in FY2024. Both lists also find far more
than three times the crossers of a random list
(<a href="#fig-versus-chance" class="quarto-xref">Figure 20</a>).
Passing the targets does not separate the model from the rule.

**Across 12 more test years, the model is a little ahead of the rule, on
far more crossers.** In FY2011 to FY2022, the model’s top 149 names a
year found 255 of the 396 crossers, and the rule’s found 243. **In the 3
trial test years together there is no lead.** There, the model’s top 149
names found 17.0 of the 42 crossers and the rule’s found 17.3. A single
year has few crossers, so a name or two moves its result.

### A second test that hides the people

Cross-validation splits the people, not the years. It puts each person
in one of five folds, fits the model on four folds and scores the fifth,
until every fold has been scored.

> [!NOTE]
>
> ### Concept: cross-validation, grouped by person and stratified
>
> <a id="concept-cross-validation"></a>
>
> **What it is.** The people are split into five folds. A fit on four
> folds scores the fifth, five times over. Grouped means all of a
> person’s rows go in one fold. Stratified means people are first sorted
> by a five-level label (held-out crosser, other untreated crosser,
> contacted crosser, nominee with no cross, and everyone else), and each
> label is spread evenly across folds. The whole split is drawn ten
> times.
>
> **Why it is used here.** Crossers are rare, and a forward test has few
> in each year. This test uses every untreated crosser, from every year.
> One person has many alike yearly rows, so a row-level split would
> grade the model on people it already knows. Ten draws show how much
> the luck of one split matters.
>
> **Main assumption.** One id is one person, and a fold is a fair
> stand-in for the people not yet seen. The test mixes years, so it
> can’t see change over time. That is why it is run beside the forward
> test.
>
> **What would break it.** A person who appears under two ids would land
> in two folds. A field built from the outcome would still flatter the
> score, because folds check for unseen people, not for leaks.

> [!TIP]
>
> ### For analysts: cross-validated scores by fold, by draw and by year, with PR-AUC
>
> The tables give the scores of the shared draw by fold, the ten draws
> together, the scores by outcome year, and the model’s forward and
> cross-validated scores side by side.
>
> | fold |    rows | crossers | rule_roc_auc | model_roc_auc | rule_pr_auc | model_pr_auc |
> |-----:|--------:|---------:|-------------:|--------------:|------------:|-------------:|
> |    1 | 101,721 |      112 |        0.914 |         0.923 |       0.105 |        0.147 |
> |    2 | 103,248 |      118 |        0.935 |         0.936 |       0.165 |        0.211 |
> |    3 | 102,957 |      127 |        0.897 |         0.909 |       0.145 |        0.221 |
> |    4 | 101,523 |      140 |        0.923 |         0.946 |       0.181 |        0.239 |
> |    5 | 102,179 |      128 |        0.924 |         0.927 |       0.142 |        0.174 |
>
> Out-of-fold scores by fold in the shared draw, untreated pool rows
>
> | measure       | mean_of_50_folds | lowest_draw | highest_draw | pooled_shared_draw |
> |:--------------|-----------------:|------------:|-------------:|-------------------:|
> | rule_roc_auc  |            0.918 |       0.918 |        0.919 |              0.918 |
> | model_roc_auc |            0.928 |       0.927 |        0.930 |              0.928 |
> | rule_pr_auc   |            0.150 |       0.148 |        0.151 |              0.149 |
> | model_pr_auc  |            0.198 |       0.192 |        0.206 |              0.190 |
>
> Cross-validated scores over ten draws of five folds; a ranking with no
> skill has PR-AUC 0.00122
>
> | scorer | outcome_fy |   rows | crossers | roc_auc | pr_auc | hits_149 | hits_658 | hits_875 |
> |:-------|:-----------|-------:|---------:|--------:|-------:|---------:|---------:|---------:|
> | rule   | 2022       | 30,843 |       55 |   0.918 |  0.181 |   28.662 |   41.451 |   42.280 |
> | model  | 2022       | 30,843 |       55 |   0.935 |  0.226 |   32.000 |   41.000 |   42.000 |
> | rule   | 2023       | 30,446 |       20 |   0.794 |  0.043 |    7.692 |   11.456 |   11.798 |
> | model  | 2023       | 30,446 |       20 |   0.831 |  0.070 |   10.000 |   11.000 |   12.000 |
> | rule   | 2024       | 32,456 |       10 |   0.866 |  0.027 |    3.984 |    6.231 |    6.413 |
> | model  | 2024       | 32,456 |       10 |   0.860 |  0.039 |    4.000 |    4.000 |    5.000 |
> | rule   | 2025       | 32,032 |        8 |   0.850 |  0.070 |    4.308 |    5.000 |    5.000 |
> | model  | 2025       | 32,032 |        8 |   0.851 |  0.063 |    5.000 |    5.000 |    5.000 |
> | rule   | 2026       | 32,135 |       24 |   0.809 |  0.048 |    8.968 |   13.209 |   14.048 |
> | model  | 2026       | 32,135 |       24 |   0.882 |  0.100 |    9.000 |   13.000 |   14.000 |
>
> Out-of-fold results by outcome year from FY2022, shared draw,
> untreated pool rows
>
> | outcome_fy | forward_roc_auc | forward_pr_auc | cv_roc_auc | cv_pr_auc |
> |:-----------|----------------:|---------------:|-----------:|----------:|
> | 2024       |           0.849 |          0.050 |      0.860 |     0.039 |
> | 2025       |           0.854 |          0.064 |      0.851 |     0.063 |
> | 2026       |           0.886 |          0.080 |      0.882 |     0.100 |
>
> The model on the same test years: forward test and cross-validation

<div id="fig-cv-folds">

<img src="model_final_figures/fig-cv-folds-1.png"
data-fig-alt="Two rows of points, one for the rule and one for the model, each in a narrow cluster at the right of the axis with its mean marked by a black diamond. A target line stands far to the left of both clusters."
alt="Two rows of points, one for the rule and one for the model, each in a narrow cluster at the right of the axis with its mean marked by a black diamond. A target line stands far to the left of both clusters." />

Figure 16: Cross-validated ROC-AUC of the model and the rule, one point
for each fold. The folds reuse the same people, so the count of folds in
which the model is ahead is a description and not a test. Synthetic
data. The officer trial was invented for teaching.

</div>

**Cross-validation, which hides the people, agrees**
(<a href="#fig-cv-folds" class="quarto-xref">Figure 16</a>). The scores
come from 50 folds, five folds drawn ten times. The model’s mean ROC-AUC
was 0.928 against the rule’s 0.918. The model scored higher in 44 of the
50 folds. The folds reuse the same people, so that count describes the
folds and is not a test. A forward test scores later years, and
cross-validation scores people the fit never saw. It also gives each
nominee a base chance from a fit that never saw them, and Model 2 uses
that base chance.

### Predicted counts against what happened

Calibration asks whether predicted chances match what happens. Of people
given one chance in ten, about one in ten should cross. Ranking and
calibration are different, and Model 2 needs the second.

> [!NOTE]
>
> ### Concept: calibration
>
> <a id="concept-calibration"></a>
>
> **What it is.** A model is calibrated when its predicted chances match
> what happens. Add up the predicted chances for a group, called the
> expected count, and compare the sum with the crossers seen.
>
> **Why it is used here.** Model 2 turns the base chance into an
> expected number of band givers. A ranking can sort people well and
> still miscount them. Held-out nominees count 125/31 times in the sums,
> so they stand for all nominees.
>
> **Main assumption.** The crossing rate in the test year is close to
> the rate in the training years.
>
> **What would break it.** A shift in the crossing rate between the
> training years and the test year. The trial years show one.

> [!TIP]
>
> ### For analysts: expected and observed crossers by year, the trial years at the earlier rate, crossers by third of score, and by years given
>
> The tables give the crossers the forward test expects and the crossers
> seen in each test year, the trial years at the rate of the years
> before the trial, crossers by third of score at \$600 to \$1,199, and
> crossers by years given.
>
> | outcome_fy | expected | observed | expected_unweighted | observed_unweighted |
> |:-----------|---------:|---------:|--------------------:|--------------------:|
> | 2011       |     16.6 |     10.0 |                16.6 |                  10 |
> | 2012       |     17.0 |     13.0 |                17.0 |                  13 |
> | 2013       |     17.0 |     20.0 |                17.0 |                  20 |
> | 2014       |     13.9 |     24.0 |                13.9 |                  24 |
> | 2015       |     19.8 |     23.0 |                19.8 |                  23 |
> | 2016       |     19.6 |     16.0 |                19.6 |                  16 |
> | 2017       |     27.9 |     28.0 |                27.9 |                  28 |
> | 2018       |     27.2 |     66.0 |                27.2 |                  66 |
> | 2019       |     39.7 |     41.0 |                39.7 |                  41 |
> | 2020       |     47.2 |     55.0 |                47.2 |                  55 |
> | 2021       |     48.8 |     45.0 |                48.8 |                  45 |
> | 2022       |     58.4 |     55.0 |                58.4 |                  55 |
> | 2024       |     36.3 |     22.1 |                19.8 |                  10 |
> | 2025       |     25.7 |     20.1 |                15.5 |                   8 |
> | 2026       |     24.3 |     51.3 |                13.5 |                  24 |
>
> Expected and observed crossers on untreated pool rows, forward test
>
> | outcome_fy | expected | observed | observed_over_expected |
> |:-----------|---------:|---------:|-----------------------:|
> | 2023       |     58.0 |     35.2 |                   0.61 |
> | 2024       |     59.6 |     22.1 |                   0.37 |
> | 2025       |     53.6 |     20.1 |                   0.38 |
> | 2026       |     53.3 |     51.3 |                   0.96 |
>
> Untreated pool rows in the trial years: crossers expected at the rate
> of the earlier years, and observed
>
> | third   | rows | crossers | rate_pct |
> |:--------|-----:|---------:|---------:|
> | Lowest  |  916 |       59 |      6.4 |
> | Middle  |  917 |       79 |      8.6 |
> | Highest |  914 |      235 |     25.7 |
>
> Crossers by third of out-of-fold score, rows at \$600-1,199, starting
> years FY2000 to FY2021
>
> | third   | rows | crossers | rate_pct | not_selected_rows | not_selected_crossers |
> |:--------|-----:|---------:|---------:|------------------:|----------------------:|
> | Lowest  |  132 |        1 |      0.8 |               111 |                     0 |
> | Middle  |  131 |        4 |      3.1 |                94 |                     1 |
> | Highest |  132 |       10 |      7.6 |                63 |                     2 |
>
> Crossers by third of forward-test score, untreated rows at
> \$600-1,199, FY2024 to FY2026
>
> | years_given |    rows | crossers | expected | expected_without_years_given |
> |:------------|--------:|---------:|---------:|-----------------------------:|
> | 1 to 3      | 123,459 |       44 |     56.3 |                         65.8 |
> | 4 to 7      |  69,867 |      123 |     98.8 |                         98.8 |
> | 8 to 14     |  34,343 |      151 |    120.9 |                        100.3 |
> | 15 or more  |   5,622 |       78 |     77.0 |                         63.1 |
>
> Crossers seen and expected by years given, forward test before the
> trial

<div id="fig-calibration">

<img src="model_final_figures/fig-calibration-1.png"
data-fig-alt="Two stacked panels of grey columns, each with a short blue mark for the predicted count. Above, the twelve test years before the trial: most columns are close to their blue marks, and one year is far above its mark. Below, the four trial years: three short columns far under their blue marks, and a fourth level with its mark."
alt="Two stacked panels of grey columns, each with a short blue mark for the predicted count. Above, the twelve test years before the trial: most columns are close to their blue marks, and one year is far above its mark. Below, the four trial years: three short columns far under their blue marks, and a fourth level with its mark." />

Figure 17: Predicted and observed crossers with no contact. The
trial-year counts are weighted and rest on a handful of held-out
crossers a year. The counts have no range. Synthetic data. The officer
trial was invented for teaching.

</div>

**The predicted counts were roughly right before the trial, though one
year can miss badly**
(<a href="#fig-calibration" class="quarto-xref">Figure 17</a>). From
FY2011 to FY2022, the model predicted 353 crossers and 396 occurred.
FY2018 alone predicted 27 and saw 66.

**In the trial years, untreated people crossed less often than the
earlier years predict.** A fit on the years before the trial, carried
into the trial years, predicts the crossers with no contact. Seen over
predicted was 0.61 in FY2023, 0.37 in FY2024, 0.38 in FY2025 and 0.96 in
FY2026. FY2023 to FY2025 together gave 0.45 times the predicted count.
The data dictionary gives a likely reason. It says the simulated contact
moves crossing toward contacted nominees from FY2023, and that the
chances of the other people are adjusted too
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>). So
the drop is probably built into these synthetic data, at least in part.
That is inferred.

**The model’s expectation for the trial years is a little higher than
the simpler one of Part 1.** From FY2023 to FY2026, the model expects
224 crossers with nobody contacted. The earlier years’ rates by giving
level and band history give about 212, against 210 crossers in all,
contacted people included. With no contact, 129 crossed once each
held-out nominee is weighted. Those weighted counts rest on few people.
In FY2025 the count rests on 8 people, 4 of them held out, and in FY2026
on 24 people, 9 of them held out. The base chance ranks well but
miscounts. So the FY2027 list is shown at the trial-era rate and at the
earlier rate.

### Sorting inside the top giving level

Inside a giving level the rule sorts by band history and then by this
year’s total. The next figure looks at the people for whom that leaves
the rule only this year’s total to sort on.

<div id="fig-score-thirds">

<img src="model_final_figures/fig-score-thirds-1.png"
data-fig-alt="Four bars. The first, orange, is the one rate of all these rows, which the rule ranks nearly all alike. The next three, in blue from light to dark, are the lowest, middle and highest thirds of Model 1&#39;s score. The rule&#39;s bar is about as tall as the middle third, and the three thirds rise from left to right. Each bar carries its share and its count."
alt="Four bars. The first, orange, is the one rate of all these rows, which the rule ranks nearly all alike. The next three, in blue from light to dark, are the lowest, middle and highest thirds of Model 1&#39;s score. The rule&#39;s bar is about as tall as the middle third, and the three thirds rise from left to right. Each bar carries its share and its count." />

Figure 18: Crossers by third of score where the rule gives nearly
everyone one rank. The whole level, band history included, is in the
fold for analysts on expected and observed crossers, above. The counts
have no range. Synthetic data. The officer trial was invented for
teaching.

</div>

**Inside the top giving level the score sorts a little further than the
rule** (<a href="#fig-score-thirds" class="quarto-xref">Figure 18</a>).
Take the yearly rows at \$600 to \$1,199 of people who were never in the
band, before the trial. The rule has only this year’s total to go on,
and 99% of these rows have the same total. So the rule gives nearly all
of them one rank, and 8.0% of them crossed (167 of 2,094). Split into
thirds by Model 1’s score, the rate rose from 5.8% in the lowest third
(41 of 707) to 7.7% in the middle third and 10.5% in the highest (73 of
698). Where the rule ties, the score still orders people, by a few
points. Across the whole \$600 to \$1,199 level, the model’s ROC-AUC is
above the rule’s, and both are above a coin flip, as a fold in the next
subsection shows.

**The data dictionary asks for results with and without the contacted
indicator and for people not selected. The fold below gives this
document’s reading of all three: contacted people left out, contacted
people counted, and people no officer picked.** The answer depends on
who is counted. In the trial test years, most of the crossers in the
model’s top names were held-out nominees, the people officers picked
(<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a>).

> [!TIP]
>
> ### For analysts: the forward test with and without contacted people and for people not selected, and held-out nominees in the model’s top 149
>
> The first table repeats the forward test on three groups of rows: rows
> with no contact, all rows, and rows of people no officer picked. The
> second counts the held-out nominees and their crossers in the model’s
> top 149 names of each test year.
>
> | view | outcome_fy | rows | crossers | rule_roc_auc | model_roc_auc | rule_hits_149 | model_hits_149 |
> |:---|:---|---:|---:|---:|---:|---:|---:|
> | A. Untreated rows | 2024 | 32,456 | 10 | 0.866 | 0.849 | 3.984 | 4 |
> | A. Untreated rows | 2025 | 32,032 | 8 | 0.850 | 0.854 | 4.308 | 4 |
> | A. Untreated rows | 2026 | 32,135 | 24 | 0.809 | 0.886 | 8.968 | 9 |
> | B. All rows, no contacted term | 2024 | 33,208 | 37 | 0.941 | 0.948 | 17.536 | 18 |
> | B. All rows, no contacted term | 2025 | 32,784 | 42 | 0.963 | 0.961 | 28.010 | 30 |
> | B. All rows, no contacted term | 2026 | 32,886 | 78 | 0.910 | 0.958 | 33.503 | 39 |
> | B. All rows, with a contacted term | 2024 | 33,208 | 37 | 0.941 | 0.953 | 17.536 | 20 |
> | B. All rows, with a contacted term | 2025 | 32,784 | 42 | 0.963 | 0.968 | 28.010 | 32 |
> | B. All rows, with a contacted term | 2026 | 32,886 | 78 | 0.910 | 0.957 | 33.503 | 39 |
> | C. Not selected for cultivation | 2024 | 32,208 | 6 | 0.781 | 0.755 | 1.000 | 1 |
> | C. Not selected for cultivation | 2025 | 31,784 | 4 | 0.704 | 0.713 | 1.000 | 1 |
> | C. Not selected for cultivation | 2026 | 31,887 | 15 | 0.698 | 0.822 | 1.027 | 1 |
>
> The rule and the model in three views, by test year
>
> | outcome_fy | crossers | heldout_names | heldout_crossers |
> |:-----------|---------:|--------------:|-----------------:|
> | 2024       |        4 |            51 |                3 |
> | 2025       |        4 |            43 |                3 |
> | 2026       |        9 |            50 |                8 |
>
> The model’s top 149 untreated names by test year, and the held-out
> nominees among them

### The list against the rule and a random list

PBS’s own success slide asks for a model that picks out a rare event,
giving at the major donor level, and does better than simple chance. The
slide says 99% of donors will not be major donors. Simple chance here is
a random list of the same length, which is expected to find its length
times that year’s share of crossers.

> [!TIP]
>
> ### For analysts: the lists against chance by year, crossers found and missed by group, and ROC-AUC inside each giving level
>
> The tables give the top 149 names against a random list in each test
> year, the test years together at two list sizes, the crossers found
> and missed by giving level and band history, and ROC-AUC inside each
> giving level.
>
> | outcome_fy | rows | crossers | not_crossing_pct | model_hits_149 | rule_hits_149 | chance_hits_149 | model_times_chance |
> |:---|---:|---:|---:|---:|---:|---:|---:|
> | 2011 | 13,663 | 10 | 99.93 | 6.0 | 6.0 | 0.11 | 55 |
> | 2012 | 14,464 | 13 | 99.91 | 11.0 | 11.5 | 0.13 | 82 |
> | 2013 | 14,163 | 20 | 99.86 | 13.0 | 13.0 | 0.21 | 62 |
> | 2014 | 14,392 | 24 | 99.83 | 16.0 | 16.0 | 0.25 | 64 |
> | 2015 | 17,899 | 23 | 99.87 | 17.0 | 17.0 | 0.19 | 89 |
> | 2016 | 16,900 | 16 | 99.91 | 11.0 | 11.0 | 0.14 | 78 |
> | 2017 | 16,253 | 28 | 99.83 | 19.0 | 18.5 | 0.26 | 74 |
> | 2018 | 19,743 | 66 | 99.67 | 38.0 | 37.2 | 0.50 | 76 |
> | 2019 | 21,980 | 41 | 99.81 | 28.9 | 24.5 | 0.28 | 104 |
> | 2020 | 25,054 | 55 | 99.78 | 38.0 | 37.2 | 0.33 | 116 |
> | 2021 | 27,937 | 45 | 99.84 | 25.0 | 22.1 | 0.24 | 104 |
> | 2022 | 30,843 | 55 | 99.82 | 32.0 | 28.7 | 0.27 | 120 |
> | 2024 | 32,456 | 10 | 99.97 | 4.0 | 4.0 | 0.05 | 87 |
> | 2025 | 32,032 | 8 | 99.98 | 4.0 | 4.3 | 0.04 | 107 |
> | 2026 | 32,135 | 24 | 99.93 | 9.0 | 9.0 | 0.11 | 81 |
>
> The top 149 names against simple chance, by test year: crossers found
> by the model, by the rule and by a random list
>
> | list_size | test_years | crossers | model_hits | rule_hits | chance_hits | model_precision_pct | rule_precision_pct | chance_precision_pct | model_share_of_crossers_pct | model_times_chance | rule_times_chance |
> |---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
> | 149 | 15 | 438 | 271.9 | 260.0 | 3.1 | 12.2 | 11.6 | 0.14 | 62.1 | 88 | 84 |
> | 658 | 15 | 438 | 354.0 | 338.4 | 13.7 | 3.6 | 3.4 | 0.14 | 80.8 | 26 | 25 |
>
> The fifteen test years together: the model, the rule and a random list
> at two list sizes
>
> | group | pool_rows_a_year | crossers | in_top_149 | in_top_658 | missed_by_top_658 | missed_pct |
> |:---|---:|---:|---:|---:|---:|---:|
> | \$1-249, in the band before | 42 | 3 | 0.0 | 0 | 3 | 100 |
> | \$1-249, never in the band | 20,565 | 55 | 0.0 | 0 | 55 | 100 |
> | \$250-599, in the band before | 23 | 17 | 7.0 | 17 | 0 | 0 |
> | \$250-599, never in the band | 1,214 | 77 | 0.0 | 51 | 26 | 34 |
> | \$600-1,199, in the band before | 33 | 154 | 154.0 | 154 | 0 | 0 |
> | \$600-1,199, never in the band | 116 | 132 | 110.9 | 132 | 0 | 0 |
>
> The crossers of the fifteen test years by giving level and band
> history: found in the model’s top 149 and top 658 names, and missed
>
> | level       | test_years_with_a_crosser | crossers | model_roc_auc | rule_roc_auc |
> |:------------|--------------------------:|---------:|--------------:|-------------:|
> | \$1-249     |                        12 |       58 |         0.663 |        0.585 |
> | \$250-599   |                        15 |       94 |         0.700 |        0.609 |
> | \$600-1,199 |                        15 |      286 |         0.724 |        0.674 |
>
> ROC-AUC inside each giving level, within each test year, the fifteen
> test years together

<div id="fig-hits-curve">

<img src="model_final_figures/fig-hits-curve-1.png"
data-fig-alt="Three lines of crossers found against the number of names listed each year, up to 1,000 names. The model&#39;s line and the rule&#39;s line rise fast and then flatten, close together all the way. The random list&#39;s grey line stays near the bottom. Marks on the model&#39;s line at 149, 658 and 875 names, and labels at 149 and 658 give the three counts."
alt="Three lines of crossers found against the number of names listed each year, up to 1,000 names. The model&#39;s line and the rule&#39;s line rise fast and then flatten, close together all the way. The random list&#39;s grey line stays near the bottom. Marks on the model&#39;s line at 149, 658 and 875 names, and labels at 149 and 658 give the three counts." />

Figure 19: Hits against list length for the model, the rule and a random
list. Ties at the cut are shared in proportion. The counts have no
range. Synthetic data. The officer trial was invented for teaching.

</div>

<div id="fig-versus-chance">

<img src="model_final_figures/fig-versus-chance-1.png"
data-fig-alt="Two groups of three bars, for the top 149 and the top 658 names a year. In each group the model&#39;s bar and the rule&#39;s bar are close in height and many times taller than the random list&#39;s bar, which is a sliver. Each bar carries its share, and the first two carry how many times a random list they found."
alt="Two groups of three bars, for the top 149 and the top 658 names a year. In each group the model&#39;s bar and the rule&#39;s bar are close in height and many times taller than the random list&#39;s bar, which is a sliver. Each bar carries its share, and the first two carry how many times a random list they found." />

Figure 20: The model, the rule and a random list at two list sizes. The
counts have no range. Synthetic data. The officer trial was invented for
teaching.

</div>

**At 149 names a year, the model found 272 of the 438 crossers, the rule
260 and a random list about 3**
(<a href="#fig-hits-curve" class="quarto-xref">Figure 19</a>). These are
the 15 test years together. At 658 names a year the counts were 354, 338
and about 14.

**The model’s edge over the rule is small.** At 149 names a year, the
model’s lists found 12 more crossers than the rule’s in 15 years, or 0.8
of a crosser a year.

**Both lists pass the slide’s test by a wide margin**
(<a href="#fig-versus-chance" class="quarto-xref">Figure 20</a>). Of the
model’s top 149 names a year, 12.2% crossed, and of the rule’s 11.6%. A
random list’s share is the base rate, 0.14%. So the model’s list found
88 times the crossers of a random list and the rule’s 84 times, against
the three times the problem statement asked for. At 658 names a year the
two lists found 26 and 25 times as many.

> [!TIP]
>
> ### For analysts: ROC and precision-recall curves, and PR-AUC
>
> <a id="concept-pr-auc"></a>
>
> The two classic curves, for readers who expect them. Each is the mean
> of the yearly forward-test curves of its period.
>
> <div id="fig-roc-pr">
>
> <img src="model_final_figures/fig-roc-pr-1.png"
> data-fig-alt="Four panels. Above, ROC curves for the two periods: the model&#39;s and the rule&#39;s curves rise steeply and nearly overlap, far above a grey diagonal. Below, precision-recall curves for the same periods: both start high and drop fast, with the model&#39;s line well above the rule&#39;s at the start. Each panel prints the mean scores of the two scorers."
> alt="Four panels. Above, ROC curves for the two periods: the model&#39;s and the rule&#39;s curves rise steeply and nearly overlap, far above a grey diagonal. Below, precision-recall curves for the same periods: both start high and drop fast, with the model&#39;s line well above the rule&#39;s at the start. Each panel prints the mean scores of the two scorers." />
>
> Figure 21: ROC and precision-recall curves of the model and the rule,
> each the mean of the yearly curves of its period. The grey diagonal is
> a random list. Synthetic data. The officer trial was invented for
> teaching.
>
> </div>
>
> **PR-AUC and its base rate.** Precision-recall area under the curve
> (PR-AUC) shows how pure the list is. Precision is the share of names
> that crossed. Walk down the ranked list, and each time a crosser
> appears, note the share of names so far that crossed. PR-AUC is the
> average of those shares, so it is high only when crossers come early.
> A ranking with no skill scores the share of crossers, not 0.5. So
> PR-AUC is always read beside that base rate. A base rate that changes
> from year to year makes scores from different years hard to compare,
> and the trial years show such a change. With few crossers, one name
> can move the score a lot.
>
> Over FY2011 to FY2022, the mean ROC-AUC was 0.954 for the model and
> 0.951 for the rule
> (<a href="#fig-roc-pr" class="quarto-xref">Figure 21</a>). The mean
> PR-AUC was 0.254 against 0.180. The two rank the whole list alike, and
> the model’s list is purer at the very top.

### The crossers the list finds and misses

The last figure splits the crossers of the test years by where they
started, and shows which of them the model’s list found.

<div id="fig-blind-spot">

<img src="model_final_figures/fig-blind-spot-1.png"
data-fig-alt="Six horizontal stacked bars, one for each giving level and band history. Each bar splits that group&#39;s crossers into those in the model&#39;s top 149 names, those in names 150 to 658, and those the top 658 missed. Beside each bar, how many the model&#39;s list missed and how many the rule&#39;s list missed. The two bars for the top giving level are all found by both lists, the two for the lowest level are all missed by both, and the bar for $250 to $599 never in the band is partly missed, more by the rule."
alt="Six horizontal stacked bars, one for each giving level and band history. Each bar splits that group&#39;s crossers into those in the model&#39;s top 149 names, those in names 150 to 658, and those the top 658 missed. Beside each bar, how many the model&#39;s list missed and how many the rule&#39;s list missed. The two bars for the top giving level are all found by both lists, the two for the lowest level are all missed by both, and the bar for $250 to $599 never in the band is partly missed, more by the rule." />

Figure 22: Crossers the model’s list found and missed, with the rule’s
misses beside each bar. Ties at the cut are shared, so some counts are
fractions rounded. The counts have no range. Synthetic data. The officer
trial was invented for teaching.

</div>

**The top of the list finds crossers at \$600 to \$1,199 and misses
every crosser who started under \$250**
(<a href="#fig-blind-spot" class="quarto-xref">Figure 22</a>). Of the
438 crossers of the test years, the model’s top 658 names a year missed
84 and the rule’s missed 100. Of the model’s misses, 58 gave under
\$250, and the list found none of the crossers who started there. Among
people at \$250 to \$599 who were never in the band, it missed 26 of 77.
Every crosser at \$600 to \$1,199 was in the top 658 names.

**The jump from a small gift into the band is the rarest event, and
neither list of this size reaches it.** The lowest giving level had
35,139 givers in FY2026 alone
(<a href="#fig-givers-2026" class="quarto-xref">Figure 2</a>). Whether
PBS Utah’s real records could predict this jump is unknown.

**The model adds a base chance for each person, which the rule can’t
give and Model 2 needs.** The ranking itself is close to the rule’s, and
a little ahead at the top of the list.

> [!NOTE]
>
> ### Why this target and this model
>
> **Other targets.** Dollars next year, \$600 or more, moving up a
> level, staying in the band and a three-year window were all considered
> as targets. The project’s review of ranking methods and its comparison
> of larger samples tried each of these. Each tied a simple rule or
> scored at chance, apart from a three-year window, where the comparison
> of larger samples found a model ahead of the rule.
>
> **Other estimators.** Random forests, boosted trees, two neural
> networks, and survival and repeat-giving models were considered. The
> same review found that each tied logistic regression or did worse, on
> earlier sets of rows.
>
> **Rare-event methods.** Firth’s correction, ridge, class weights and
> case-control sampling were considered. The project’s rare-event
> analysis found that they return nearly the same list, and that
> weighting or sampling makes the predicted counts worse.
>
> **Outlier scores.** The rare-event analysis found that they find far
> fewer crossers.
>
> **A wider pool of all givers.** The rare-event analysis found it
> easier and less useful, because the top of that list is people already
> in the band.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: Model 1’s
>   odds ratios, with giving level far ahead of every other input. In
>   the FY2026 forward test, the model’s ROC-AUC was 0.886 against the
>   rule’s 0.809, and each had 9 of the 24 crossers in its top 149
>   names. Cross-validation gave 0.928 against 0.918. Before the trial
>   the model predicted 353 crossers and 396 occurred. Over the 15 test
>   years, the top 149 names a year found 272 crossers for the model,
>   260 for the rule and about 3 for a random list. The model’s top 658
>   names missed 84 crossers and the rule’s 100.
> - **Inferred.** Reasoned from measured results: the model is a little
>   ahead of the rule, and the lead is small. The drop in crossing with
>   no contact is at least partly built into the synthetic trial.
>   Officers’ picks may carry information the giving record lacks.
>   Scores on real records will probably be lower than here.
> - **Assumed.** Taken without evidence here: that the future behaves
>   like the past, though the trial years did not. That these tables
>   resemble PBS Utah’s real systems.

## Model 2: what officer contact adds

**Contacted nominees reached the band more often than held-out nominees,
and the gap is largest near the band. It is what contact adds only if
the gap is crossing added and not crossing moved.** Part 1 shows why
that condition matters
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
Only Model 2’s evidence supports causal words in this document, and they
are used only about officer contact in this trial. The design of the
trial is in <a href="#fig-trial-grid" class="quarto-xref">Figure 11</a>,
and the [randomized holdout](#concept-randomized-holdout) is explained
beside it. A tier is the nominee’s giving level in the selection year.

### Band givers in the two arms

> [!TIP]
>
> ### For analysts: band givers by tier and arm, as a table
>
> The effect column is in percentage points. The range is Newcombe’s,
> for the gap between two arms. The last column is 100 divided by the
> effect. For the two lower tiers the range includes zero, so that
> column is arithmetic and not a finding.
>
> | tier        | held_out | contacted   | effect |  low | high | contacts_per_extra_donor |
> |:------------|:---------|:------------|-------:|-----:|-----:|-------------------------:|
> | \$1-249     | 0 of 177 | 5 of 550    |    0.9 | -1.3 |  2.1 |                    110.0 |
> | \$250-599   | 3 of 138 | 24 of 380   |    4.1 | -0.4 |  7.4 |                     24.1 |
> | \$600-1,199 | 5 of 57  | 56 of 198   |   19.5 |  7.8 | 27.8 |                      5.1 |
> | All         | 8 of 372 | 85 of 1,128 |    5.4 |  2.9 |  7.4 |                     18.6 |
>
> Band givers next year by tier in adopted strata, with the effect of
> contact in points

<div id="fig-arms-by-tier">

<img src="model_final_figures/fig-arms-by-tier-1.png"
data-fig-alt="Two panels that share four rows: all nominees and the three giving tiers. On the left, two points in each row show the share of contacted and of held-out nominees who reached the band the next year, each labelled with its count and share. In every row the contacted point is to the right of the held-out point. On the right, a green point with a range line shows the gap between the arms in each row. The gap is widest in the second row, and the ranges of the two lowest tiers cross zero."
alt="Two panels that share four rows: all nominees and the three giving tiers. On the left, two points in each row show the share of contacted and of held-out nominees who reached the band the next year, each labelled with its count and share. In every row the contacted point is to the right of the held-out point. On the right, a green point with a range line shows the gap between the arms in each row. The gap is widest in the second row, and the ranges of the two lowest tiers cross zero." />

Figure 23: Band givers by arm and tier, and the gap between the arms.
Each row rests on few held-out band givers. Synthetic data. The officer
trial was invented for teaching.

</div>

**In the adopted strata, 8 of 372 held-out nominees gave in the band the
next year (2.2%), against 85 of 1,128 contacted nominees (7.5%).**
<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a> shows the
two arms and the gap between them. The gap is 5.4 points, with a 95%
range of 2.9 to 7.4 points. A point is one percentage point, the gap
between two shares. The range comes from Newcombe’s method, which suits
small counts. The gap is what contact added if it is crossing added and
not crossing moved.

**The gap depends on how close a person already is to the band.** Among
nominees who gave \$600 to \$1,199, 56 of 198 contacted nominees reached
the band, against 5 of 57 held out. That gap is 19.5 points, with a
range of 7.8 to 27.8. At \$250 to \$599 it is 4.1 points (24 of 380
contacted, 3 of 138 held out), with a range of -0.4 to 7.4. At \$1 to
\$249 it is 0.9 points (5 of 550 contacted, 0 of 177 held out), with a
range of -1.3 to 2.1. Across all nominees, the gap means about 5 more
band givers for every 100 contacts, if it is crossing added. The ranges
of the two lower tiers include zero, so a count of contacts for each
added band giver by tier would claim too much.

**Each result rests on few held-out band givers.** The row for all
nominees rests on 8. The \$600 to \$1,199 row rests on 5, the \$250 to
\$599 row on 3, and the lowest tier on 0. Read the ranges before the
point estimates.

### The result against chance alone

> [!TIP]
>
> ### For analysts: the same gap from a regression that allows for repeat nominees, and the randomization test’s p-value
>
> <a id="concept-linear-probability"></a>
>
> The first table is a linear regression of the band on contact, with
> stratum fixed effects and a range clustered by person. The second
> gives the raw gap in points and the exact randomization p-value.
>
> | term      | estimate | std.error | conf.low | conf.high | p.value |
> |:----------|---------:|----------:|---------:|----------:|:--------|
> | contacted |   0.0538 |     0.011 |   0.0323 |    0.0754 | 1.2e-06 |
>
> Effect of contact on band giving: linear probability model with
> stratum fixed effects
>
> | effect_points | randomization_p |
> |--------------:|----------------:|
> |          5.38 |         0.00017 |
>
> Raw effect of contact in points, and its exact randomization p-value
>
> **The linear probability model**
>
> **What it is.** A linear probability model fits an ordinary
> straight-line regression to an outcome that is 0 or 1, here whether a
> nominee gave in the band. The coefficient on contact is the change in
> the share of band givers, in points.
>
> **Why it is used here.** It reads directly in the unit a budget needs,
> and with the same split in every stratum it equals the raw gap between
> the two arms. Its range can also be made robust to repeat nominees,
> which a plain count cannot do.
>
> **Main assumption.** The model fits one gain in points for everyone.
> When the gain differs, as it does across tiers, the coefficient is the
> average gain over the nominees in the fit. Shares far from 0 or 1 suit
> a straight line best.
>
> **What would break it.** A fit that mixes people with very different
> base chances would let the line predict shares below 0 or above 1.
> That is why Model 2 carries the gap to new people as an odds ratio and
> uses points only as a summary.

<div id="fig-randomization">

<img src="model_final_figures/fig-randomization-1.png"
data-fig-alt="A bar chart of grey bars shaped like a bell and centred near zero, on an axis of the gap between the arms in points. A green vertical line far to the right of the bars marks the gap seen in the trial, with a note beside it."
alt="A bar chart of grey bars shaped like a bell and centred near zero, on an axis of the gap between the arms in points. A green vertical line far to the right of the bars marks the gap seen in the trial, with a note beside it." />

Figure 24: The exact randomization distribution of the gap between the
arms. The test shows that chance in the draw alone would almost never
give this gap. It does not tell crossing added from crossing moved.
Synthetic data. The officer trial was invented for teaching.

</div>

**The draw alone does not explain the gap.** If contact did nothing, the
band givers would be the same people whatever the draw was. An exact
randomization test counts every way the draw could have come out in the
12 adopted strata
(<a href="#fig-randomization" class="quarto-xref">Figure 24</a>). A gap
as far from zero as 5.4 points comes up about once in 5,700 draws.

> [!NOTE]
>
> ### Concept: exact randomization test
>
> <a id="concept-randomization-test"></a>
>
> **What it is.** Suppose contact did nothing. Then each stratum’s band
> givers are fixed, and only the draw decides how many end up in the
> held-out group. That count follows a known distribution, the
> hypergeometric. Combining the strata gives the exact distribution of
> the total. The p-value is the chance, under the draw alone, of a gap
> at least as far from zero as the one seen.
>
> **Why it is used here.** With so few band givers among the held-out
> nominees, approximations based on large samples can mislead. This test
> is exact and assumes nothing beyond the draw.
>
> **Main assumption.** The draw was random inside each stratum, and a
> person’s outcome doesn’t depend on who else was contacted.
>
> **What would break it.** Held-out nominees who were contacted anyway,
> or a draw that wasn’t random. The test also says only whether zero is
> a plausible gap. It gives no range for the size of the gap.

The test speaks to chance in the draw. It cannot tell crossing added
from crossing moved, because both readings leave the draw random.

### Other outcomes, credits and dollars

> [!TIP]
>
> ### For analysts: other outcomes, credits and own money, as tables
>
> Each row is the same regression on another outcome: contact, with
> stratum fixed effects and a range clustered by person. The dollar rows
> count next year’s figure up to a cap unless they say no cap.
>
> | outcome | rows | held_out_average | effect | low | high |
> |:---|---:|---:|---:|---:|---:|
> | In the band next year, points | 1,500 | 2.2 | 5.4 | 3.2 | 7.5 |
> | Gave \$600 or more next year, points | 1,500 | 10.5 | 8.0 | 4.1 | 12.0 |
> | Gave less than in the selection year, or nothing, points | 1,500 | 37.1 | -5.1 | -10.7 | 0.5 |
> | Gave nothing next year, points | 1,500 | 14.5 | -2.7 | -6.8 | 1.4 |
> | Change in dollars, next year’s total capped at \$2,500 | 1,500 | -18.5 | 77.4 | 42.0 | 112.9 |
> | Change in own money, capped at \$2,500 | 1,500 | -40.3 | 22.9 | 2.0 | 43.8 |
> | Change in dollars, no cap | 1,500 | 172.4 | -81.3 | -358.2 | 195.5 |
> | In the band next year, selection years FY2023 and FY2024, points | 750 | 1.1 | 5.3 | 2.7 | 7.9 |
> | In the band two years out, the same nominations, points | 750 | 2.7 | 2.3 | -0.5 | 5.0 |
>
> Effect of contact on other outcomes: the headline regression, one
> outcome at a time
>
> | outcome | rows | held_out_average | effect | low | high |
> |:---|---:|---:|---:|---:|---:|
> | Had a soft credit next year, points | 1,500 | 9.7 | 6.3 | 2.7 | 9.8 |
> | Credit dollars next year, capped at \$2,500 | 1,500 | 61.5 | 66.5 | 30.0 | 102.9 |
> | Own money next year, capped at \$2,500 | 1,500 | 140.3 | 20.8 | 0.8 | 40.7 |
> | Change in own money, no cap | 1,500 | -40.3 | 25.0 | 2.8 | 47.2 |
>
> Effect of contact on soft credits and own money the next year: the
> headline regression on four more outcomes

<div id="fig-outcomes">

<img src="model_final_figures/fig-outcomes-1.png"
data-fig-alt="Three stacked panels of green points with range lines and a vertical line at zero: four outcomes in percentage points, six outcomes in dollars per nominee, and two band outcomes for nominees of two selection years. Most ranges are to one side of zero. One dollar row, all credit with no cap, has a very wide range across zero. In the last panel the second row is closer to zero than the first."
alt="Three stacked panels of green points with range lines and a vertical line at zero: four outcomes in percentage points, six outcomes in dollars per nominee, and two band outcomes for nominees of two selection years. Most ranges are to one side of zero. One dollar row, all credit with no cap, has a very wide range across zero. In the last panel the second row is closer to zero than the first." />

Figure 25: Other outcomes of the trial, in points and in dollars. All
credit counts soft credits and own money leaves them out. Neither is new
money. The dollar rows cap different amounts, so they do not add up.
Synthetic data. The officer trial was invented for teaching. What
contact adds assumes the trial’s gap is crossing added, not crossing
moved.

</div>

**A wider target gives a second result, and nothing shows harm one year
out.** Contacted nominees gave \$600 or more 8.0 points more often than
held-out nominees, with a 95% range of 4.1 to 12.0
(<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>). The share
who gave less than in the selection year, or nothing, moved by -5.1
points, with a range of -10.7 to 0.5. The share who gave nothing moved
by -2.7 points, with a range of -6.8 to 1.4. Both ranges include zero.

**Contacted nominees also had a soft credit more often.** A soft credit
is an organization’s gift, recorded on the person who brought the
organization to PBS Utah. Contacted nominees had a soft credit the next
year 6.3 points more often, with a range of 2.7 to 9.8.

**Contacted nominees gave more dollars when credits count, and the
result depends on the cap.** All credit means the nominee’s total, which
counts soft credits. Own money means the nominee’s own payments only.
The dollar rows count next year’s total up to \$2,500, so a few very
large totals can’t set the result. With that cap, the change from the
selection year was \$77 higher with contact counting all credit (range
\$42 to \$113). It was \$23 higher counting own money (range \$2 to
\$44). Next year’s credit dollars were \$66 higher (range \$30 to
\$103), and next year’s own money \$21 higher (range \$1 to \$41).
Neither figure is new money, and each is what contact adds only if the
gap is crossing added and not crossing moved.

**Without the cap, the trial can’t say that all-credit dollars rose.**
With no cap, the gap is -\$81 counting all credit (range -\$358 to
\$195) and \$25 counting own money (range \$3 to \$47). A few very large
totals swing the all-credit figure, and its range includes zero. The
own-money gap is what contact adds only if the gap is crossing added and
not crossing moved.

**The gap is not shown to last past a year.** The year after next is in
the data only for nominees selected in FY2023 and FY2024. For them, the
gap in band giving was 5.3 points the next year, with a range of 2.7 to
7.9. Two years out it was 2.3 points, with a range of -0.5 to 5.0, which
includes zero. Of the 36 contacted nominees of those years who reached
the band, 9 were in it a year later. Both rows rest on few held-out band
givers: 2 the next year and 5 two years out, of 186. Count the value of
a new band giver as one year’s worth.

### The effect as one odds ratio

> [!TIP]
>
> ### For analysts: the ratio tables, the two nominees above \$25,000, and the points one odds ratio implies by tier
>
> The ratios come from logistic and Poisson regressions with tier and
> stratum held fixed, and their ranges are clustered by person. The last
> table gives the headline, the line with all held-out nominees and the
> outcome “\$600 or more”.
>
> | ratio                    | estimate |  low | high |      p |
> |:-------------------------|---------:|-----:|-----:|-------:|
> | Odds ratio               |     4.12 | 1.92 | 8.81 | 0.0003 |
> | Risk ratio               |     3.41 | 1.70 | 6.82 | 0.0005 |
> | Odds ratio, no upper cap |     3.22 | 1.60 | 6.47 | 0.0010 |
>
> Effect of contact as a ratio, with intervals clustered by person
>
> | tier        | arm      | sel_total | next_total |
> |:------------|:---------|----------:|-----------:|
> | \$600-1,199 | Held out |       600 |     39,212 |
> | \$600-1,199 | Held out |       600 |     34,825 |
>
> Adopted nominees who gave more than \$25,000 the next year
>
> | tier        | estimate | conf.low | conf.high |
> |:------------|---------:|---------:|----------:|
> | \$1-249     |      0.6 |      0.0 |       1.2 |
> | \$250-599   |      4.8 |      2.6 |       7.1 |
> | \$600-1,199 |     19.5 |     11.5 |      27.5 |
> | All         |      5.3 |      3.2 |       7.3 |
>
> Effect of contact in points implied by one odds ratio
>
> | ratio                                             | estimate |  low | high |      p |
> |:--------------------------------------------------|---------:|-----:|-----:|-------:|
> | Headline: band, adopted portfolios                |     4.12 | 1.92 | 8.81 | 0.0003 |
> | Robustness: band, all 992 held out                |     3.60 | 1.93 | 6.72 | 0.0001 |
> | Second outcome: \$600 or more, adopted portfolios |     2.54 | 1.60 | 4.02 | 0.0001 |
>
> Odds ratio for contact: the headline, a robustness line and a second
> outcome, intervals clustered by person

<div id="fig-odds-ratios">

<img src="model_final_figures/fig-odds-ratios-1.png"
data-fig-alt="Four points with range lines on a log axis, all to the right of a vertical line at 1. The top point, the headline, is in full green and is the furthest right. The three checks below it are in a lighter green, and each check&#39;s point is inside the headline&#39;s range."
alt="Four points with range lines on a log axis, all to the right of a vertical line at 1. The top point, the headline, is in full green and is the furthest right. The three checks below it are in a lighter green, and each check&#39;s point is inside the headline&#39;s range." />

Figure 26: Model 2’s headline and its checks. The row with all held-out
nominees is a robustness line, not the headline. Synthetic data. The
officer trial was invented for teaching. What contact adds assumes the
trial’s gap is crossing added, not crossing moved.

</div>

**The headline is one [odds ratio](#concept-odds-ratio), 4.12, with a
95% range of 1.92 to 8.81.** If the gap between the arms is crossing
added and not crossing moved, contact multiplies the odds of reaching
the band by about that factor
(<a href="#fig-odds-ratios" class="quarto-xref">Figure 26</a>). The fit
uses the adopted strata with tier and stratum held fixed. Its range is
[clustered by person](#concept-clustered-se), because a person nominated
in more than one year is in more than one row.

> [!NOTE]
>
> ### Concept: fixed effects for strata
>
> <a id="concept-fixed-effects"></a>
>
> **What it is.** A fixed effect gives each group its own starting level
> in the fit. Here a group is a stratum, one portfolio in one year.
> Contacted nominees are then compared only with held-out nominees from
> the same portfolio and year.
>
> **Why it is used here.** The draw happened inside each stratum, so the
> fair comparison is inside it too. Portfolios and years differ in how
> often their nominees reach the band, and the fixed effects keep those
> differences out of the gap between the arms.

The same gap can be stated as points, as a risk ratio or as an odds
ratio.

> [!NOTE]
>
> ### Concept: risk ratio, odds ratio and percentage points
>
> <a id="concept-ratios-and-points"></a>
>
> **What it is.** Points are the change in a share. Here the held-out
> share was 2.2% and the contacted share was 7.5%, so the gap is 5.4
> points. A risk ratio divides one chance by the other and says how many
> times as high it is. An odds ratio divides the odds, where odds are
> the chance divided by one minus the chance.
>
> **Why it is used here.** Points convert straight into contacts per
> added band giver, so a budget needs them. The odds ratio is the one
> carried to new people. It is a single number that applies at any base
> chance, and it can never push a chance past 100%. Points can’t do
> that, because the same ratio gives a different gain at each base
> chance.
>
> **Main assumption.** One ratio fits people at every base chance. The
> trial can check this only coarsely, with three tiers.
>
> **What would break it.** An effect of contact that differs for
> different kinds of people. This document tests this for former band
> givers and finds no evidence of it.

**The checks agree with the headline.** With all 992 held-out nominees,
the odds ratio is 3.60, with a range of 1.93 to 6.72. That design rests
on 22 held-out band givers, where the headline rests on 8 among 372
held-out nominees. It is a robustness line only, because the extra
held-out nominees are in strata the random draw does not protect. The
outcome “\$600 or more” gives 2.54, with a range of 1.60 to 4.02. The
band with no \$25,000 upper edge gives 3.22, with a range of 1.60 to
6.47. Each check’s estimate is inside the headline’s range.

### The gain for one person

> [!TIP]
>
> ### For analysts: the gain at four base chances
>
> The table applies the headline odds ratio to four base chances, and
> its caption gives the turning point.
>
> | p0   | uplift_points | contacts_per_extra_donor |
> |:-----|--------------:|-------------------------:|
> | 0.5% |           1.5 |                     65.5 |
> | 2%   |           5.7 |                     17.4 |
> | 5%   |          12.8 |                      7.8 |
> | 8.8% |          19.6 |                      5.1 |
>
> Uplift from one odds ratio at different base chances; uplift peaks at
> a base chance of 33%

<div id="fig-uplift-curve">

<img src="model_final_figures/fig-uplift-curve-1.png"
data-fig-alt="A green curve that rises steeply from zero and flattens to a peak near the right edge of an axis that runs to 40%, inside a wide light green band. Three marked points on the curve carry their gains, and notes name the odds ratio of the curve and of each edge of the band. A note at the bottom right says how few pool rows have a base chance above 20%."
alt="A green curve that rises steeply from zero and flattens to a peak near the right edge of an axis that runs to 40%, inside a wide light green band. Three marked points on the curve carry their gains, and notes name the odds ratio of the curve and of each edge of the band. A note at the bottom right says how few pool rows have a base chance above 20%." />

Figure 27: The gain from contact as a function of the base chance.
Sorting people by gain or by base chance picks nearly the same names,
because almost no one is beyond the turning point. Synthetic data. The
officer trial was invented for teaching. What contact adds assumes the
trial’s gap is crossing added, not crossing moved.

</div>

**The gain from contact for one person is the odds ratio applied to that
person’s base chance.** Model 1 supplies the base chance, the chance of
reaching the band with no contact. The gain is the change contact makes
for one person, if the trial’s gap is crossing added
(<a href="#fig-uplift-curve" class="quarto-xref">Figure 27</a>). At a
base chance of 2% the gain is 5.7 points. At 8.8% it is 19.6 points. The
band around the curve runs from the odds ratio 1.92 to 8.81, the two
ends of its range.

> [!NOTE]
>
> ### Concept: uplift and ranking by expected gain
>
> <a id="concept-uplift"></a>
>
> **What it is.** Uplift is a person’s chance of reaching the band with
> contact minus the chance without it. To find it, turn the base chance
> into odds, multiply by the odds ratio, turn the result back into a
> chance, and subtract the base chance.
>
> **Why it is used here.** Contact costs an officer’s time, and it is
> spent to change an outcome. It isn’t spent to find people who would
> give anyway. Someone almost sure to give has little uplift, and so
> does someone with almost no chance. Ranking by uplift sends each
> contact where it changes the most.
>
> **Main assumption.** The odds ratio from the trial carries over to
> people who weren’t in it, and Model 1’s base chance is about right for
> them.
>
> **What would break it.** A ratio that differs for the people being
> ranked, or a base chance that is wrong. Most people on the FY2027 list
> were never nominated, so the first can’t be checked for them in these
> data.

**The gain rises with the base chance for nearly everyone.** A
multiplier on tiny odds adds little. A person already likely to cross
has little room left. If the trial’s gap is crossing added, the gain is
largest, 34 points, at a base chance of 33%, the turning point. Almost
no one is beyond it: 304 of 511,628 untreated pool rows have a higher
base chance. So ranking by gain and ranking by base chance pick nearly
the same names. The gain applies one ratio to people the trial never
covered, and whether it carries over is assumed.

### The trial’s check on the gain ranking

> [!TIP]
>
> ### For analysts: contact by band history, and the odds ratio on Model 1’s scale
>
> The first tables compare the arms by band history and test for a
> different odds ratio for former band givers. The last two refit the
> odds ratio with Model 1’s base chance in place of tier, and set
> predicted band givers against those seen.
>
> | group                 |  rows | people |
> |:----------------------|------:|-------:|
> | All nominees          | 1,500 |  1,133 |
> | Ever in the band      |   152 |    111 |
> | Never in the band     | 1,348 |  1,025 |
> | Left 1 to 2 years ago |    77 |     62 |
>
> Adopted nominations by band history before the selection year
>
> | group | contacted | held_out | effect | low | high | odds_ratio | or_low | or_high | one_multiplier_predicts |
> |:---|:---|:---|---:|---:|---:|---:|---:|---:|---:|
> | All nominees | 85 of 1,128 | 8 of 372 | 5.4 | 2.9 | 7.4 | 3.71 | 1.78 | 7.73 | 6.14 |
> | Ever in the band | 46 of 120 | 5 of 32 | 22.7 | 4.6 | 35.2 | 3.36 | 1.21 | 9.33 | 27.63 |
> | Never in the band | 39 of 1,008 | 3 of 340 | 3.0 | 1.0 | 4.5 | 4.52 | 1.39 | 14.73 | 2.65 |
> | Left 1 to 2 years ago | 31 of 62 | 1 of 15 | 43.3 | 17.2 | 56.6 | 14.00 | 1.73 | 113.07 | 16.05 |
>
> Effect of contact by band history: points, the raw odds ratio, and the
> points one odds ratio predicts
>
> | ratio | estimate | low | high | p |
> |:---|---:|---:|---:|---:|
> | Ratio of odds ratios, ever against never in the band | 0.63 | 0.13 | 3.22 | 0.58 |
> | Odds ratio for people never in the band | 5.07 | 1.57 | 16.33 | 0.01 |
>
> Test of a different odds ratio for former band givers, clustered by
> person
>
> | ratio                                    | estimate |  low |  high |      p |
> |:-----------------------------------------|---------:|-----:|------:|-------:|
> | Tier and stratum held fixed              |     4.12 | 1.92 |  8.81 | 0.0003 |
> | Base chance and stratum held fixed       |     4.42 | 1.82 | 10.73 | 0.0010 |
> | Base chance held fixed, no stratum terms |     4.18 | 1.70 | 10.27 | 0.0018 |
>
> The odds ratio for contact on two scales, on the rows with a base
> chance
>
> | tier | arm | rows | observed | base_chance_alone | odds_ratio_tier_scale | odds_ratio_base_chance_scale |
> |:---|:---|---:|---:|---:|---:|---:|
> | \$1-249 | Held out | 177 | 0 | 0.03 | 0.03 | 0.03 |
> | \$1-249 | Contacted | 549 | 5 | 0.11 | 0.45 | 0.48 |
> | \$250-599 | Held out | 138 | 3 | 0.81 | 0.81 | 0.81 |
> | \$250-599 | Contacted | 380 | 24 | 2.43 | 9.55 | 10.22 |
> | \$600-1,199 | Held out | 57 | 5 | 5.40 | 5.40 | 5.40 |
> | \$600-1,199 | Contacted | 198 | 56 | 22.09 | 59.86 | 62.42 |
> | All | Held out | 372 | 8 | 6.24 | 6.24 | 6.24 |
> | All | Contacted | 1,127 | 85 | 24.63 | 69.85 | 73.11 |
>
> Observed band givers and the counts the rule predicts with each odds
> ratio

> [!TIP]
>
> ### For analysts: twelve groups of nominees, and the four groups by predicted gain
>
> The first table sets twelve groups of nominees against what the base
> chance and one odds ratio predict. The second sorts the nominees into
> four groups by predicted gain.
>
> | group | held_out | held_out_expected | contacted | rule_predicts | effect | predicted_effect |
> |:---|:---|---:|:---|---:|---:|---:|
> | All nominees | 8 of 372 | 6.2 | 85 of 1,127 | 69.9 | 5.4 | 4.0 |
> | Gave \$600 to \$1,199 | 5 of 57 | 5.4 | 56 of 198 | 59.9 | 19.5 | 19.1 |
> | Gave \$250 to \$599 | 3 of 138 | 0.8 | 24 of 380 | 9.5 | 4.1 | 1.9 |
> | Gave \$1 to \$249 | 0 of 177 | 0.0 | 5 of 549 | 0.4 | 0.9 | 0.1 |
> | Former band giver | 5 of 32 | 3.7 | 46 of 120 | 40.9 | 22.7 | 20.3 |
> | In the band in the last 3 years | 3 of 19 | 3.2 | 36 of 81 | 31.0 | 28.7 | 22.2 |
> | Soft credit this year | 1 of 41 | 2.1 | 31 of 158 | 32.1 | 17.2 | 12.8 |
> | DAF credit this year | 0 of 9 | 0.3 | 16 of 46 | 10.7 | 34.8 | 14.1 |
> | Given in 8 or more years | 8 of 198 | 4.5 | 69 of 597 | 52.7 | 7.5 | 5.6 |
> | Given in 3 or fewer years | 0 of 33 | 0.3 | 0 of 110 | 2.8 | 0.0 | 1.8 |
> | Gave less than the year before | 2 of 74 | 1.9 | 27 of 218 | 18.8 | 9.7 | 4.9 |
> | Contacted the year before too | 3 of 62 | 1.0 | 14 of 195 | 12.5 | 2.3 | 4.4 |
>
> Band givers by group: seen in each arm, and what the base chance and
> one odds ratio predict
>
> | predicted_gain | contacted | held_out | effect | predicted_effect | share_of_contacts | share_of_added |
> |:---|:---|:---|---:|---:|---:|---:|
> | 13.9 to 34.0 | 49 of 123 | 4 of 27 | 25.0 | 24.5 | 11 | 55 |
> | 3.8 to 13.9 | 15 of 108 | 3 of 42 | 6.7 | 9.5 | 10 | 13 |
> | 0.7 to 3.7 | 16 of 331 | 1 of 118 | 4.0 | 1.4 | 29 | 23 |
> | 0.0 to 0.7 | 5 of 565 | 0 of 185 | 0.9 | 0.1 | 50 | 9 |
>
> Effect of contact by predicted gain in points, highest gain first

<div id="fig-gain-groups">

<img src="model_final_figures/fig-gain-groups-1.png"
data-fig-alt="Two panels over four rows, the groups of predicted gain, with the highest gain at the top. On the left, the top row&#39;s gap is far to the right of zero and the other rows are near zero, and an open diamond marks the predicted gap in each row. On the right, the top group has a short grey bar for its share of the contacts and a long green bar for its share of the added band givers, and the bottom group has the reverse."
alt="Two panels over four rows, the groups of predicted gain, with the highest gain at the top. On the left, the top row&#39;s gap is far to the right of zero and the other rows are near zero, and an open diamond marks the predicted gap in each row. On the right, the top group has a short grey bar for its share of the contacts and a long green bar for its share of the added band givers, and the bottom group has the reverse." />

Figure 28: The trial’s gap by group of predicted gain. Each group has
very few held-out band givers, so the order of the rows is the finding.
The shares have no range, and only the top group’s gap has a range clear
of zero. Synthetic data. The officer trial was invented for teaching.
What contact adds assumes the trial’s gap is crossing added, not
crossing moved.

</div>

**The predicted gain sorts the trial’s gap.** In the tenth of nominees
with the highest predicted gain, the gap between the arms was 25.0
points, and the two models predicted 24.5
(<a href="#fig-gain-groups" class="quarto-xref">Figure 28</a>). If the
gap is crossing added, that tenth took 11% of the contacts and brought
55% of the added band givers, about 31 of 56. In the half with the
lowest predicted gain, the gap was 0.9 points. That half took 50% of the
contacts and brought 9% of the added band givers, about 5. The four
groups have 4, 3, 1 and 0 held-out band givers, so one row’s gap is
rough. The order of the rows is the finding. The tiers of
<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a> sort the
gap in much the same way, so this check does not show that the gain
ranking beats the fundraiser’s rule.

**The two models together predicted fewer band givers than the trial saw
among contacted nominees.** Among all contacted nominees, 85 reached the
band. The two models predicted 70, the sum over the same nominees of
Model 1’s base chance raised by the headline odds ratio. Read the gains
on the FY2027 list as a ranking first, and as a rough forecast of band
givers at best.

**The trial does not show that contact works better on former band
givers.** A former band giver was in the band in an earlier year and
gave less than \$1,200 in the selection year. The test of a different
odds ratio for them has a range that includes 1, and it rests on very
few held-out band givers. The odds ratio is about the same when Model
1’s base chance takes the place of tier. The two folds above give both
tables.

> [!NOTE]
>
> ### Why one odds ratio and this design
>
> Each item is the finding of an analysis of this project. None is run
> in this document.
>
> - **A different effect for each person** (causal forest, causal tree,
>   policy tree). The project’s review of starter models and its study
>   of person-level effect models found that, with so few held-out band
>   givers, they find the tier again and nothing more, or split on
>   noise.
> - **Person fixed effects.** The project’s Model 2 guide found them
>   pulled toward zero by how people are renominated.
> - **All held-out nominees as the headline.** This document’s own check
>   (<a href="#fig-odds-ratios" class="quarto-xref">Figure 26</a>) gives
>   a narrower range, but that design is not protected by the random
>   draw. It stays a robustness line.
> - **A contact effect read from campaign lists.** This document’s own
>   check shows that the lists follow that year’s giving
>   (<a href="#fig-lapsed" class="quarto-xref">Figure 10</a>).
> - **A model of who responds.** The project’s who-responds study looked
>   at many traits and found no group whose ratio clearly differs.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: 8 of 372
>   held-out and 85 of 1,128 contacted nominees reached the band, a gap
>   of 5.4 points with a range of 2.9 to 7.4. The exact test puts a gap
>   that large at about one draw in 5,700. The headline odds ratio is
>   4.12, with a range of 1.92 to 8.81, and its three checks agree. The
>   other outcomes and the four groups by predicted gain are measured
>   too.
> - **Inferred.** Reasoned from measured results: the holdout supports a
>   causal reading of the gap among nominees, in this invented trial. It
>   does not show whether the gap is crossing added or crossing moved.
>   One odds ratio is consistent with larger gaps near the band. The gap
>   is not shown to last two years out. List gains are a ranking first
>   and a rough forecast at best.
> - **Assumed.** Taken without evidence here: the draw was random and
>   held-out nominees got no contact. The gap is crossing added and not
>   crossing moved. A credit that follows a contact is money PBS Utah
>   would not otherwise have received. The odds ratio carries over to
>   people never nominated.

## The two models together: the FY2027 list

**Sorted by gain, the two models rank everyone who gave under \$1,200 in
FY2026, and about two thirds of the predicted gain is in the first 658
names.** Model 1 gives each person a base chance of reaching the band in
FY2027 with no contact, from one fit on every untreated pool row. Model
2’s odds ratio is applied to that chance to give the
[gain](#concept-uplift) from contact. The list is sorted by that gain,
so officers can work it from the top. Every figure in this section is a
projection for FY2027.

### The people on the list

> [!TIP]
>
> ### For analysts: the fit behind the base chance, the list by giving level, and the top of the list at three sizes and two crossing rates
>
> The list itself is not printed, because it would show person ids. It
> belongs in a dashboard, where PBS’s own picture of success puts a
> table of prospects. The tables below describe the fit behind the base
> chance and the list in summary.
>
> | training_rows | training_crossers | list_people | over_turning_point | highest_base_chance_pct | trial_era_odds_ratio |
> |---:|---:|---:|---:|---:|---:|
> | 511,628 | 625 | 38,221 | 12 | 39.2 | 0.49 |
>
> The final Model 1 fit and the FY2027 list
>
> | level | people | mean_base_chance_pct | mean_gain_points | sum_base_chances | sum_gains |
> |:---|---:|---:|---:|---:|---:|
> | \$1-249 | 35,139 | 0.01 | 0.04 | 4.79 | 14.90 |
> | \$250-599 | 2,600 | 0.35 | 1.06 | 9.07 | 27.53 |
> | \$600-1,199 | 482 | 6.86 | 13.34 | 33.05 | 64.30 |
>
> The FY2027 list by giving level in FY2026
>
> | top | from_600_1199 | from_250_599 | ever_in_band | band_givers_no_contact | extra_from_contact | contacts_per_extra_donor | lowest_gain_points |
> |---:|---:|---:|---:|---:|---:|---:|---:|
> | 149 | 149 | 0 | 71 | 21.7 | 33.9 | 4.4 | 14.1 |
> | 658 | 482 | 176 | 134 | 35.0 | 70.0 | 9.4 | 1.8 |
> | 875 | 482 | 393 | 137 | 36.2 | 73.6 | 11.9 | 1.5 |
>
> The top of the FY2027 list at three list sizes
>
> | top | band_givers_no_contact | extra_from_contact | contacts_per_extra_donor |
> |----:|-----------------------:|-------------------:|-------------------------:|
> | 149 |                   36.2 |               41.7 |                      3.6 |
> | 658 |                   62.3 |              104.4 |                      6.3 |
> | 875 |                   64.6 |              111.3 |                      7.9 |
>
> The top of the FY2027 list at the crossing rate of the years before
> the trial

<div id="fig-list-by-level">

<img src="model_final_figures/fig-list-by-level-1.png"
data-fig-alt="Two horizontal bars, each split into three shades of blue by giving level. The first bar, the people on the list, is almost all the lightest shade. The second bar, the predicted gain from contact, is more than half the darkest shade."
alt="Two horizontal bars, each split into three shades of blue by giving level. The first bar, the people on the list, is almost all the lightest shade. The second bar, the predicted gain from contact, is more than half the darkest shade." />

Figure 29: The FY2027 list by giving level. The gain is a prediction.
Synthetic data. The officer trial was invented for teaching. What
contact adds assumes the trial’s gap is crossing added, not crossing
moved.

</div>

**The list has 38,221 people, and most of them have almost no chance of
reaching the band.** People who gave under \$250 in FY2026 are 92% of
the list, and people who gave \$250 to \$599 are 7%
(<a href="#fig-list-by-level" class="quarto-xref">Figure 29</a>). The
482 people who gave \$600 to \$1,199 are only 1.3% of the list. Yet they
carry 60% of the gain the two models predict. The middle level carries
26% and the lowest 14%.

### Added band givers down the list

<div id="fig-added-curve">

<img src="model_final_figures/fig-added-curve-1.png"
data-fig-alt="Two stacked panels over the number of names contacted. Top: a green curve that climbs fast and then flattens inside a wide green band, with a lower blue line under it. Bottom: a grey line that swings at the start and then rises slowly."
alt="Two stacked panels over the number of names contacted. Top: a green curve that climbs fast and then flattens inside a wide green band, with a lower blue line under it. Bottom: a grey line that swings at the start and then rises slowly." />

Figure 30: Expected band givers down the list. These are sums of chances
and not named people. The range covers the odds ratio alone. Synthetic
data. The officer trial was invented for teaching. What contact adds
assumes the trial’s gap is crossing added, not crossing moved.

</div>

**A short list of 149 names already covers the people with the most to
gain.** With no contact, about 22 of the top 149 names are expected to
reach the band. If the gap between the arms is crossing added and not
crossing moved
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>),
contacting all of them is expected to add about 34 more
(<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>). These
counts are sums of chances, so they are expected values and not named
people.

**On the same condition, wider lists are expected to add more band
givers, at more contacts for each.** The top 658 names are expected to
add about 70 band givers, beside about 35 expected with no contact. At
875 names the figure is about 74. The curve flattens. All 38,221 names
together are expected to add about 107, and the first 658 names carry
66% of that. The list ranks everyone, so 149, 658 and 875 are only
points where the tables read results off the top.

**The size of the gain is uncertain, because it rests on few held-out
band givers.** On the same condition and across the 95% range of the
[odds ratio](#concept-odds-ratio), the top 149 names would add from 13
to 58 band givers. The top 658 would add from 25 to 137. The direction
is firmer than the size.

**The list applies the trial’s odds ratio to people who were not in the
trial.** People no officer ever nominated carry 24% of the top 149
names’ predicted gain and 47% of the top 658’s (the lower panel of
<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>). The trial
can’t check the effect on them. So the top 149 figure is safer than the
top 658 figure.
<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a> in Part 3
returns to this.

### The list at two crossing rates

<div id="fig-two-rates">

<img src="model_final_figures/fig-two-rates-1.png"
data-fig-alt="Two panels, for the top 149 and the top 658 names, each with two rows of paired points joined by a line. In each pair the open point, at the earlier rate, is to the right of the filled point. A thin green range line runs under the filled point of each added row."
alt="Two panels, for the top 149 and the top 658 names, each with two rows of paired points joined by a line. In each pair the open point, at the earlier rate, is to the right of the filled point. A thin green range line runs under the filled point of each added row." />

Figure 31: Expected band givers in the top of the list at two crossing
rates. The marks at the earlier rate and the no-contact marks have no
range. Synthetic data. The officer trial was invented for teaching. What
contact adds assumes the trial’s gap is crossing added, not crossing
moved.

</div>

**The base chance ranks well, but how high it runs is uncertain.** The
list uses the crossing rate of the trial years, because Model 1 has a
trial-era term. The rate of the years before the trial came back in
FY2026. At that rate the top 149 names would include about 36 band
givers with no contact, against 22
(<a href="#fig-two-rates" class="quarto-xref">Figure 31</a>). If the
trial’s gap is crossing added, contact would add about 42, against 34.
For the top 658 names the figures are 62 against 35 with no contact, and
104 against 70 added. Which rate FY2027 will follow is unknown. The
forward tests show that the ranking works, and the predicted counts were
the weaker part
(<a href="#fig-calibration" class="quarto-xref">Figure 17</a>).

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: the list has
>   38,221 people. The 482 people who gave \$600 to \$1,199 are 1.3% of
>   them.
> - **Inferred.** Reasoned from measured results: the two models put
>   about 22 expected band givers in the top 149 names with no contact,
>   and about 34 more if every name is contacted. Both are sums of
>   modeled chances for FY2027 and not counts seen, and so is every
>   other figure of this section. If the trial’s gap is crossing added,
>   sorting by gain is the right rule for spending contacts, because
>   gain is then what contact adds. Each gain is a chance of reaching
>   the band in FY2027 only.
> - **Assumed.** Taken without evidence here: that the trial’s odds
>   ratio carries over to people never nominated. That FY2027 follows
>   the trial-year crossing rate, or the earlier one, which
>   <a href="#fig-two-rates" class="quarto-xref">Figure 31</a> shows
>   side by side. That the gap between the arms is crossing added and
>   not crossing moved.

## Giving levels for each prospect

**The chance of a level is the chance of reaching the band times a
landing share.** PBS’s slide asks for the giving level each prospect
could reach next year, with \$1,000, \$5,000 and \$10,000 and up as
examples. The two models predict reaching the band, which starts at
\$1,200, so this section adds a level layer on top of them. Neither
model changes. The layer’s levels are \$2,000, \$5,000 and \$10,000 or
more, the amounts the yearly totals pile up on
(<a href="#fig-totals-comb" class="quarto-xref">Figure 6</a>). With no
contact, the chance of reaching the band is the base chance. With
contact, it is the base chance plus the [gain](#concept-uplift). A
landing share is the share of past crossers who reached a level or
higher the next year, worked out by band history. A level counts soft
credits, as the band does.

### The level a crosser reaches

> [!TIP]
>
> ### For analysts: landing shares, expected people at each level, and how high the chances go
>
> The first table gives the landing shares by band history. The second
> gives the expected people at each level in the top 149, 658 and 875
> names, and the third gives how high the chances go on the whole list.
>
> | band_history | crossers | above_25000 | landed_2000_or_more_pct | landed_5000_or_more_pct | landed_10000_or_more_pct |
> |:---|---:|---:|---:|---:|---:|
> | In the band before | 341 | 5 | 50.4 | 9.1 | 3.8 |
> | Never in the band | 439 | 2 | 26.7 | 2.5 | 0.9 |
>
> Landing shares: where past crossers landed, by band history, outcome
> years FY2001 to FY2026
>
> | top | band | band_contact | at_2000 | at_2000_contact | at_5000 | at_5000_contact | at_10000 | at_10000_contact |
> |---:|---:|---:|---:|---:|---:|---:|---:|---:|
> | 149 | 21.7 | 55.6 | 9.7 | 23.8 | 1.6 | 3.9 | 0.7 | 1.6 |
> | 658 | 35.0 | 105.1 | 13.5 | 38.1 | 2.0 | 5.4 | 0.8 | 2.2 |
> | 875 | 36.2 | 109.8 | 13.9 | 39.4 | 2.1 | 5.6 | 0.8 | 2.2 |
>
> Expected people at each level next year in the top of the FY2027 list,
> with no contact and if every name is contacted
>
> | level | highest_pct | people_at_25_pct | people_at_10_pct | people_at_5_pct | people_at_1_pct |
> |:---|---:|---:|---:|---:|---:|
> | The band, no contact | 39.2 | 31 | 65 | 187 | 530 |
> | The band, contacted | 72.6 | 85 | 403 | 522 | 2,158 |
> | \$2,000 or more, contacted | 36.6 | 45 | 70 | 183 | 549 |
> | \$5,000 or more, contacted | 6.6 | 0 | 0 | 33 | 82 |
> | \$10,000 or more, contacted | 2.8 | 0 | 0 | 0 | 69 |
>
> How high the chances go on the FY2027 list: the highest chance, and
> the people at or above each chance

<div id="fig-landing">

<img src="model_final_figures/fig-landing-1.png"
data-fig-alt="Two horizontal bars split into three shades of blue for the level reached the next year. The upper bar, people never in the band, is about three quarters the lightest shade. The lower bar, people in the band before, is about half the lightest shade and has a larger darkest segment. Labels at the bar ends give the share at $2,000 or more and the count at $5,000 or more."
alt="Two horizontal bars split into three shades of blue for the level reached the next year. The upper bar, people never in the band, is about three quarters the lightest shade. The lower bar, people in the band before, is about half the lightest shade and has a larger darkest segment. Labels at the bar ends give the share at $2,000 or more and the count at $5,000 or more." />

Figure 32: Landing shares by band history. The top level rests on few
crossers. The counts have no range. Synthetic data. The officer trial
was invented for teaching.

</div>

**Crossers who had been in the band before gave at the higher levels
more often.** The landing shares come from 780 crossers, each a year
under \$1,200 followed by a year of \$1,200 or more, in outcome years
FY2001 to FY2026
(<a href="#fig-landing" class="quarto-xref">Figure 32</a>). Of the 341
crossers who had been in the band before, 50% gave \$2,000 or more the
next year. Of the 439 crossers never in the band, 27% did.

**The top levels are the roughest part.** Only 42 crossers gave \$5,000
or more, and 17 gave \$10,000 or more. A few gifts could move those
shares. The landing shares also count the 7 crossers who gave more than
\$25,000, whom the band leaves out. That raises every share, and most at
\$10,000 or more, where they are 7 of the 17 crossers. So that level
means \$10,000 or more with no upper limit, which is wider than the
band.

### Expected people at each level

<div id="fig-level-totals">

<img src="model_final_figures/fig-level-totals-1.png"
data-fig-alt="Two panels, the top 149 and the top 658 names, each with four rows on a log axis: the band and the three higher levels. Each row has a blue point for no contact and a green point with a range line for every name contacted. The values fall from row to row, and the last two rows are near the left edge."
alt="Two panels, the top 149 and the top 658 names, each with four rows on a log axis: the band and the three higher levels. Each row has a blue point for no contact and a green point with a range line for every name contacted. The values fall from row to row, and the last two rows are near the left edge." />

Figure 33: Expected people at each giving level, with no contact and if
every name is contacted. The range leaves out the landing shares’ own
uncertainty. The three higher levels have no upper limit, so they are
wider than the band: 7 of the 17 past crossers at \$10,000 or more gave
more than \$25,000. Synthetic data. The officer trial was invented for
teaching. What contact adds assumes the trial’s gap is crossing added,
not crossing moved.

</div>

**In the top 149 names about 9.7 people are expected at \$2,000 or more
with no contact, and about 24 if every name is contacted.** These are
projections for FY2027, sums of chances and not named people
(<a href="#fig-level-totals" class="quarto-xref">Figure 33</a>). The
figures with contact assume the trial’s gap is crossing added and not
crossing moved
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>). In
the same names about 22 people are expected in the band with no contact,
and 56 with contact. With contact, about 3.9 are expected at \$5,000 or
more and 1.6 at \$10,000 or more. In the top 658 names the three figures
with contact are 38, 5.4 and 2.2. The two higher levels stay at a few
people in both lists.

### The spread of the \$2,000 chance

<div id="fig-level-spread">

<img src="model_final_figures/fig-level-spread-1.png"
data-fig-alt="Five green bars from light to dark, one for each group of chance from under 2% to 25% or more. The second bar is by far the tallest and the last two are short. Each bar carries its count of people, and a bracket over the last two bars gives their total."
alt="Five green bars from light to dark, one for each group of chance from under 2% to 25% or more. The second bar is by far the tallest and the last two are short. Each bar carries its count of people, and a bracket over the last two bars gives their total." />

Figure 34: The spread of one level chance. It is the chance of the band
times one of two landing shares, so it orders people almost as the band
chance does. The chances of \$5,000 and \$10,000 or more are not drawn
for people. The chances use the estimate of the odds ratio, and its
range is not drawn. The counts have no range. Synthetic data. The
officer trial was invented for teaching. What contact adds assumes the
trial’s gap is crossing added, not crossing moved.

</div>

**The chance of \$2,000 or more can be shown for each person, and the
chances of the two higher levels are best shown as small chances and
list totals.** On the FY2027 list, 482 people gave \$600 to \$1,199. If
contacted, and if the trial’s gap is crossing added, their chance of
\$2,000 or more next year runs from under 2% to 36.6%
(<a href="#fig-level-spread" class="quarto-xref">Figure 34</a>). Most of
them, 250, are at 2% to 5%. At the top, 70 are at 10% or more, and 45 of
those at 25% or more. Nobody else on the list reaches 10%. That is
enough spread to rank names. The chance is the band chance times one of
two landing shares, so it orders people almost as the band chance does.
No name stands out at the two higher levels.

**The layer rests on assumptions that this document does not test.** It
assumes band history is the one split worth making. It also assumes
contact changes the chance of crossing and not the level a crosser
reaches. The project’s giving-level study tested both on these data and
found little else that predicts the level. That is its finding, not this
document’s.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: the landing
>   shares and their counts. The shares rest on 780 crossers in outcome
>   years FY2001 to FY2026, 341 of them in the band before. Of the
>   crossers, 42 gave \$5,000 or more, 17 gave \$10,000 or more, and 7
>   gave more than \$25,000.
> - **Inferred.** Reasoned from measured results: the 17 and 42 crossers
>   at the two higher levels are too few to say who reaches them. So the
>   chance of \$2,000 or more is the one level worth showing for each
>   person. The expected people at each level are sums of chances for
>   FY2027, not counts seen, so they work as list totals.
> - **Assumed.** Taken without evidence here: band history is the one
>   split worth making for the landing shares. Contact changes the
>   chance of crossing and not the level a crosser reaches. Past landing
>   shares stay the same in FY2027. Everything the gain itself assumes
>   holds too, including that the trial’s gap is crossing added and not
>   crossing moved.

# Part 3. Business value and conclusion

This part turns the ranked list into dollars. It then says what could
change the decision, and it ends with what PBS Utah should do first.
Every dollar figure here is against no contact at all, for one year and
before any cost. Each is what contact adds only if the trial’s gap is
crossing added.

## Business value

**If the trial’s gap is crossing added, working the FY2027 list is worth
a partial gain in these synthetic data, and its size is provisional: the
list helps and does not close the shortfall.**

**The ranking passes two of the problem statement’s three tests and ties
the third.** The statement asked for a [ROC-AUC](#concept-roc-auc) of
0.75 or higher and for a top 149 with three times the band givers of a
random list. In the FY2026 forward test the model scored 0.886 and the
rule 0.809
(<a href="#fig-test-years" class="quarto-xref">Figure 15</a>). Both
lists found many times what a random list finds
(<a href="#fig-hits-curve" class="quarto-xref">Figure 19</a>). The third
test, beating what a fundraiser already targets, is close to a tie. Over
15 test years the model’s top 149 lists found 12 more crossers than the
rule’s. The case for the method rests on what contact adds, not on
out-picking the fundraiser.

### One year of contact against the shortfall

> [!TIP]
>
> ### For analysts: the ranking tests by test year, and what each block of names adds in band givers and in dollars, with the illustration
>
> The first table gives the ranking tests by test year. The next two
> give what contacting each block of the FY2027 list adds, in band
> givers and then in dollars. The illustration values each added band
> giver at the median rise in giving among recent crossers. The text
> uses the trial’s measured dollars instead.
>
> | outcome_fy | scorer | crossers | roc_auc | hits_149 | random_list | times_random |
> |:-----------|:-------|---------:|--------:|---------:|------------:|-------------:|
> | 2024       | model  |       10 |   0.849 |      4.0 |        0.05 |           87 |
> | 2024       | rule   |       10 |   0.866 |      4.0 |        0.05 |           87 |
> | 2025       | model  |        8 |   0.854 |      4.0 |        0.04 |          107 |
> | 2025       | rule   |        8 |   0.850 |      4.3 |        0.04 |          116 |
> | 2026       | model  |       24 |   0.886 |      9.0 |        0.11 |           81 |
> | 2026       | rule   |       24 |   0.809 |      9.0 |        0.11 |           81 |
>
> The ranking tests by test year: ROC-AUC, and band givers in the top
> 149 names next to a random list of 149
>
> | names_on_list | names | band_givers_no_contact | added_by_contact | contacts_per_added_band_giver | dollars_at_median_increase |
> |:---|---:|---:|---:|---:|---:|
> | 1 to 149 | 149 | 21.7 | 33.9 | 4.4 | 32,226 |
> | 150 to 658 | 509 | 13.3 | 36.1 | 14.1 | 34,319 |
> | 659 to 875 | 217 | 1.2 | 3.5 | 61.3 | 3,365 |
>
> What contacting each block of the FY2027 list adds, with an
> illustration in dollars
>
> | names_on_list | dollars_at_median_increase | dollars_measured | own_dollars_measured |
> |:---|---:|---:|---:|
> | 1 to 149 | 32,226 | 48,770 | 14,428 |
> | 150 to 658 | 34,319 | 51,936 | 15,365 |
> | 659 to 875 | 3,365 | 5,092 | 1,506 |
>
> Dollars added by contacting each block of the FY2027 list: the
> illustration and the trial’s measured dollars

<div id="fig-value-shortfall">

<img src="model_final_figures/fig-value-shortfall-1.png"
data-fig-alt="Two panels, for the top 149 and the top 658 names. Each has two coloured bars, all credit and own money, each with a shorter grey bar under it and a thin range line through it. All the bars stop far short of a vertical line at the right for the shortfall, and the longest reaches less than half way to it."
alt="Two panels, for the top 149 and the top 658 names. Each has two coloured bars, all credit and own money, each with a shorter grey bar under it and a thin range line through it. All the bars stop far short of a vertical line at the right for the shortfall, and the longest reaches less than half way to it." />

Figure 35: Value of one year of contact against the yearly shortfall,
for one year, against no contact and before any cost. Read neither
figure as new money. The range leaves out the uncertainty of the dollars
for each added band giver. Synthetic data. The officer trial was
invented for teaching. What contact adds assumes the trial’s gap is
crossing added, not crossing moved.

</div>

**If the trial’s gap is crossing added
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>), one
year of contacting the top 149 names is expected to add about \$48,800
counting all credit and \$14,400 in own money, against no contact at all
and before any cost.** That is 21% and 6% of the \$230,000 yearly
shortfall in the business problem statement
(<a href="#fig-value-shortfall" class="quarto-xref">Figure 35</a>).
Across the odds ratio’s range the first share runs from 8% to 36%, and
the second from 2% to 11%. Next year’s totals are capped at \$2,500. The
top 149 figure is the safer one, so it leads. For the top 658 names the
figures are about \$100,700 and \$29,800. That is 44% of the shortfall
(range 15% to 86%) and 13% (range 5% to 25%). All of this is for one
year, before any cost, on synthetic data.

**On the same condition, about half of the top 658 figure is what the
same number of contacts would add at the trial’s average effect.** At
that average, 658 contacts would add about 35 band givers, against 70
for the top 658 names. In dollars that is \$50,900 counting all credit
and \$15,100 in own money, the grey bars of
<a href="#fig-value-shortfall" class="quarto-xref">Figure 35</a>. For
the top 149 names the same comparison is about 8 band givers against 34,
or \$11,500 and \$3,400. If officers would make that many contacts
anyway, the list’s own part is the difference. In the top 658 that is
about \$49,800 counting all credit and \$14,700 in own money, or 22% and
6% of the shortfall. This reading is inferred.

**The dollars per added band giver have a range of their own, which
these figures leave out.** They are one estimate divided by another
(<a href="#fig-dollars-made-of" class="quarto-xref">Figure 37</a>). The
ranges above cover the odds ratio alone.

### What one contact is expected to add

<div id="fig-contact-buys">

<img src="model_final_figures/fig-contact-buys-1.png"
data-fig-alt="Two panels over three rows, one row for each block of names from the top of the list. Left: green points with range lines on a log axis, moving right from row to row, so the contacts needed for each added band giver rise. Right: pairs of green bars that get shorter from row to row, so the dollars a contact adds drop."
alt="Two panels over three rows, one row for each block of names from the top of the list. Left: green points with range lines on a log axis, moving right from row to row, so the contacts needed for each added band giver rise. Right: pairs of green bars that get shorter from row to row, so the dollars a contact adds drop." />

Figure 36: What a contact is expected to add by block of names. The data
have no cost of a contact, so these are break-even costs and not costs.
Synthetic data. The officer trial was invented for teaching. What
contact adds assumes the trial’s gap is crossing added, not crossing
moved.

</div>

**Where to stop is a cost question the data can’t answer.** Down the
list, each added band giver takes more contacts
(<a href="#fig-contact-buys" class="quarto-xref">Figure 36</a>). Names 1
to 149 need about 4.4 contacts for each, with a range of 2.6 to 11.2.
Names 150 to 658 need about 14.1, and names 659 to 875 about 61.3. The
three blocks are expected to add about 34, 36 and 3.5 band givers. The
project has no cost data, so this document can only say what a contact
may cost before it loses money. Each figure assumes the trial’s gap is
crossing added. For names 1 to 149, one contact is expected to add about
\$327 counting all credit and \$97 in own money. The next block gives
\$102 and \$30, and the last \$23 and \$7. A contact breaks even only if
it costs less, so the own-money figure is the stricter test. PBS Utah
knows what it counts as a contact and what one costs, so the comparison
is its to make.

### The dollars behind an added band giver

<div id="fig-dollars-made-of">

<img src="model_final_figures/fig-dollars-made-of-1.png"
data-fig-alt="Two panels. Left: one column split into own money at the bottom, about a third of it, and soft credit above. Right: three horizontal bars, for FY2026 band givers, contacted nominees and held-out nominees who reached the band, all nearly full."
alt="Two panels. Left: one column split into own money at the bottom, about a third of it, and soft credit above. Right: three horizontal bars, for FY2026 band givers, contacted nominees and held-out nominees who reached the band, all nearly full." />

Figure 37: What an added band giver is made of. The dollars for each
added band giver are one estimate divided by another. Both have wide
ranges, and no range is drawn for the result. Whether a credit that
follows a contact is money PBS Utah would not otherwise have received is
assumed. Synthetic data. The officer trial was invented for teaching.
What contact adds assumes the trial’s gap is crossing added, not
crossing moved.

</div>

**An added band giver is not the same as added own money.** The trial’s
dollar gap, divided by its band gap, comes to about \$1,440 for each
added band giver counting all credit and \$430 in own money
(<a href="#fig-dollars-made-of" class="quarto-xref">Figure 37</a>). So
about 70% of it is soft credit and 30% is own money. Most band givers
reach the band through a credit. In FY2026, 120 of 127 band givers were
under \$1,200 on their own payments alone. So were 82 of 85 contacted
nominees and 8 of 8 held-out nominees who reached the band. Whether a
credit that follows a contact is money PBS Utah would not otherwise have
received is assumed. Confirm it with PBS Utah first, and read neither
dollar figure as new money until then.

**The dollar result depends on the cap, and the gain is not shown to
last past one year.** With no cap on next year’s totals, the trial can’t
say that all-credit dollars rose (the dollar rows of
<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>). Two years
out the gap between the arms is smaller, and its range includes zero
(the last panel of
<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>). Count the
figures above as one year’s worth, to be earned again each year.

### The cut-off on the dashboard

> [!TIP]
>
> ### For analysts: the dashboard’s read-offs, and the files this section writes for it
>
> The project’s dashboard reads its figures from files this section
> writes, so no figure on it is typed by hand. The list file holds
> person ids, so it is written to a file and not printed here.
>
> | names | no_contact | with_contact | added | last_name_adds_points | all_credit_dollars | own_dollars |
> |---:|---:|---:|---:|---:|---:|---:|
> | 150 | 21.8 | 55.8 | 34.1 | 14.0 | 48,971 | 14,488 |
> | 500 | 33.8 | 100.0 | 66.2 | 4.0 | 95,199 | 28,164 |
> | 520 | 34.0 | 101.0 | 67.0 | 4.0 | 96,351 | 28,505 |
> | 1,000 | 36.8 | 112.1 | 75.4 | 1.4 | 108,356 | 32,056 |
>
> The dashboard’s read-offs down the FY2027 list

**The dashboard draws its line at name 520, the last person on the
FY2027 list who gave \$600 to \$1,199 in FY2026.** Above it are all 482
people at that level and 38 who gave \$250 to \$599. With no contact,
about 34 of them are expected to reach the band. If the trial’s gap is
crossing added
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>),
contacting all of them is expected to bring that to about 101, so
contact adds about 67 band givers
(<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>). At the
trial’s dollars for each added band giver, that is about \$96,400
counting all credit and \$28,500 in own money, for one year and before
any cost.

**The line is not a cliff.** A contact adds 4.0 points to the chance of
name 520, 3.9 to name 521 and 2.0 to name 600. With one odds ratio for
everyone, these 520 names are also the top 520 by base chance. The trial
therefore does not change who is on the list. It says what each contact
is worth and where to stop.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: the trial’s
>   dollar gaps between the arms
>   (<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>). In
>   FY2026, 120 of 127 band givers reached the band only through a
>   credit, and so did 82 of 85 contacted nominees who reached it.
> - **Inferred.** Reasoned from measured results: the two models project
>   that contacting the top 149 names adds about 34 band givers (range
>   13 to 58) and the top 658 about 70 (range 25 to 137). These are
>   projections for FY2027 and not counts seen, and each range covers
>   the odds ratio alone. So are the dollars built on them. The list
>   helps and does not close the shortfall. The list’s gain probably
>   comes from sending contacts near the band. The value has to be
>   earned again each year. The dollars a contact is expected to add are
>   break-even costs and not costs.
> - **Assumed.** Taken without evidence here: that a credit that follows
>   a contact is money PBS Utah would not otherwise have received. That
>   the odds ratio and the dollars for each added band giver carry over
>   to the people on the list. That FY2027 follows the trial-year
>   crossing rate. That the gap between the arms is crossing added and
>   not crossing moved.

## Limits and the next trial

**The gap between the arms is sturdy in direction and not in size, and
whether it is crossing added is open.** So no figure should guide a
budget until PBS Utah’s own records confirm it. The limits run from the
one most able to change the decision to the one least able.

**The data are synthetic, PBS Utah’s own records may contain no randomly
held-out nominees, and the gap between the arms may be crossing moved
and not crossing added.** In outcome years FY2023 to FY2026 the pool had
210 crossers in all, contacted people included, against about 212
expected with nobody contacted
(<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
Four years are too few to settle it. Model 2 needs a [randomized
holdout](#concept-randomized-holdout), and without one the effect of
contact can’t be re-estimated.

**The band results rest on few held-out band givers, so their ranges are
wide.** Only 8 of 372 held-out nominees reached the band
(<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a>). If the
gap is crossing added, then across the odds ratio’s range the top 149
names would add from 13 to 58 band givers
(<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>).

**The list applies the trial’s odds ratio to people who were not in the
trial, and to people contacted the year before.** People no officer ever
nominated carry 24% of the top 149 names’ predicted gain and 47% of the
top 658’s
(<a href="#fig-added-curve" class="quarto-xref">Figure 30</a>). Among
people no officer picked, the base chance expected 12.6 crossers in the
model’s top 149 untreated names, and 3 came
(<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a>, below).
The top 149 figure is safer than the top 658 figure, and the list isn’t
shown to find prospects officers missed.

**The dollar value depends on credits and on the cap.** Most band givers
reach the band only through a credit, so an added band giver is not
added own money
(<a href="#fig-dollars-made-of" class="quarto-xref">Figure 37</a>).
Without the cap, the trial can’t say that all-credit dollars rose
(<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>).

**There is no cost data, so the data can’t show that any block of names
pays.** <a href="#fig-contact-buys" class="quarto-xref">Figure 36</a>
gives what a contact may cost before it loses money. That runs from
\$327 counting all credit for names 1 to 149 down to \$7 in own money
for names 659 to 875.

**The base chance ranks well, but how high it runs is uncertain.** At
the earlier crossing rate the top 149 names would include about 36 band
givers with no contact, against 22
(<a href="#fig-two-rates" class="quarto-xref">Figure 31</a>). Among
contacted nominees, the two models predicted 70 band givers and 85
reached the band
(<a href="#fig-gain-groups" class="quarto-xref">Figure 28</a>). So read
the counts as a ranking first and as a rough forecast at best.

**Model 1 does little more than tie the rule a fundraiser could run by
hand.** Over 15 test years, the model’s top 149 lists found 272 of 438
crossers and the rule’s found 260
(<a href="#fig-hits-curve" class="quarto-xref">Figure 19</a>). The
models earn their place through Model 2’s gap and the base chance that
sizes each gain.

**The gain is not shown to last past a year.** For nominees selected in
FY2023 and FY2024, the gap between the arms was 5.3 points of band
giving the next year. Two years out it was 2.3 points, with a range of
-0.5 to 5.0 that includes zero
(<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>).

**No nominee was in the band when nominated, so the models say nothing
about keeping band givers.** In outcome years FY2022 to FY2026, 43% of
the people in the band one year were in it the next
(<a href="#fig-band-flow" class="quarto-xref">Figure 9</a>).

**The list misses crossers who start from a small gift.** Over the test
years the top 658 names missed 84 of 438 crossers, and 58 of those gave
under \$250
(<a href="#fig-blind-spot" class="quarto-xref">Figure 22</a>).

**The level layer gives small chances and list totals for the higher
levels, not names.** If the gap is crossing added and every name in the
top 149 is contacted, about 3.9 people are expected at \$5,000 or more
and 1.6 at \$10,000 or more
(<a href="#fig-level-totals" class="quarto-xref">Figure 33</a>).

### The list beyond officers’ picks

<div id="fig-beyond-picks">

<img src="model_final_figures/fig-beyond-picks-1.png"
data-fig-alt="Two panels. Left: two bars of crossers seen, each with a blue tick for the crossers expected. The bar for held-out nominees passes its tick, and the bar for people no officer picked stops far short of it. Right: three bars of similar length for the top 149 names of the list by what happened to them in the officer rounds."
alt="Two panels. Left: two bars of crossers seen, each with a blue tick for the crossers expected. The bar for held-out nominees passes its tick, and the bar for people no officer picked stops far short of it. Right: three bars of similar length for the top 149 names of the list by what happened to them in the officer rounds." />

Figure 38: The list and officers’ picks. The counts are small and have
no range. Synthetic data. The officer trial was invented for teaching.

</div>

**The list is not shown to find prospects officers missed.** In the
model’s top 149 untreated names over the 3 trial test years, held-out
nominees crossed a little more often than the base chance expected: 14
seen against 11.4
(<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a>). People
no officer picked crossed far less often: 3 seen against 12.6. These
counts are small. The top of the FY2027 list also leans on the last
round of officer picks. Of its top 149 names, 61 were contacted in the
FY2025 round and 48 were held out in it or nominated only in an earlier
round. The other 40 were never nominated. The list applies the full odds
ratio to people contacted the year before. The trial can’t tell whether
a second year of contact adds as much as a first.

### A larger holdout

> [!TIP]
>
> ### For analysts: the size of trial each open question needs, and holding out 31 or 62
>
> The first table sizes a trial that could tell whether contact works
> better on former band givers. The second sizes a trial for people
> already in the band. The third compares holding out 31 or 62 of each
> 125 nominees. All are rough planning figures for a trial built like
> this one.
>
> | ratio_to_detect | se_needed | times_this_trial | more_years |
> |----------------:|----------:|-----------------:|-----------:|
> |               2 |     0.247 |             10.4 |       14.1 |
> |               3 |     0.392 |              4.1 |        4.7 |
> |               4 |     0.495 |              2.6 |        2.4 |
>
> Trial size needed to detect a different odds ratio for former band
> givers; the standard error now is 0.797, and held-out band givers
> supply 84% of its variance
>
> | rise_points | people_even_split | people_3_to_1 | years_even_split | years_3_to_1 |
> |------------:|------------------:|--------------:|-----------------:|-------------:|
> |           5 |             3,112 |         4,150 |             24.5 |         32.7 |
> |          10 |               782 |         1,043 |              6.2 |          8.2 |
> |          15 |               348 |           464 |              2.7 |          3.7 |
>
> People and years needed to detect a rise in the stay rate from 43%,
> with 127 band givers a year
>
> | held_per_stratum | held_out_a_year | held_out_band_givers_a_year | years_to_halve_range | added_band_givers_given_up_a_year |
> |---:|---:|---:|---:|---:|
> | 31 | 248 | 5.3 | 4.5 | 0.0 |
> | 62 | 496 | 10.7 | 2.5 | 13.4 |
>
> Holding out 31 or 62 of each 125 nominees once every portfolio has
> adopted: held-out band givers a year, years until the range for the
> odds ratio is half as wide, and added band givers given up a year

<div id="fig-hold-out">

<img src="model_final_figures/fig-hold-out-1.png"
data-fig-alt="A dark grey curve that drops from left to right, from few nominees held out to many, with a labelled mark near its middle for today&#39;s design and one at its right end."
alt="A dark grey curve that drops from left to right, from few nominees held out to many, with a labelled mark near its middle for today&#39;s design and one at its right end." />

Figure 39: A planning curve for the next trial. It rests on the
assumptions in the subtitle. Synthetic data. The officer trial was
invented for teaching. What contact adds assumes the trial’s gap is
crossing added, not crossing moved.

</div>

**A larger random holdout would firm up the answer faster.** The trial
in these data was invented for teaching. So the years below are planning
figures for a trial built like it, and not a schedule for PBS Utah. Once
every portfolio has adopted the program, the trial could hold out 62 of
each 125 nominees in place of 31. The range of the odds ratio would then
be half as wide in about 2.5 years instead of 4.5
(<a href="#fig-hold-out" class="quarto-xref">Figure 39</a>). It would
mean 248 fewer contacts a year. It would give up about 13 added band
givers a year, but only if the gap between the arms is crossing added.
If it is crossing moved, a larger holdout gives up none. Whether to give
up that outreach for a clearer answer is the station’s choice.

**The trial can’t yet tell the odds ratio for former band givers from
the one for everyone else, and current band givers need a trial of their
own.** No nominee was in the band when nominated, so nothing here speaks
to keeping band givers. The tables in the fold above give rough planning
figures for both questions.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: among the
>   model’s top 149 untreated names in the trial test years, 14 held-out
>   nominees and 3 people no officer picked crossed. Of the top 149
>   names of the FY2027 list, 61 were contacted in the FY2025 round, 48
>   were held out in it or nominated only in an earlier round, and 40
>   were never nominated.
> - **Inferred.** Reasoned from measured results: the gap between the
>   arms is sturdy in direction and not in size. Whether it is crossing
>   added is open. The top 149 figure is safer than the top 658 figure,
>   because people never nominated carry less of its gain. The crossers
>   the base chance expected are model figures, not counts. Every figure
>   of <a href="#fig-hold-out" class="quarto-xref">Figure 39</a> is a
>   planning figure: the years, the contacts and the band givers given
>   up. The order of the limits is a judgment about which could change
>   the decision most.
> - **Assumed.** Taken without evidence here: that the trial’s draw was
>   random. That PBS Utah’s own records contain or can build a
>   comparable holdout. For the planning curve, that every portfolio
>   adopts the program, that the trial’s band rates stay the same and
>   that nominations are independent.

## Recommendations and conclusion

**PBS Utah should first check its own records for a randomized holdout,
then rebuild the list on those records and work it from the top while it
settles what a contact is worth.** Where a step below names the list, it
means the list rebuilt on PBS Utah’s own records. The list in this
document ranks synthetic people. The figure that follows belongs to step
4, the hand rule.

<div id="fig-rule-vs-list">

<img src="model_final_figures/fig-rule-vs-list-1.png"
data-fig-alt="Two pairs of horizontal bars, blue for the list sorted by gain and orange for the rule&#39;s top names, each with a thin range line. In each pair the two bars are of nearly equal length, and the lower pair, for the top 658 names, is about twice as long as the upper pair."
alt="Two pairs of horizontal bars, blue for the list sorted by gain and orange for the rule&#39;s top names, each with a thin range line. In each pair the two bars are of nearly equal length, and the lower pair, for the top 658 names, is about twice as long as the upper pair." />

Figure 40: The rule against the gain ranking on the FY2027 list. Both
bars are the two models’ projection, so this is not a test of the rule.
Synthetic data. The officer trial was invented for teaching. What
contact adds assumes the trial’s gap is crossing added, not crossing
moved.

</div>

1.  **Look in PBS Utah’s own records for randomly held-out nominees, and
    re-estimate both models on them. If there are none, start a holdout
    in the next round.** The band results here rest on 8 of 372 held-out
    nominees who reached the band, in synthetic data whose trial tables
    were invented for teaching
    (<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a>).
    Only a [randomized holdout](#concept-randomized-holdout) on real
    records can show what contact adds at PBS Utah. There, a gap between
    the arms can be read as crossing added if contacting one person does
    not change what another gives. Counting each year’s crossers against
    the earlier years’ rate, as
    <a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>
    does, is a second check.

2.  **Once a holdout is in place, hold out more nominees each round, and
    count what it costs.** The figures here are planning figures for a
    trial built like the invented one, and not a schedule for PBS Utah.
    Once every portfolio in such a trial has adopted the program, it
    could hold out 62 of each 125 nominees in place of 31. The range of
    the odds ratio would then be half as wide in about 2.5 years instead
    of 4.5 (<a href="#fig-hold-out" class="quarto-xref">Figure 39</a>).
    If the gap between the arms is crossing added and not crossing moved
    (<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>),
    it would give up about 13 added band givers a year. Taking the extra
    holdouts from lower-ranked names would probably cost less. Names 150
    to 658 need about 14.1 contacts for each added band giver, against
    4.4 in the top 149
    (<a href="#fig-contact-buys" class="quarto-xref">Figure 36</a>). It
    would also narrow the range more slowly, because fewer of those
    names reach the band.

3.  **Settle three things before putting a dollar figure in a budget.**
    They are whether a credit that follows a contact is money PBS Utah
    would not otherwise have received, what a contact costs, and how
    many contacts officers can make. Own money is about 30% of the
    all-credit dollars behind an added band giver
    (<a href="#fig-dollars-made-of" class="quarto-xref">Figure 37</a>).
    So the first answer decides which figure is the value. The second
    and third decide where on the list to stop.

4.  **Start with the hand rule on PBS Utah’s own records, which needs no
    model, and add the gain ranking once it is re-estimated.** This
    rests first on what was measured. In the forward tests the rule’s
    top 149 lists found 260 of the 438 crossers and the model’s found
    272 (<a href="#fig-hits-curve" class="quarto-xref">Figure 19</a>).
    That is 84 and 88 times what a random list finds
    (<a href="#fig-versus-chance" class="quarto-xref">Figure 20</a>). It
    rests second on a projection. By the two models’ own figures for
    FY2027, the rule’s top 149 names carry about 87% of the list’s
    predicted gain
    (<a href="#fig-rule-vs-list" class="quarto-xref">Figure 40</a>). If
    the trial’s gap is crossing added, that is about 30 added band
    givers, with a range of 12 to 50, against 34 for the list. At 658
    names the share is 98%. The rule has a limit. Inside a giving level
    it sorts by band history and then by this year’s total, which at
    \$600 to \$1,199 is the same for nearly everyone. The model’s score
    goes a little further
    (<a href="#fig-score-thirds" class="quarto-xref">Figure 18</a>).

5.  **Once the list is rebuilt, work it from the top, and stop where a
    contact costs more than it is expected to add.** In these synthetic
    data, and if the trial’s gap is crossing added, each added band
    giver takes about 4.4 contacts in the top 149 names and about 61.3
    for names 659 to 875
    (<a href="#fig-contact-buys" class="quarto-xref">Figure 36</a>).
    Former band givers rank high because their base chance is higher,
    and the trial doesn’t show that contact works better on them.

6.  **Stop officer contacts on people with almost no predicted gain,
    once PBS Utah’s own records show the same pattern.** In the trial,
    and if the gap is crossing added, the half of nominees with the
    lowest predicted gain took 50% of the contacts and brought 9% of the
    added band givers
    (<a href="#fig-gain-groups" class="quarto-xref">Figure 28</a>).
    Among nominees who gave under \$250, 5 of 550 contacted nominees
    reached the band, against 0 of 177 held out
    (<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a>). The
    evidence here counts band givers only, so it can’t say what else
    those contacts bring.

7.  **Use the list beside officers’ own picks, not in place of them.**
    Among people no officer picked, the base chance expected 12.6
    crossers in the model’s top 149 untreated names, and 3 came
    (<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a>). At
    the same giving level, held-out nominees crossed more often than
    people no officer picked, 8.8% against 1.9%
    (<a href="#fig-officer-picks" class="quarto-xref">Figure 12</a>).
    Officers’ nominations may use information that the giving record
    lacks.

8.  **Put current band givers in the next trial, and follow new band
    givers a second year.** Holding current band givers out of contact
    has a cost this document can’t size, so the station should weigh it
    before it starts. No one in the trial was in the band when
    nominated. In outcome years FY2022 to FY2026, only 43% of the people
    in the band one year were in it the next
    (<a href="#fig-band-flow" class="quarto-xref">Figure 9</a>). Of the
    36 contacted nominees selected in FY2023 or FY2024 who reached the
    band, 9 were in it a year later
    (<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>).

9.  **Write down the traits to test before the next trial.** The oldest
    donors, the Alumni constituent type and contact two years in a row
    are the candidates the project’s who-responds study named. None is
    shown here. Contact two years in a row matters for the list too: 61
    of its top 149 names were contacted in the FY2025 round
    (<a href="#fig-beyond-picks" class="quarto-xref">Figure 38</a>).
    Traits chosen after seeing results invite false findings.

10. **Test any appeal to lapsed donors with a random holdout before
    counting on it.** About 3.2% of lapsed people give again in a year
    (<a href="#fig-lapsed" class="quarto-xref">Figure 10</a>). The
    campaign lists follow giving, so they can’t show that an appeal
    works. A test to detect a one-point rise needs about 5,635 people in
    each group.

11. **In the dashboard, show each person’s base chance, gain and chance
    of \$2,000 or more, and show the two higher levels as small chances
    and list totals.** If contacted, and if the gap is crossing added,
    the chance of \$2,000 or more runs up to 36.6%
    (<a href="#fig-level-spread" class="quarto-xref">Figure 34</a>). At
    the two higher levels only a few people are expected, even in the
    top of the list
    (<a href="#fig-level-totals" class="quarto-xref">Figure 33</a>).
    Show own money and credit in separate columns, and keep person ids
    inside PBS Utah.

**The project’s wider research adds findings in three areas.** Each is
that research’s finding, given here in words and not re-run in this
document. Each rests on the same synthetic data, so PBS Utah should
check it on its own records before acting on it.

*Soft credits and donor-advised funds.* The project’s research on soft
credits suggests asking PBS Utah what its two credit accounts record.
Treat a soft credit as an outcome that contact moves, and measure it in
the next trial. In this trial, contacted nominees got a soft credit more
often than held-out nominees (the credit row of
<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>). A written
prompt about donor-advised funds to people who have never had a credit
is an untested idea.

*The step in FY2026.* The number of givers stepped up in FY2026
(<a href="#fig-givers-dollars" class="quarto-xref">Figure 3</a>). The
project’s exploration found that the FY2026 step is mostly people giving
for the first time. Part 1 reads the step as a likely setting of the
synthetic data, so this applies only if PBS Utah’s own records show such
a step. If they do, do not aim those people at the band. The research
found nothing that predicts a second gift from these people, and every
idea for them needs a holdout test.

*What to skip.* The research advises against more models of who lapses,
who converts to monthly giving or who comes back. It found no
program-interest signal in Passport viewing. It found no case for
officer time on “saving” donors whose giving shrank, or for shrinking
the holdout to free up contacts.

**The advice would change on any of three results from PBS Utah’s own
records.** A real holdout that shows no gap among nominees at \$600 to
\$1,199 would overturn the case for contact. This trial shows a gap of
19.5 points there
(<a href="#fig-arms-by-tier" class="quarto-xref">Figure 23</a>). If the
top of the list finds only a few times as many crossers as a random
list, the case for the list weakens. Here it finds 88 times as many
(<a href="#fig-versus-chance" class="quarto-xref">Figure 20</a>). If PBS
Utah rules out credits as money it would not otherwise have received,
own money is the figure to use. With the \$2,500 cap, the gap for one
contact runs from \$42 to \$113 counting all credit. In own money it
runs from \$2 to \$44, which starts near zero
(<a href="#fig-outcomes" class="quarto-xref">Figure 25</a>).

**Contacts belong near the band, if the trial’s gap is crossing added.**
Contacted nominees who gave \$600 to \$1,199 reached the band far more
often than held-out nominees at that level. The list beats chance many
times over, and so does a rule a fundraiser can run by hand. The model’s
edge over the rule is small. The value is partial and provisional. On
the same condition, one year of contacting the top 149 names is worth
about 21% of the shortfall counting all credit and 6% in own money
(<a href="#fig-value-shortfall" class="quarto-xref">Figure 35</a>). That
is against no contact at all and before any cost, on synthetic data and
on few held-out band givers. The random holdout is the lasting asset,
because it is what lets PBS Utah measure contact on its own records.

> [!IMPORTANT]
>
> ### How sure are we
>
> - **Measured.** Computed in this data and confirmed by R: in the
>   trial, 8 of 372 held-out nominees reached the band. In the forward
>   tests the rule’s top 149 lists found 260 of 438 crossers and the
>   model’s 272. The lowest half of nominees by predicted gain took 50%
>   of the contacts and 9% of the trial’s gap in band givers.
> - **Inferred.** Reasoned from measured results: by the two models’ own
>   projection for FY2027, the rule’s top 149 names carry about 87% of
>   the list’s predicted gain. The contacts for each added band giver by
>   block are projections too. So are the planning figures of the larger
>   holdout. That working the list from the top is the best use of
>   limited contacts, and that officers’ picks carry information the
>   giving record lacks. The order of the steps is a judgment.
> - **Assumed.** Taken without evidence here: that PBS Utah’s own
>   records contain or can build a randomized holdout. That a credit
>   that follows a contact is money PBS Utah would not otherwise have
>   received. That the trial’s odds ratio carries over to people who
>   were not in it. That the gap between the arms is crossing added and
>   not crossing moved. What a contact costs and how many contacts
>   officers can make are unknown, because the data contain neither.

# Appendix

## A. Concepts glossary

**The project’s words.** Each line says how this document uses the word.

- **Band**: a yearly total of \$1,200 to \$25,000. Soft credits count
  toward it. Exactly \$1,200 is in, and a total above \$25,000 is out.
- **Band giver**: a person whose total for a fiscal year is in the band.
- **Base chance**: a person’s chance of giving in the band next year
  with no contact. Model 1 estimates it.
- **Contact**: an officer’s outreach to a nominee. In the trial, a
  random draw chose who got it.
- **Crosser**: a person under \$1,200 this year who gives in the band
  next year.
- **Crossing added and crossing moved.** Two readings of the gap between
  contacted and held-out nominees. Crossing added: contact made more
  people reach the band than would have without it. Crossing moved:
  about the same number of people reached the band, and contact changed
  who they were. The synthetic trial was built in a way that allows the
  second reading, so every figure for what contact adds assumes the
  first
  (<a href="#fig-crossers-by-year" class="quarto-xref">Figure 13</a>).
- **Fiscal year (FY)**: a year from July to June, named for the year it
  ends in, so FY2026 runs July 2025 to June 2026.
- **Forward test**: a fit on earlier years only, then a score for a
  later year. A person can be in both the fit and the test year.
- **Gain**: the change contact is expected to make to one person’s
  chance of reaching the band. The FY2027 list is sorted by it. The
  concept list below calls it uplift.
- **Giving level**: the bracket that a person’s yearly total is in.
  Model 1 uses the three brackets under \$1,200: \$1 to \$249, \$250 to
  \$599 and \$600 to \$1,199.
- **Hard credit**: an organization’s own record of a gift it paid. The
  models never count it, because the person’s soft credit already counts
  that gift.
- **Held out**: a nominee whom a random draw left with no contact.
  Held-out nominees are Model 2’s comparison group.
- **Landing share**: among past pool rows that gave \$1,200 or more the
  next year, the share that gave at a level or higher, worked out
  separately for people who had been in the band before and for people
  who had not.
- **Lapsed**: a person who gave in an earlier year and gave nothing the
  year before. Lapsed people are outside the ranked list.
- **Leakage**: a field built from the thing being predicted, or one that
  follows the year’s giving. It would flatter a score, so the code never
  uses one.
- **Legacy system**: the old donor database, which recorded gifts
  through FY2020. The word means only this system, never a kind of gift.
- **Level layer**: a layer on top of the two models that gives each
  person on the FY2027 list a chance of giving \$2,000 or more, \$5,000
  or more and \$10,000 or more next year. Each chance is the chance of
  reaching the band times a landing share.
- **Nominee**: a person an officer named in a portfolio for a year.
- **Own money**: what a person paid directly, without soft credits. This
  document shows it beside the all-credit figure, which counts soft
  credits.
- **Pool**: every person in a fiscal year who gave under \$1,200 and has
  a known next year. Model 1 learns from the pool and ranks it.
- **Portfolio**: one officer’s list of people. Each of the eight
  portfolios named 125 nominees a year.
- **Rule**: the ranking a fundraiser could run by hand. It sorts by
  giving level, then by ever being in the band, then by this year’s
  total. Model 1 is compared with it.
- **Simple chance**: a random list of the same length. It is expected to
  find its length times that year’s share of rows that cross.
- **Soft credit**: a gift an organization paid, recorded on the person
  who brought the organization to PBS Utah. It is the same money as the
  hard credit, counted once.
- **Stratum**: one portfolio in one year. The random draw for contact
  was made inside each stratum.
- **Tier**: the same three brackets as the giving level, read from a
  nominee’s giving in the selection year. Model 2 holds tier fixed.
- **Top 149**: the first 149 names of a ranked list, a short list this
  document reads results off. It does the same at 658 and 875 names.
- **Unite**: the current donor database, which records gifts from
  FY2021.
- **Untreated**: not contacted that year. It covers held-out nominees
  and people no officer named.

**The method concepts.** Each name links to the callout or the fold that
explains it.

- **[Calibration](#concept-calibration)**: a model is calibrated when
  its predicted chances match what happens. The expected count for a
  group is the sum of its chances, and it is compared with the crossers
  seen.
- **[Cluster-robust standard errors](#concept-clustered-se)**: standard
  errors that allow for the many rows one person can have, so intervals
  aren’t too narrow. This document clusters by person.
- **[Cross-validation](#concept-cross-validation)**: people are split
  into five folds, and a fit on four scores the fifth. A person’s rows
  stay in one fold, the folds are stratified by a five-level person
  label, and the split is drawn ten times.
- **[Exact randomization test](#concept-randomization-test)**: if
  contact did nothing, each stratum’s held-out band givers follow a
  known distribution. Combining strata gives the exact chance of an
  effect as far from zero as the one seen.
- **[Fixed effects for strata](#concept-fixed-effects)**: each stratum
  gets its own starting level, so contacted nominees are compared only
  with held-out nominees from the same portfolio and year.
- **[Forward test](#concept-forward-test)**: a fit on the years before a
  test year scores that year, as the station would use the model.
- **[Hits in the top k names](#concept-top-k)**: the crossers among the
  first k names of a ranking. Precision at k is the hits divided by k.
- **[Linear probability model](#concept-linear-probability)**: an
  ordinary regression of a 0 or 1 outcome, here whether a nominee gave
  in the band. Its coefficient on contact is the change in the share, in
  points. It is explained in the fold for analysts on the same gap from
  a regression, in the Model 2 section.
- **[Logistic regression](#concept-logistic-regression)**: a model that
  weights the inputs, adds them on the log-odds scale and converts the
  sum to a chance between 0 and 1.
- **[Odds and odds ratios](#concept-odds-ratio)**: odds are the chance
  of yes divided by the chance of no. An odds ratio divides one group’s
  odds by another’s, with the other inputs held fixed. In Model 1 it
  describes association, not cause.
- **[PR-AUC](#concept-pr-auc)**: the average purity of a ranked list at
  each point where a crosser appears. A ranking with no skill scores the
  share of crossers, not 0.5. It is explained in the fold for analysts
  with the ROC and precision-recall curves, in the Model 1 section.
- **[Randomized holdout](#concept-randomized-holdout)**: nominees an
  officer named and a random draw left with no contact, so contact is
  the only difference between the groups.
- **[Risk ratio, odds ratio and percentage
  points](#concept-ratios-and-points)**: three ways to state one gap.
  Points are the change in a share, a risk ratio divides chances, and an
  odds ratio divides odds.
- **[ROC-AUC](#concept-roc-auc)**: the chance that a ranking scores a
  random crosser above a random non-crosser. A tied pair counts one
  half, and a coin flip scores 0.5.
- **[Uplift](#concept-uplift)**: a person’s chance of reaching the band
  with contact minus the chance without it. Ranking by uplift sends each
  contact where it changes the most.

## B. Methods at a glance

Each row names a method the code uses, the chunks that run it, why it
was chosen, and the assumption that matters most.

| Method | Where used | Why | Main assumption |
|----|----|----|----|
| [Logistic regression](#concept-logistic-regression) on untreated rows, held-out nominees weighted 125/31 | Model 1 fits, tests and the FY2027 list (`quiet_glm`) | Turns a person’s history into a base chance, which Model 2 needs. | Each input moves the log-odds by a fixed amount, and the draw of held-out nominees was random. |
| [Forward tests](#concept-forward-test) | Model 1, FY2024 to FY2026 and FY2011 to FY2022 (`fitting-the-model`, `earlier-test-years`, `three-views`) | Scores a later year from a fit on earlier years only. | The link between past and next-year giving stays close to what it was. |
| [Cross-validation](#concept-cross-validation): five folds grouped by person, stratified with caret’s `createFolds`, drawn ten times | Model 1 scores, and the first draw’s base chances that Model 2 reuses (`cross-validation-folds`, `cross-validation`, `scale-row`) | Uses every untreated crosser and scores each person from a fit that never saw them. | One id is one person, and a fold stands in for people not yet seen. |
| [ROC-AUC](#concept-roc-auc) by mid-ranks | Model 1 tests and the Business value scorecard (`metrics-and-rule`) | Scores the whole ranking in one number, with a tie counting one half. | Test crossers and non-crossers are a fair sample of the people PBS would rank. |
| [PR-AUC](#concept-pr-auc), by tie group | Model 1 tests (`metrics-and-rule`) | Shows how pure the list is when crossers are rare. | The base rate in the test is close to the one PBS Utah will meet. |
| [Hits in the top k names](#concept-top-k), a tied group at the cut counting in proportion to its rows | Model 1 tests, Business value (`metrics-and-rule`, `three-views`, `business-value`) | Matches an officer’s call list, which has a fixed length. | The test names stand for the names PBS Utah would call. |
| Expected against observed crossers, both weighted ([calibration](#concept-calibration)) | Model 1, by test year and by years given (`calibration-and-sorting`) | Model 2 needs counts as well as an order. | The crossing rate in the test year is close to the rate in the training years. |
| A no-contact expectation with no model: the crossing rates of the years before the trial, by giving level and band history, applied to every pool row of each trial year | Part 1, crossers by year and arm (`crossers-by-arm`) | Shows whether the trial years had more crossers in all, or the same crossers in other hands, without leaning on Model 1. | The earlier years’ rates by giving level and band history would have held in the trial years with nobody contacted. |
| Comparison with a random list: [hits in the top k names](#concept-top-k) at 149 and 658 against the list’s length times the yearly crossing rate, and [ROC-AUC](#concept-roc-auc) within each giving level and test year | Model 1, the list against the rule and a random list (`versus-chance`, `blind-spot`, `hits-curve`) | Tests the list against PBS’s bar of doing better than simple chance, and shows which crossers it misses. | A random list of the same length is the simple chance the slide means. |
| [Standard errors clustered by person](#concept-clustered-se): HC1 or CR2 | HC1 (`vcovCL`) for Model 1’s coefficients and Model 2’s ratio fits, CR2 (`lm_robust`) for Model 2’s regressions | A person has many rows or several nominations, so plain intervals would be too narrow. | People are independent of one another. |
| [Randomized holdout](#concept-randomized-holdout) | Model 2, the whole trial (`trial-rows`) | A random draw inside each stratum removes officers’ choice, so a gap reads as the effect of contact. | The draw was random, and held-out nominees got no contact. |
| Linear regression with [stratum fixed effects](#concept-fixed-effects), the [linear probability model](#concept-linear-probability) | Model 2 (`headline-effect`, `other-outcomes`, `credit-outcomes`) | Gives the effect in points, comparing nominees only within their stratum. | Contact shifts the share by about the same number of points for everyone in the fit. |
| Wilson and Newcombe intervals | Model 2 arm tables (`tier-table`, `former-band-givers`, `who-responds-groups`) | Give a 95% range for the gap between two shares that suits small counts. | Each row is independent, so repeat nominees are not allowed for. |
| [Exact randomization test](#concept-randomization-test) | Model 2 (`headline-effect`) | Needs no large-sample approximation when held-out band givers are few. | The draw was random inside each stratum, and a person’s outcome doesn’t depend on who else was contacted. |
| Logistic regression for the [odds ratio](#concept-odds-ratio) and Poisson fit for the [risk ratio](#concept-ratios-and-points), tier and stratum held fixed | Model 2 (`one-odds-ratio`), with variants in `m2-robustness`, `former-band-givers` and `scale-row` | The odds ratio is the one carried to new people, and the risk ratio says how many times as likely. | One ratio fits people at every base chance. |
| Points implied by the odds ratio (`avg_comparisons`) | Model 2 (`one-odds-ratio`, `or-points`) | Turns the ratio back into points, which a budget needs. | One odds ratio fits every tier. |
| [Uplift](#concept-uplift): the base chance raised by the odds ratio, less the base chance | Model 2 (`uplift`), the FY2027 list and Business value | Ranks people by what contact adds, not by who would give anyway. | The trial’s odds ratio carries over to people who weren’t in it, and the base chance is about right. |
| Level layer: the chance of the band, with or without contact, times a landing share by band history | Giving levels for each prospect (`level-layer`) | Answers PBS’s ask for the level each prospect could reach, with no new model. | Band history is the one thing worth splitting landing shares by, and contact changes the chance of crossing and not where a crosser ends up. |
| Planning calculations for the next trial: 80% power at the 5% level, with `power.prop.test` and `uniroot` | Limits and the next trial (`next-trial`, `hold-out-more`, `plan-curve`) and the test size in `lapsed-donors` | Shows how much more trial each open question would need. | Today’s band rates and spread carry forward, and every portfolio adopts the program. |
| The ranges drawn on the charts: Newcombe’s range for the gap between two arms, the regression’s range clustered by person, and the odds ratio’s 95% range carried through to the gain, the list, the levels and the dollars | Every chart that draws a range, one kind of range for each chart, named in its subtitle | Shows the uncertainty wherever the text quotes a range, without new resampling. | A range carried from the odds ratio leaves out other sources, such as the landing shares and the dollars for each added band giver, and each caption says which. |

The Wilson and Newcombe ranges and the four-cell range for the raw odds
ratio by band history are not clustered by person. A count or a sum that
has no range in the code is drawn with the count behind it, and its
caption says it has no range.

## C. Reproducibility

**To re-run the document, render it from the repo root.** The command is
`quarto render team/rex/model_final.qmd`. The project file `_quarto.yml`
sets the working folder to the repo root, so the data paths resolve from
there. The render writes two files beside the source. `model_final.html`
is the page, with its figures and resources embedded. `model_final.md`
is a GitHub Markdown copy with the code left out, and its figures are
files in `team/rex/model_final_figures/`.

**The code reads the same five data files from `data/r/` as the
executive report.** They are `unite_payments.rds`, `soft_credits.rds`,
`team_approach_legacy_payments.rds`, `cultivation.rds` and
`campaign_members.rds`. The campaign file feeds only the lapsed-donor
check, and no model uses it. The files are tracked with Git LFS, so a
clone needs the real files and not pointers.

**The models load seven packages, and the charts use two more.** The
setup chunk loads `tidyverse`, `knitr`, `caret`, `estimatr`, `sandwich`,
`lmtest` and `marginaleffects` with `pacman::p_load`. That call installs
any package it can’t find, so install them first if you want to control
the versions. The setup chunk needs `pacman` itself. The chart style
loads `patchwork`, and the figures are drawn with the `ragg` device that
the document’s options name. The code and text call `scales` functions
by name, and `scales` installs with `tidyverse`.

**The seed is 1235, and the folds come out the same on any machine with
the same data.** The value is `seed_val` in the setup chunk. Just before
the folds are drawn, the code names the random number generator and sets
the seed again. It also sorts the person ids in radix order, which
doesn’t depend on the computer’s locale. No other step in the code draws
random numbers. The one chart with jittered points sets its own seed
inside the jitter, so it leaves the session’s random numbers alone.

**The charts use the default font family, which resolves to Arial on the
PC that built this document.** Another machine may pick another font,
and a label may then fit a little differently.

**The 42 computation chunks of the executive report are copied unchanged
from `team/rex/model_report.qmd`.** Of these, 29 were first copied from
`team/rex/model.qmd`. The report’s one chart chunk is the only one not
reused, and a new chart draws the same comparison in this document’s
colours
(<a href="#fig-versus-chance" class="quarto-xref">Figure 20</a>). The
copied chunks keep the report’s order inside each model, and a few move
forward: `band-flow`, `band-moves`, `lapsed-donors` and `trial-rows`
move up into Part 1, `values-9` moves up beside `check-m1-fit`, and
`business-value` and `values-8` move ahead of `next-trial` and
`hold-out-more`. Each moved chunk needs only objects that chunks above
it make, and a run of every chunk in this order in one fresh R session
gave the same objects as the report.

**The new chunks are of three kinds, and none refits a model.** Each new
data chunk builds a small table from objects the copied chunks make, for
one chart or for the text.

- **Hidden value chunks:** `chart-style` (the colours, the theme and the
  helpers every chart uses), `m1-values` and `value-checks`.
- **Data chunks:** `level-counts-2026`, `chart-givers`, `chart-credit`,
  `chart-totals`, `chart-origin`, `chart-cells`, `chart-flow`, `strata`,
  `chart-picks`, `crossers-by-arm`, `calibration-parts`, `score-thirds`,
  `hits-curve`, `curves`, `tier-arms`, `null-draws`, `m2-outcomes`,
  `ratios`, `uplift-curve`, `list-by-level`, `added-curve`,
  `landing-bins`, `level-chart`, `level-spread`, `value-chart`,
  `blocks`, `made-of`, `beyond-picks`, `plan-curve` and `rule-on-list`.
- **Chart chunks, one for each figure:** `fig-givers-2026`,
  `fig-givers-dollars`, `fig-band-by-year`, `fig-band-credit`,
  `fig-totals-comb`, `fig-band-origin`, `fig-crossing-cells`,
  `fig-band-flow`, `fig-lapsed`, `fig-trial-grid`, `fig-officer-picks`,
  `fig-crossers-by-year`, `fig-m1-inputs`, `fig-test-years`,
  `fig-cv-folds`, `fig-calibration`, `fig-score-thirds`,
  `fig-hits-curve`, `fig-versus-chance`, `fig-roc-pr`, `fig-blind-spot`,
  `fig-arms-by-tier`, `fig-randomization`, `fig-outcomes`,
  `fig-odds-ratios`, `fig-uplift-curve`, `fig-gain-groups`,
  `fig-list-by-level`, `fig-added-curve`, `fig-two-rates`,
  `fig-landing`, `fig-level-totals`, `fig-level-spread`,
  `fig-value-shortfall`, `fig-contact-buys`, `fig-dollars-made-of`,
  `fig-beyond-picks`, `fig-hold-out`, `fig-rule-vs-list` and
  `fig-summary`, the summary’s chart, which runs last.

**The chunk below prints the commit of the code source and the R and
package versions.** The commit is the latest one that changed
`team/rex/model.qmd`, the first source of the copied model code, or a
note if no git history is available. The session information lists the R
version, the platform and the version of each loaded package, so you can
compare them with your own.

    Code source: team/rex/model.qmd at commit 68004e6 

    R version 4.3.3 (2024-02-29)
    Platform: x86_64-pc-linux-gnu (64-bit)
    Running under: Ubuntu 24.04.5 LTS

    Matrix products: default
    BLAS:   /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 
    LAPACK: /usr/lib/x86_64-linux-gnu/lapack/liblapack.so.3.12.0

    locale:
    [1] C

    time zone: Etc/UTC
    tzcode source: system (glibc)

    attached base packages:
    [1] stats     graphics  grDevices utils     datasets  methods   base     

    other attached packages:
     [1] patchwork_1.2.0        marginaleffects_0.18.0 lmtest_0.9-40         
     [4] zoo_1.8-12             sandwich_3.1-0         estimatr_1.0.2        
     [7] caret_6.0-94           lattice_0.22-5         knitr_1.45            
    [10] lubridate_1.9.3        forcats_1.0.0          stringr_1.5.1         
    [13] dplyr_1.1.4            purrr_1.0.2            readr_2.1.5           
    [16] tidyr_1.3.1            tibble_3.2.1           ggplot2_3.4.4         
    [19] tidyverse_2.0.0       

    loaded via a namespace (and not attached):
     [1] pROC_1.18.5          rlang_1.1.3          magrittr_2.0.3      
     [4] multcomp_1.4-25      compiler_4.3.3       systemfonts_1.0.5   
     [7] vctrs_0.6.5          reshape2_1.4.4       pkgconfig_2.0.3     
    [10] crayon_1.5.2         fastmap_1.1.1        backports_1.4.1     
    [13] labeling_0.4.3       utf8_1.2.4           rmarkdown_2.25      
    [16] prodlim_2023.08.28   tzdb_0.4.0           ragg_1.2.7          
    [19] bit_4.0.5            xfun_0.41            jsonlite_1.8.8      
    [22] recipes_1.0.9        parallel_4.3.3       R6_2.5.1            
    [25] stringi_1.8.3        parallelly_1.37.1    rpart_4.1.23        
    [28] estimability_1.4.1   Rcpp_1.0.12          iterators_1.0.14    
    [31] future.apply_1.11.1  pacman_0.5.1         Matrix_1.6-5        
    [34] splines_4.3.3        nnet_7.3-19          timechange_0.3.0    
    [37] tidyselect_1.2.0     yaml_2.3.8           timeDate_4032.109   
    [40] codetools_0.2-19     listenv_0.9.1        plyr_1.8.9          
    [43] withr_2.5.0          coda_0.19-4.1        evaluate_0.23       
    [46] future_1.33.1        survival_3.5-8       pillar_1.9.0        
    [49] checkmate_2.3.1      foreach_1.5.2        stats4_4.3.3        
    [52] insight_0.19.8       generics_0.1.3       vroom_1.6.5         
    [55] hms_1.1.3            munsell_0.5.0        scales_1.3.0        
    [58] globals_0.16.2       xtable_1.8-4         class_7.3-22        
    [61] glue_1.7.0           emmeans_1.10.0       tools_4.3.3         
    [64] data.table_1.14.10   ModelMetrics_1.2.2.2 gower_1.0.1         
    [67] mvtnorm_1.2-4        grid_4.3.3           ipred_0.9-14        
    [70] colorspace_2.1-0     nlme_3.1-164         Formula_1.2-5       
    [73] cli_3.6.2            textshaping_0.3.7    fansi_1.0.5         
    [76] lava_1.7.3           gtable_0.3.4         digest_0.6.34       
    [79] TH.data_1.1-2        farver_2.1.1         htmltools_0.5.7     
    [82] lifecycle_1.0.4      hardhat_1.3.1        bit64_4.0.5         
    [85] MASS_7.3-60.0.1     

## D. Claude Code use note

Rex Linder directed the build of this document with Claude Code,
Anthropic’s AI coding assistant, and decided the open points. A lead
session assembled the document and ran mechanical checks: that the
copied code is unchanged, that each number comes after the code that
makes it, and that no person id appears. Building agents, four of them
working at the same time, wrote the sections and drew the charts from a
blueprint shaped by audits of the executive report and the project’s
research and by critiques of its draft, with every number from the data
as an inline R expression. Four checking agents, each on a part it had
not written, checked each number and each method claim against R output
they computed themselves. A reviewing agent then read the finished page
and its figures for claims that say more than the evidence.
