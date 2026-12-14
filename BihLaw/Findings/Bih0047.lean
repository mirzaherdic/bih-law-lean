import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0047: employee who ceases to meet the conditions of the post because a final decision bans him from its work: put on raspolaganje (Pravilnik o internom premještaju čl. 12 st. 1) vs employment ended by force of law where a final decision bans him from the work and he cannot be reassigned (Zakon o radu u institucijama BiH čl. 71 st. 1 tač. a)

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10,
32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text) and the Council
of Ministers' Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i
Hercegovine (Službeni glasnik BiH 19/12), adopted under čl. 9 st. 2 of the law. Formalized in MH-279.

An employee works on a post whose conditions, set in the employer's internal organisation rulebook
(Pravilnik čl. 3 st. 1), include the right to do the work the post consists of (a driver's post and a
valid right to drive, say). A final decision of a court or another competent body forbids the employee
to do that work, and no other post is free: he cannot be reassigned, and internal transfer is not
possible. The law ends the employment by force of law on the day the final decision is delivered (čl. 71
st. 1 tač. a, third indent). The rulebook requires the employer to put him on raspolaganje (čl. 12
st. 1: 'Zaposlenik se stavlja na raspolaganje … ako zaposlenik prestane ispunjavati uvjete radnog mjesta
na koje je raspoređen, a interni premještaj nije moguć'), which keeps the employment and full pay for
two to six months (law čl. 88 st. 1, 3) and lets him be taken over by another employer (Pravilnik čl. 12
st. 2–3). No conduct of the employer honours both.

Modelling choices.
* The situation type is an employee of an institution of BiH or its bodies who is not a civil servant,
  or one expressly exempted from the civil service law (law čl. 1 st. 2 tač. a–b, Pravilnik čl. 2 st. 1
  tač. a–b), on the day a final ban is delivered or the change in conditions occurs. Employees of tač. c
  are left out for both norms alike.
* 'ne može se rasporediti na druge poslove' (law) and 'interni premještaj nije moguć' (rulebook) are kept
  as two fields; the witness sets both false.
* Whether a ban on the work of the post is a case of 'prestane ispunjavati uvjete radnog mjesta' is the
  reading this finding rests on. The rulebook does not define the phrase; its čl. 3 st. 1 counts among a
  post's conditions those 'utvrđenih pravilnikom o unutrašnjoj organizaciji, kao i sposobnostima'. The
  witness is an employee whose post's conditions include the right the ban takes away; an employer whose
  internal rulebook sets no such condition is outside the witness.
* Conduct: what becomes of the employment: it ends, he is put on raspolaganje, or it continues
  unchanged.
* The law's own raspolaganje cases (čl. 87 st. 1 abolition of the employer or the post 'i u drugim
  slučajevima određenim zakonom'; čl. 46 st. 3 reduced working capacity) are not modelled: they do not
  cover a ban, and the conflict does not need them.
-/

namespace BihLaw.Findings.Bih0047

/-- An employee on the day the case arises. -/
structure Employee where
  /-- By law or a final decision of a court or another competent body he is forbidden to do certain
  work, and the final decision has been delivered (law čl. 71 st. 1 tač. a, third indent). -/
  bannedByFinalDecision : Bool
  /-- He can be reassigned to other work ('a ne može se rasporediti na druge poslove'). -/
  reassignable : Bool
  /-- The employer is abolished (Pravilnik čl. 12 st. 1). -/
  employerAbolished : Bool
  /-- The post is abolished by the employer's rulebook (Pravilnik čl. 12 st. 1). -/
  postAbolished : Bool
  /-- He has ceased to meet the conditions of his post (Pravilnik čl. 12 st. 1). -/
  ceasedToMeetConditions : Bool
  /-- Internal transfer is possible (Pravilnik čl. 12 st. 1, 'a interni premještaj nije moguć'). -/
  transferPossible : Bool
  deriving Repr

/-- What becomes of the employment. -/
inductive Outcome where
  | ended
  | raspolaganje
  | continues
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12", article }

/-- Law čl. 71 st. 1: "Radni odnos prestaje: a) po sili zakona: … • ako mu je po zakonu, odnosno
pravosnažnoj odluci suda ili drugog nadležnog organa, zabranjeno da obavlja određene poslove, a ne može se
rasporediti na druge poslove - danom dostavljanja pravosnažne odluke o zabrani obavljanja tih poslova;"

Conditions encoded: a delivered final ban on certain work and no reassignment possible. Compliant: the
employment ends. -/
def endedByLaw : Norm Employee Outcome :=
  { source := lawSource "čl. 71 st. 1 tač. a"
    scope := fun e => e.bannedByFinalDecision = true ∧ e.reassignable = false
    deontic := .duty fun _ o => o = .ended }

/-- Pravilnik čl. 12 st. 1: "Zaposlenik se stavlja na raspolaganje u slučaju ako se ukida poslodavac, ako
se pravilnikom poslodavca ukine radno mjesto na koje je zaposlenik raspoređen ili ako zaposlenik prestane
ispunjavati uvjete radnog mjesta na koje je raspoređen, a interni premještaj nije moguć."

Conditions encoded: one of the three cases, and internal transfer not possible. Compliant: he is put on
raspolaganje. -/
def raspolaganje : Norm Employee Outcome :=
  { source := rulebookSource "čl. 12 st. 1"
    scope := fun e => (e.employerAbolished = true ∨ e.postAbolished = true ∨
        e.ceasedToMeetConditions = true) ∧ e.transferPossible = false
    deontic := .duty fun _ o => o = .raspolaganje }

/-- Witness: a driver forbidden to drive by a final court decision, whose post requires the right to
drive, with no free post he could be reassigned or transferred to; employer and post not abolished. -/
def witness : Employee :=
  { bannedByFinalDecision := true, reassignable := false, employerAbolished := false,
    postAbolished := false, ceasedToMeetConditions := true, transferPossible := false }

theorem collide : Collide endedByLaw raspolaganje witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩,
    fun o h => by
      have h₁ : o = .ended := h.1
      have h₂ : o = .raspolaganje := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Neither norm yields to the other and their ranks differ, so neither *lex specialis* nor *lex
posterior* reaches across, and no rule reconciles them: the collision is genuine. -/
theorem conflict : GenuineConflict endedByLaw raspolaganje :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which norm to apply: the law over the rulebook, wherever both govern. It does
not reconcile them: the rulebook is unlawful where it collides. -/
theorem law_prevails (e : Employee) (ha : endedByLaw.applies e) (hb : raspolaganje.applies e) :
    Prevails endedByLaw raspolaganje e :=
  (superior_beats_posterior (a := endedByLaw) (b := raspolaganje) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0047
