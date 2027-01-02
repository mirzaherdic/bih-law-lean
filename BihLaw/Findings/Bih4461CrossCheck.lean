import BihLaw.Defeasible

/-!
# BIH-4461, cross-check (MH-3968)

Second formalization, written without reading `BihLaw.Findings.Bih4461` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3968 and the texts in `corpus/`.

**Canton, čl. 132 st. 1.** "Prava utvrđena ovim zakonom, ostvaruju i koriste državljani Bosne i Hercegovine sa prebivalištem u
Županiji (u daljnjem tekstu: korisnik), ako ovim Zakonom nije drukčije uređeno." Otherwise in čl. 7 st. 3: "Stranim
državljanima s trajnim nastanjenjem u Županiji osiguravaju se ona prava koja su u odnosu na njih utvrđena ovim i Federalnim
Zakonom i međunarodnim ugovorima." Čl. 7 st. 4 gives others only "prava socijalne skrbi", and for a time.

**Federation, čl. 12 st. 4.** "Strani državljani, koji su tjelesno oštećenje zadobili … kao civilna žrtva rata, ostvaruju prava
utvrđena ovim zakonom, ako po istom osnovu ne ostvaruju prava od države čiji su državljani ili države na čijem teritoriju imaju
prebivalište." St. 7: the municipal body of the last residence in the Federation decides.

**The same rights.** Canton čl. 135 and federal čl. 11 name the same benefits, and the canton regulates them beside the Federation and may
widen them (federal čl. 3, 4, 11 st. 2, 56). `conflict` reads them as one right; no clause says so, and
`none_if_separate_rights` is the other reading.
-/

namespace BihLaw.Findings.Bih4461CrossCheck

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26",
    article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- A person wounded in the war who claims personal disability allowance. -/
structure Situation where
  citizenOfBiH : Bool
  residesInCanton : Bool
  /-- "trajno nastanjenje u Županiji" (canton čl. 7 st. 3) -/
  settledInCanton : Bool
  /-- the last residence in the Federation was in the canton (federal čl. 12 st. 7) -/
  lastResidenceInCanton : Bool
  /-- civilian wounded between 30. 4. 1991 and 14. 2. 1996 (federal čl. 8 st. 1, 10 st. 1 a) -/
  woundedCivilian : Bool
  /-- percentage of damage to the organism -/
  damage : Nat
  /-- day of the request, `YYYYMMDD` -/
  filed : Nat
  /-- rights on the same ground from the state of citizenship or of residence (federal čl. 12 st. 4) -/
  rightsFromOwnOrHomeState : Bool
  /-- the same right enjoyed or available under other rules (federal čl. 6 st. 1) -/
  sameRightElsewhere : Bool
  /-- finally convicted of an offence of federal čl. 13 st. 1 -/
  convicted : Bool

/-- What the decision grants: a right under the federal law, a right under the cantonal law, or neither. -/
structure Grant where
  federal : Bool
  cantonal : Bool

/-- Whether the cantonal law's "prava utvrđena ovim Zakonom" are granted. If its chapter III regulates the federal rights
(`same`), a grant of these counts too; if its rights are separate ones, only its own do. -/
def GrantsCantonal (same : Bool) (c : Grant) : Prop := c.cantonal = true ∨ (same = true ∧ c.federal = true)

/-- Federal čl. 12 st. 4 and 7, with the conditions of the allowance: a civilian victim (čl. 8, 10), damage of at least 60 % (čl. 18),
a request within six months of 17. 8. 2023 (čl. 20 st. 1) while the law applies (čl. 58), no other source of the right (čl. 6) and no
conviction (čl. 13). It allows the federal right to be granted and says nothing of a cantonal one. The six months of residence of čl. 12 st. 2 are asked of citizens of BiH. -/
def foreignVictim : Norm Situation Grant :=
  { source := federalSource "čl. 12 st. 4, 7", enacted := 20230817,
    scope := fun s => s.citizenOfBiH = false ∧ s.woundedCivilian = true ∧ 60 ≤ s.damage ∧ s.lastResidenceInCanton = true ∧
      20240101 ≤ s.filed ∧ s.filed ≤ 20240217 ∧ s.rightsFromOwnOrHomeState = false ∧ s.sameRightElsewhere = false ∧
      s.convicted = false,
    deontic := .permission fun _ c => c.federal = true ∧ c.cantonal = false }

/-- Canton čl. 7 st. 3: foreign citizens settled in the canton. -/
def settledForeigners : Exception Situation :=
  { source := cantonSource "čl. 7 st. 3", holds := fun s => s.citizenOfBiH = false ∧ s.settledInCanton = true }

/-- Canton čl. 132 st. 1, for every claim: only a citizen of BiH with residence in the canton gets the rights. -/
def citizensOnly (same : Bool) : Norm Situation Grant :=
  { source := cantonSource "čl. 132 st. 1", enacted := 20020105,
    scope := fun _ => True,
    exceptions := [settledForeigners],
    deontic := .duty fun s c => GrantsCantonal same c → s.citizenOfBiH = true ∧ s.residesInCanton = true }

/-- A foreign citizen wounded by a shell in Široki Brijeg in 1993, 70 % damage, who lived there until 1997 and now lives abroad; no
state gives them anything for it. They file on 15. 1. 2024. -/
def witness : Situation := ⟨false, false, false, true, true, 70, 20240115, false, false, false⟩

theorem conflict : GenuineConflict foreignVictim (citizensOnly true) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨trivial, ?_⟩, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · simp [foreignVictim, witness]
  · intro e he
    simp [citizensOnly] at he
    subst he
    simp [settledForeigners, witness]
  · intro h
    have := (h (Or.inr ⟨rfl, rfl⟩)).1
    simp [witness] at this
  · simp [foreignVictim, citizensOnly, cantonSource, federalSource]

/-! ## Controls -/

/-- A foreign citizen settled in the canton: čl. 7 st. 3 takes the case out of čl. 132 st. 1. -/
theorem none_if_settled (s : Situation) (hf : s.citizenOfBiH = false) (h : s.settledInCanton = true) :
    ¬ GenuineConflictAt foreignVictim (citizensOnly true) s :=
  not_genuine_of_defeated (Or.inr ⟨settledForeigners, by simp [citizensOnly], hf, h⟩)

/-- Canton čl. 156 st. 2 speaks of "korisnicima sa prebivalištem u inozemstvu". Even if residence abroad did no harm, the condition
of citizenship would refuse the same person. -/
theorem conflict_if_residence_abroad_suffices :
    GenuineConflict foreignVictim
      { citizensOnly true with deontic := .duty fun s c => GrantsCantonal true c → s.citizenOfBiH = true } := by
  obtain ⟨ha, hb, _⟩ : Collide foreignVictim (citizensOnly true) witness := by
    refine ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨trivial, ?_⟩, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩
    · simp [foreignVictim, witness]
    · intro e he
      simp [citizensOnly] at he
      subst he
      simp [settledForeigners, witness]
    · intro h
      have := (h (Or.inr ⟨rfl, rfl⟩)).1
      simp [witness] at this
  refine ⟨witness, ⟨ha, hb, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩, unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · intro h
    have := h (Or.inr ⟨rfl, rfl⟩)
    simp [witness] at this
  · simp [foreignVictim, citizensOnly, cantonSource, federalSource]

/-- The other reading: the cantonal law limits only its own rights. Then the federal right can be granted without a cantonal one,
and nothing forbids it. -/
theorem none_if_separate_rights :
    ¬ GenuineConflict foreignVictim (citizensOnly false) := by
  intro ⟨s, h⟩
  obtain ⟨c, hp, hn⟩ := h.1.2.2
  apply hn
  intro hg
  rcases hg with hg | hg
  · rw [hp.2] at hg
    cases hg
  · cases hg.1

end BihLaw.Findings.Bih4461CrossCheck
