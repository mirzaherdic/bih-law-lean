import BihLaw.Defeasible

/-!
# BIH-3805, second formalization (MH-2566)

Written from the claim and the articles alone (docs/method/cross-check.md), without the first module or the finding's explanation.

State law čl. 30 st. 1: a citizen registered in Brčko who has the citizenship of an entity stays its citizen "osim ako na svoj zahtjev ne
promijeni svoje entitetsko državljanstvo". Brčko law čl. 4 st. 4: that right "može se ostvariti samo jednom po osnovu prebivališta u
Distriktu". The state clause names one condition, the person's own request, and no number of changes.

What the result rests on: that the state clause lets the person change on every request. It is written as an exception to staying a
citizen, not as "ima pravo" (st. 2 has these words for the choice). If it only refers to a change other laws regulate, nothing
collides: `no_conflict_if_number_left_open`. The laws of the entities have the same limit (FBiH čl. 28 st. 4, RS čl. 30 st. 4), and
Statut čl. 12 st. 3 leaves the right to the laws of BiH, the entities and the District; neither is a clause of the state law.

**Priority.** The norms are of two legal orders, so *specialis* and *posterior* do not reach. The Brčko law must agree with the state law
(its čl. 1 st. 3: "Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta"; Statut
čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine").
That is an order to whoever makes the District's laws, no clause 'ako nije drugačije određeno': it puts the state norm above
(`outranks`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3805CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva"
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09"
    article }

/-- The two entities (state law čl. 2 st. 1). -/
inductive Entitet where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

structure Situation where
  /-- A citizen of BiH. -/
  drzavljaninBiH : Bool
  /-- Registered residence in Brčko District. With the citizenship this makes a "stanovnik Distrikta" (Statut čl. 11). -/
  prebivalisteUDistriktu : Bool
  /-- The entity citizenship held; `none`: not declared. -/
  entitetsko : Option Entitet
  /-- Changes of entity citizenship already made on the basis of residence in the District. A first choice (čl. 3) is no change. -/
  ranijePromjene : Nat
  deriving Repr, DecidableEq

/-- On what basis entity citizenship is changed. -/
inductive Osnov where
  | prebivalisteUDistriktu
  /-- a move of residence from one entity to the other (state law čl. 29) -/
  | preseljenje
  deriving Repr, DecidableEq

inductive Conduct where
  /-- changes entity citizenship at the person's own request -/
  | mijenja (osnov : Osnov)
  | ostaje
  deriving Repr, DecidableEq

/-- State law čl. 30 st. 1: "Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji
ima državljanstvo jednog od entiteta, ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko
državljanstvo." -/
def mayChange : Norm Situation Conduct :=
  { source := stateLaw "čl. 30 st. 1"
    scope := fun s => s.drzavljaninBiH = true ∧ s.prebivalisteUDistriktu = true ∧ s.entitetsko ≠ none
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .permission fun _ c => c = .mijenja .prebivalisteUDistriktu ∨ c = .ostaje }

/-- Brčko law čl. 4 st. 4: "Pravo stanovnika Distrikta da promijeni svoje entitetsko državljanstvo može se ostvariti samo jednom po osnovu
prebivališta u Distriktu." A resident with an entity citizenship (st. 1) who has used the right once may not change again on that
basis; a change on another basis is not touched. -/
def onlyOnce : Norm Situation Conduct :=
  { source := brckoLaw "čl. 4 st. 4"
    scope := fun s => s.drzavljaninBiH = true ∧ s.prebivalisteUDistriktu = true ∧ s.entitetsko ≠ none ∧ 1 ≤ s.ranijePromjene
    deontic := .duty fun _ c => c ≠ .mijenja .prebivalisteUDistriktu }

/-- A resident of the District changed once from the Republika Srpska to the Federation and now asks to change back. -/
def witness : Situation :=
  { drzavljaninBiH := true, prebivalisteUDistriktu := true, entitetsko := some .federacija, ranijePromjene := 1 }

theorem mayChange_witness : mayChange.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

theorem onlyOnce_witness : onlyOnce.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩

theorem clash : Deontic.Clash mayChange.deontic onlyOnce.deontic witness :=
  ⟨.mijenja .prebivalisteUDistriktu, Or.inl rfl, fun h => h rfl⟩

/-- **The conflict.** The person in `witness` is a citizen of BiH registered in Brčko with the citizenship of an entity, so čl. 30 st. 1 lets
them change it on request; čl. 4 st. 4 forbids it, as they have done so once. -/
theorem conflict : GenuineConflict mayChange onlyOnce :=
  ⟨witness, ⟨mayChange_witness, onlyOnce_witness, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state norm is the one to apply where they collide; that does not cure the District's norm. -/
theorem state_prevails : Prevails mayChange onlyOnce witness := by
  refine ⟨mayChange_witness, onlyOnce_witness, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | posterior => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a first change does not collide. -/
theorem no_collision_first_change (s : Situation) (h : s.ranijePromjene = 0) : ¬ Collide mayChange onlyOnce s := by
  intro hc
  have h1 : 1 ≤ s.ranijePromjene := hc.2.1.1.2.2.2
  omega

/-- Control, the reading not taken: if čl. 30 st. 1 says nothing on a second change and leaves it to other laws, nothing collides. -/
theorem no_conflict_if_number_left_open :
    ¬ GenuineConflict { mayChange with scope := fun s => mayChange.scope s ∧ s.ranijePromjene = 0 } onlyOnce := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h0 : s.ranijePromjene = 0 := ha.1.2
  have h1 : 1 ≤ s.ranijePromjene := hb.1.2.2.2
  omega

/-- The limit is the narrower rule; in one legal order it would be the special one. -/
theorem limit_narrower : MoreSpecific onlyOnce mayChange :=
  ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩, { witness with ranijePromjene := 0 }, ⟨rfl, rfl, by decide⟩,
    fun h => absurd h.2.2.2 (by decide)⟩

end BihLaw.Findings.Bih3805CrossCheck
