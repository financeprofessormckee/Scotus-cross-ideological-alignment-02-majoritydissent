set more off

* ------------------------------------------------------------
* Conservative Justices – Majority vs Dissent
* ------------------------------------------------------------

use "data/conservative_pairs.dta", clear

* ------------------------------------------------------------
* Construct sorted justice variable (ordered by gap, descending)
* SCDB justice codes:
* Breyer = 110
* Sotomayor = 113
* Jackson = 118
* Kagan = 114
* ------------------------------------------------------------
gen justice_sorted = .
replace justice_sorted = 1 if justice1 == 110   // Breyer
replace justice_sorted = 2 if justice1 == 113   // Sotomayor
replace justice_sorted = 3 if justice1 == 118   // Jackson
replace justice_sorted = 4 if justice1 == 114   // Kagan

label define sortedlbl ///
    1 "Breyer" ///
    2 "Sotomayor" ///
    3 "Jackson" ///
    4 "Kagan"

label values justice_sorted sortedlbl

* ------------------------------------------------------------
* Interaction model for plotting
* ------------------------------------------------------------
logit same_side i.justice_sorted##i.opinion_type, cluster(caseId)

margins justice_sorted#opinion_type

marginsplot, ///
    horizontal ///
    recast(scatter) ///
    recastci(rcap) ///
	ciopts(lwidth(thin)) ///
    plot1opts(msymbol(circle) mcolor(navy)) ///
    plot2opts(msymbol(circle) mcolor(maroon)) ///
	xscale(range(.05 .80)) ///
	xlabel(.05 .15 .25 .35 .45 .55 .65 .75 .85, nogrid) ///
	yscale(reverse) ///
    ylabel(, nogrid valuelabel angle(0)) ///
    legend(off) ///
    xtitle("Probability of Voting with Conservative Justices") ///
	ytitle("") ///
    title("Cross-Ideological Alignment by Opinion Type")
	
graph export "output/figures/part01_liberals.png", replace
	
* ------------------------------------------------------------
* Majority-only pairwise comparisons
* ------------------------------------------------------------
logit same_side i.justice_sorted if maj1 == 1, cluster(caseId)
margins justice_sorted, pwcompare(effects)

* ------------------------------------------------------------
* Dissent-only pairwise comparisons
* ------------------------------------------------------------
logit same_side i.justice_sorted if diss1 == 1, cluster(caseId)
margins justice_sorted, pwcompare(effects)

* ------------------------------------------------------------
* Majority–Dissent gap (interaction marginal effects)
* ------------------------------------------------------------
logit same_side i.justice_sorted##i.opinion_type, cluster(caseId)
margins justice_sorted, dydx(opinion_type)
