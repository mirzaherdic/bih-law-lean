import BihLaw.Defeasible

/-!
# BIH-2332: the child of parents who are citizens of Republika Srpska: acquires citizenship of the Federation if they agree (FBiH Zakon o državljanstvu čl. 6 st. 2 and 3, čl. 26 st. 1) vs the citizenship of the parents' entity (Zakon o državljanstvu BiH čl. 28 st. 1)

Formalized in MH-1759. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* SL čl. 6 tač. a, b: a child of two citizens of BiH, or of one if born in BiH, acquires the citizenship of BiH by descent.
* SL čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom … stiče državljanstvo entiteta roditelja … koji posjeduje državljanstvo BiH.' Only
  st. 2, for parents 'različitih entiteta' and a birth abroad, looks to their agreement.
* CL čl. 6 st. 2: 'Državljanstvo Federacije stiče dijete rođeno na teritoriji Federacije nakon stupanja na snagu Ustava Bosne i Hercegovine čiji
  roditelji u vrijeme rođenja djeteta imaju državljanstvo Bosne i Hercegovine i Republike Srpske i prebivalište na teritoriji Federacije ili na
  teritoriji Republike Srpske, ukoliko su saglasni da dijete ima državljanstvo Federacije.'
* CL čl. 6 st. 3: 'Dijete rođeno na teritoriji Federacije čiji jedan roditelj … ima državljanstvo Republike Srpske, a drugi roditelj nema državljanstvo
  Bosne i Hercegovine, stiče državljanstvo Federacije na zahtjev roditelja koji ima državljanstvo Republike Srpske i prebivalište u Federaciji.'
* CL čl. 26 st. 1: 'Dijete rođeno u inozemstvu, čiji roditelji u trenutku rođenja djeteta imaju državljanstvo Republike Srpske i prebivalište na teritoriji
  Federacije, stiče državljanstvo Federacije ukoliko su roditelji djeteta sa tim saglasni.'

CL čl. 29 st. 1: citizenship under čl. 5 to 7 is acquired on the day of birth. That the FBiH law rests it on the birth in the Federation does not take the child out
of SL čl. 28 st. 1, which asks only how it acquired the citizenship of BiH: by descent. SL čl. 29 (change after a move, if the person wants it)
does not carry the FBiH rule: it speaks of a person who has an entity citizenship and moves, and the witness's parents live in Republika Srpska.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; čl. 28 names one entity for each case. No article says outright that a person cannot have both. If both could be held, the
two laws would add up: `no_collision_if_both_can_be_held`.

**Priority.** Different legal orders, and no clause by which a rule of CL gives way (see BIH-2330).
-/

namespace BihLaw.Findings.Bih2332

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

structure Parent where
  citizenship : Citizenship
  residence : Place
  deriving DecidableEq, Repr

/-- A child born after the Constitution of BiH entered into force, with the citizenship and residence of each parent on the day of birth. -/
structure Child where
  bornIn : Place
  parent : Parent
  otherParent : Parent
  /-- Both parents agree that the child has the citizenship of the Federation. -/
  agreed : Bool
  /-- `parent` has asked for the citizenship of the Federation for the child. -/
  requested : Bool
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

/-- The child acquires the citizenship of BiH by descent: SL čl. 6 tač. a (both parents citizens) or b (one, and born in BiH). -/
def Child.byDescent (s : Child) : Prop :=
  s.parent.citizenship ≠ .foreign ∧ (s.otherParent.citizenship ≠ .foreign ∨ s.bornIn ≠ .abroad)

/-- SL čl. 28 st. 1 (quoted above), with `content` what it requires. Conditions: citizenship of BiH by descent; each parent who is a citizen of BiH is a citizen of
Republika Srpska. -/
def stateRule (content : Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 1"
    scope := fun s => s.byDescent ∧ s.parent.citizenship = .republikaSrpska ∧ s.otherParent.citizenship ≠ .federation
    deontic := .duty fun _ c => content c }

/-- The reading taken: the citizenship of the parents' entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun c => c.republikaSrpska = true ∧ c.federation = false

/-- CL čl. 6 st. 2 (quoted above). Conditions: born in the Federation; both parents citizens of Republika Srpska (and so of BiH), each with residence in the
Federation or in Republika Srpska; both agree. Compliant: the child has the citizenship of the Federation. -/
def birthNorm : Norm Child Holding :=
  { source := fbihSource "čl. 6 st. 2"
    scope := fun s => s.bornIn = .federation ∧ s.parent.citizenship = .republikaSrpska ∧ s.otherParent.citizenship = .republikaSrpska ∧
      (s.parent.residence = .federation ∨ s.parent.residence = .republikaSrpska) ∧
      (s.otherParent.residence = .federation ∨ s.otherParent.residence = .republikaSrpska) ∧ s.agreed = true
    deontic := .duty fun _ c => c.federation = true }

/-- CL čl. 6 st. 3 (quoted above). Conditions: born in the Federation; one parent a citizen of Republika Srpska with residence in the Federation, who asks for it; the
other not a citizen of BiH. -/
def requestNorm : Norm Child Holding :=
  { source := fbihSource "čl. 6 st. 3"
    scope := fun s => s.bornIn = .federation ∧ s.parent = ⟨.republikaSrpska, .federation⟩ ∧ s.otherParent.citizenship = .foreign ∧ s.requested = true
    deontic := .duty fun _ c => c.federation = true }

/-- CL čl. 26 st. 1 (quoted above). Conditions: born abroad; both parents citizens of Republika Srpska with residence in the Federation; both agree. -/
def abroadNorm : Norm Child Holding :=
  { source := fbihSource "čl. 26 st. 1"
    scope := fun s => s.bornIn = .abroad ∧ s.parent = ⟨.republikaSrpska, .federation⟩ ∧ s.otherParent = ⟨.republikaSrpska, .federation⟩ ∧
      s.agreed = true
    deontic := .duty fun _ c => c.federation = true }

def witness : Child :=
  { bornIn := .federation, parent := ⟨.republikaSrpska, .republikaSrpska⟩, otherParent := ⟨.republikaSrpska, .republikaSrpska⟩,
    agreed := true, requested := false }

/-- The witness in words: a child is born in a Sarajevo hospital to two citizens of Republika Srpska who live in Pale and agree that it be a citizen of the Federation.
By the FBiH law it is one from birth; by the state law it is a citizen of its parents' entity, Republika Srpska. -/
theorem conflict : GenuineConflict stateNorm birthNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl (by decide)⟩, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl, Or.inr rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a child born in the Federation of a citizen of Republika Srpska living there, who asks for it, and a foreigner. -/
theorem conflict_on_request : GenuineConflict stateNorm requestNorm :=
  ⟨{ bornIn := .federation, parent := ⟨.republikaSrpska, .federation⟩, otherParent := ⟨.foreign, .federation⟩, agreed := false, requested := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inr (by decide)⟩, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same for a child born abroad of two citizens of Republika Srpska living in the Federation who agree. -/
theorem conflict_born_abroad : GenuineConflict stateNorm abroadNorm :=
  ⟨{ bornIn := .abroad, parent := ⟨.republikaSrpska, .federation⟩, otherParent := ⟨.republikaSrpska, .federation⟩, agreed := true, requested := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, Or.inl (by decide)⟩, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control, the reading not taken: if a person could have both entity citizenships, the child would have both and nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) :
    let both := stateRule fun c => c.republikaSrpska = true
    ¬ Collide both birthNorm s ∧ ¬ Collide both requestNorm s ∧ ¬ Collide both abroadNorm s :=
  ⟨fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩, fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩, fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih2332
