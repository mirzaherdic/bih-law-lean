import BihLaw.Defeasible

/-!
# BIH-3124: the child of parents who are citizens of the Federation: acquires citizenship of Republika Srpska if they agree (Zakon o državljanstvu RS čl. 8 st. 2 and 3, čl. 9 st. 1 and 2) vs the citizenship of the parents' entity (Zakon o državljanstvu BiH čl. 28 st. 1)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 6: a child acquires the citizenship of BiH by descent with two parents who are citizens (tač. a), with one if born in BiH (tač. b), and with one if born abroad where it
  would otherwise be without citizenship (tač. c) or is reported before the age of 23 (tač. d).
* SL čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom … stiče državljanstvo entiteta roditelja … koji posjeduje državljanstvo BiH.' Only st. 2, for parents
  'različitih entiteta' and a birth abroad, looks to their agreement.
* RL čl. 9 st. 1: 'Dijete rođeno na teritoriji Republike Srpske, čiji roditelji u vrijeme rođenja djeteta imaju državljanstvo Federacije Bosne i Hercegovine, stiče državljanstvo
  Republike Srpske ukoliko su roditelji djeteta s tim saglasni.' St. 2: the same where one parent 'ima državljanstvo Federacije Bosne i Hercegovine i prebivalište na teritoriji
  Republike Srpske, a drugi roditelj nema državljanstvo Republike Srpske, odnosno Federacije Bosne i Hercegovine, a ima odobren privremeni boravak na teritoriji Republike Srpske'.
* RL čl. 8 st. 2: 'Dijete rođeno u inostranstvu, čiji roditelji u trenutku rođenja djeteta imaju državljanstvo Federacije Bosne i Hercegovine i prebivalište na teritoriji Republike
  Srpske, stiče državljanstvo Republike Srpske ukoliko su roditelji djeteta s tim saglasni.' St. 3: the same with one parent of the Federation and a foreigner as in čl. 9 st. 2.

These children stand in RL among those who acquire citizenship at birth, entered without a ruling (čl. 36 st. 2), and not under čl. 29 (a citizen of the Federation who moved and
applies). SL čl. 29 (change after a move) does not carry the rule: čl. 9 st. 1 does not even ask that the parents live in Republika Srpska, and the witness's live in Sarajevo.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; RL čl. 29 st. 3: who acquires the citizenship of the Federation loses that of Republika Srpska. No article says outright that a person
cannot have both. If both could be held, the two laws would add up: `no_collision_if_both_can_be_held`. Twin: BIH-2332 (FBiH law).

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3124

inductive Place where
  | federation
  | republikaSrpska
  | brcko
  | abroad
  deriving DecidableEq, Repr

inductive Citizenship where
  | federation
  | republikaSrpska
  /-- Not a citizen of BiH. -/
  | foreign
  deriving DecidableEq, Repr

/-- `residence`: the residence of a citizen; for a foreigner, where there is approved temporary residence. -/
structure Parent where
  citizenship : Citizenship
  residence : Place
  deriving DecidableEq, Repr

/-- A child born after the Constitution of BiH entered into force, with the citizenship and residence of each parent on the day of birth. -/
structure Child where
  bornIn : Place
  parent : Parent
  otherParent : Parent
  /-- Both parents agree that the child acquires the citizenship of Republika Srpska. -/
  agreed : Bool
  /-- Without the citizenship of BiH the child would have none (SL čl. 6 tač. c). -/
  otherwiseStateless : Bool
  /-- An application to record the citizenship of BiH was filed before the age of 23 (SL čl. 6 tač. d). -/
  reported : Bool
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

/-- RS law on citizenship ("RL"). -/
def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- The child acquires the citizenship of BiH by descent through `parent`, alone or with the other: SL čl. 6 tač. a, b, c, d. -/
def Child.byDescent (s : Child) : Prop :=
  s.parent.citizenship ≠ .foreign ∧
    (s.otherParent.citizenship ≠ .foreign ∨ s.bornIn ≠ .abroad ∨ s.otherwiseStateless = true ∨ s.reported = true)

/-- SL čl. 28 st. 1 (quoted above), with `content` what it requires. Conditions: citizenship of BiH by descent; each parent who is a citizen of BiH is a citizen of
the Federation. -/
def stateRule (content : Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 1"
    scope := fun s => s.byDescent ∧ s.parent.citizenship = .federation ∧ s.otherParent.citizenship ≠ .republikaSrpska
    deontic := .duty fun _ c => content c }

/-- The reading taken: the citizenship of the parents' entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun c => c.federation = true ∧ c.republikaSrpska = false

/-- RL čl. 9 st. 1 (quoted above). Conditions: born in Republika Srpska; both parents citizens of the Federation; both agree. The article asks for no residence. Compliant: the child has the citizenship of Republika Srpska. -/
def birthNorm : Norm Child Holding :=
  { source := rsSource "čl. 9 st. 1"
    scope := fun s => s.bornIn = .republikaSrpska ∧ s.parent.citizenship = .federation ∧ s.otherParent.citizenship = .federation ∧ s.agreed = true
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- RL čl. 9 st. 2 (quoted above). Conditions: born in Republika Srpska; one parent a citizen of the Federation with residence in Republika Srpska; the other a citizen of neither entity with approved temporary residence there; both agree. Compliant: the child has the citizenship of Republika Srpska. -/
def birthForeignerNorm : Norm Child Holding :=
  { source := rsSource "čl. 9 st. 2"
    scope := fun s => s.bornIn = .republikaSrpska ∧ s.parent = ⟨.federation, .republikaSrpska⟩ ∧ s.otherParent = ⟨.foreign, .republikaSrpska⟩ ∧ s.agreed = true
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- RL čl. 8 st. 2 (quoted above). Conditions: born abroad; both parents citizens of the Federation with residence in Republika Srpska; both agree. Compliant: the child has the citizenship of Republika Srpska. -/
def abroadNorm : Norm Child Holding :=
  { source := rsSource "čl. 8 st. 2"
    scope := fun s => s.bornIn = .abroad ∧ s.parent = ⟨.federation, .republikaSrpska⟩ ∧ s.otherParent = ⟨.federation, .republikaSrpska⟩ ∧ s.agreed = true
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- RL čl. 8 st. 3 (quoted above). Conditions: born abroad; the parents as in čl. 9 st. 2; both agree. Compliant: the child has the citizenship of Republika Srpska. -/
def abroadForeignerNorm : Norm Child Holding :=
  { source := rsSource "čl. 8 st. 3"
    scope := fun s => s.bornIn = .abroad ∧ s.parent = ⟨.federation, .republikaSrpska⟩ ∧ s.otherParent = ⟨.foreign, .republikaSrpska⟩ ∧ s.agreed = true
    deontic := .duty fun _ c => c.republikaSrpska = true }

def witness : Child :=
  { bornIn := .republikaSrpska, parent := ⟨.federation, .federation⟩, otherParent := ⟨.federation, .federation⟩,
    agreed := true, otherwiseStateless := false, reported := false }

/-- The witness in words: a child is born in a hospital in Banja Luka to two citizens of the Federation who live in Sarajevo and agree that it be a citizen of Republika
Srpska. By RL it is one; by SL it is a citizen of its parents' entity, the Federation. -/
theorem conflict : GenuineConflict stateNorm birthNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl (by decide)⟩, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Čl. 9 st. 2: the same where a citizen of the Federation living in Republika Srpska has the child with a foreigner who has temporary residence there. -/
theorem conflict_foreign_parent : GenuineConflict stateNorm birthForeignerNorm :=
  ⟨{ witness with parent := ⟨.federation, .republikaSrpska⟩, otherParent := ⟨.foreign, .republikaSrpska⟩ },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inr (Or.inl (by decide))⟩, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Čl. 8 st. 2: a birth abroad to two citizens of the Federation living in Republika Srpska. -/
theorem conflict_born_abroad : GenuineConflict stateNorm abroadNorm :=
  ⟨{ witness with bornIn := .abroad, parent := ⟨.federation, .republikaSrpska⟩, otherParent := ⟨.federation, .republikaSrpska⟩ },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl (by decide)⟩, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Čl. 8 st. 3: a birth abroad to a citizen of the Federation living in Republika Srpska and a foreigner; the child was reported in time, so it is a citizen of BiH by
descent (SL čl. 6 tač. d). -/
theorem conflict_born_abroad_foreign_parent : GenuineConflict stateNorm abroadForeignerNorm :=
  ⟨{ witness with
      bornIn := .abroad, parent := ⟨.federation, .republikaSrpska⟩, otherParent := ⟨.foreign, .republikaSrpska⟩, reported := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inr (Or.inr (Or.inr rfl))⟩, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control, the reading not taken: if a person could have both entity citizenships, the child would have both and nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) :
    let both := stateRule fun c => c.federation = true
    ¬ Collide both birthNorm s ∧ ¬ Collide both birthForeignerNorm s ∧ ¬ Collide both abroadNorm s ∧ ¬ Collide both abroadForeignerNorm s :=
  ⟨fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩, fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩, fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩,
    fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih3124
