import BihLaw.Patterns.Numeric

/-!
# BIH-2853: fine on a legal person for untreated carcasses and waste: 4.350 to 87.000 KM (čl. 93 st. 1 tač. 34) vs 2.600 KM on the spot (čl. 94 st. 1 tač. c)

Formalized in MH-2012; **rejected** (`settled`). State Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02):
* čl. 93 st. 1 tač. 34: 'Novčanom kaznom u iznosu od 4.350 KM do 87.000 KM kažnjava se za prekršaj pravno lice: … ako postupa u suprotnosti sa članom 43. stav 1.'
* čl. 43 st. 1: 'Trupove uginulih životinja i otpatke potrebno je preraditi, obraditi ili uništiti u objektima za preradu, obradu ili uništenje otpadaka životinjskog porijekla.' Čl. 44 st. 1 lets carcasses be buried or burnt in exceptional cases.
* čl. 94 st. 1 tač. c: 'Novčanom kaznom od 2.600 KM, koja se naplaćuje odmah na licu mjesta, za prekršaj će se kazniti pravno lice: … ako se ponaša u suprotnosti sa članom 9.'
* čl. 9, headed 'Obavezne, opće preventivne mjere …': 'Obavezne, opće, preventivne mjere …, koje moraju izvoditi imaocičuvari životinja i druga pravna i fizička lica, su: … h) tretiranje životinjskih trupova i drugih otpadaka, otpadnih voda,
  životinjskog izmeta i urina na propisan način'.

**The fine on the spot is a penalty of its own**, as in `BihLaw/Findings/Bih2850.lean`: čl. 94 has its own amount and its own list, no provision is named in both lists, and st. 4 has the inspector impose it 'zavisno od vrste učinjenog prekršaja'.

**Why the pair is settled.** Čl. 9 binds everybody, so the persons do not differ. 'Na propisan način' takes in where the law prescribes that carcasses and waste be treated, čl. 43 st. 1, so every breach of čl. 43 st. 1 breaches čl. 9 tač. h. The
reverse does not hold: čl. 9 tač. h also covers waste water, dung and urine, and carcasses brought to the right plant but treated against the further rules (čl. 43 st. 8). Čl. 93 tač. 34 is strictly narrower and *lex specialis* gives it the case. The
law itself calls the measures of čl. 9 general. So the fine is from 4.350 to 87.000 KM. The result is the same when carcasses are compared alone (`settled_carcasses_alone`).

**Control.** Were čl. 9 tač. h, for carcasses and waste, no more than čl. 43 st. 1 over again, the conditions would be equal and the pair genuine (`conflict_if_same_rule`).
-/

namespace BihLaw.Findings.Bih2853

open BihLaw BihLaw.Patterns

/-- What is to be treated (čl. 9 tač. h). -/
inductive Matter where
  | carcass
  | waste
  | wasteWater
  | dungOrUrine
  deriving DecidableEq, Repr

/-- A legal person deals with one of these. -/
structure Handling where
  matter : Matter
  /-- processed, treated or destroyed in a plant for animal waste (čl. 43 st. 1) -/
  inPlant : Bool
  /-- a carcass buried or burnt as čl. 44 allows in exceptional cases -/
  burialAllowed : Bool
  /-- the further prescribed rules on the manner are kept (čl. 43 st. 8 and the bylaws) -/
  mannerKept : Bool
  deriving DecidableEq, Repr

abbrev Fine := Qty .fening

def zvs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article }

/-- Čl. 43 st. 1 is broken, čl. 44 considered. -/
def breaks43 (s : Handling) : Prop :=
  (s.matter = .carcass ∨ s.matter = .waste) ∧ s.inPlant = false ∧ ¬ (s.matter = .carcass ∧ s.burialAllowed = true)

/-- Čl. 9 tač. h is broken: not 'na propisan način', whether as to the place (čl. 43 st. 1) or the manner. -/
def breaks9h (s : Handling) : Prop := breaks43 s ∨ s.mannerKept = false

/-- 'od 4.350 KM do 87.000 KM', both ends included. -/
def range : Band .fening := { lower := .atLeast (km 4350), upper := .atMost (km 87000) }

/-- Čl. 93 st. 1 tač. 34 (quoted above). -/
def fine93 : Norm Handling Fine :=
  { source := zvs "čl. 93 st. 1 tač. 34", scope := breaks43, deontic := .duty fun _ c => range.Contains c }

/-- Čl. 94 st. 1 tač. c with čl. 9 tač. h (quoted above). The other points of čl. 9 would only widen it. -/
def fine94 : Norm Handling Fine :=
  { source := zvs "čl. 94 st. 1 tač. c", scope := breaks9h, deontic := .duty fun _ c => c = km 2600 }

/-- A farm throws carcasses into a pit. -/
def pit : Handling := { matter := .carcass, inPlant := false, burialAllowed := false, mannerKept := false }

theorem breaks_pit : breaks43 pit := ⟨Or.inl rfl, rfl, fun h => Bool.noConfusion h.2⟩

/-- The two amounts do collide for the pit: only priority decides. -/
theorem collide : Collide fine93 fine94 pit :=
  ⟨Norm.applies_of_no_exceptions rfl breaks_pit, Norm.applies_of_no_exceptions rfl (Or.inl breaks_pit),
    fun _ h => (by decide : ¬ range.Contains (km 2600)) (h.2 ▸ h.1)⟩

/-- **The rejection.** The fine for a breach of čl. 43 st. 1 is the special rule and prevails. -/
theorem settled : Settled fine93 fine94 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, { pit with matter := .wasteWater }, Or.inr rfl,
      fun h => h.1.elim (fun e => Matter.noConfusion e) (fun e => Matter.noConfusion e)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict fine93 fine94 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- Both rules for carcasses only. -/
def fine93Carcass : Norm Handling Fine := { fine93 with scope := fun s => breaks43 s ∧ s.matter = .carcass }

def fine94Carcass : Norm Handling Fine := { fine94 with scope := fun s => breaks9h s ∧ s.matter = .carcass }

/-- Carcasses alone: one brought to the plant but treated against the further rules breaks čl. 9 only. -/
theorem settled_carcasses_alone : Settled fine93Carcass fine94Carcass :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2⟩, { pit with inPlant := true }, ⟨Or.inr rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: čl. 9 tač. h only repeats čl. 43 st. 1. -/
def fine94Repeats : Norm Handling Fine := { fine94 with scope := breaks43 }

theorem conflict_if_same_rule : GenuineConflict fine93 fine94Repeats :=
  ⟨pit,
    ⟨Norm.applies_of_no_exceptions rfl breaks_pit, Norm.applies_of_no_exceptions rfl breaks_pit,
      fun _ h => (by decide : ¬ range.Contains (km 2600)) (h.2 ▸ h.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2853
