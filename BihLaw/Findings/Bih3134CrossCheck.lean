import BihLaw.Defeasible

/-!
# BIH-3134, cross-check (MH-2392)

Second formalization, written without reading `BihLaw.Findings.Bih3134` or the finding's explanation
(docs/method/cross-check.md). **It does not confirm the conflict**: with RS čl. 2 st. 3 read, nothing collides
(`not_genuine`).

An adult citizen of Republika Srpska living abroad renounces citizenship. Two rulings exist, of two bodies:

* the ruling on the end of **citizenship of BiH**, by the state Ministry of Civil Affairs (state čl. 31 st. 1; čl. 19 is
  not among the decisions st. 2 gives the entities). Citizenship of BiH ends when it is handed over "ili kad joj ga
  nadležno diplomatsko-konzularno predstavništvo … uputi poštom" (čl. 19 st. 3), and "Lice koje izgubi državljanstvo
  BiH istovremeno gubi i državljanstvo entiteta" (čl. 27);
* the ruling on the end of **citizenship of RS**, by the RS ministry (RS čl. 31 st. 1 and 6). That citizenship ends on
  the day this ruling is served (RS čl. 23 st. 2, čl. 27 st. 1), and that of BiH with it (RS čl. 2 st. 2, state čl. 27).

State čl. 19 st. 3 says nothing about the RS ruling, and RS čl. 23 and 27 nothing about the ruling of the state. If
only one is made, only one law sets the day. If both are made, the first to take effect ends both citizenships, and
both laws say so: RS čl. 2 st. 3, "Državljanima Republike Srpske kojima je prestalo državljanstvo Bosne i Hercegovine
istovremeno prestaje i državljanstvo Republike Srpske", is the rule of state čl. 27 second sentence. The RS law thus
does not keep the person a citizen of RS between the posting of the state's ruling and the service of its own.
`conflict_without_cl_2` shows that the claim's collision needs čl. 2 st. 3 left out.
-/

namespace BihLaw.Findings.Bih3134CrossCheck

open BihLaw

/-- A renunciation by a citizen of Republika Srpska. Days are counted from any common day. -/
structure Renunciation where
  age : Nat
  /-- "živi u inostranstvu" (state čl. 19 st. 1), "ima prebivalište u inostranstvu" (RS čl. 23 st. 1), at a known
  address (so not state čl. 24 st. 2 or RS čl. 27 st. 2) -/
  livesAbroad : Bool
  /-- has, or is guaranteed, the citizenship of another state -/
  foreignCitizenship : Bool
  /-- the RS ministry found the conditions met, ruled on RS citizenship and served its ruling -/
  rsRuling : Bool
  rsServed : Nat
  /-- the state Ministry found the conditions met, ruled on BiH citizenship, and the mission posted its ruling -/
  bihRuling : Bool
  bihPosted : Nat
  deriving Repr, DecidableEq

def Entitled (s : Renunciation) : Prop :=
  18 ≤ s.age ∧ s.livesAbroad = true ∧ s.foreignCitizenship = true

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article }

/-- RS čl. 2 st. 3: "Državljanima Republike Srpske kojima je prestalo državljanstvo Bosne i Hercegovine istovremeno
prestaje i državljanstvo Republike Srpske." Where citizenship of BiH ended first, that of RS ended with it, and the
later service of the RS ruling ends nothing. -/
def endedWithBih : Exception Renunciation :=
  { source := rsSrc "čl. 2 st. 3", holds := fun s => s.bihRuling = true ∧ s.bihPosted < s.rsServed }

/-- State čl. 27 first sentence: "Lice koje izgubi državljanstvo jednog entiteta, a ne stekne državljanstvo drugog
entiteta gubi državljanstvo BiH." Where RS citizenship ended first, the later posting ends nothing. -/
def endedWithEntity : Exception Renunciation :=
  { source := stateSrc "čl. 27", holds := fun s => s.rsRuling = true ∧ s.rsServed < s.bihPosted }

/-- RS čl. 23 st. 2: "Licu prestaje državljanstvo Republike Srpske na osnovu odricanja, nakon što nadležni organ utvrdi
da su ispunjeni uslovi propisani stavom 1. ovog člana i dostavi mu rješenje o tome"; čl. 27 st. 1: "Državljanstvo
prestaje danom dostavljanja rješenja o prestanku državljanstva Republike Srpske licu na koje se rješenje odnosi." The
conduct is the day from which the authorities treat RS citizenship as ended. -/
def onService : Norm Renunciation Nat :=
  { source := rsSrc "čl. 27 st. 1", scope := fun s => Entitled s ∧ s.rsRuling = true,
    exceptions := [endedWithBih],
    deontic := .duty fun s day => day = s.rsServed }

/-- State čl. 19 st. 3: "državljanstvo BiH prestaje licu kada nadležni organ utvrdi da su ispunjeni potrebni uslovi …
i stranci uruči rješenje o prestanku državljanstva BiH, ili kad joj ga nadležno diplomatsko-konzularno
predstavništvo Bosne i Hercegovine u inostranstvu uputi poštom"; čl. 27 second sentence: "Lice koje izgubi
državljanstvo BiH istovremeno gubi i državljanstvo entiteta." -/
def onPosting : Norm Renunciation Nat :=
  { source := stateSrc "čl. 19 st. 3; čl. 27", scope := fun s => Entitled s ∧ s.bihRuling = true,
    exceptions := [endedWithEntity],
    deontic := .duty fun s day => day = s.bihPosted }

/-- In no situation do the two laws set different days for the end of RS citizenship. -/
theorem no_collision (s : Renunciation) : ¬ Collide onService onPosting s := by
  intro ⟨ha, hb, hc⟩
  have h₁ : ¬ s.bihPosted < s.rsServed := fun h =>
    ha.2 endedWithBih (List.mem_singleton.mpr rfl) ⟨hb.1.2, h⟩
  have h₂ : ¬ s.rsServed < s.bihPosted := fun h =>
    hb.2 endedWithEntity (List.mem_singleton.mpr rfl) ⟨ha.1.2, h⟩
  have h : s.rsServed = s.bihPosted := by omega
  exact hc s.rsServed ⟨rfl, h⟩

theorem not_genuine : ¬ GenuineConflict onService onPosting :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ### Control: RS čl. 2 st. 3 left out -/

/-- Both rulings are made; the mission posts the state's on day 10 and the RS ruling is served on day 20. -/
def witness : Renunciation :=
  { age := 30, livesAbroad := true, foreignCitizenship := true, rsRuling := true, rsServed := 20,
    bihRuling := true, bihPosted := 10 }

/-- RS čl. 23 st. 2 and 27 st. 1 read without čl. 2 st. 3 would give day 20 against day 10. -/
theorem conflict_without_cl_2 : GenuineConflict { onService with exceptions := [] } onPosting := by
  refine ⟨witness, ⟨⟨⟨by unfold Entitled; decide, rfl⟩, by intro e he; cases he⟩,
    ⟨⟨by unfold Entitled; decide, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd h.2 (by decide)
    | tail _ h => cases h
  · intro c h
    have h₁ : c = 20 := h.1
    have h₂ : c = 10 := h.2
    omega

end BihLaw.Findings.Bih3134CrossCheck
