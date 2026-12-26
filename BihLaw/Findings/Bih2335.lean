import BihLaw.Defeasible

/-!
# BIH-2335: a child adopted by one FBiH and one RS adopter: citizenship of the Federation by agreement or on the FBiH adopter's request (FBiH Zakon o državljanstvu čl. 7 st. 2, 3) vs that of the entity of birth, or of residence (Zakon o državljanstvu BiH čl. 28 st. 2)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* SL čl. 8: a child under 18 fully adopted by a citizen of BiH acquires its citizenship. Čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih
  entiteta, dijete će: a) steći državljanstvo entiteta u kojem je rođeno, i b) ako je rođeno u inostranstvu, dijete će: 1) steći državljanstvo entiteta kako
  je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut, dijete će steći: … - u slučaju sticanja potpunim usvajanjem, državljanstvo entiteta u
  kojem ima prebivalište u Bosni i Hercegovini, ili ako mjesto prebivališta ne postoji, državljanstvo entiteta roditelja koji je podnio molbu za upisivanje
  djeteta.'
* CL čl. 7 st. 1: a child under 18 with a foreign citizenship or none, fully adopted by a citizen of the Federation. St. 2: 'Ako je jedan od usvojilaca državljanin
  Republike Srpske a drugi je državljanin Federacije, dijete stiče državljanstvo Federacije ako se o tome saglase oba usvojioca.' St. 3: 'Ako oba usvojioca
  nisu saglasni …, u tom slučaju dijete stiče državljanstvo Federacije ako je rođeno na teritoriji Federacije ili ako ima prebivalište na teritoriji
  Federacije ili ukoliko dijete nema prebivalište na teritoriji Federacije, stiče državljanstvo Federacije ako je usvojilac koji je državljanin Federacije
  podnio zahtjev za sticanje državljanstva Federacije.'

**Two pairs.** St. 3: the applicant decides wherever the child does not live in the Federation, while under SL the applicant counts only where the child has no residence in
BiH. St. 2: the adopters' agreement decides wherever the child was born, while under SL it counts only for a birth abroad. For a child born abroad on which the adopters
agree, or who has no residence in BiH, the two laws give the same (`no_collision_abroad_agreed`, `no_collision_abroad_no_residence`).
SL tač. b names 'roditelji' in items 1 and 2; its lead-in and second indent show that adopters are meant too.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; čl. 28 names one entity for each case. No article says outright that a person cannot have both. If both could be held, the
two laws would add up: `no_collision_if_both_can_be_held`.

**Priority.** Different legal orders, and no clause by which a rule of CL gives way (see BIH-2330).
-/

namespace BihLaw.Findings.Bih2335

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

inductive Place where
  | entity (e : Entity)
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A child under 18, a foreigner or without citizenship, fully adopted by a citizen of the Federation and a citizen of Republika Srpska. -/
structure Child where
  bornIn : Place
  /-- Where the child has its residence. -/
  residence : Place
  /-- The entity citizenship on which the adopters have agreed; `none`: no agreement. -/
  agreement : Option Entity
  /-- The entity citizenship of the adopter who applied for the entry and the citizenship. -/
  applicant : Option Entity
  deriving Repr

/-- Which entity citizenships the child has, as the authorities treat and enter it. Kept apart, so that the premise that a person has only one is visible. -/
structure Holding where
  federation : Bool
  republikaSrpska : Bool
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- FBiH law on citizenship ("CL"). -/
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- Only the citizenship of the given entity. -/
def onlyThatOf : Entity → Holding
  | .federation => ⟨true, false⟩
  | .republikaSrpska => ⟨false, true⟩

/-- At least the citizenship of the given entity. -/
def atLeastThatOf : Entity → Holding → Prop
  | .federation, c => c.federation = true
  | .republikaSrpska, c => c.republikaSrpska = true

/-- The entity that SL čl. 28 st. 2 names for an adopted child whose adopters are of different entities; `none` where it names none (a birth or a residence in the Distrikt, or
no applicant): there the model lets the state law require nothing. -/
def stateEntity (s : Child) : Option Entity :=
  match s.bornIn with
  | .entity e => some e
  | .brcko => none
  | .abroad =>
    match s.agreement with
    | some e => some e
    | none =>
      match s.residence with
      | .entity e => some e
      | .brcko => none
      | .abroad => s.applicant

/-- SL čl. 28 st. 2 (quoted above), with `content` what it requires. -/
def stateRule (content : Entity → Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2"
    scope := fun s => (stateEntity s).isSome = true
    deontic := .duty fun s c => ∀ e, stateEntity s = some e → content e c }

/-- The reading taken: that entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun e c => c = onlyThatOf e

/-- CL čl. 7 st. 2 (quoted above). Condition: both adopters agree on the citizenship of the Federation. -/
def agreementNorm : Norm Child Holding :=
  { source := fbihSource "čl. 7 st. 2"
    scope := fun s => s.agreement = some .federation
    deontic := .duty fun _ c => c.federation = true }

/-- CL čl. 7 st. 3 (quoted above). Conditions: the adopters do not both agree on it; the child was born in the Federation, or lives there, or does not live there and the
adopter who is a citizen of the Federation applied. -/
def noAgreementNorm : Norm Child Holding :=
  { source := fbihSource "čl. 7 st. 3"
    scope := fun s => s.agreement ≠ some .federation ∧
      (s.bornIn = .entity .federation ∨ s.residence = .entity .federation ∨
        (s.residence ≠ .entity .federation ∧ s.applicant = some .federation))
    deontic := .duty fun _ c => c.federation = true }

theorem clash_of_republikaSrpska {s : Child} (h : stateEntity s = some .republikaSrpska) (c : Holding) :
    ¬ ((∀ e, stateEntity s = some e → c = onlyThatOf e) ∧ c.federation = true) := by
  intro ⟨h1, h2⟩
  have h' := h1 _ h
  subst h'
  exact Bool.noConfusion h2

def witness : Child :=
  { bornIn := .abroad, residence := .entity .republikaSrpska, agreement := none, applicant := some .federation }

/-- The witness in words: a couple in Banja Luka, the husband a citizen of the Federation, the wife of Republika Srpska, adopt a child born in Ukraine who lives with them. They do
not agree, and the husband applies for the citizenship of the Federation. By the FBiH law the child has it; by the state law it has that of the entity where it
lives, Republika Srpska. -/
theorem conflict : GenuineConflict stateNorm noAgreementNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inr (Or.inr ⟨by decide, rfl⟩)⟩, clash_of_republikaSrpska rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- St. 2: a foreign child born in Republika Srpska whose adopters agree on the citizenship of the Federation. By the FBiH law it has that; by the state law that of the entity
of birth. -/
theorem conflict_agreed : GenuineConflict stateNorm agreementNorm :=
  ⟨{ bornIn := .entity .republikaSrpska, residence := .entity .federation, agreement := some .federation, applicant := some .federation },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash_of_republikaSrpska rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

theorem no_collision_of_federation {s : Child} {b : Norm Child Holding} (h : stateEntity s = some .federation)
    (hb : b.deontic = .duty fun _ c => c.federation = true) : ¬ Collide stateNorm b s := by
  intro ⟨_, _, hc⟩
  rw [hb] at hc
  refine hc ⟨true, false⟩ ⟨fun e he => ?_, rfl⟩
  cases Option.some.inj (h.symm.trans he)
  rfl

/-- Control: for a child born abroad the two laws give the same where the adopters agree on the Federation. -/
theorem no_collision_abroad_agreed (s : Child) (hb : s.bornIn = .abroad) (ha : s.agreement = some .federation) :
    ¬ Collide stateNorm agreementNorm s :=
  no_collision_of_federation (by simp [stateEntity, hb, ha]) rfl

/-- Control: and where they do not agree, the child has no residence in BiH and the citizen of the Federation applied. -/
theorem no_collision_abroad_no_residence (s : Child) (hb : s.bornIn = .abroad) (ha : s.agreement = none) (hr : s.residence = .abroad)
    (hp : s.applicant = some .federation) : ¬ Collide stateNorm noAgreementNorm s :=
  no_collision_of_federation (by simp [stateEntity, hb, ha, hr, hp]) rfl

/-- Control, the reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) :
    ¬ Collide (stateRule atLeastThatOf) agreementNorm s ∧ ¬ Collide (stateRule atLeastThatOf) noAgreementNorm s :=
  ⟨fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, rfl⟩,
    fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, rfl⟩⟩

end BihLaw.Findings.Bih2335
