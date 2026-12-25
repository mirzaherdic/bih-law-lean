import BihLaw.Findings.Bih2190

/-!
# BIH-2211: a person convicted of an offence punishable by three months of prison or more may not be head or acting head of a primary school, without a limit of time (Zeničko-dobojski kanton, Zakon o osnovnoj školi čl. 98 st. 10 tač. b) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1599, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2190
(`BihLaw/Findings/Bih2190.lean`: a bar that looks at the offence, its general theorems, the two readings of 'može izreći', the witnesses). As there, only
final convictions are claimed, up to their deletion; the confirmed indictment and a 'mjera' without a conviction are not.

**The cantonal law.** Zakon o osnovnoj školi, Službene novine Zeničko-dobojskog kantona 3/18 (2. 3. 2018), in force on the eighth day after publication,
10. 3. 2018 (čl. 121).
* čl. 98 st. 10: 'Za direktora osnovne škole i vršioca dužnosti direktora osnovne škole ne može se konačno imenovati: … b) osoba protiv koje je potvrđena
  optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se odredbama važećeg Krivičnog zakona Federacije Bosne i
  Hercegovine i Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više; …'
* čl. 76 st. 1: a school worker sentenced to prison for a listed offence is unfit for work with children 'osim ako je nastupila rehabilitacija po posebnom
  zakonu'.
* čl. 18 st. 1: 'Osnovna škola ima svojstvo pravnog lica'; the head's post is a function in one (KZ čl. 118 st. 2 tač. a).

**The exception of čl. 76 does not reach čl. 98.** It is written for the unfitness of čl. 76 st. 1 alone. Čl. 98 st. 10 is a separate list of bars for the
head, needs no sentence of prison and names no rehabilitation. So the legislator knew the exception and left it out here.

**Two criminal codes.** The offence may be one under the code of BiH or of the Federation. 'i' is read as joining two lists
of offences, not as asking that one offence be punishable under both codes: a judgment convicts under one of them. The witnesses are offences under the federal code; convictions under the code
of BiH are not covered (`Case`).
-/

namespace BihLaw.Findings.Bih2211

open BihLaw Bih1792 Bih2190
open Bih1805 (Application onApplication OffenceReading)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article := article }

/-- čl. 98 st. 10 tač. b (quoted above). Conditions: head or acting head of a primary school; a final conviction, not deleted; an offence for which prison of three months or more
can be imposed. -/
def cl98 (r : OffenceReading) : Norm Application Decision := offenceBar (cantonalSource "čl. 98 st. 10 tač. b") 20180310 [.schoolHead] (Reaches r)

/-- After prison, on either reading of the offence and whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (r : OffenceReading) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (cl98 r) :=
  offence_after_prison isConsequence "Zeničko-dobojski" rfl .schoolHead (by decide) (prison_reached r _)

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury (KZ čl. 172 st. 2) served the sentence eleven years ago, has no
later conviction, meets every other condition and is a candidate for head of the school. The conviction is deleted only after 15 years, so čl. 98 st. 10 tač. b
bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl98 .maximum) :=
  conflict_on_either_reading true .maximum

/-- The commoner case: a teacher fined for light bodily injury (KZ čl. 173 st. 1, up to a year of prison) paid the fine a year ago. KZ čl. 117 st. 2 lets no
legal consequence follow a fine; čl. 98 st. 10 tač. b bars them. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl98 .maximum) :=
  offence_after_fine "Zeničko-dobojski" rfl .schoolHead (by decide) (fine_reached _)

/-- The same after a suspended sentence for bodily injury (KZ čl. 172 st. 1), on either reading of the offence. -/
theorem conflict_after_suspended (r : OffenceReading) : GenuineConflict (onApplication noConsequence) (cl98 r) :=
  offence_after_suspended "Zeničko-dobojski" rfl .schoolHead (by decide) (suspended_reached r _)

end BihLaw.Findings.Bih2211
