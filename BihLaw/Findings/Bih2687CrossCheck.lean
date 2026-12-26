import BihLaw.Defeasible

/-!
# BIH-2687 (cross-check, MH-2337)

Second formalization, written from the claim and the articles in `corpus/` without the first module or the
finding's explanation.

Zakon o pravobraniteljstvu of Županija Posavska čl. 26 st. 2 against the FBiH criminal procedure law.

FBiH Zakon o krivičnom postupku (ZKP) čl. 19, whole: "Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju
potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom
kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je
li postala pravomoćna."

Reading. ZKP čl. 19 does not itself restrict anybody: it fixes the day from which a restriction prescribed
elsewhere may take effect. Čl. 26 st. 2 is such a rule in
its own words ("ako je protiv njega pokrenut kazneni postupak").
That is a reading, not a word of the text, so it is a field of the situation (`tiedToOpening`), and
`no_collision_if_not_tied` proves the result without it.

Added after the comparison with the first module (the rest was committed before it was opened): the dismissal procedure as a
ground of its own in `zkp19` (left out by mistake, so that a case with it collided), `no_collision_dismissal`, and the
reading of `cl26FromOnset`.
-/

namespace BihLaw.Findings.Bih2687CrossCheck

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

/-- A person against whom criminal proceedings may run. -/
structure Case where
  /-- 'pravobranitelj odnosno njegov zamjenik', of the canton, a city or a municipality (čl. 6, 26 st. 3, 4) -/
  attorneyOrDeputy : Bool
  /-- 'pokrenut postupak smjenjivanja od obavljanja dužnosti', the second case of st. 2 -/
  dismissalProcedure : Bool
  penalty : Penalty
  /-- 'pokrenut kazneni postupak'. The ZKP does not say on which act proceedings are opened; by the confirmation of the
  indictment they are, and the witness is taken there. -/
  opened : Bool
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
  /-- a ground other than the opening of the criminal proceedings: detention (st. 1), …; the dismissal procedure has its own field -/
  otherGround : Bool
  deriving Repr, DecidableEq

/-- Whether the person is kept from the service. -/
structure Conduct where
  removed : Bool
  deriving Repr, DecidableEq

/-- **Čl. 26 st. 2.** "Pravobranitelj odnosno njegov zamjenik bit će udaljen od obavljanja službe ako je protiv njega
pokrenut kazneni postupak ili postupak smjenjivanja od obavljanja dužnosti." Any criminal offence. St. 3 and 4 name who
decides (the prime minister of the canton; the mayor or head of the municipality), without discretion on the ground.
St. 5 ("do okončanja postupka") ends the measure with the proceedings. In force 27. 3. 2021. -/
def cl26 : Norm Case Conduct where
  source := {
    jurisdiction := .canton "Posavski"
    rank := .law
    act := "Zakon o pravobraniteljstvu"
    gazette := "Narodne novine Županije Posavske 4/21, 11/25"
    article := "čl. 26 st. 2"
  }
  enacted := 20210327
  scope := fun s => s.attorneyOrDeputy = true ∧
    ((s.opened = true ∧ s.ended = false) ∨ s.dismissalProcedure = true)
  deontic := .duty fun _ c => c.removed = true

/-- From when a restriction tied to the opening of proceedings may take effect, by ZKP čl. 19: the first conviction,
final or not, for the lesser offences; the confirmation of the indictment for the others. -/
def Case.onset (s : Case) : Prop :=
  (s.penalty.lesser ∧ s.convicted = true) ∨ (¬ s.penalty.lesser ∧ s.confirmed = true)

/-- **ZKP čl. 19.** Conditions: a restriction of rights is prescribed as a consequence of the opening of criminal
proceedings ("Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava").
Duty: before the day of `onset` it is not put into effect, unless it rests on the dismissal procedure or another ground (`otherGround`), which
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
  deontic := .duty fun s c => c.removed = true → s.onset ∨ s.dismissalProcedure = true ∨ s.otherGround = true

/-- The clash is not one of the witness only: it arises in every case of the cantonal rule for a lesser offence,
before any conviction and without a court ban, a dismissal procedure or another ground. -/
theorem collide_of (s : Case) (ha : cl26.scope s) (ht : s.tiedToOpening = true) (hl : s.penalty.lesser)
    (hc : s.convicted = false) (hb : s.courtBan = false) (ho : s.otherGround = false)
    (hd : s.dismissalProcedure = false) :
    Collide cl26 zkp19 s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, ⟨ht, ?_⟩, ?_⟩
  · intro e he
    simp only [zkp19, List.mem_singleton] at he
    subst he
    simp [hb]
  · intro c ⟨h1, h2⟩
    have h2' := h2 h1
    simp [Case.onset, hl, hc, ho, hd] at h2'

/-- The public attorney is indicted for endangering road traffic with damage of over 5.000 KM (KZ FBiH čl. 332 st. 1: prison
of up to five years). The indictment is confirmed, so the proceedings are open on any view; no judgment has been given;
no detention, dismissal procedure, court ban or other ground. -/
def attorneyCase : Case where
  attorneyOrDeputy := true
  dismissalProcedure := false
  penalty := ⟨60, false⟩
  opened := true
  confirmed := true
  convicted := false
  ended := false
  tiedToOpening := true
  courtBan := false
  otherGround := false

theorem collide_witness : Collide cl26 zkp19 attorneyCase :=
  collide_of _ ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩ rfl (Or.inl (by decide)) rfl rfl rfl rfl

/-- The attorney of `attorneyCase` must be removed from the service (čl. 26 st. 2), but čl. 19 lets such a consequence begin
only with a conviction (prison of up to five years). The canton's law and the Federation's law are of
different legal orders and neither gives way by its text, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cl26 zkp19 :=
  ⟨attorneyCase, collide_witness, unsettled_of_order_ne (by simp [cl26, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: if the cantonal rule is not one on the consequences of the opening of proceedings, čl. 19 does not
govern the case and nothing collides. -/
theorem no_collision_if_not_tied (s : Case) (h : s.tiedToOpening = false) : ¬ Collide cl26 zkp19 s := by
  intro hc
  have := hc.2.1.1
  simp [zkp19, h] at this

/-- Control: for an offence punishable by more than five years, once the indictment is confirmed, both are met. -/
theorem no_collision_graver (s : Case) (hp : 60 < s.penalty.maxPrisonMonths) (hc : s.confirmed = true) :
    ¬ Collide cl26 zkp19 s := by
  intro h
  refine h.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inl (Or.inr ⟨?_, hc⟩)⟩
  intro hl
  rcases hl with hl | hl <;> omega

/-- Control: with another ground for the measure (detention, …) both are met. -/
theorem no_collision_other_ground (s : Case) (ho : s.otherGround = true) : ¬ Collide cl26 zkp19 s :=
  fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inr (Or.inr ho)⟩

/-- Control: where the dismissal procedure runs too, both are met. -/
theorem no_collision_dismissal (s : Case) (hd : s.dismissalProcedure = true) : ¬ Collide cl26 zkp19 s :=
  fun h => h.2.2 ⟨true⟩ ⟨rfl, fun _ => Or.inr (Or.inl hd)⟩

/-- The other reading of čl. 26 st. 2. It names no day ('bit će udaljen … ako je protiv njega pokrenut kazneni postupak', without
'odmah'), and čl. 19 is written for a rule of just this kind ('Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu …') and says when its consequence begins. So read, st. 2 orders the removal and čl. 19 gives its first day. -/
def cl26FromOnset : Norm Case Conduct :=
  { cl26 with
    scope := fun s => s.attorneyOrDeputy = true ∧
      ((s.opened = true ∧ s.ended = false ∧ s.onset) ∨ s.dismissalProcedure = true) }

/-- On that reading the two laws complete each other and never collide. -/
theorem no_collision_if_zkp_sets_the_day (s : Case) : ¬ Collide cl26FromOnset zkp19 s := by
  intro h
  refine h.2.2 ⟨true⟩ ⟨rfl, fun _ => ?_⟩
  rcases h.1.1.2 with ho | hd
  · exact Or.inl ho.2.2
  · exact Or.inr (Or.inl hd)

end BihLaw.Findings.Bih2687CrossCheck
