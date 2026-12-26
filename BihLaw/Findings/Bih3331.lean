import BihLaw.Findings.Bih3378

/-!
# BIH-3331: an assembly notified less than seven days before must be banned (TK Zakon o javnom okupljanju čl. 17 tač. d) vs only limits necessary in a democratic society (European Convention čl. 11, Covenant čl. 21)

Formalized in MH-2377. Treaty norms and open terms: `BihLaw/Findings/Bih3377.lean`; the ban, its general proof and the controls: `BihLaw/Findings/Bih3378.lean`.

**The cantonal law** (Službene novine Tuzlanskog kantona 1/12, 11/15):
* čl. 17: 'Zabranit će se održavanje mirnog okupljanja, ako: … d) nije blagovremeno i uredno prijavljeno kada je prijavljivanje obvezno'. Danger is a separate ground (tač. a). Čl. 18 st. 2: the ban must be made 48 hours before the start (24 in the case of čl. 10 st. 5).
* čl. 10 st. 4: notice 'najkasnije sedam dana prije početka' (168 hours); st. 5: 48 hours 'iz naročito opravdanih razloga … uz obrazloženje'.
* čl. 12: indoor meetings, election rallies and protests of individuals are not notified; čl. 8 st. 3: nor spontaneous assemblies on the places set aside (čl. 15).
* čl. 26 tač. d lets the police ('ovlašteni su') stop an assembly not notified in time. A power; the ban of čl. 17 is none.
* čl. 5 st. 1 on limits 'nužna u demokratskom društvu' is worded as in Kanton Sarajevo (`Bih3378.no_collision_if_art5_is_a_condition` for the other reading).

The witness, six days before and without reasons, is weaker than that of BIH-3377, as in BIH-3378; but the time of notice is the longest of the four cantons, and the police have four days to decide.
-/

namespace BihLaw.Findings.Bih3331

open BihLaw BihLaw.Findings.Bih3377 BihLaw.Findings.Bih3378

def tkSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article := "čl. 17 tač. d, čl. 10 st. 4 i 5" }

/-- Čl. 17 tač. d with čl. 10 st. 4 (seven days) and st. 5 (48 hours). -/
def ban : Norm Gathering Stopped := lateNoticeBan tkSource 168 48

/-- The witness in words: 50 people send a complete notice of a protest in a park in Tuzla six days (144 hours) before it and give no reasons for the delay. Nobody is in danger. Čl. 17 tač. d has the police ban it. If the ban is not necessary in a democratic society
in this case, čl. 11 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 144 false)) : GenuineConflict ban freedom :=
  conflict_of "Tuzlanski" tkSource rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 144 false)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Tuzlanski" tkSource rfl (by decide) (by decide) h

end BihLaw.Findings.Bih3331
