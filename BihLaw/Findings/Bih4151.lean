import BihLaw.Findings.Bih4149

/-!
# BIH-4151: a public event reported late must be banned (Županija Posavska, Zakon o javnim priredbama čl. 8 st. 1 tač. a) vs freedom of expression, limited only where necessary in a democratic society (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3663. The treaty norms, their open terms, the case law, the general proof and the controls are in `BihLaw/Findings/Bih4149.lean`.

**The cantonal law** (Narodne novine Županije Posavske 13/24):
* čl. 8 st. 1: 'Policijska stanica će rješenjem zabraniti održavanje javne priredbe, ako: a) nije pravodobno i uredno prijavljena'; danger is tač. d. St. 2: the ban is made 'najkasnije 48 sati prije početka'.
* čl. 6 st. 2: the report is due 'najkasnije sedam dana prije početka održavanja' (168 hours).
* čl. 4 st. 1 defines the public event as in Kanton 10, but asks for 'mjera osiguranja', not 'dodatnih'; čl. 2 st. 1 tač. a and c have the same two definitions ('osobito opravdani razlozi' here), and no article uses the second.
* čl. 3 leaves the rest to the FBiH Zakon o upravnom postupku. Čl. 7 st. 2: 24 hours can be enough to carry out extra measures; čl. 17 st. 2: the contract on their cost is made at the latest 48 hours before.
-/

namespace BihLaw.Findings.Bih4151

open BihLaw BihLaw.Findings.Bih4149

def source : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Narodne novine Županije Posavske 13/24", article := "čl. 8 st. 1 tač. a i st. 2, čl. 6 st. 2, čl. 4 st. 1" }

/-- Čl. 8 st. 1 tač. a: reports later than 168 hours before the start; the ban is possible until 48 hours before it. -/
def ban : Norm Event Banned := lateReportBan source 168 48

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire in Orašje, with sold tickets, six days (144 hours) before it. The report is complete; extra security is needed, but nothing suggests a danger; the company
has no excuse for the delay and asks for no reinstatement. Čl. 8 st. 1 tač. a has the police ban it. If the ban is not necessary in a democratic society in this case, čl. 10 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 144)) : GenuineConflict ban freedom :=
  conflict_of "Posavski" source rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 144)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Posavski" source rfl (by decide) (by decide) h

end BihLaw.Findings.Bih4151
