import BihLaw.Defeasible

/-!
# BIH-3683: boundary dispute of low value, by the stronger right (Brčko Zakon o vanparničnom postupku čl. 168 st. 1) vs by the last peaceful possession (Zakon o vlasništvu i drugim stvarnim pravima čl. 189 st. 3)

Formalized in MH-2457. Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine (ZVP-B): Službeni glasnik Brčko distrikta BiH 5/01, 36/17 (36/17 changed neither article used
here). Zakon o vlasništvu i drugim stvarnim pravima (ZV-B): official consolidated text 8/24 (11/01, 8/03, 40/04, 19/07, 26/21, 44/22).

* ZVP-B čl. 164: 'U postupku uređenja međa Osnovni sud uređuje među između susjednih nepokretnosti na području Distrikta kad su međašnji znaci uništeni, oštećeni ili pomjereni.'
* ZVP-B čl. 168 st. 1: 'Ako među sudionicima postoji spor o međašnjoj površini čija vrijednost ne prelazi vrijednost spora male vrijednosti u parničnom postupku, sud će utvrditi među na
  temelju jačeg prava, a ako to nije moguće onda na temelju poslednjeg mirnog posjeda. Ukoliko se spor ne može riješiti ni na ovaj način, sud će spornu međašnju površinu podijeliti po
  pravičnosti.' St. 2: 'Ako sudionici predhodno o tome postignu sporazum sud može među urediti i na temelju važećih katastarskih planova.'
* ZV-B čl. 189 st. 1: 'Ako su međašni znakovi … toliko oštećeni da bi se moglo dogoditi da se međe neće moći raspoznati, ili ako se međe više ne raspoznaju, ili su sporne, onda svaki od
  susjeda ima pravo da zahtijeva da sud u vanparničnom postupku (postupku uređenja međa) obnovi ili ispravi među.'
* ZV-B čl. 189 st. 2: '… prema katastarskom nacrtu, ako je to moguće i ako na to stranke pristaju.' St. 3: 'Ako se međa ne može uspostaviti u skladu sa odredbom stava 2 ovog člana, sud će
  obnoviti ili ispraviti među prema sporazumu susjeda čija je međa u pitanju, a ukoliko se sporazum ne postigne, prema posljednjem mirnom posjedu, a ako ne uspije utvrditi posljednji mirni
  posjed - prema pravičnoj ocjeni.' St. 6 leaves ownership to a later suit.

**Priority.** The ZV-B is later (in force 14. 10. 2001, its čl. 211; the ZVP-B was adopted on 30. 4. 2001). It has no clause on contrary laws, and its čl. 210, which lists the laws that stop
applying, does not name the ZVP-B. The ZVP-B's rule is strictly narrower (`earlier_is_special`): a dispute, damaged or moved markers, and a low value. An earlier special law and a later
general one point opposite ways.

**The two articles of the ZVP-B taken together** (čl. 168 and 169) cover every value. Even so they are narrower than čl. 189, which also reaches a boundary that is disputed although its
markers stand in place (`regime_also_special`). If that difference is thought not to count, both regimes are equally wide and the later one prevails (`settled_if_as_wide`): this is the main doubt.

The proceedings modelled are those a neighbour started (ZVP-B čl. 165, ZV-B čl. 189 st. 1); those of an authority are left out for both norms.
-/

namespace BihLaw.Findings.Bih3683

/-- A court's proceedings on a boundary, started by a neighbour. Lines are numbered: a line is a possible position of the boundary. -/
structure Boundary where
  /-- 'međašnji znaci uništeni, oštećeni ili pomjereni' (ZVP-B čl. 164) -/
  markersDamagedOrMoved : Bool
  /-- the boundary can no longer be recognised, or may soon not be (ZV-B čl. 189 st. 1) -/
  unrecognisable : Bool
  /-- the neighbours dispute the boundary area; they then have no agreement on a line -/
  disputed : Bool
  /-- value of the boundary area, and the limit of a small claim, in KM -/
  value : Nat
  smallClaim : Nat
  /-- the line of the cadastral plan, if it can be used and the parties agree to it -/
  agreedPlan : Option Nat
  /-- the line the neighbours agreed on, where there is no dispute -/
  agreedLine : Option Nat
  /-- the line the stronger right gives, if it can be established -/
  strongerRight : Option Nat
  /-- the line of the last peaceful possession, if it can be established -/
  lastPossession : Option Nat
  deriving Repr

/-- What the court orders. -/
inductive Order where
  /-- the boundary on this line -/
  | line (n : Nat)
  /-- by equity -/
  | equity
  deriving Repr, DecidableEq

def zvpSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/01, 36/17", article := "čl. 168 st. 1" }

def zvSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)", article := "čl. 189 st. 3" }

/-- The first basis that can be established decides; where none can, equity does. -/
def byFirst : List (Option Nat) → Order
  | [] => .equity
  | some n :: _ => .line n
  | none :: rest => byFirst rest

/-- ZVP-B čl. 168 st. 1 with čl. 164 (quoted above). Conditions: markers destroyed, damaged or moved; a dispute; a value not above that of a small claim. Exception, st. 2: the parties agreed
to the cadastral plan. The date is the law's adoption: its entry into force is not known, but came before that of the ZV-B (5/01 is an earlier issue than 11/01). -/
def strongerRightFirst : Norm Boundary Order :=
  { source := zvpSource
    enacted := 20010430
    scope := fun s => s.markersDamagedOrMoved = true ∧ s.disputed = true ∧ s.value ≤ s.smallClaim
    exceptions := [{ source := { zvpSource with article := "čl. 168 st. 2" }, holds := fun s => s.agreedPlan.isSome = true }]
    deontic := .duty fun s o => o = byFirst [s.strongerRight, s.lastPossession] }

/-- ZV-B čl. 189 st. 1 to 3 (quoted above). Conditions: a boundary that cannot be, or may soon not be, recognised, or is disputed. Any value. -/
def possessionFirst : Norm Boundary Order :=
  { source := zvSource
    enacted := 20011014
    scope := fun s => s.unrecognisable = true ∨ s.disputed = true
    deontic := .duty fun s o => o = byFirst [s.agreedPlan, if s.disputed then none else s.agreedLine, s.lastPossession] }

/-- A strip worth 1,000 KM, below the limit (3,000 KM here; any limit of at least that value will do); the stronger right gives line 1, the last peaceful possession line 2. -/
def witness : Boundary :=
  { markersDamagedOrMoved := true, unrecognisable := true, disputed := true, value := 1000, smallClaim := 3000,
    agreedPlan := none, agreedLine := none, strongerRight := some 1, lastPossession := some 2 }

/-- *Lex specialis* points to the ZVP-B: every case of čl. 168 st. 1 is one of čl. 189, not the reverse (a strip of high value). -/
theorem earlier_is_special : PrevailsBy .specialis strongerRightFirst possessionFirst :=
  ⟨rfl, rfl, fun _ h => Or.inr h.2.1, { witness with value := 5000 }, Or.inl rfl, fun h => absurd h.2.2 (by decide)⟩

/-- *Lex posterior* points to the ZV-B. -/
theorem later_property_law : PrevailsBy .posterior possessionFirst strongerRightFirst :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: the markers between two parcels are gone and the neighbours dispute a strip of low value without agreeing on anything. The stronger right reaches to one line, the last
peaceful possession to another. ZVP-B čl. 168 st. 1 orders the first line, ZV-B čl. 189 st. 3 the second. -/
theorem conflict : GenuineConflict strongerRightFirst possessionFirst := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩,
    unsettled_specialis_posterior earlier_is_special later_property_law⟩
  · intro e he
    cases he with
    | head => intro h; exact Bool.noConfusion h
    | tail _ h => cases h
  · intro o ho
    have h1 : o = .line 1 := ho.1
    have h2 : o = .line 2 := ho.2
    rw [h1] at h2
    exact absurd h2 (by decide)

/-- No collision where both bases give one line, or where no stronger right can be established. -/
theorem no_clash_without_other_right (s : Boundary) (hd : s.disputed = true) (hp : s.agreedPlan = none)
    (h : s.strongerRight = none ∨ s.strongerRight = s.lastPossession) :
    ∃ o, o = byFirst [s.strongerRight, s.lastPossession] ∧
      o = byFirst [s.agreedPlan, if s.disputed then none else s.agreedLine, s.lastPossession] := by
  refine ⟨_, rfl, ?_⟩
  rw [hp, hd]
  rcases h with h | h
  · rw [h]; rfl
  · rw [h]; cases s.lastPossession <;> rfl

/-- The ZVP-B's rule with the conditions of čl. 168 and 169 taken together: any value. -/
def regime : Norm Boundary Order :=
  { strongerRightFirst with scope := fun s => s.markersDamagedOrMoved = true ∧ s.disputed = true }

/-- Even taken together the ZVP-B's rules are narrower: čl. 189 also reaches a disputed boundary whose markers stand in place. -/
theorem regime_also_special : MoreSpecific regime possessionFirst :=
  ⟨fun _ h => Or.inr h.2, { witness with markersDamagedOrMoved := false }, Or.inl rfl, fun h => Bool.false_ne_true h.1⟩

/-- The reading not taken: the ZVP-B's regime is as wide as čl. 189. -/
def asWide : Norm Boundary Order := { strongerRightFirst with scope := possessionFirst.scope }

/-- On that reading the later property law prevails and the collision is no defect. -/
theorem settled_if_as_wide : Settled possessionFirst asWide := by
  refine ⟨⟨.posterior, rfl, later_property_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3683
