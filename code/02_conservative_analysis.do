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
replace justice_sorted = 1 if justice1 == 112   // Alito
replace justice_sorted = 2 if justice1 == 116   // Kavanaugh
replace justice_sorted = 3 if justice1 == 108   // Thomas
replace justice_sorted = 4 if justice1 == 111   // Roberts
replace justice_sorted = 5 if justice1 == 117   // Barrett
replace justice_sorted = 6 if justice1 == 115   // Gorsuch

label define sortedlbl ///
    1 "Alito" ///
    2 "Kavanaugh" ///
    3 "Thomas" ///
    4 "Roberts" ///
    5 "Barrett" ///
    6 "Gorsuch"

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
    xscale(range(.05 .78)) ///
    xlabel(.05(.10).75, nogrid) ///
    yscale(reverse) ///
    ylabel(, nogrid valuelabel angle(0)) ///
    legend(off) ///
    xtitle("Probability of Voting with Liberal Justices") ///
    ytitle("") ///
    title("Cross-Ideological Alignment by Opinion Type") ///
    name(cons_plot, replace)

graph export "output/figures/part02_conservatives.png", replace width(2400)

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