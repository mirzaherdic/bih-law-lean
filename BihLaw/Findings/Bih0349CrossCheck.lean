import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0349, cross-check (MH-504)

Second formalization, written without reading `BihLaw.Findings.Bih0349` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-predskolskom-vaspitanju-i-obrazovanju/` (100/25 with 59/26 applied by hand).

**The texts.** Zakon o predškolskom vaspitanju i obrazovanju:

* čl. 26 st. 2: within the comprehensive development programme apply "1) specijalizovani razvojni
  programi, …".
* čl. 28 st. 3: "Specijalizovani razvojni programi mogu biti programi za vaspitne grupe koje vode obučena
  fizička lica ili pravna lica registrovana za obavljanje djelatnosti u oblasti vaspitanja, kao što su:
  jezički, muzički, plesno-ritmički, dramski, umjetnički, sportski i rekreativni, informatički i drugi
  programi."
* čl. 103 st. 1: "Roditelji u javnim predškolskim ustanovama, u skladu sa utvrđenom ekonomskom cijenom
  usluge, a na osnovu ugovora kojim se uređuju međusobna prava i obaveze između roditelja kao korisnika
  usluge i predškolske ustanove kao pružaoca usluge, obezbjeđuju sredstva za direktne ili indirektne
  troškove ishrane, realizaciju specijalizovanih programa i osiguranje djece."
* čl. 103 st. 3: "Troškovi za realizaciju specijalizovanih programa i troškovi osiguranja djece ne ulaze u
  mjesečni iznos koji roditelj plaća za boravak djeteta u predškolskoj ustanovi." So they are paid on top.
* čl. 47 st. 1: "Nevladine organizacije, druge ustanove i organizacije, kao i fizička lica mogu, uz
  saglasnost Ministarstva, realizovati programe, projekte, istraživanja ili druge aktivnosti u ustanovama,
  s tim da se za realizaciju tih aktivnosti ne mogu naplaćivati sredstva od roditelja."
* čl. 47 st. 7: "U ustanovi nije dopušteno promovisanje i prodaja robe i/ili usluga." (context: it points the
  same way as st. 1; not encoded).
* čl. 3 st. 3: 'ustanove' are the preschool institutions and the other bodies that carry out the
  programme; a public preschool institution is one of them.

**The collision.** A public preschool institution runs a language programme, a specialised development
programme, for a group led by a trained natural person from outside (čl. 28 st. 3), with the Ministry's
consent (čl. 47 st. 1), and has the parents' contract at the economic price (čl. 103 st. 1). Čl. 103 has the
parents provide the funds for the programme, on top of the monthly price; čl. 47 st. 1 forbids collecting
funds from parents for a programme a natural person carries out in an institution. Either the parents pay or
they do not. Norms of one act whose conditions cross (čl. 103 also covers programmes the institution's own
staff run; čl. 47 covers private institutions and programmes that are not specialised), no clause on
priority: genuine (`unsettled_within_act_of_incomparable`).

**Readings.**

* 'Obezbjeđuju sredstva' (čl. 103 st. 1) is read as a duty: the parents bear the cost of the specialised
  programme, and the institution charges it under the contract.
* 'Ne mogu naplaćivati sredstva od roditelja' (čl. 47 st. 1) is passive and names no one: no funds for the
  activity may be collected from the parents, by the provider or by the institution. It is read as covering
  a specialised programme an outside natural person leads in the institution: čl. 47 st. 1 names "fizička
  lica" and "programe", the very words of čl. 28 st. 3. A narrower reading (čl. 47 covers only outsiders'
  own projects, not programmes the institution engages them for) would remove the overlap; the text gives
  no ground for it.
* The Ministry's consent is part of čl. 47 st. 1's conditions (without it the outsider may not run the
  programme at all).
-/

namespace BihLaw.Findings.Bih0349CrossCheck

open BihLaw

/-- A programme carried out in a preschool institution. -/
structure Situation where
  /-- a public preschool institution (čl. 103 st. 1) -/
  publicInstitution : Bool
  /-- the programme is a specialised development programme (čl. 26 st. 2 t. 1, čl. 28) -/
  specialised : Bool
  /-- it is carried out by a non-governmental organisation, another institution or organisation, or a
  natural person from outside the institution (čl. 47 st. 1; čl. 28 st. 3) -/
  outsideProvider : Bool
  /-- the Ministry consented (čl. 47 st. 1) -/
  ministryConsent : Bool
  /-- the parents' contract with the institution at the economic price (čl. 103 st. 1) -/
  parentContract : Bool
  deriving Repr, DecidableEq

/-- Whether funds for carrying out the programme are collected from the parents. -/
structure Conduct where
  chargeParents : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- čl. 103 st. 1 and 3: parents in public preschool institutions "obezbjeđuju sredstva za … realizaciju
specijalizovanih programa", outside the monthly price. Conditions: a public institution, a specialised
programme, the parents' contract. Duty: the parents are charged for it. -/
def parentsFund : Norm Situation Conduct :=
  { source := src "čl. 103 st. 1",
    scope := fun s => s.publicInstitution = true ∧ s.specialised = true ∧ s.parentContract = true,
    deontic := .duty fun _ c => c.chargeParents = true }

/-- čl. 47 st. 1: outside organisations and natural persons "mogu, uz saglasnost Ministarstva, realizovati
programe … u ustanovama, s tim da se za realizaciju tih aktivnosti ne mogu naplaćivati sredstva od
roditelja." Conditions: an outside provider, the Ministry's consent. Duty: nothing is charged to parents. -/
def noChargeForOutsiders : Norm Situation Conduct :=
  { source := src "čl. 47 st. 1",
    scope := fun s => s.outsideProvider = true ∧ s.ministryConsent = true,
    deontic := .duty fun _ c => c.chargeParents = false }

/-- A language programme in a public institution, led by an outside trained natural person with the
Ministry's consent; the parents' contract in place. -/
def witness : Situation :=
  { publicInstitution := true, specialised := true, outsideProvider := true, ministryConsent := true,
    parentContract := true }

theorem collide : Collide parentsFund noChargeForOutsiders witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  exact Bool.false_ne_true (h2.symm.trans h1)

/-- Parents must fund the outside provider's language programme (čl. 103 st. 1, 3) and may not be charged
for it (čl. 47 st. 1). Conditions cross, one act, no priority clause: genuine. -/
theorem conflict : GenuineConflict parentsFund noChargeForOutsiders :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with outsideProvider := false }) ⟨rfl, rfl, rfl⟩ (by simp [noChargeForOutsiders, witness]))
      (not_moreSpecific_of (t := { witness with publicInstitution := false }) ⟨rfl, rfl⟩ (by simp [parentsFund, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a specialised programme the institution's own staff run is outside čl. 47 st. 1; charging the
parents honours both. -/
theorem no_collision_own_staff :
    ¬ Collide parentsFund noChargeForOutsiders { witness with outsideProvider := false } := by
  intro ⟨_, h, _⟩
  exact absurd h.1.1 (by decide)

end BihLaw.Findings.Bih0349CrossCheck
