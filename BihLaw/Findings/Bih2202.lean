import BihLaw.Findings.Bih2190

/-!
# BIH-2202: a person convicted of an offence punishable by three months of prison or more may not be head of a primary school, nor one convicted of an offence that makes them unsafe or unsuitable for work with children its employee, without a limit of time (Unsko-sanski kanton, Zakon o osnovnom odgoju i obrazovanju čl. 138 st. 12 tač. c, čl. 110 st. 1 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1599, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2190
(`BihLaw/Findings/Bih2190.lean`: a bar that looks at the offence, its general theorems, the two readings of 'može izreći', the witnesses). As there, only
final convictions are claimed, up to their deletion; the confirmed indictment and a 'mjera' without a conviction are not.

**The cantonal law.** Zakon o osnovnom odgoju i obrazovanju, Službeni glasnik Unsko-sanskog kantona 19/23 (18. 9. 2023), 20/24, 5/26 (amendments applied in
`corpus/`), in force on the eighth day after publication, 26. 9. 2023 (čl. 170).
* čl. 138 st. 12: 'Dužnost direktora i vršioca dužnosti direktora ne može vršiti lice: … c) protiv kojeg je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više
  krivičnih djela za koja se odredbama važećeg Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna
  zatvora u trajanju od tri mjeseca i više.'
* čl. 110 st. 1: 'Kandidati koji konkurišu na radna mjesta u osnovnim školama moraju ispunjavati sljedeće opće uvjete: … f) da nisu osuđeni za krivično djelo
  koje ih s obzirom na prirodu krivičnog djela čini nesigurnim ili na drugi način nepodobnim za rad s djecom, …'
Neither names a sentence, a time or rehabilitation. The head's post is a function in a legal person (čl. 48 st. 4; KZ čl. 118 st. 2 tač. a), a job in the
school an occupation (tač. b).

**Two criminal codes.** The offence may be one under the code of BiH or of the Federation. 'i' is read as joining two lists
of offences, not as asking that one offence be punishable under both codes: a judgment convicts under one of them. The witnesses are offences under the federal code; convictions under the code
of BiH are not covered (`Case`).

**Two bars.** The finding rests on čl. 138, which leaves nothing to judge (`conflict`). In čl. 110 the kind of offence is an open term (`unsuitable`), so its
theorems take the school's finding as a hypothesis. The law gives no body the power to decide and says 'moraju ispunjavati': once the offence is of that kind
the candidate is out by law, a legal consequence as KZ čl. 118 defines it. Read as a mere condition for the job, the case after prison still stands.
A head must meet the general conditions too ('pored općih uvjeta', čl. 138 st. 1). `eligible` holds every condition other than the conviction.
-/

namespace BihLaw.Findings.Bih2202

open BihLaw Bih1792 Bih2190
open Bih1805 (Application onApplication OffenceReading)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article := article }

/-- čl. 138 st. 12 tač. c (quoted above). Conditions: head or acting head of a primary school; a final conviction, not deleted; an offence for which prison of three months or more
can be imposed. -/
def cl138 (r : OffenceReading) : Norm Application Decision := offenceBar (cantonalSource "čl. 138 st. 12 tač. c") 20230926 [.schoolHead] (Reaches r)

/-- After prison, on either reading of the offence and whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (r : OffenceReading) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (cl138 r) :=
  offence_after_prison isConsequence "Unsko-sanski" rfl .schoolHead (by decide) (prison_reached r _)

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury (KZ čl. 172 st. 2) served the sentence eleven years ago, has no
later conviction, meets every other condition and is a candidate for head of the school. The conviction is deleted only after 15 years, so čl. 138 st. 12 tač. c
bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl138 .maximum) :=
  conflict_on_either_reading true .maximum

/-- The commoner case: a teacher fined for light bodily injury (KZ čl. 173 st. 1, up to a year of prison) paid the fine a year ago. KZ čl. 117 st. 2 lets no
legal consequence follow a fine; čl. 138 st. 12 tač. c bars them. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl138 .maximum) :=
  offence_after_fine "Unsko-sanski" rfl .schoolHead (by decide) (fine_reached _)

/-- The same after a suspended sentence for bodily injury (KZ čl. 172 st. 1), on either reading of the offence. -/
theorem conflict_after_suspended (r : OffenceReading) : GenuineConflict (onApplication noConsequence) (cl138 r) :=
  offence_after_suspended "Unsko-sanski" rfl .schoolHead (by decide) (suspended_reached r _)

/-! ## Employees of a primary school -/

/-- The description of the offence in čl. 110 st. 1 tač. f. -/
def unsuitable : OpenTerm Application :=
  { term := "krivično djelo koje ih s obzirom na prirodu krivičnog djela čini nesigurnim ili na drugi način nepodobnim za rad s djecom"
    source := cantonalSource "čl. 110 st. 1 tač. f"
    decidedBy := "the primary school that takes the person on, under inspection and court review; the law names no body for it"
    why := "the law lists no offences and gives no measure beyond the nature of the offence" }

/-- čl. 110 st. 1 tač. f (quoted above). Conditions: a candidate for a job in a primary school; a conviction, not deleted; an offence that by its nature makes the person unsafe or otherwise
unsuitable for work with children. -/
def cl110 : Norm Application Decision := offenceBar (cantonalSource "čl. 110 st. 1 tač. f") 20230926 [.primarySchoolEmployee] unsuitable.Holds

/-- A candidate for a job in a primary school sentenced to six years of prison for grave bodily injury, served eleven years ago; the school finds that the offence makes them unsuitable for work
with children. The bar still stands, the consequence ended a year ago. On either reading of the bar (legal consequence or mere condition). -/
theorem conflict_employee (isConsequence : Bool) (h : Determined [unsuitable] (prisonWitness .primarySchoolEmployee)) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) cl110 :=
  offence_after_prison isConsequence "Unsko-sanski" rfl .primarySchoolEmployee (by decide) (h _ (by simp))

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_employee_after_fine (h : Determined [unsuitable] (fineWitness .primarySchoolEmployee)) :
    GenuineConflict (onApplication noConsequence) cl110 :=
  offence_after_fine "Unsko-sanski" rfl .primarySchoolEmployee (by decide) (h _ (by simp))

end BihLaw.Findings.Bih2202
