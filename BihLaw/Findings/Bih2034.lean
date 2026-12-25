import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2034: foreign and stateless pupils pay the costs of education (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 61), secondary and primary education is free for every person in the District (Statut čl. 15 st. 1)

Formalized in MH-1468.

Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26):
* čl. 15 st. 1: 'Svako lice u Distriktu ima jednako pravo na obrazovanje bez diskriminacije. Osnovno obrazovanje je obavezno i besplatno.
  Srednjoškolsko obrazovanje je besplatno, i može biti obavezno ukoliko je to predviđeno zakonima Distrikta.'
* čl. 15 st. 2: 'Privatne škole i akademske institucije mogu se osnivati u skladu sa zakonom.'

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (21/24, consolidated, 27/26, 35/26):
* čl. 61: 'Strani državljanin i lice bez državljanstva plaćaju troškove obrazovanja, ukoliko međunarodnim ugovorima, sporazumima ili drugim
  aktima nije drugačije utvrđeno.'
* čl. 10 st. 2: 'Srednje obrazovanje u školama čiji je osnivač Distrikt je besplatno u smislu plaćanja bilo kakvih naknada ili taksi za
  pohađanje škole.'
* čl. 16: foreign nationals and stateless persons have the right to primary and secondary education under the law, conventions, treaties and
  agreements concluded by BiH or the Assembly of the District.

Modelling choices.
* Situation: a pupil of a school in the District. Conduct: whether the pupil is charged the costs of education.
* The Statute is taken for schools founded by the District only: st. 2 allows private schools. This is the weaker claim.
* The reach of čl. 61 (`Reading`) divided the two modules of BIH-0352: it stands in GLAVA II 'UPIS UČENIKA U SREDNJU ŠKOLU', its words are
  general. Here nothing turns on it: the Statute makes both levels free. `conflict` is on the narrow reading, `conflict_general` on the other.
* 'drugim aktima' is read as acts of the kind listed before it (čl. 16 of the law lists the same kind). If the Statute were such an act, čl. 61
  would yield to it; but the Statute makes both levels free for everyone, so čl. 61 would charge nobody in the District's schools.
* 'Troškovi obrazovanja' are the costs of the schooling itself, as the title of čl. 61 has it.
* The Statute is the higher act; that tells which norm to apply (`statute_prevails`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih2034

inductive Level where
  | primary
  | secondary
  deriving Repr, DecidableEq

/-- A pupil of a school in Brčko District ('lice u Distriktu'). -/
structure Pupil where
  level : Level
  /-- The school was founded by the District (not a private school, Statut čl. 15 st. 2). -/
  districtSchool : Bool
  /-- A foreign national or a stateless person. -/
  foreignOrStateless : Bool
  /-- An international treaty, agreement or other such act provides otherwise for the pupil (čl. 61). -/
  otherwiseProvided : Bool
  deriving Repr

/-- The two readings of the reach of čl. 61. -/
inductive Reading where
  /-- Its place in the chapter on enrolling in secondary school limits it. -/
  | secondaryOnly
  /-- Its words and title are general. -/
  | general
  deriving Repr, DecidableEq

def statuteSource : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article := "čl. 15 st. 1" }

def lawSource : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article := "čl. 61" }

/-- Statut čl. 15 st. 1: 'Svako lice u Distriktu ima jednako pravo na obrazovanje bez diskriminacije. Osnovno obrazovanje je obavezno i
besplatno. Srednjoškolsko obrazovanje je besplatno'. Conditions encoded: a pupil, primary or secondary, of a school founded by the District;
no condition of citizenship. Compliant: the pupil is not charged. -/
def free : Norm Pupil Bool :=
  { source := statuteSource
    scope := fun p => p.districtSchool = true ∧ (p.level = .primary ∨ p.level = .secondary)
    deontic := .duty fun _ charged => charged = false }

/-- Čl. 61, the proviso: 'ukoliko međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno'. -/
def proviso : Exception Pupil :=
  { source := lawSource, holds := fun p => p.otherwiseProvided = true }

/-- Čl. 61: 'Strani državljanin i lice bez državljanstva plaćaju troškove obrazovanja'. Conditions encoded: a foreign or stateless pupil, on
`.secondaryOnly` of a secondary school. Exception: the proviso. Compliant: the pupil is charged the costs. -/
def pays (r : Reading) : Norm Pupil Bool :=
  { source := lawSource
    scope := fun p => p.foreignOrStateless = true ∧ (r = .secondaryOnly → p.level = .secondary)
    exceptions := [proviso]
    deontic := .duty fun _ charged => charged = true }

/-- A stateless pupil of a secondary school founded by the District, whom no treaty, agreement or similar act covers. -/
def witness : Pupil := ⟨.secondary, true, true, false⟩

theorem pays_applies (r : Reading) : (pays r).applies witness := by
  refine ⟨⟨rfl, fun _ => rfl⟩, ?_⟩
  intro e he
  simp only [pays, List.mem_singleton] at he
  subst he
  simp [proviso, witness]

theorem free_applies : free.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, .inr rfl⟩

theorem genuine (r : Reading) : GenuineConflict free (pays r) :=
  ⟨witness, ⟨free_applies, pays_applies r, fun c h => by have h1 : c = false := h.1; have h2 : c = true := h.2; rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness is a stateless pupil in a District secondary school without a treaty. Čl. 61 has the pupil pay the costs of education, even
where it reaches secondary schools only; the Statute makes secondary education free for every person in the District. A pupil cannot be both
charged and not charged. The acts have different ranks and neither yields. -/
theorem conflict : GenuineConflict free (pays .secondaryOnly) := genuine .secondaryOnly

theorem conflict_general : GenuineConflict free (pays .general) := genuine .general

/-- The Statute is the norm to apply (*lex superior*). -/
theorem statute_prevails : Prevails free (pays .secondaryOnly) witness :=
  (superior_beats_posterior (a := free) (b := pays .secondaryOnly) rfl (by decide) (fun h => h) (fun h => h) free_applies
    (pays_applies .secondaryOnly)).2

/-- Control: a pupil for whom a treaty provides otherwise is outside čl. 61. -/
theorem no_collision_treaty (r : Reading) : ¬ Collide free (pays r) { witness with otherwiseProvided := true } :=
  not_collide_of_defeated_right ⟨proviso, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih2034
