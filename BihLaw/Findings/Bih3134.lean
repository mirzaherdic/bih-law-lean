import BihLaw.Defeasible

/-!
# BIH-3134: renunciation by a citizen living abroad: citizenship of Republika Srpska ends when the ruling is served (Zakon o državljanstvu RS čl. 23 st. 2, čl. 27 st. 1) vs already when the mission posts the ruling (Zakon o državljanstvu BiH čl. 19 st. 3, čl. 27)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 23 st. 1: 'Državljanin koji je napunio 18 godina života, ima prebivalište u inostranstvu i stekao je ili mu je garantovano državljanstvo druge države, ima pravo da se
  odrekne državljanstva Republike Srpske.' St. 2: 'Licu prestaje državljanstvo Republike Srpske na osnovu odricanja, nakon što nadležni organ utvrdi da su ispunjeni uslovi propisani
  stavom 1. ovog člana i dostavi mu rješenje o tome.'
* RS law čl. 27 st. 1: 'Državljanstvo prestaje danom dostavljanja rješenja o prestanku državljanstva Republike Srpske licu na koje se rješenje odnosi.' St. 2: where the residence is
  unknown, on publication.
* State law čl. 19 st. 3: in the same case citizenship of BiH ends 'kada nadležni organ utvrdi da su ispunjeni potrebni uslovi … i stranci uruči rješenje o prestanku državljanstva BiH,
  ili kad joj ga nadležno diplomatsko-konzularno predstavništvo Bosne i Hercegovine u inostranstvu uputi poštom.'
* State law čl. 27: 'Lice koje izgubi državljanstvo BiH istovremeno gubi i državljanstvo entiteta.'

**Service is not posting.** The RS law counts from service on the person. The RS law on general administrative procedure has service made at the home or place of work (čl. 71 st. 1), and in
case of an error on the day the person is found to have received the document (čl. 86 st. 1); nothing there makes the day of posting the day of service.

**One ruling.** The model has one ruling on renunciation. Who gives it is disputed between the laws (RS law čl. 31 st. 1 the RS ministry, state law čl. 31 st. 1 the Ministry of Civil
Affairs): that is BIH-3140. The day from which an RS decision takes effect (čl. 33 st. 1) is BIH-3112. Both are left out here.

**The state law's own čl. 24 st. 1** ('danom dostavljanja') speaks of every ruling on the end of citizenship; čl. 19 st. 3 is the narrower rule for renunciation and prevails there.

**RS law čl. 2 st. 3**: 'Državljanima Republike Srpske kojima je prestalo državljanstvo Bosne i Hercegovine istovremeno prestaje i državljanstvo Republike Srpske.' Read as an exception to
čl. 23 st. 2 and 27 st. 1, or beside them as a second event, it takes over the day of posting and nothing collides (`apart_if_art2_governs`). The theorem does **not** take that reading:
čl. 23 st. 2 is the narrower rule, written for those who live abroad, and no words make it give way. But the text leaves it open; for this reason the twin BIH-2324 stayed a candidate after
its cross-check (MH-2155), and this finding shares the doubt.

**Children** (RS law čl. 24, state law čl. 19 st. 2) are left out: for them čl. 27 st. 1 alone says when citizenship ends.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: the day from which the person is no longer treated as a citizen of Republika Srpska. Days are counted from any fixed day.
-/

namespace BihLaw.Findings.Bih3134

open BihLaw

structure Renunciation where
  adult : Bool
  /-- lives and has the residence abroad -/
  livesAbroad : Bool
  /-- has acquired or is guaranteed another citizenship -/
  foreignCitizenship : Bool
  /-- the authority has found the conditions met -/
  established : Bool
  /-- the person's residence is known (otherwise RS law čl. 27 st. 2, state law čl. 24 st. 2) -/
  residenceKnown : Bool
  /-- the day the mission posted the ruling, if it did -/
  posted : Option Nat
  /-- the day the ruling was served on the person -/
  served : Nat
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The conditions of RS law čl. 23 st. 1 and state law čl. 19 st. 1, found to be met. -/
def Renounced (r : Renunciation) : Prop :=
  r.adult = true ∧ r.livesAbroad = true ∧ r.foreignCitizenship = true ∧ r.established = true

/-- RS law čl. 23 st. 2 with čl. 27 st. 1 (quoted above). Conditions encoded: those of čl. 23 st. 1, found to be met. Exception: čl. 27 st. 2, residence unknown. Compliant: citizenship of
Republika Srpska ends on the day of service. -/
def onService : Norm Renunciation Nat :=
  { source := rsLaw "čl. 23 st. 2, čl. 27 st. 1"
    scope := Renounced
    exceptions := [{ source := rsLaw "čl. 27 st. 2", holds := fun r => r.residenceKnown = false }]
    deontic := .duty fun r day => day = r.served }

/-- The day of state law čl. 19 st. 3: posting or handing over, whichever comes first. -/
def stateDay (r : Renunciation) : Nat :=
  match r.posted with
  | some p => min p r.served
  | none => r.served

/-- State law čl. 19 st. 3 with čl. 27 (quoted above). Conditions encoded: those of čl. 19 st. 1, found to be met. Exception: čl. 24 st. 2, residence unknown. Compliant: citizenship of BiH,
and with it that of the entity, ends on `stateDay`. -/
def onPosting : Norm Renunciation Nat :=
  { source := stateLaw "čl. 19 st. 3, čl. 27"
    scope := Renounced
    exceptions := [{ source := stateLaw "čl. 24 st. 2", holds := fun r => r.residenceKnown = false }]
    deontic := .duty fun r day => day = stateDay r }

/-- A woman in Vienna. The embassy posts the ruling on 1 March (day 60) and she receives it on 9 March (day 68). -/
def vienna : Renunciation := ⟨true, true, true, true, true, some 60, 68⟩

/-- Witness: `vienna`. By the RS law she was a citizen of Republika Srpska until 9 March, by the state law until 1 March. -/
theorem conflict : GenuineConflict onService onPosting := by
  refine ⟨vienna, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro day ⟨h₁, h₂⟩
    have h₁' : day = 68 := h₁
    have h₂' : day = 60 := h₂
    omega

/-- Control: a ruling handed over in person and never posted ends both on one day. -/
theorem apart_if_not_posted (r : Renunciation) (h : r.posted = none) : ¬ Collide onService onPosting r := by
  intro ⟨_, _, hc⟩
  refine hc r.served ⟨rfl, ?_⟩
  show r.served = stateDay r
  unfold stateDay
  rw [h]

/-- The reading **not** taken: RS law čl. 2 st. 3 takes out of čl. 23 st. 2 every case in which citizenship of BiH ended before service. -/
def onServiceUnlessEnded : Norm Renunciation Nat :=
  { onService with
    exceptions := [{ source := rsLaw "čl. 2 st. 3", holds := fun r => stateDay r < r.served }] }

theorem apart_if_art2_governs (r : Renunciation) : ¬ Collide onServiceUnlessEnded onPosting r := by
  intro ⟨ha, _, hc⟩
  have h₁ : ¬ stateDay r < r.served := ha.2 _ (List.Mem.head _)
  refine hc r.served ⟨rfl, ?_⟩
  show r.served = stateDay r
  have h₂ : stateDay r ≤ r.served := by
    unfold stateDay
    cases r.posted with
    | none => exact Nat.le_refl _
    | some p => exact Nat.min_le_right _ _
  omega

end BihLaw.Findings.Bih3134
