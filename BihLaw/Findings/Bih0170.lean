import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0170 (rejected): who bears the costs of an autopsy of a person who died in a health institution of an undetermined cause: the competent ministry (ZZZ čl. 183 st. 3 tač. 1, case st. 2 tač. 5) vs the health institution (čl. 183 st. 3 tač. 2, case st. 2 tač. 2)

Zakon o zdravstvenoj zaštiti (RS; Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; the corpus's
consolidation; čl. 179–183 as in corpus/). Formalized in MH-437.

čl. 183 st. 2: 'Obdukcija se obavezno obavlja u sljedećim slučajevima: … 2) kada je lice umrlo u zdravstvenoj
ustanovi, a nije utvrđen uzrok smrti, … 5) na zahtjev doktora medicine koji utvrđuje uzrok smrti, …'. St. 3: 'Troškove
obdukcije iz stava 2. ovog člana snosi: 1) u slučajevima iz t. 1) i 5) stava 2. ovog člana – nadležno ministarstvo,
2) u slučajevima iz tačke 2) stava 2. ovog člana – zdravstvena ustanova, …'.

Who establishes the cause of death: for a person who died in an institution of čl. 69, 76, 77, 78, 85, 86 and 89
'uzrok i vrijeme smrti utvrđuje odgovorni doktor medicine zdravstvene ustanove u kojoj je lice umrlo' (čl. 180
st. 1); for anyone else, the doctor the local self-government appoints (st. 2, 3). And: 'U slučaju da doktor
medicine koji utvrđuje uzrok smrti lica ne može pouzdano utvrditi uzrok smrti, obavezan je zatražiti obdukciju
umrlog lica kod nadležne zdravstvene ustanove' (čl. 181 st. 2).

So whenever the cause of a death in an institution is not established (case 2), the doctor who establishes the
cause, whichever doctor that is, must have requested the autopsy (case 5). Read on their own words the two cases
cross (case 2 without a request, case 5 outside an institution), and the two cost rules collide on every autopsy of
case 2 (`collide`). But case 2 without a request exists only where the doctor breaks čl. 181 st. 2, and there
nothing collides (tač. 1 does not govern). Read with čl. 181 st. 2, case 2 is a strict part of case 5, and if tač. 1
prevailed on it, tač. 2 would govern only autopsies where the doctor broke the law. The legislator wrote tač. 2 for
the institution's own unexplained deaths: it is the special rule, and the institution bears the costs.

Modelling choices.
* Situation: an autopsy performed under čl. 183 st. 2: whether there are grounds to suspect a crime (case 1),
  whether the person died in a health institution, whether the cause of death was established, whether the doctor
  establishing the cause requested the autopsy. The situation type carries čl. 181 st. 2 as a constraint
  (`lawful`): a cause not established means the doctor requested the autopsy. Cases 3, 4 and 6 (other payers) are not
  modelled; they are left out of both norms alike.
* 'nije utvrđen uzrok smrti' (case 2) is read as the doctor who establishes the cause could not establish it
  reliably (čl. 181 st. 2): the doctor's finding is how the cause is established (čl. 179 st. 2, 180).
* Conduct: who bears the costs.
* No priority clause between the points; one act, so posterior does not apply.
-/

namespace BihLaw.Findings.Bih0170

/-- An autopsy performed under ZZZ čl. 183 st. 2, in a course of events that honours čl. 181 st. 2. -/
structure Autopsy where
  /-- Grounds to suspect that the death was caused by or connected with a criminal offence (st. 2 tač. 1). -/
  crimeSuspicion : Bool
  /-- The person died in a health institution (st. 2 tač. 2). -/
  diedInInstitution : Bool
  /-- The cause of death was established (st. 2 tač. 2; čl. 180, 181 st. 2). -/
  causeEstablished : Bool
  /-- The doctor establishing the cause of death requested the autopsy (st. 2 tač. 5; čl. 181 st. 2). -/
  doctorRequested : Bool
  /-- čl. 181 st. 2: "U slučaju da doktor medicine koji utvrđuje uzrok smrti lica ne može pouzdano utvrditi uzrok
  smrti, obavezan je zatražiti obdukciju umrlog lica kod nadležne zdravstvene ustanove." -/
  lawful : causeEstablished = false → doctorRequested = true

/-- Who bears the costs of the autopsy (st. 3). -/
inductive Bearer where
  | ministry
  | institution
  | localGovernment
  | requester
  deriving Repr, DecidableEq

def zzzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26", article }

/-- čl. 183 st. 3 tač. 1: "u slučajevima iz t. 1) i 5) stava 2. ovog člana – nadležno ministarstvo", with st. 2
tač. 1 ("kada postoje osnovi sumnje da je smrt prouzrokovana krivičnim djelom ili da je smrt nastupila u vezi s
izvršenjem krivičnog djela") and tač. 5 ("na zahtjev doktora medicine koji utvrđuje uzrok smrti").

Conditions encoded: case 1 or case 5. Compliant: the competent ministry bears the costs. -/
def ministryPays : Norm Autopsy Bearer :=
  { source := zzzSource "čl. 183 st. 3 tač. 1"
    scope := fun a => a.crimeSuspicion = true ∨ a.doctorRequested = true
    deontic := .duty fun _ b => b = .ministry }

/-- čl. 183 st. 3 tač. 2: "u slučajevima iz tačke 2) stava 2. ovog člana – zdravstvena ustanova", with st. 2
tač. 2 ("kada je lice umrlo u zdravstvenoj ustanovi, a nije utvrđen uzrok smrti").

Conditions encoded: the person died in a health institution and the cause of death was not established.
Compliant: the health institution bears the costs. -/
def institutionPays : Norm Autopsy Bearer :=
  { source := zzzSource "čl. 183 st. 3 tač. 2"
    scope := fun a => a.diedInInstitution = true ∧ a.causeEstablished = false
    deontic := .duty fun _ b => b = .institution }

/-- A patient dies in a general hospital; its responsible doctor cannot establish the cause reliably and requests
an autopsy (čl. 180 st. 1, 181 st. 2). No suspicion of a crime. -/
def witness : Autopsy :=
  { crimeSuspicion := false, diedInInstitution := true, causeEstablished := false, doctorRequested := true,
    lawful := fun _ => rfl }

/-- The two cost rules do collide on such an autopsy: the ministry and the institution cannot both bear the
costs. -/
theorem collide : Collide institutionPays ministryPays witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    fun _ ⟨h1, h2⟩ => Bearer.noConfusion (h1.symm.trans h2)⟩

/-- Every autopsy of case 2 falls under case 5 too (čl. 181 st. 2) … -/
theorem case2_within_case5 (a : Autopsy) (h : institutionPays.scope a) : ministryPays.scope a :=
  Or.inr (a.lawful h.2)

/-- … and case 5 reaches further: a person who died at home, whose cause of death the local doctor could not
establish, so he requested the autopsy. -/
def diedAtHome : Autopsy :=
  { crimeSuspicion := false, diedInInstitution := false, causeEstablished := false, doctorRequested := true,
    lawful := fun _ => rfl }

theorem moreSpecific : MoreSpecific institutionPays ministryPays :=
  ⟨case2_within_case5, diedAtHome, Or.inr rfl, fun ⟨h, _⟩ => Bool.noConfusion h⟩

/-- *Lex specialis* settles the collision for tač. 2: within one act, rank and legal order, its conditions are
strictly narrower, and no clause orders the points otherwise. The institution bears the costs of an autopsy of its
own unexplained death; tač. 1 keeps case 5 outside institutions, and inside them where the cause was established
and the doctor still asked for an autopsy. -/
theorem settled : Settled institutionPays ministryPays :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two points are in no genuine conflict in any situation. -/
theorem no_genuine (a : Autopsy) : ¬ GenuineConflictAt institutionPays ministryPays a :=
  not_genuine_of_settled (Or.inl settled)

end BihLaw.Findings.Bih0170
