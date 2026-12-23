"""Notes of the state travel document bylaws (state_travel_document_bylaws.py, MH-972)."""

LAW = "the Zakon o putnim ispravama Bosne i Hercegovine (corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine)"
SOURCE = ("Source: the act page of sluzbenilist.ba (free HTML), which says 'Ovaj akt nije unešen na bosanskom jeziku' but carries the "
          "Bosnian edition. Every line was compared, whitespace and dashes removed, with the free PDF of the whole issue: identical. ")
CHECK = ("Amendments: the act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py --gazette bih, patterns 'putn(e|oj|ih|a|im) "
         "isprav' and 'pasos', 2026-12-23) list no act that amends or repeals this one; issues whose page lists no act and whose PDF "
         "was not conclusive are not covered.")

NOTES = {
    "pravilnik-o-cijeni-putnih-isprava": [
        "Issued by the Council of Ministers of BiH under čl. 28 st. (4) of " + LAW + "; 110th session, 23. 10. 2014 (VM broj 174/14). "
        "In force on the eighth day after publication (čl. 6 st. 1), 12. 11. 2014. It replaces the rulebook of 56/14, whose prices for "
        "old official and diplomatic passports stay until the stock of forms runs out (čl. 5). (MH-972)",
        SOURCE + "The page prints each amount of the price list (čl. 2) on its own line and breaks two rows (items a) 2) and 3)); each "
        "row is one line here, in the page's words and order.",
        CHECK,
    ],
    "uputstvo-o-postupku-cijeni-i-nadleznosti-organa-za-izdavanje-putnih-isprava-u-roku-kracem-od-propisanog": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 19 st. (5) of " + LAW + "; signed 29. 10. 2014 (Broj "
        "06-2-30-4-121/14). In force on the eighth day after publication (čl. 6), 12. 11. 2014. (MH-972)",
        "It has no clause on the earlier instruction with the same title and subject (55/09, amended in 103/13), which it regulates anew.",
        SOURCE.rstrip(),
        CHECK,
    ],
}
