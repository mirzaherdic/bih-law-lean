import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2251: careless work in service that gravely violates another's right: three months to five years (čl. 387 st. 1) vs one to ten years (čl. 387 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1621.

The law: 'Službena ili odgovorna osoba u Federaciji koja povredom zakona, drugog propisa ili općeg akta ili propuštanjem dužnosti nadzora, očito nesavjesno postupi u
vršenju dužnosti, pa zbog toga pravo drugog bude teško povrijeđeno ili nastupi imovinska šteta koja prelazi 1.000 KM, kaznit će se kaznom zatvora od tri mjeseca do pet
godina.' (st. 1). 'Ako je krivičnim djelom iz stava 1. ovog člana teško povrijeđeno pravo drugog ili nastupi imovinska šteta koja prelazi 10.000 KM, učinitelj će se kazniti
kaznom zatvora od jedne do deset godina.' (st. 2).

Modelling choices.
* The two results, a right gravely violated 'ili' damage, are different facts, so they are compared one by one (`docs/method/conflicts.md`, "Which conditions to compare",
  MH-1247). For the damage the paragraphs are graded and st. 2 is special (`settled_damage`). For the right both say 'teško povrijeđeno': the same conditions.
* Compared as whole paragraphs st. 2 is narrower, since its damage is higher (`settled_whole_paragraphs`, the verdict of the schedule `fbih-kz-387`). That reading is not
  taken: a difference in the damage says nothing about a case without damage.
* Usually the paragraph for the graver form takes its cases from the lighter one. Here it would take every grave violation of a right, and those words of st. 1 would
  never apply to one (`right_words_idle_if_graver_takes`). So st. 2 is not written as an exception.
* 'Očito nesavjesno' and 'teško' are open terms: the court decides whether they are met, so the theorem takes that as a hypothesis. Both paragraphs use the same words
  for the right, and whatever the court holds to be a grave violation is one under both.
* One article and one offence, stated twice for this result: čl. 54 (several offences) has nothing to join.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay
  within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
  As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih2251

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- An official or responsible person acts in the performance of duty. -/
structure Case where
  /-- A law, other regulation or general act is broken, or the duty of supervision omitted (st. 1). -/
  breach : Bool
  /-- Another's right is violated because of it. -/
  rightViolated : Bool
  /-- The property damage because of it, in KM. -/
  damage : Nat
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool

/-- 'Očito nesavjesno postupi' (st. 1). -/
def careless : OpenTerm Case :=
  { term := "očito nesavjesno", source := kzSource "čl. 387 st. 1", decidedBy := "the criminal court"
    why := "the law gives no measure of plainly careless conduct" }

/-- 'Teško povrijeđeno' (st. 1 and st. 2). -/
def grave : OpenTerm Case :=
  { term := "teško povrijeđeno", source := kzSource "čl. 387 st. 1, 2", decidedBy := "the criminal court"
    why := "the law does not say when the violation of a right is grave, nor that st. 2 means a graver one than st. 1" }

/-- The conduct of st. 1. -/
def Careless (s : Case) : Prop := s.breach = true ∧ careless.Holds s

/-- Another's right is gravely violated. -/
def Grave (s : Case) : Prop := s.rightViolated = true ∧ grave.Holds s

/-- St. 1 for a gravely violated right: the court must stay within three months to five years (with mitigation from 30 days, čl. 51 st. 1 tač. e, written as one month). -/
def right1 : Norm Case Nat :=
  { source := kzSource "čl. 387 st. 1"
    scope := fun s => Careless s ∧ Grave s
    deontic := .duty fun s m => (if s.mitigated then 1 else 3) ≤ m ∧ m ≤ 60 }

/-- St. 2 for a gravely violated right: the court may impose one to ten years. -/
def right2 : Norm Case Nat :=
  { source := kzSource "čl. 387 st. 2"
    scope := fun s => Careless s ∧ Grave s
    deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 120 }

/-- Witness: an official plainly carelessly leaves a request unanswered and a person loses a right for good; no property damage. -/
def witness : Case := { breach := true, rightViolated := true, damage := 0, mitigated := false }

/-- The witness in words: an official's plainly careless breach of duty gravely violates another's right, without property damage. St. 1 and st. 2 both name this result.
Eight years are allowed by st. 2 and above the ceiling of st. 1. The conditions are the same, the act is one and no clause orders the paragraphs. It holds if the court finds the conduct plainly careless and the violation grave. -/
theorem conflict (h : Determined [careless, grave] witness) : GenuineConflict right2 right1 :=
  have hc : Careless witness ∧ Grave witness := ⟨⟨rfl, h _ (by simp)⟩, rfl, h _ (by simp)⟩
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hc,
      96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The damage: graded, no conflict -/

/-- St. 1 for damage over 1 000 KM. -/
def damage1 : Norm Case Nat :=
  { right1 with scope := fun s => Careless s ∧ 1000 < s.damage }

/-- St. 2 for damage over 10 000 KM. -/
def damage2 : Norm Case Nat :=
  { right2 with scope := fun s => Careless s ∧ 10000 < s.damage }

/-- Plainly careless conduct with 5 000 KM of damage and no right violated: st. 1 only. -/
def smallerDamage : Case := { witness with rightViolated := false, damage := 5000 }

theorem settled_damage (h : careless.Holds smallerDamage) : Settled damage2 damage1 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Nat.lt_trans (by decide) h.2⟩,
      smallerDamage, ⟨⟨rfl, h⟩, by decide⟩, fun h => absurd h.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The readings not taken -/

/-- St. 1 as one whole. -/
def whole1 : Norm Case Nat :=
  { right1 with scope := fun s => Careless s ∧ (Grave s ∨ 1000 < s.damage) }

/-- St. 2 as one whole. -/
def whole2 : Norm Case Nat :=
  { right2 with scope := fun s => Careless s ∧ (Grave s ∨ 10000 < s.damage) }

/-- Compared as wholes st. 2 is the narrower paragraph and would prevail. -/
theorem settled_whole_paragraphs (h : careless.Holds smallerDamage) : Settled whole2 whole1 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.imp id (Nat.lt_trans (by decide))⟩,
      smallerDamage, ⟨⟨rfl, h⟩, Or.inr (by decide)⟩,
      fun h => h.2.elim (fun h => Bool.noConfusion h.1) (fun h => absurd h (by decide))⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 1 if st. 2 took its cases from it. -/
def whole1IfGraverTakes : Norm Case Nat :=
  { whole1 with exceptions := [{ source := kzSource "čl. 387 st. 2", holds := whole2.scope }] }

/-- Then st. 1 would govern no case of a gravely violated right, although it names that result first. -/
theorem right_words_idle_if_graver_takes (s : Case) (h : Grave s) :
    ¬ whole1IfGraverTakes.applies s :=
  fun ha => ha.2 _ (List.mem_singleton.2 rfl) ⟨ha.1.1, Or.inl h⟩

end BihLaw.Findings.Bih2251
