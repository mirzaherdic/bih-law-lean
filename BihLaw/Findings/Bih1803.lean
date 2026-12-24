import BihLaw.Findings.Bih1792

/-!
# BIH-1803: a convicted person may not be the founder of a preschool institution or a playroom, without a limit of time (USK Zakon o predškolskom odgoju i obrazovanju čl. 13 st. 6, čl. 23 st. 2) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1309, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju, Službeni glasnik Unsko-sanskog kantona 5/26 (10. 3. 2026), in force on the eighth day
after publication, 18. 3. 2026 (čl. 98).
* čl. 13 st. 6: 'Ukoliko je osnivač predškolske ustanove fizičko lice, to lice ne može biti lice protiv koga se vodi krivični postupak, ni lice koje je
  pravosnažno osuđeno na kaznu propisanu Krivičnim zakonom Federacije Bosne i Hercegovine (…), ni lice koje se vodi u registru osoba pravosnažno
  osuđenih za kaznena djela protiv spolne slobode i morala prema djeci i maloljetnicima …'
* čl. 23 st. 2: the same words for 'osnivač igraonice'.
* čl. 16 st. 5, čl. 18 st. 3: the minister decides that the conditions are met and approves the work ('rješenje o odobrenju za rad predškolske ustanove').
* čl. 23 st. 5, 8, 10: a playroom is registered as a company or a craft, by a 'rješenje o registraciji' of the competent body.
Both bars therefore close an approval or a status that a body of authority gives by decision (KZ čl. 118 st. 2 tač. c).

**'osuđeno na kaznu'.** KZ čl. 41 knows three punishments: prison, long-term prison and the fine (`Punished`). A suspended sentence is a 'mjera upozorenja'
(čl. 59): the court fixes a punishment and orders that it is not carried out (čl. 62 st. 1). Whether such a person is 'osuđeno na kaznu' can be doubted,
so suspended sentences are left out, in favour of no conflict; a remitted punishment is out by the words.

Not claimed: the bar during criminal proceedings, and the bar on persons in the register of 13/24 (KZ čl. 125 st. 4 never deletes a conviction for sexual
abuse of a child). In both witnesses the offence is another one. The cantonal law names the Krivični zakon only to say which punishments it means; it
does not yield to it.
-/

namespace BihLaw.Findings.Bih1803

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := article }

/-- 'osuđeno na kaznu propisanu Krivičnim zakonom': one of the punishments of KZ čl. 41. -/
def Punished : Sanction → Prop
  | .prison _ | .longTermPrison | .fine => True
  | _ => False

/-- USK čl. 13 st. 6 (quoted above). Conditions: founder of a preschool institution, a natural person; sentenced to a punishment of the KZ. -/
def cl13 : Norm Case Decision := bar (cantonalSource "čl. 13 st. 6") 20260318 [.founder] Punished

/-- USK čl. 23 st. 2 (quoted above). Conditions: founder of a playroom, a natural person; sentenced to a punishment of the KZ. -/
def cl23 : Norm Case Decision := bar (cantonalSource "čl. 23 st. 2") 20260318 [.founder] Punished

/-- The witness in words: a person sentenced to six years of prison for robbery served the sentence eleven years ago, has no later conviction, meets every
other condition and asks to found a preschool institution. The conviction is not yet deleted, so čl. 13 st. 6 bars them; under KZ čl. 119 st. 2 every
ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl13 :=
  genuine_after_prison "Unsko-sanski" rfl .founder (by decide) trivial

/-- The same for the founder of a playroom. -/
theorem conflict_playroom : GenuineConflict rehabilitation cl23 :=
  genuine_after_prison "Unsko-sanski" rfl .founder (by decide) trivial

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl13 :=
  genuine_after_fine "Unsko-sanski" rfl .founder (by decide) trivial

/-- The same for the founder of a playroom. -/
theorem conflict_playroom_after_fine : GenuineConflict noConsequence cl23 :=
  genuine_after_fine "Unsko-sanski" rfl .founder (by decide) trivial

end BihLaw.Findings.Bih1803
