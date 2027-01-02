import BihLaw.Findings.Bih4149

/-!
# BIH-4153: a public event reported late must be banned (Zeničko-dobojski kanton, Zakon o javnim priredbama čl. 8 st. 1 tač. a) vs freedom of expression, limited only where necessary in a democratic society (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3663. The treaty norms, their open terms, the case law, the general proof and the controls are in `BihLaw/Findings/Bih4149.lean`.

**The cantonal law** (Službene novine Zeničko-dobojskog kantona 18/23):
* čl. 8 st. 1: 'Nadležna policijska stanica će rješenjem zabraniti održavanje javne priredbe, ako: a) nije blagovremeno i uredno prijavljena; b) …; c) je prijavljena na prostoru koji nije namijenjen … i d) postoji stvarna opasnost …'. St. 2: the ban is made and
  served 'najkasnije 48 sati prije održavanja'.
* **The 'i' before tač. d.** Read as a list of grounds, each enough by itself: the events laws of the other four cantons have the same grounds without 'i', and together they would leave a dangerous event that was reported in time without a ban. An inference from the
  text. If all four had to be met together, there would be no ban without danger and nothing would collide (`no_collision_if_cumulative`).
* čl. 6 st. 2: the report is due 'najkasnije sedam dana prije početka održavanja' (168 hours).
* čl. 4 st. 1 defines the public event as in Kanton 10; čl. 2 tač. a and c have the same two definitions, and no article uses 'naročito opravdani razlozi'.
* čl. 3 leaves the rest to the FBiH Zakon o upravnom postupku. Čl. 7 st. 2: 24 hours can be enough to carry out extra measures. Čl. 14 st. 1 tač. e only gives the power to stop such an event.
-/

namespace BihLaw.Findings.Bih4153

open BihLaw BihLaw.Findings.Bih4149

def source : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Službene novine Zeničko-dobojskog kantona 18/23", article := "čl. 8 st. 1 tač. a i st. 2, čl. 6 st. 2, čl. 4 st. 1" }

/-- Čl. 8 st. 1 tač. a: reports later than 168 hours before the start; the ban is possible until 48 hours before it. -/
def ban : Norm Event Banned := lateReportBan source 168 48

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire in Zenica, with sold tickets, six days (144 hours) before it. The report is complete; extra security is needed, but nothing suggests a danger; the company
has no excuse for the delay and asks for no reinstatement. Čl. 8 st. 1 tač. a has the police ban it. If the ban is not necessary in a democratic society in this case, čl. 10 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 144)) : GenuineConflict ban freedom :=
  conflict_of "Zeničko-dobojski" source rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 144)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Zeničko-dobojski" source rfl (by decide) (by decide) h

/-! ## Control: the four grounds read together -/

/-- The reading not taken: 'i' before tač. d joins all four grounds. Only the one that matters, danger, is added here; the others could only narrow the ban further. -/
def banIfCumulative : Norm Event Banned :=
  { ban with scope := fun s => ban.scope s ∧ s.danger = true }

/-- On it nothing collides where there is no danger, so not in the witness either. -/
theorem no_collision_if_cumulative (s : Event) (h : s.danger = false) : ¬ Collide banIfCumulative freedom s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih4153
