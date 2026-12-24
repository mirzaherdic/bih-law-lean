import BihLaw.Findings.Bih1792

/-!
# BIH-1800: a convicted person may not enter the police service or be a member of the police board, without a limit of time (USK Zakon o policijskim službenicima čl. 46 tač. g, čl. 125 st. 4 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1308, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o policijskim službenicima Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst (14/06 with its
amendments to 8/24). `inForce` is the day 14/06 entered into force, 13. 9. 2006; the amendments that may have worded the points were not read, and the
date decides nothing between two legal orders.
* čl. 46: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … b) životna dob između 18 i 30 godina života za
  početni čin policajac i do 35 godina za početni čin mlađi inspektor; … g) da nije pravomoćno osuđena za krivično djelo; …'
* čl. 125 st. 1: the police board is an independent body of five, two serving officers, one former officer and 'dva člana iz reda građana'. St. 4: 'Član
  policijskog odbora može biti svaka osoba koja: … f) nije osuđivano za krivično djelo; …'
* čl. 122 st. 1 tač. g: service ends when a final sentence of three months of prison or more is imposed.

**Two witnesses.** Applicants to the police are at most 35, so more than five years of prison and ten years after it practically do not occur there: for
čl. 46 the witness is a person who was fined (`conflict_entry`). Entry into service is 'sticanje određenih zvanja, poziva ili zanimanja' (KZ čl. 118 st. 2
tač. b). A member of the police board from among the citizens can be of any age: there the first case stands too.
-/

namespace BihLaw.Findings.Bih1800

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := article }

/-- USK čl. 46 tač. g (quoted above). Conditions: employment as a police officer; convicted of a criminal offence. -/
def cl46 : Norm Case Decision := bar (cantonalSource "čl. 46 tač. g") 20060913 [.policeEntry] Convicted

/-- USK čl. 125 st. 4 tač. f (quoted above). Conditions: member of the police board; convicted of a criminal offence. -/
def cl125 : Norm Case Decision := bar (cantonalSource "čl. 125 st. 4 tač. f") 20060913 [.policeBoard] Convicted

/-- The witness in words: a lawyer, candidate from among the citizens, sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 125. The conviction is not yet deleted, so čl. 125 st. 4 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl125 :=
  genuine_after_prison "Unsko-sanski" rfl .policeBoard (by decide) (by simp [Convicted])

/-- A person of 25 fined for a criminal offence paid the fine a year ago and applies to the police. The conviction is deleted only after three years, so
čl. 46 tač. g bars them; KZ čl. 117 st. 2 lets no legal consequence, a ban on acquiring an occupation among them, follow a fine. -/
theorem conflict_entry : GenuineConflict noConsequence cl46 :=
  genuine_after_fine "Unsko-sanski" rfl .policeEntry (by decide) (by simp [Convicted])

/-- The same after a fine for the police board. -/
theorem conflict_board_after_fine : GenuineConflict noConsequence cl125 :=
  genuine_after_fine "Unsko-sanski" rfl .policeBoard (by decide) (by simp [Convicted])


end BihLaw.Findings.Bih1800
