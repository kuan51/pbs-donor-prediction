# Rows removed from the synthetic donor data, and the links they lack

**To:** Professor Jeff Webb
**From:** Rex Linder, IS 6813 Group 4
**Date:** October 7, 2026
**Updated:** October 10, 2026, with the answers (see the Answers section)
**About:** Pull requests [#3](https://github.com/kuan51/pbs-donor-prediction/pull/3) (merged) and [#4](https://github.com/kuan51/pbs-donor-prediction/pull/4) in our team repo

## Summary

While cleaning the synthetic tables, we removed 36,044 Unite payments and propose removing 216,128 legacy payments.
Every one of these rows is a field-for-field copy of another row, with one link or value blanked out: the donor, the campaign code, the constituent, or the amount.
We removed them so that totals do not count the same gift twice.
For two of the groups, the data cannot tell us whether a copy is the same gift recorded twice or a second gift from someone who could not be matched, so we would like your answer on that (questions 1 and 2 below).
Update, October 10: all four questions were answered; every group is a copy, and the answers are recorded below.
The appendix lists the columns that hold only a placeholder in this release.

## What was removed

| File                                | Rows labeled                                        | Rows    | Dollars    | What the row is missing                     | Status               |
| ----------------------------------- | --------------------------------------------------- | ------- | ---------- | ------------------------------------------- | -------------------- |
| `unite_payments.csv`                | `payment_id` starts `SYN-DEF-unmatched_constituent` | 33,733  | $433,233   | Donor (`donor_id` is `SYN-ORPHAN`)          | Removed (#3, merged) |
| `unite_payments.csv`                | `payment_id` starts `SYN-DEF-unmatched_campaign`    | 1,225   | $14,297    | Campaign (`marketing_code` is `SYN-ORPHAN`) | Removed (#3, merged) |
| `unite_payments.csv`                | `payment_id` starts `SYN-DEF-nonpositive_amount`    | 1,086   | $0         | Amount (set to 0)                           | Removed (#3, merged) |
| `team_approach_legacy_payments.csv` | `ta_account_id` starts `SYN-UNMATCHED`              | 216,128 | $6,299,033 | Constituent (all seven ID columns blank)    | Removed (#4)         |

Effect on the clean tables:

| Table                           | Rows before | Rows after | Dollars before | Dollars after |
| ------------------------------- | ----------- | ---------- | -------------- | ------------- |
| `unite_payments`                | 1,722,698   | 1,686,654  | $20,079,042    | $19,631,512   |
| `team_approach_legacy_payments` | 1,202,857   | 986,729    | $35,215,057    | $28,916,024   |

We kept the 113 labeled soft credits (79 with recipient `SYN-ORPHAN`, 34 at $0).
They do not change any person's giving total.
Update, October 10: they are confirmed copies (answer 2), and a follow-up pull request drops them.

## How we know they are copies

**Unite payments.**
Each `SYN-DEF` row carries the `opportunity_id` of exactly one `SYN-PAY` payment.
Across all 13 columns, the pair differs only in `payment_id` and the one field the label names.
All 36,044 rows sit together at the end of the file (rows 1,686,655 to 1,722,698).
The no-donor rows are 2.00% of the `SYN-PAY` payments overall, and between 1.98% and 2.04% in every fiscal year and pledge type, which looks like a fixed sampling rate.

**Legacy payments.**
On rows with a constituent, `source_code` is a serial number: unique, and rising from 1 to 986,729 down the file.
Each `SYN-UNMATCHED` row reuses the `source_code` of exactly one of those rows.
Across all 44 columns, the pair differs only in `ta_account_id` and the constituent IDs.
Chance does not explain the match: 36.1% of rows with a constituent share date, amount, kind, type, state and zip with another such row, but none of them also share a `source_code`.
Each `SYN-UNMATCHED` "account" has exactly one row, and 134,362 of them are a lone `Sustaining` or `Additional` row.
No account with a constituent looks like that, because every one of them has a `One-Time` gift.

**What we could not prove.**
For the no-campaign copies, the giving fields in the constituents table leave the copies out for every donor where it makes a difference (87 of 87 and 17 of 17).
That confirms they are repeats.
For the no-donor Unite copies and the legacy copies, nothing in the data can show whether a copy is the same gift or a second gift from an unmatched donor, because no donor is attached.
We treated them as repeats.
If they are extra gifts instead, Unite revenue is $20.06 million, not $19.63 million, and legacy revenue is $35.2 million, not $28.9 million.
Donor-level histories and the $1,200 to $25,000 major-donor label come out the same either way, because these rows never joined to a donor.

## The missing links and why they matter

Each removed row is missing one link.
Here is what that link would let the project measure if it were present.

**Payment to donor (33,733 Unite rows).**
The donor link is what turns a payment into giving history: how often a person gives, how much each year, how recently, and whether a year lands in the $1,200 to $25,000 range we are predicting.
A payment with no donor can only count toward station revenue.
If these rows are extra gifts from people we cannot identify, we have no way to know whether those people would fall in the target range.
The student data dictionary (line 21) says every Unite donor link matches a constituent, so these rows were a surprise.

**Payment to campaign (1,225 Unite rows).**
The marketing code ties a gift to the solicitation that produced it.
That link is how a gift connects to `campaign_members`, where `responded` is built from payments on the same code in the same fiscal year.
With it, we can ask which kinds of asks move a donor up into the target range.
In this release, the code carries only a campaign name and a communication method, because the other campaign fields are placeholders (see the appendix).

**Legacy gift to household (216,128 legacy rows, 18% of the file).**
Legacy rows are the only giving history before FY2021 (gift dates run from July 1983 to June 2020).
That history gives each donor a first-gift year, a length of support, lifetime giving, and a record of past upgrades and lapses.
An unlinked legacy gift adds none of those to any donor.
If these rows stand for separate donors, those donors look brand new when they first appear in Unite.

**Amount (1,086 Unite rows at $0).**
No link is missing, but a $0 payment adds a payment row with no dollars, so payment counts per donor go up.
If a $0 row is meant to stand for something, such as a failed or reversed recurring charge, that would be a useful signal about donors at risk of lapsing.
The data does not say what it stands for.

## Questions for you

1. Are the `SYN-UNMATCHED` legacy rows extra gifts, or repeats of the row that shares their `source_code`? The student data dictionary (line 21) says only that "some legacy rows link to no constituent." PR #4 stayed a draft until we knew.
2. Same question for the 33,733 no-donor `SYN-DEF-unmatched_constituent` Unite rows. Are they anonymous payments, or repeats of the payment with the same `opportunity_id`?
3. Were the `SYN-DEF` rows planted as a cleaning exercise? If so, could the Known issues section of the student data dictionary name them? It currently says "None at release," and line 21 lists only legacy rows and soft credits as unmatched links.
4. If these rows are meant to be separate gifts, could a later release attach them to donors, or say that they should stay unlinked? That would let us test how much unlinked giving changes the target-range counts.

## Answers (October 8, 2026)

Professor Webb answered on PR #4 (comment of October 8, 2026).
In his words, the analysis "was correct on every point I checked."

1. The `SYN-UNMATCHED` legacy rows "are copies of the linked rows that share their `source_code`. They are not separate gifts and are not part of any constituent's giving." Removing them, as PR #4 does, is consistent with that.
2. "The same holds for the `SYN-DEF` Unite rows with no donor, and for the `SYN-DEF` soft credits."
3. "Yes, these rows were planted. The labels in their IDs were an oversight, not part of the design."
4. "No. The data files will not change, and these rows stay unlinked."

Two more points from the reply:

- The student data dictionary's statement about links was an error: it "left out the Unite payments whose donor or marketing code matches nothing." He said a corrected dictionary is in the data repo and announced it on Canvas. As of October 10 the GitHub copy of the repo still shows the October 3 version (`3b93fa5`), so the line 21 link below points to the old wording.
- On the placeholder columns in the appendix: channel, campaign type, timing and thank-you gifts "could well matter for who moves into the major-donor range," but this release did not model them and will not be extended to add them.

What changed in our repo as a result: the cleaning notebook and `data/README.md` now state the copy rule as confirmed rather than as an assumption, PR #4 is out of draft, and the 113 planted soft credits will be dropped in a follow-up pull request.

## Appendix: columns that hold only a placeholder

We checked every column in the synthetic CSVs.
The columns below hold one placeholder value or are blank in every row, so they carry no information and we dropped them.
The meaning column is quoted or paraphrased from your reference dictionaries (`data_dictionary_unite_and_team_approach.md` and `soft_credits_data_dictionary.md`).

| Table            | Column                                                                                               | Value in this release                          | Meaning, per the reference dictionary                                                                                                                                         |
| ---------------- | ---------------------------------------------------------------------------------------------------- | ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| campaign_codes   | `Activity`, `Activity Type`, `Campaign Type`                                                         | `"A"`, `"M"`, `"Q"`                            | Characters 1-3 of the code: annual vs. matching vs. legacy giving; membership vs. major gift vs. sustainers; new, lapsed, renewal, upgrade, add-gift and other campaign types |
| campaign_codes   | `Initiative Year`, `Initiative Month`                                                                | `"00"`, `"00"`                                 | Characters 4-7: year and month of the campaign                                                                                                                                |
| campaign_codes   | `Effort`, `Segment`                                                                                  | `"00"`, `"000"`                                | Characters 8-12: solicitation attempt number, and donor segment within the effort                                                                                             |
| campaign_codes   | `Source Category`, `Communication Type`, `Gift Type`                                                 | `"Synthetic"`                                  | Category of the code; type of contact (direct mail, email, giving day, ...); gift type the code asks for (renewal, upgrade, new sustainer, ...)                               |
| campaign_codes   | `Active`, `Solicitation`                                                                             | `"True"`                                       | Whether the campaign happened; whether it was a solicitation                                                                                                                  |
| campaign_codes   | `Campaign Description`                                                                               | blank                                          | Text description of the campaign                                                                                                                                              |
| unite_payments   | `pledge_gift_status`                                                                                 | `"Paid"`                                       | Status of the pledge: Funded, Paid, Terminated, Active                                                                                                                        |
| team_approach    | `activity`, `activity_type`, `campaign`, `initiative`, `effort`, `segment`                           | `"A"`, `"M"`, `"Q"`, `"0000"`, `"00"`, `"000"` | The same code characters as above, for legacy gifts                                                                                                                           |
| team_approach    | `source_category`, `communication_method`, `communication_type`, `technique_trans`, `payment_method` | `"Synthetic"`                                  | How the gift reached PBS Utah, and how the donor was asked                                                                                                                    |
| team_approach    | `program_source`                                                                                     | `"SYN"`                                        | Where the TV program tied to the gift came from                                                                                                                               |
| team_approach    | `source_description`, `program`, `county`                                                            | blank                                          | Name of the source code; TV program tied to the gift; county of the constituent                                                                                               |
| team_approach    | `city`                                                                                               | `"Synthetic City"`                             | City of the constituent                                                                                                                                                       |
| team_approach    | `premium_1_code` ... `premium_6_name` (12 columns)                                                   | blank                                          | Thank-you gift codes and names                                                                                                                                                |
| team_approach    | `constituent_id_3` ... `constituent_id_7` (5 columns)                                                | blank                                          | Further household members matched to the gift                                                                                                                                 |
| constituents     | `Address City`                                                                                       | `"Synthetic City"` or blank                    | City of the constituent                                                                                                                                                       |
| constituents     | `UofU Degree Count`, `UofU Degree Info`, `Latest UofU Degree Year`, `UofU Employment Status`         | `0` or blank                                   | University of Utah degrees and employment (your dictionary notes these are blank)                                                                                             |
| constituents     | `Has UofU Legacy Gift`, `Legacy Circle Member PBS Utah`                                              | `"False"`                                      | Planned or bequest gift on record                                                                                                                                             |
| soft_credits     | `Credit Gift Type`                                                                                   | `"Payment"`                                    | Outright Gift, Payment, or Matching Gift                                                                                                                                      |
| campaign_members | `indirect_response`                                                                                  | `"False"`                                      | The constituent joined the campaign without being directly asked                                                                                                              |

Three related points:

- **Codes have no structure.** Marketing codes (`SYN-CODE-000456`) and legacy source codes (`SYN-00000019`) are serial numbers, not the 12-character codes your Supplement 1 describes. So the campaign type, timing, effort and segment cannot be read from the code either.
- **Some columns copy another column.** `payment_frequency` pairs one-to-one with `pledge_gift_type` (Monthly with Recurring, Annual with Outright), and legacy `pledge_time` copies `gift_date`. In this release, `Marital Status` is only `"Married"` or blank.
- **Why it matters.** Together, these columns would describe how each donor was asked, through which channel, at what point in a campaign, and what thank-you gift they chose. Those are the parts of the data most likely to explain why a donor moves up into the $1,200 to $25,000 range.

We kept a list of every dropped column in our cleaning notebook so we can review it again later in the project.

## Links

- PR #3, Unite copies removed: [https://github.com/kuan51/pbs-donor-prediction/pull/3](https://github.com/kuan51/pbs-donor-prediction/pull/3)
- PR #4, legacy copies: [https://github.com/kuan51/pbs-donor-prediction/pull/4](https://github.com/kuan51/pbs-donor-prediction/pull/4)
- Cleaning notebook, Unite rule and proof: [data_sanitization.qmd L559-L606](https://github.com/kuan51/pbs-donor-prediction/blob/27dc3feb15e90d4f53811a9bbcd794f6601a4433/data/data_sanitization.qmd#L559-L606)
- Cleaning notebook, legacy rule and proof (PR #4 branch): [data_sanitization.qmd L731-L787](https://github.com/kuan51/pbs-donor-prediction/blob/35927b9d48993aee8d0fa5d8a18e42f2ce4e7545/data/data_sanitization.qmd#L731-L787)
- Student data dictionary, line 21 (expected unmatched links): [https://github.com/jefftwebb/donor_prediction_capstone_project/blob/3b93fa5a6e696d48b2343a74a3a0ad271ea239a7/docs/student_data_dictionary_synthetic.md#L21](https://github.com/jefftwebb/donor_prediction_capstone_project/blob/3b93fa5a6e696d48b2343a74a3a0ad271ea239a7/docs/student_data_dictionary_synthetic.md#L21)
