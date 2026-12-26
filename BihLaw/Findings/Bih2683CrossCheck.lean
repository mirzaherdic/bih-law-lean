import BihLaw.Defeasible

/-!
# BIH-2683 (cross-check, MH-2337)

Second formalization, written from the claim and the articles in `corpus/` without the first module or the
finding's explanation.

Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona čl. 53 st. 1 and 2 against the FBiH criminal procedure law. The
FBiH law on police officers (čl. 114, suspension) covers only the police officers of the Federation (its čl. 1, 2).

FBiH Zakon o krivičnom postupku (ZKP) čl. 19, whole: "Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju
potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom
kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je
li postala pravomoćna."

Reading. ZKP čl. 19 does not itself restrict anybody: it fixes the day from which a restriction prescribed
elsewhere may take effect. A cantonal rule that suspends or removes a person because
an indictment was confirmed is such a restriction: confirmation is the very act to which čl. 19, first sentence, ties
the consequences of the opening of proceedings, and the measure falls away with the proceedings.
That is a reading, not a word of the text, so it is a field of the situation (`tiedToOpening`), and
`no_collision_if_not_tied` proves the result without it.
-/

namespace BihLaw.Findings.Bih2683CrossCheck

open BihLaw

/-- The penalty the criminal law prescribes for the offence charged: the highest prison term in months (0 = no
prison) and whether a fine is a principal penalty. -/
structure Penalty where
  maxPrisonMonths : Nat
  finePrincipal : Bool
  deriving Repr, DecidableEq

/-- ZKP čl. 19, second sentence: "s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom".
A fine beside a prison term of more than five years is not counted here (the narrower reading). -/
def Penalty.lesser (p : Penalty) : Prop :=
  (0 < p.maxPrisonMonths ∧ p.maxPrisonMonths ≤ 60) ∨ (p.maxPrisonMonths = 0 ∧ p.finePrincipal = true)

/-- A person against whom criminal proceedings run. -/
structure Case where
  /-- 'policijski komesar' of the canton -/
  commissioner : Bool
  penalty : Penalty
  /-- 'potvrđena optužnica' -/
  confirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not (ZKP čl. 19) -/
  convicted : Bool
  /-- the criminal proceedings have ended -/
  ended : Bool
  /-- the measure is one prescribed as a consequence of the opening of the proceedings -/
  tiedToOpening : Bool
  /-- a court's ban on official duties under ZKP čl. 140a -/
  courtBan : Bool
  /-- a ground other than the opening of the proceedings (detention, a disciplinary measure, …) -/
  otherGround : Bool
  deriving Repr, DecidableEq

/-- Whether the person is kept from the service. -/
structure Conduct where
  removed : Bool
  deriving Repr, DecidableEq

/-- **Čl. 53 st. 1 and 2.** "Policijski komesar se privremeno suspenduje sa rada ako je protiv njega potvrđena optužnica
za krivično djelo do okončanja krivičnog postupka." Any criminal offence, whatever its penalty. St. 2: the Government of
the canton decides on the minister's proposal "u skladu sa stavom (1)"; that names who acts and leaves no discretion.
In force on the eighth day after 27. 9. 2018 (čl. 90), applied from 1. 1. 2019. -/
def cl53 : Norm Case Conduct where
  source := {
    jurisdiction := .canton "Zeničko-dobojski"
    rank := .law
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23"
    article := "čl. 53 st. 1, 2"
  }
  enacted := 20181005
  scope := fun s => s.commissioner = true ∧ s.confirmed = true ∧ s.ended = false
  deontic := .duty fun _ c => c.removed = true

/-- From when a restriction tied to the opening of proceedings may take effect, by ZKP čl. 19: the first conviction,
final or not, for the lesser offences; the confirmation of the indictment for the others. -/
def Case.onset (s : Case) : Prop :=
  (s.penalty.lesser ∧ s.convicted = true) ∨ (¬ s.penalty.lesser ∧ s.confirmed = true)

/-- **ZKP čl. 19.** Conditions: a restriction of rights is prescribed as a consequence of the opening of criminal
proceedings ("Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava").
Duty: before the day of `onset` it is not put into effect, unless it rests on another ground (`otherGround`), which
čl. 19 does not touch. The proviso "ako ovim zakonom nije drugačije određeno" is the exception: čl. 140a st. 1
tač. a lets the court forbid the accused "preduzimanja određenih poslovnih aktivnosti ili službenih dužnosti" at any
stage. No clause gives way to cantonal laws. In force 1. 8. 2003. -/
def zkp19 : Norm Case Conduct where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19"
  }
  enacted := 20030801
  scope := fun s => s.tiedToOpening = true
  exceptions := [{
    source := {
      jurisdiction := .fbih
      rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 140a st. 1 tač. a"
    }
    holds := fun s => s.courtBan = true }]
  deontic := .duty fun s c => c.removed = true → s.onset ∨ s.otherGround = true

/-- The clash is not one of the witness only: it arises in every case of the cantonal rule for a lesser offence,
before any conviction and without a court ban or another ground. -/
theorem collide_of (s : Case) (ha : cl53.scope s) (ht : s.tiedToOpening = true) (hl : s.penalty.lesser)
    (hc : s.convicted = false) (hb : s.courtBan = false) (ho : s.otherGround = false) :
    Collide cl53 zkp19 s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, ⟨ht, ?_⟩, ?_⟩
  · intro e he
    simp only [zkp19, List.mem_singleton] at he
    subst he
    simp [hb]
  · intro c ⟨h1, h2⟩
    have h2' := h2 h1
    simp [Case.onset, hl, hc, ho] at h2'

/-- The commissioner is indicted for endangering road traffic with damage of over 5.000 KM (KZ FBiH čl. 332 st. 1: prison
of up to five years). The indictment is confirmed, no judgment has been given, no detention, court ban or other ground. -/
def commissionerCase : Case where
  commissioner := true
  penalty := ⟨60, false⟩
  confirmed := true
  convicted := false
  ended := false
  tiedToOpening := true
  courtBan := false
  otherGround := false

theorem collide_witness : Collide cl53 zkp19 commissionerCase :=
  collide_of _ ⟨rfl, rfl, rfl⟩ rfl (Or.inl (by decide)) rfl rfl rfl

/-- The commissioner of `commissionerCase` must be suspended (čl. 53), but čl. 19 lets such a consequence begin only with a
conviction (prison of up to five years). The canton's law and the Federation's law are of
different legal orders and neither gives way by its text, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cl53 zkp19 :=
  ⟨commissionerCase, collide_witness, unsettled_of_order_ne (by simp [cl53, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: if the cantonal rule is not one on the consequences of the opening of proceedings, čl. 19 does not
govern the case and nothing collides. -/
theorem no_collision_if_not_tied (s : Case) (h : s.tiedToOpening = false) : ¬ Collide cl53 zkp19 s := by
  intro hc
  have := hc.2.1.1
  simp [zkp19, h] at this

/-- Control: for an offence punishable by more than five years, once the indictment is confirmed, both are met. -/
theorem no_collision_graver (s : Case) (hp : 60 < s.penalty.maxPrisonMonths) (hc : s.confirmed = true) :
    ¬ Collide cl53 zkp19 s := by
  intro h
  refine h.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inl (Or.inr ⟨?_, hc⟩)⟩
  intro hl
  rcases hl with hl | hl <;> omega

/-- Control: with another ground for the measure (detention, …) both are met. -/
theorem no_collision_other_ground (s : Case) (ho : s.otherGround = true) : ¬ Collide cl53 zkp19 s :=
  fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inr ho⟩

end BihLaw.Findings.Bih2683CrossCheck
