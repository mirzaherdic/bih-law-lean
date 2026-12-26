import BihLaw.Defeasible

/-!
# BIH-2324: renunciation by a citizen living abroad: citizenship of the Federation ends when the ruling is handed over (FBiH Zakon o državljanstvu čl. 18 st. 4, čl. 25 st. 1) vs already when the mission posts the ruling (Zakon o državljanstvu BiH čl. 19 st. 3, čl. 27)

Formalized in MH-1758. Federal law 34/16; state law in the official consolidated text 22/16.

* Federal law čl. 18 st. 4: 'U slučajevima iz st. (1) i (2) ovog člana državljanstvo Federacije prestaje licu kada nadležni organ utvrdi da su ispunjeni
  potrebni uvjeti iz st. (1) i (2) ovog člana i stranci uruči rješenje o prestanku državljanstva Federacije.'
* Federal law čl. 25 st. 1: 'Državljanstvo Federacije prestaje danom uručenja (dostave) rješenja o prestanku državljanstva Federacije licu na koje se rješenje
  odnosi.' St. 2: where the residence is unknown, on publication.
* State law čl. 19 st. 3: in the same cases citizenship of BiH ends 'kada nadležni organ utvrdi da su ispunjeni potrebni uslovi … i stranci uruči rješenje
  o prestanku državljanstva BiH, ili kad joj ga nadležno diplomatsko-konzularno predstavništvo Bosne i Hercegovine u inostranstvu uputi poštom.'
* State law čl. 27: 'Lice koje izgubi državljanstvo BiH istovremeno gubi i državljanstvo entiteta.'

**One ruling.** The Ministry of Civil Affairs decides on renunciation for both citizenships (state law čl. 31 st. 1, federal law čl. 33 tač. d).

**The state law's own čl. 24 st. 1** ('danom dostavljanja') speaks of every ruling on the end of citizenship; čl. 19 st. 3 is the narrower rule for
renunciation and prevails there.

**Federal law čl. 2 st. 3**: 'Državljanima Federacije kojima prestane državljanstvo Bosne i Hercegovine istovremeno prestaje i državljanstvo Federacije.' Read as
an exception to čl. 18 st. 4, it takes over the day of posting and nothing collides (`apart_if_art2_governs`). That reading is **not** taken: čl. 18 st. 4 is
written for exactly those who live abroad and names one event only, where the state sentence it otherwise repeats names two, and no words make it give way.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: the day from which the person is no longer treated as a citizen of the Federation. Days are counted from any fixed day.
-/

namespace BihLaw.Findings.Bih2324

open BihLaw

structure Renunciation where
  /-- lives abroad (čl. 18 st. 1 and 2, čl. 19 st. 1 and 2) -/
  livesAbroad : Bool
  /-- the other conditions of those paragraphs are found to be met -/
  conditionsMet : Bool
  /-- the person's residence is known (otherwise federal law čl. 25 st. 2) -/
  residenceKnown : Bool
  /-- the day the mission posted the ruling, if it did -/
  posted : Option Nat
  /-- the day the ruling was handed to the person -/
  handedOver : Nat
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- Federal law čl. 18 st. 4 with čl. 25 st. 1 (quoted above). Conditions encoded: lives abroad; the conditions are met; the residence is known.
Compliant: citizenship of the Federation ends on the day the ruling is handed over. -/
def onHandingOver : Norm Renunciation Nat :=
  { source := federalLaw "čl. 18 st. 4, čl. 25 st. 1"
    scope := fun r => r.livesAbroad = true ∧ r.conditionsMet = true ∧ r.residenceKnown = true
    deontic := .duty fun r day => day = r.handedOver }

/-- State law čl. 19 st. 3 with čl. 27 (quoted above). Conditions encoded: lives abroad; the conditions are met; the residence is known (otherwise čl. 24 st. 2,
publication; added in the cross-check, MH-2155). Compliant: citizenship of BiH, and with it
that of the entity, ends on the day of posting or of handing over, whichever comes first. -/
def onPosting : Norm Renunciation Nat :=
  { source := stateLaw "čl. 19 st. 3, čl. 27"
    scope := fun r => r.livesAbroad = true ∧ r.conditionsMet = true ∧ r.residenceKnown = true
    deontic := .duty fun r day => day = (match r.posted with | some p => min p r.handedOver | none => r.handedOver) }

/-- A woman in Vienna. The embassy posts the ruling on 1 March (day 60) and she receives it on 9 March (day 68). -/
def vienna : Renunciation := ⟨true, true, true, some 60, 68⟩

/-- Witness: `vienna`. By the federal law she was a citizen of the Federation until 9 March, by the state law until 1 March. -/
theorem conflict : GenuineConflict onHandingOver onPosting := by
  refine ⟨vienna, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro day ⟨h₁, h₂⟩
  have h₁' : day = 68 := h₁
  have h₂' : day = 60 := h₂
  omega

/-- Control: a ruling handed over in person and never posted ends both on one day. -/
theorem apart_if_not_posted (r : Renunciation) (h : r.posted = none) : ¬ Collide onHandingOver onPosting r := by
  intro ⟨_, _, hc⟩
  refine hc r.handedOver ⟨rfl, ?_⟩
  show r.handedOver = (match r.posted with | some p => min p r.handedOver | none => r.handedOver)
  rw [h]

/-- The reading **not** taken: federal law čl. 2 st. 3 takes out of čl. 18 st. 4 every case in which citizenship of BiH ended before the handing over. -/
def onHandingOverUnlessEnded : Norm Renunciation Nat :=
  { onHandingOver with
    exceptions := [{ source := federalLaw "čl. 2 st. 3", holds := fun r => ∃ p, r.posted = some p ∧ p < r.handedOver }] }

theorem apart_if_art2_governs (r : Renunciation) : ¬ Collide onHandingOverUnlessEnded onPosting r := by
  intro ⟨ha, _, hc⟩
  refine hc r.handedOver ⟨rfl, ?_⟩
  show r.handedOver = (match r.posted with | some p => min p r.handedOver | none => r.handedOver)
  cases hp : r.posted with
  | none => rfl
  | some p =>
    have hle : ¬ p < r.handedOver := fun hlt => ha.2 _ (List.Mem.head _) ⟨p, hp, hlt⟩
    show r.handedOver = min p r.handedOver
    omega

end BihLaw.Findings.Bih2324
