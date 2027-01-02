import BihLaw.Findings.Bih4149

/-!
# BIH-4152: a public event reported late must be banned (Županija Zapadnohercegovačka, Zakon o javnim priredbama čl. 8 st. 1 tač. a) vs freedom of expression, limited only where necessary in a democratic society (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3663. The treaty norms, their open terms, the case law, the general proof and the controls are in `BihLaw/Findings/Bih4149.lean`.

**The cantonal law** (Narodne novine Županije Zapadnohercegovačke 17/24):
* čl. 8 st. 1: 'Nadležna Policijska uprava rješenjem će zabraniti održavanje javne priredbe, ako: a) nije pravodobno i uredno prijavljena'; danger is tač. d. St. 2: the ban is made 'najkasnije 24 sata prije početka'.
* čl. 6 st. 2: the report is due 'najkasnije pet dana prije početka održavanja' (120 hours).
* čl. 2 tač. a defines the public event with the words of Kanton 10 čl. 4 st. 1 (income, registered business, extra security). It has no 'u skladu s ovim zakonom', so `Bih4149.no_collision_if_compliance_defines` is no reading of this law.
  Tač. c defines 'naročito opravdani razlozi', which no article uses.
* čl. 3 leaves the rest to the FBiH Zakon o upravnom postupku. Čl. 7 st. 2: 24 hours can be enough to carry out extra measures. Čl. 14 st. 1 tač. e only gives the power to stop such an event.
-/

namespace BihLaw.Findings.Bih4152

open BihLaw BihLaw.Findings.Bih4149

def source : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/24", article := "čl. 8 st. 1 tač. a i st. 2, čl. 6 st. 2, čl. 2 tač. a" }

/-- Čl. 8 st. 1 tač. a: reports later than 120 hours before the start; the ban is possible until 24 hours before it. -/
def ban : Norm Event Banned := lateReportBan source 120 24

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire in Široki Brijeg, with sold tickets, four days (96 hours) before it. The report is complete; extra security is needed, but nothing suggests a danger; the company
has no excuse for the delay and asks for no reinstatement. Čl. 8 st. 1 tač. a has the police ban it. If the ban is not necessary in a democratic society in this case, čl. 10 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 96)) : GenuineConflict ban freedom :=
  conflict_of "Zapadnohercegovački" source rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 96)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Zapadnohercegovački" source rfl (by decide) (by decide) h

end BihLaw.Findings.Bih4152
