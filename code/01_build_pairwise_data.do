* ------------------------------------------------------------
* Supreme Court Cross-Ideological Alignment – Part 2
* Data Preparation File
* Terms 2020–2024
*
* This file:
* 1. Loads justice-centered SCDB voting data
* 2. Restricts to Terms 2020–2024
* 3. Constructs pairwise justice voting observations
* 4. Identifies ideological blocs
* 5. Generates same-side alignment indicator
* 6. Creates opinion-type variable (majority vs dissent)
* 7. Exports analysis-ready datasets
* ------------------------------------------------------------

* ------------------------------------------------------------
* Load justice-centered SCDB voting data
* ------------------------------------------------------------
use "SCDB_2025_01_justiceCentered_Citation", clear

* Restrict to Terms 2020–2024
keep if term >= 2020 & term <= 2024

* Retain only variables needed for alignment analysis
keep term justice caseId vote

* Drop equally divided votes and missing votes
drop if missing(vote) | vote == 8

* ------------------------------------------------------------
* Define majority and dissent status
* Majority includes concurrences (vote codes 1, 3, 4, 5)
* Dissent includes codes 2 and 7
* ------------------------------------------------------------
gen maj1  = inlist(vote, 1, 3, 4, 5)
gen diss1 = inlist(vote, 2, 7)

* ------------------------------------------------------------
* Construct pairwise justice observations within each case
* Each justice is paired with every other participating justice
* ------------------------------------------------------------
rename justice justice1
rename vote vote1

tempfile temp
save `temp'

rename justice1 justice2
rename maj1 maj2
rename diss1 diss2
rename vote vote2

joinby caseId using `temp'

* Remove self-pairs (justice paired with themselves)
drop if justice1 == justice2

* ------------------------------------------------------------
* Identify ideological blocs (SCDB justice codes)
*
* Liberals:
*   Breyer = 110
*   Sotomayor = 113
*   Kagan = 114
*   Jackson = 118
*
* Conservatives:
*   Thomas = 108
*   Roberts = 111
*   Alito = 112
*   Gorsuch = 115
*   Kavanaugh = 116
*   Barrett = 117
* ------------------------------------------------------------
gen liberal1      = inlist(justice1, 110, 113, 114, 118)
gen liberal2      = inlist(justice2, 110, 113, 114, 118)
gen conservative1 = inlist(justice1, 108, 111, 112, 115, 116, 117)
gen conservative2 = inlist(justice2, 108, 111, 112, 115, 116, 117)

* ------------------------------------------------------------
* Generate same-side alignment indicator
* Equals 1 if both justices are on the same side of the case
* (both majority or both dissent)
* ------------------------------------------------------------
gen same_side = maj1 == maj2

* ------------------------------------------------------------
* Generate opinion-type variable for justice1
* 1 = Majority
* 2 = Dissent
* ------------------------------------------------------------
gen opinion_type = .
replace opinion_type = 1 if maj1 == 1
replace opinion_type = 2 if diss1 == 1

label define opinion_lbl 1 "Majority" 2 "Dissent"
label values opinion_type opinion_lbl

* ------------------------------------------------------------
* Export datasets for separate analysis
* ------------------------------------------------------------

* Conservative–Liberal pairs
preserve
keep if conservative1 == 1 & liberal2 == 1
save "data/conservative_pairs.dta", replace
restore

* Liberal–Conservative pairs
preserve
keep if conservative2 == 1 & liberal1 == 1
save "data/liberal_pairs.dta", replace
restore

* ------------------------------------------------------------
* End of data preparation file
* ------------------------------------------------------------