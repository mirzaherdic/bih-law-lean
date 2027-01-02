import BihLaw.Findings.Bih4149

/-!
# BIH-4150: a public event reported late must be banned (Srednjobosanski kanton, Zakon o javnim priredbama čl. 9 st. 1 tač. a) vs freedom of expression, limited only where necessary in a democratic society (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3663. The treaty norms, their open terms, the case law, the general proof and the controls are in `BihLaw/Findings/Bih4149.lean`.

**The cantonal law** (Službene novine Srednjobosanskog kantona 10/24):
* čl. 9 st. 1: 'Policijska stanica će rješenjem zabraniti održavanje javne priredbe, ako: a) nije pravovremeno i uredno prijavljena'; danger is tač. d. St. 2: the ban is made 'najkasnije 48 sati prije početka'.
* čl. 7 st. 2: the report is due 'najkasnije sedam dana prije početka održavanja' (168 hours). St. 6: where all conditions are met, the police approve the event by a ruling.
* čl. 5 st. 1 defines the public event as in Kanton 10 (income, registered business, extra security); čl. 2 tač. a and d have the same two definitions, and no article uses 'naročito opravdani razlozi'.
* čl. 3 leaves the rest to the FBiH Zakon o upravnom postupku. Čl. 8 st. 2: 24 hours can be enough to carry out extra measures. Čl. 15 st. 1 tač. e only gives the power to stop such an event.
-/

namespace BihLaw.Findings.Bih4150

open BihLaw BihLaw.Findings.Bih4149

def source : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Službene novine Srednjobosanskog kantona 10/24", article := "čl. 9 st. 1 tač. a i st. 2, čl. 7 st. 2, čl. 5 st. 1" }

/-- Čl. 9 st. 1 tač. a: reports later than 168 hours before the start; the ban is possible until 48 hours before it. -/
def ban : Norm Event Banned := lateReportBan source 168 48

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire in Travnik, with sold tickets, six days (144 hours) before it. The report is complete; extra security is needed, but nothing suggests a danger; the company
has no excuse for the delay and asks for no reinstatement. Čl. 9 st. 1 tač. a has the police ban it. If the ban is not necessary in a democratic society in this case, čl. 10 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 144)) : GenuineConflict ban freedom :=
  conflict_of "Srednjobosanski" source rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 144)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Srednjobosanski" source rfl (by decide) (by decide) h

end BihLaw.Findings.Bih4150
