import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0264 (rejected): who may work as an educator in a preschool institution, čl. 48 st. 4 and čl. 41 st. 2

Unsko-sanski kanton, Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26):

* čl. 41 st. 2: "Radno mjesto odgajatelja u predškolskoj ustanovi može imati osoba koja, uz opće uvjete propisane
  ovim Zakonom, ima višu (VI) ili visoku školsku spremu (VII) nastavničkog smjera, odnosno osoba sa završenim I, II i
  III ciklusom bolonjskog visokoobrazovnog procesa ili ekvivalent na nastavničkom fakultetu - smjer odgajatelj."
* čl. 48 st. 4: "Poslove odgajatelja u predškolskoj ustanovi mogu obavljati lica koja, pored općih uvjeta u pogledu
  stručne spreme, imaju završen VI ili VII stepen stručne spreme, odnosno I, II ili III ciklus bolonjskog sistema
  obrazovanja ili ekvivalent."
* čl. 42 st. 1 (Opći uvjeti za zapošljavanje): "Kandidati koji konkurišu na radna mjesta u predškolskim ustanovama
  moraju ispunjavati sljedeće opće uvjete: … c) da ima odgovarajuću diplomu, odnosno stepen stručne spreme utvrđen
  ovim Zakonom ili Pedagoškim standardima i normativima za predškolski odgoj i obrazovanje,"

**The candidate** read čl. 48 st. 4 as a sufficient condition of its own (any VI or VII degree, of any branch) and
čl. 41 st. 2 *a contrario* (no post without a teaching-branch degree): a graduate economist would be allowed by the
one and refused by the other.

**Why it is rejected.** Čl. 48 st. 4 does not stand alone: it applies "pored općih uvjeta u pogledu stručne spreme",
besides the general condition on qualifications, and the act has one such condition, čl. 42 st. 1 tač. c, "odgovarajuću
diplomu, odnosno stepen stručne spreme utvrđen ovim Zakonom ili Pedagoškim standardima". For an educator the diploma
this law fixes is the one of čl. 41 st. 2 (teaching branch, or a teachers' faculty, educator branch), and the
Pedagoški standardi (27/18, 31/21, 26/22, 25/25, čl. X st. 4) fix the preschool branch ("usmjerenje predškolski
odgoj i obrazovanje"); neither accepts a degree of another branch. So čl. 48 st. 4 adds the level (VI or VII, or a
Bologna cycle) to an appropriate diploma; it never allows a person without one. Read so, every person čl. 48 st. 4
allows holds the diploma čl. 41 st. 2 names, and the two never collide (`no_collision`). The economist of the
candidate has no appropriate diploma and falls under neither permission. The text, not a priority rule, settles it:
the words "pored općih uvjeta u pogledu stručne spreme" carry the cumulation.

Modelled: the applicant's level and whether the diploma is of the teaching / educator branch (the one čl. 41 st. 2
and the standards name). The other general conditions of čl. 42 (citizenship, age, health, …) are the same for both
paragraphs and are left out of both alike.
-/

namespace BihLaw.Findings.Bih0264

open BihLaw

/-- An applicant for an educator post, by the qualifications the paragraphs test. -/
structure Applicant where
  /-- "VI ili VII stepen stručne spreme, odnosno I, II ili III ciklus bolonjskog sistema … ili ekvivalent" -/
  higherLevel : Bool
  /-- the diploma is "nastavničkog smjera, … na nastavničkom fakultetu - smjer odgajatelj" (čl. 41 st. 2), the
  appropriate diploma of čl. 42 st. 1 tač. c for an educator -/
  educatorBranch : Bool

/-- Whether the preschool institution gives the applicant the educator post. -/
structure Hiring where
  hired : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- čl. 48 st. 4 read with čl. 42 st. 1 tač. c: "mogu obavljati lica koja, pored općih uvjeta u pogledu stručne
spreme, imaju završen VI ili VII stepen …".

Conditions encoded: the appropriate diploma (the general condition čl. 42 st. 1 tač. c, which for an educator is
the teaching / educator branch) and the level. Allows: hiring. -/
def mayWork : Norm Applicant Hiring :=
  { source := src "čl. 48 st. 4",
    scope := fun a => a.educatorBranch = true ∧ a.higherLevel = true,
    deontic := .permission fun _ h => h.hired = true }

/-- čl. 41 st. 2 *a contrario* (as the candidate reads it): the post is not given to a person without a VI or VII
degree of the teaching branch, or a Bologna cycle at a teachers' faculty, educator branch.

Conditions encoded: lacking the level or the branch. Compliant: not hiring. -/
def onlyTeachingBranch : Norm Applicant Hiring :=
  { source := src "čl. 41 st. 2 (a contrario)",
    scope := fun a => ¬ (a.educatorBranch = true ∧ a.higherLevel = true),
    deontic := .duty fun _ h => h.hired = false }

/-- The rejection: read with the general condition čl. 48 st. 4 names, the two paragraphs govern no common applicant,
so they collide nowhere. -/
theorem no_collision (a : Applicant) : ¬ Collide mayWork onlyTeachingBranch a :=
  fun ⟨ha, hb, _⟩ => hb.1 ha.1

/-- Hence no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict mayWork onlyTeachingBranch :=
  fun ⟨a, h, _⟩ => no_collision a h

/-- The candidate's reading of čl. 48 st. 4, without the general condition: any VI or VII degree. -/
def mayWorkAlone : Norm Applicant Hiring :=
  { mayWork with scope := fun a => a.higherLevel = true }

/-- A graduate economist: a VII degree, not of the teaching branch. -/
def economist : Applicant := { higherLevel := true, educatorBranch := false }

/-- Control: on the candidate's reading the economist is a collision. That reading drops the words "pored općih
uvjeta u pogledu stručne spreme", which is why it is not taken. -/
theorem candidate_reading_collides : Collide mayWorkAlone onlyTeachingBranch economist :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl fun h => Bool.noConfusion h.1,
    ⟨{ hired := true }, rfl, fun h => Bool.noConfusion h⟩⟩

end BihLaw.Findings.Bih0264
