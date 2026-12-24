import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1555: officers who may not be declared surplus (KU čl. 20 st. 5, 6) vs the commissioner's power to declare an officer surplus (KS 38/18 čl. 77 st. 1–2)

Formalized in MH-1079.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"), čl. 20:
* st. 5: 'Prekobrojnim se ne može proglasiti policijski službenik kojem je do ostvarivanja prava na starosnu penziju ostalo manje od pet godina rada,
  osim u slučaju kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima …'
* st. 6: 'Prekobrojnim se ne može proglasiti policijski službenik kojem je za vrijeme rada od strane nadležnog organa utvrđena bolest, profesionalno
  oboljenje i povreda na radu, zbog čega je utvrđena invalidnost II kategorije, osim u slučaju …' (the same exception).
* čl. 2 st. 1 tač. c binds the Uprava policije; čl. 81: applied from 1. 1. 2026 to 31. 12. 2027.

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"), čl. 77:
* st. 1: 'Prekobrojnost policijskih službenika nastaje u slučajevima: a) smanjenja obima posla policijskog organa; b) reorganizacije policijskog organa;
  c) kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje …'
* st. 2: 'Policijski komesar može rješenjem proglasiti policijskog službenika prekobrojnim u slučajevima iz stava (1) ovog člana samo onda kada taj
  policijski službenik ne može biti interno premješten prema članu 73. ovog zakona.'

**Priority.** The agreement stands below the law (FBiH Zakon o radu čl. 141 st. 1 'u skladu sa zakonom i drugim propisima'). As decided in MH-1070 for
this agreement:
* 38/18 čl. 93 (agreements apply 'ukoliko nije drugačije određeno ovim zakonom') names the norm to apply, as the hierarchy does, and leaves the lower
  rule unlawful where it collides. Read as an exception it would remove the pair (`not_genuine_if_excluded`).
* KU čl. 3 st. 3 (the most favourable right) stands in the lower act and cannot settle its own clash with the law; FBiH Zakon o radu čl. 19 allows
  better rights than 'ovim zakonom', which is not the police law. An `overrides` clause has no effect across ranks, so it is not encoded.

**The power.** 'može' is a power, not a duty: a commissioner who declares nobody surplus honours both texts (`both_met_by_restraint`). The conflict is
one of a permission with a prohibition: the law fixes the cases and the only condition ('samo onda kada') under which the decision may be taken, and
the lower act forbids it in cases where they are met. Whether the employer may bind itself by contract not to use a power the law gives the
commissioner is the main doubt of the finding.

Modelling choices.
* Situation: a police officer of the canton in the period of KU čl. 81.
* The grounds, the impossibility of a transfer and the category of disability are established facts, not open standards.
* 'manje od pet godina rada': fewer than 60 months.
* 38/18 čl. 77 st. 5 leaves only the procedure to a bylaw (not in the corpus).
-/

namespace BihLaw.Findings.Bih1555

/-- A police officer of Kanton Sarajevo in the period of KU čl. 81. -/
structure Officer where
  /-- 38/18 čl. 77 st. 1 tač. a -/
  lessWork : Bool
  /-- 38/18 čl. 77 st. 1 tač. b -/
  reorganisation : Bool
  /-- 38/18 čl. 77 st. 1 tač. c; the exception in KU čl. 20 st. 5 and 6 -/
  securityObstacle : Bool
  /-- 'može biti interno premješten prema članu 73.' -/
  canBeTransferred : Bool
  /-- months of work left to the right to an old-age pension -/
  monthsToPension : Nat
  /-- category II disability established because of an illness or injury established during service (KU čl. 20 st. 6) -/
  disabilityII : Bool
  deriving Repr

inductive Decision where
  | declaredSurplus
  | notDeclared
  deriving DecidableEq, Repr

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- 'osim u slučaju kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje …' (KU čl. 20 st. 5 and 6). -/
def obstacle (article : String) : Exception Officer :=
  { source := agreementSource article, holds := fun o => o.securityObstacle = true }

/-- KU čl. 20 st. 5 (quoted above). Condition: less than five years of work to the old-age pension. Exception: the security obstacle. -/
def nearPension : Norm Officer Decision :=
  { source := agreementSource "čl. 20 st. 5"
    enacted := 20260325
    scope := fun o => o.monthsToPension < 60
    exceptions := [obstacle "čl. 20 st. 5"]
    deontic := .duty fun _ d => d ≠ .declaredSurplus }

/-- KU čl. 20 st. 6 (quoted above). Condition: category II disability from service. Exception: the security obstacle. -/
def disabled : Norm Officer Decision :=
  { source := agreementSource "čl. 20 st. 6"
    enacted := 20260325
    scope := fun o => o.disabilityII = true
    exceptions := [obstacle "čl. 20 st. 6"]
    deontic := .duty fun _ d => d ≠ .declaredSurplus }

/-- 38/18 čl. 77 st. 2 with st. 1 (quoted above). Conditions: one of the three cases; no internal transfer possible. The commissioner may declare the
officer surplus, and need not. -/
def lawPower : Norm Officer Decision :=
  { source := lawSource "čl. 77 st. 2"
    enacted := 20180921
    scope := fun o => (o.lessWork = true ∨ o.reorganisation = true ∨ o.securityObstacle = true) ∧ o.canBeTransferred = false
    deontic := .permission fun _ _ => True }

/-- Four years short of the pension; the post is abolished in a reorganisation and no other of the same rank is vacant. -/
def witness : Officer :=
  { lessWork := false, reorganisation := true, securityObstacle := false, canBeTransferred := false, monthsToPension := 48, disabilityII := false }

/-- An officer four years short of the old-age pension whose post a reorganisation abolished and who cannot be transferred: by the law the commissioner
may declare the officer surplus, by the agreement not. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict nearPension lawPower := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inl rfl), rfl⟩, .declaredSurplus, trivial, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · show 48 < 60
    decide
  · simp [nearPension, obstacle, witness]

/-- The same for an officer with category II disability from service, far from the pension, when there is less work. -/
theorem conflict_disability : GenuineConflict disabled lawPower := by
  refine ⟨⟨true, false, false, false, 240, true⟩, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, .declaredSurplus, trivial,
    fun h => h rfl⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  simp [disabled, obstacle]

/-- Control: with a security obstacle the agreement's own exception applies and nothing collides. -/
theorem no_collision_obstacle (o : Officer) (h : o.securityObstacle = true) :
    ¬ Collide nearPension lawPower o ∧ ¬ Collide disabled lawPower o :=
  ⟨not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩, not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩⟩

/-- Control: an officer who can be transferred may not be declared surplus by the law either, except as the agreement also allows. -/
theorem no_collision_transferable (o : Officer) (h : o.canBeTransferred = true) : ¬ Collide nearPension lawPower o := by
  intro hc
  have h' : o.canBeTransferred = false := hc.2.1.1.2
  rw [h] at h'
  exact absurd h' (by decide)

/-- Control, the main doubt: the law orders no declaration, so a commissioner who refrains honours the agreement and acts within the power. -/
theorem both_met_by_restraint (o : Officer) :
    (∀ p, nearPension.deontic = .duty p → p o .notDeclared) ∧ (∀ p, disabled.deontic = .duty p → p o .notDeclared) ∧
      (∀ p, lawPower.deontic = .permission p → p o .notDeclared) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro p hp <;> cases hp
  · exact fun h => Decision.noConfusion h
  · exact fun h => Decision.noConfusion h
  · trivial

/-- Control, the other reading of 38/18 čl. 93: it takes what the police law regulates out of the agreement. -/
def nearPensionExcluded : Norm Officer Decision :=
  { nearPension with exceptions := [{ source := lawSource "čl. 93", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict nearPensionExcluded lawPower :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih1555
