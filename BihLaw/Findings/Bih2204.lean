import BihLaw.Findings.Bih2190

/-!
# BIH-2204: a person convicted of an offence punishable by three months of prison or more may not be head or acting head of a secondary school, without a limit of time (Unsko-sanski kanton, Zakon o srednjem obrazovanju čl. 145 st. 12 tač. c) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1599, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2190
(`BihLaw/Findings/Bih2190.lean`: a bar that looks at the offence, its general theorems, the two readings of 'može izreći', the witnesses). As there, only
final convictions are claimed, up to their deletion; the confirmed indictment and a 'mjera' without a conviction are not.

**The cantonal law.** Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25 (22. 12. 2025), in force on 1. 1. 2026 (čl. 198).
* čl. 145 st. 12: 'Dužnost direktora i vršioca dužnosti direktora ne može vršiti lice: … c) protiv kojeg je potvrđena optužnica ili izrečena osuđujuća pravosnažna presuda ili mjera za jedno ili više
  krivičnih djela za koja se odredbama važećeg Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna
  zatvora u trajanju od tri mjeseca i više.'
The item names no sentence, no time and no rehabilitation. The head's post is a function in a legal person (KZ čl. 118 st. 2 tač. a). BIH-1802 holds the bar of
this law on founders (čl. 23 st. 4), BIH-2216 the licence of teachers (čl. 122).

**Two criminal codes.** The offence may be one under the code of BiH or of the Federation. 'i' is read as joining two lists
of offences, not as asking that one offence be punishable under both codes: a judgment convicts under one of them. The witnesses are offences under the federal code; convictions under the code
of BiH are not covered (`Case`).
-/

namespace BihLaw.Findings.Bih2204

open BihLaw Bih1792 Bih2190
open Bih1805 (Application onApplication OffenceReading)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := article }

/-- čl. 145 st. 12 tač. c (quoted above). Conditions: head or acting head of a secondary school; a final conviction, not deleted; an offence for which prison of three months or more
can be imposed. -/
def cl145 (r : OffenceReading) : Norm Application Decision := offenceBar (cantonalSource "čl. 145 st. 12 tač. c") 20260101 [.schoolHead] (Reaches r)

/-- After prison, on either reading of the offence and whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (r : OffenceReading) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (cl145 r) :=
  offence_after_prison isConsequence "Unsko-sanski" rfl .schoolHead (by decide) (prison_reached r _)

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury (KZ čl. 172 st. 2) served the sentence eleven years ago, has no
later conviction, meets every other condition and is a candidate for head of the school. The conviction is deleted only after 15 years, so čl. 145 st. 12 tač. c
bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl145 .maximum) :=
  conflict_on_either_reading true .maximum

/-- The commoner case: a teacher fined for light bodily injury (KZ čl. 173 st. 1, up to a year of prison) paid the fine a year ago. KZ čl. 117 st. 2 lets no
legal consequence follow a fine; čl. 145 st. 12 tač. c bars them. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl145 .maximum) :=
  offence_after_fine "Unsko-sanski" rfl .schoolHead (by decide) (fine_reached _)

/-- The same after a suspended sentence for bodily injury (KZ čl. 172 st. 1), on either reading of the offence. -/
theorem conflict_after_suspended (r : OffenceReading) : GenuineConflict (onApplication noConsequence) (cl145 r) :=
  offence_after_suspended "Unsko-sanski" rfl .schoolHead (by decide) (suspended_reached r _)

end BihLaw.Findings.Bih2204
