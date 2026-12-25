import BihLaw.Findings.Bih2190

/-!
# BIH-2212: a person convicted of an offence punishable by three months of prison or more may not be head of a secondary school, nor one convicted of an offence that makes them unsuitable for work with children an employee of a pupils' home, without a limit of time (Zeničko-dobojski kanton, Zakon o srednjoj školi čl. 141 st. 12 tač. b, čl. 161 st. 2) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1599, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2190
(`BihLaw/Findings/Bih2190.lean`: a bar that looks at the offence, its general theorems, the two readings of 'može izreći', the witnesses). As there, only
final convictions are claimed, up to their deletion; the confirmed indictment and a 'mjera' without a conviction are not.

**The cantonal law.** Zakon o srednjoj školi, Službene novine Zeničko-dobojskog kantona 9/17 (7. 8. 2017), in force on the eighth day after publication,
15. 8. 2017 (čl. 177).
* čl. 141 st. 12: 'Za direktora srednje škole i vršioca dužnosti direktora srednje škole ne može se imenovati: … b) osoba protiv koje je potvrđena
  optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se odredbama važećeg Krivičnog zakona Federacije Bosne i
  Hercegovine i Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više; …'
* čl. 161 st. 2: 'Osobi kojoj je izrečena pravosnažna presuda za krivično djelo koje, s obzirom na prirodu krivičnog djela, takvu osobu čini nepodobnom za rad
  s djecom neće biti dozvoljen rad u svojstvu odgajatelja, odnosno zaposlenika u domu.'
* čl. 120 st. 1: a school worker sentenced to prison for a listed offence is unfit for work with pupils 'osim ako je nastupila rehabilitacija po posebnom
  zakonu'. As in BIH-2211, the exception is written for that unfitness alone; čl. 141 and 161 do not repeat it.
* čl. 4 st. 3, 19 st. 5: a secondary school and a pupils' home are legal persons (KZ čl. 118 st. 2 tač. a, b).

**Two criminal codes.** The offence may be one under the code of BiH or of the Federation. 'i' is read as joining two lists
of offences, not as asking that one offence be punishable under both codes: a judgment convicts under one of them. The witnesses are offences under the federal code; convictions under the code
of BiH are not covered (`Case`).

**Two bars.** The finding rests on čl. 141, which leaves nothing to judge (`conflict`). In čl. 161 the kind of offence is an open term (`unsuitable`), so its
theorems take the home's finding as a hypothesis. The law names no body for it and says 'neće biti dozvoljen rad': once the offence is of that kind the bar
follows by law. Read as a mere condition for the job, the case after prison still stands. Only admission to the job is claimed, not its end for someone
already employed (KZ čl. 118 st. 1).
-/

namespace BihLaw.Findings.Bih2212

open BihLaw Bih1792 Bih2190
open Bih1805 (Application onApplication OffenceReading)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article := article }

/-- čl. 141 st. 12 tač. b (quoted above). Conditions: head or acting head of a secondary school; a final conviction, not deleted; an offence for which prison of three months or more
can be imposed. -/
def cl141 (r : OffenceReading) : Norm Application Decision := offenceBar (cantonalSource "čl. 141 st. 12 tač. b") 20170815 [.schoolHead] (Reaches r)

/-- After prison, on either reading of the offence and whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (r : OffenceReading) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (cl141 r) :=
  offence_after_prison isConsequence "Zeničko-dobojski" rfl .schoolHead (by decide) (prison_reached r _)

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury (KZ čl. 172 st. 2) served the sentence eleven years ago, has no
later conviction, meets every other condition and is a candidate for head of the school. The conviction is deleted only after 15 years, so čl. 141 st. 12 tač. b
bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl141 .maximum) :=
  conflict_on_either_reading true .maximum

/-- The commoner case: a teacher fined for light bodily injury (KZ čl. 173 st. 1, up to a year of prison) paid the fine a year ago. KZ čl. 117 st. 2 lets no
legal consequence follow a fine; čl. 141 st. 12 tač. b bars them. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl141 .maximum) :=
  offence_after_fine "Zeničko-dobojski" rfl .schoolHead (by decide) (fine_reached _)

/-- The same after a suspended sentence for bodily injury (KZ čl. 172 st. 1), on either reading of the offence. -/
theorem conflict_after_suspended (r : OffenceReading) : GenuineConflict (onApplication noConsequence) (cl141 r) :=
  offence_after_suspended "Zeničko-dobojski" rfl .schoolHead (by decide) (suspended_reached r _)

/-! ## Employees of a pupils' home -/

/-- The description of the offence in čl. 161 st. 2. -/
def unsuitable : OpenTerm Application :=
  { term := "krivično djelo koje, s obzirom na prirodu krivičnog djela, takvu osobu čini nepodobnom za rad s djecom"
    source := cantonalSource "čl. 161 st. 2"
    decidedBy := "the pupils' home that takes the person on, under inspection and court review; the law names no body for it"
    why := "the law lists no offences and gives no measure beyond the nature of the offence" }

/-- čl. 161 st. 2 (quoted above). Conditions: educator or other employee of a pupils' home; a final conviction, not deleted; an offence that by its nature makes the person unsuitable
for work with children. -/
def cl161 : Norm Application Decision := offenceBar (cantonalSource "čl. 161 st. 2") 20170815 [.pupilsHomeEmployee] unsuitable.Holds

/-- A candidate for educator in a pupils' home sentenced to six years of prison for grave bodily injury, served eleven years ago; the home finds that the offence makes them unsuitable for work
with children. The bar still stands, the consequence ended a year ago. On either reading of the bar (legal consequence or mere condition). -/
theorem conflict_home (isConsequence : Bool) (h : Determined [unsuitable] (prisonWitness .pupilsHomeEmployee)) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) cl161 :=
  offence_after_prison isConsequence "Zeničko-dobojski" rfl .pupilsHomeEmployee (by decide) (h _ (by simp))

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_home_after_fine (h : Determined [unsuitable] (fineWitness .pupilsHomeEmployee)) :
    GenuineConflict (onApplication noConsequence) cl161 :=
  offence_after_fine "Zeničko-dobojski" rfl .pupilsHomeEmployee (by decide) (h _ (by simp))

end BihLaw.Findings.Bih2212
