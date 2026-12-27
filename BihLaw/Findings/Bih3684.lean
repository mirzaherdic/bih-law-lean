import BihLaw.Defeasible

/-!
# BIH-3684: boundary dispute of higher value, end the proceedings (Brčko Zakon o vanparničnom postupku čl. 169) vs set the boundary in them (Zakon o vlasništvu i drugim stvarnim pravima čl. 189)

Formalized in MH-2457. Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine (ZVP-B): Službeni glasnik Brčko distrikta BiH 5/01, 36/17 (36/17 changed neither article used
here). Zakon o vlasništvu i drugim stvarnim pravima (ZV-B): official consolidated text 8/24 (11/01, 8/03, 40/04, 19/07, 26/21, 44/22).

* ZVP-B čl. 164: '… Osnovni sud uređuje među između susjednih nepokretnosti na području Distrikta kad su međašnji znaci uništeni, oštećeni ili pomjereni.'
* ZVP-B čl. 169: 'Ako među sudionicima postoji spor o međašnjoj površini čija vrijednost prelazi vrijednost spora male vrijednosti u parničnom postupku, a ne postignu sporazum u smislu stava
  3 člana 168 ovog zakona, sud će predlagača uputiti na parnicu i a vanparnični postupak obustaviti.' Čl. 168 st. 3: 'Sud može urediti među po jačem pravu bez obzira na vrijednost međašnje
  površine, ako sudionici o tome predhodno postignu sporazum.' St. 2: by agreement the court may also set the boundary by the cadastral plans.
* ZV-B čl. 189 st. 1: 'Ako su međašni znakovi … toliko oštećeni da bi se moglo dogoditi da se međe neće moći raspoznati, ili ako se međe više ne raspoznaju, ili su sporne, onda svaki od
  susjeda ima pravo da zahtijeva da sud u vanparničnom postupku (postupku uređenja međa) obnovi ili ispravi među.' St. 2 and 3: 'sud će obnoviti ili ispraviti među' by the plan, by agreement,
  by the last peaceful possession, by equity. St. 6: 'Nakon što je sud u postupku uređenja međa obnovio ili ispravio među, zainteresovano lice može u parnici dokazivati vlasništvo …'

**The collision.** Čl. 189 st. 3 ends with equity, so the court always has a basis on which to set the boundary, whatever the value, and the suit comes afterwards (st. 6). Čl. 169 has the
court end the same proceedings without setting it. St. 2 and 3 are orders to the court ('sud će'), so the collision does not rest on st. 1 alone, which gives the neighbour the right to ask.

**Priority**, as in BIH-3683: the ZV-B is later (14. 10. 2001 against a law adopted on 30. 4. 2001) and has no clause on contrary laws; čl. 169 is strictly narrower. The rules point opposite
ways. If the ZVP-B's articles on boundaries are taken as one regime as wide as čl. 189, the later law prevails (`settled_if_as_wide`): the main doubt.

The proceedings modelled are those a neighbour started; those of an authority (ZVP-B čl. 165 st. 1) are left out for both norms.
-/

namespace BihLaw.Findings.Bih3684

/-- A court's proceedings on a boundary, started by a neighbour. -/
structure Boundary where
  /-- 'međašnji znaci uništeni, oštećeni ili pomjereni' (ZVP-B čl. 164) -/
  markersDamagedOrMoved : Bool
  /-- the boundary can no longer be recognised, or may soon not be (ZV-B čl. 189 st. 1) -/
  unrecognisable : Bool
  /-- the neighbours dispute the boundary area -/
  disputed : Bool
  /-- value of the boundary area, and the limit of a small claim, in KM -/
  value : Nat
  smallClaim : Nat
  /-- agreement that the court sets the boundary by the stronger right (ZVP-B čl. 168 st. 3) -/
  agreedOnStrongerRight : Bool
  /-- agreement that it sets the boundary by the cadastral plans (ZVP-B čl. 168 st. 2) -/
  agreedOnPlan : Bool
  deriving Repr

/-- How the court ends the non-contentious proceedings. -/
inductive Outcome where
  /-- it renews or corrects the boundary -/
  | boundarySet
  /-- it ends them and refers the proposer to a suit -/
  | referredToSuit
  deriving Repr, DecidableEq

def zvpSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/01, 36/17", article := "čl. 169" }

def zvSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)", article := "čl. 189 st. 1, 2, 3" }

/-- ZVP-B čl. 169 with čl. 164 (quoted above). Conditions: markers destroyed, damaged or moved; a dispute; a value above that of a small claim; no agreement of čl. 168 st. 3. Exception: the
agreement of čl. 168 st. 2, which names no limit of value. The date is the law's adoption: its entry into force is not known, but came before that of the ZV-B (5/01 is an earlier issue than 11/01). -/
def endProceedings : Norm Boundary Outcome :=
  { source := zvpSource
    enacted := 20010430
    scope := fun s => s.markersDamagedOrMoved = true ∧ s.disputed = true ∧ s.smallClaim < s.value ∧ s.agreedOnStrongerRight = false
    exceptions := [{ source := { zvpSource with article := "čl. 168 st. 2" }, holds := fun s => s.agreedOnPlan = true }]
    deontic := .duty fun _ o => o = .referredToSuit }

/-- ZV-B čl. 189 st. 1 to 3 (quoted above). Conditions: a boundary that cannot be, or may soon not be, recognised, or is disputed. Any value. -/
def setBoundary : Norm Boundary Outcome :=
  { source := zvSource
    enacted := 20011014
    scope := fun s => s.unrecognisable = true ∨ s.disputed = true
    deontic := .duty fun _ o => o = .boundarySet }

/-- A building strip worth 20,000 KM (limit 3,000 KM here; any lower limit than the value will do), no agreement. -/
def witness : Boundary :=
  { markersDamagedOrMoved := true, unrecognisable := true, disputed := true, value := 20000, smallClaim := 3000,
    agreedOnStrongerRight := false, agreedOnPlan := false }

/-- *Lex specialis* points to the ZVP-B. -/
theorem earlier_is_special : PrevailsBy .specialis endProceedings setBoundary :=
  ⟨rfl, rfl, fun _ h => Or.inr h.2.1, { witness with value := 1000 }, Or.inl rfl, fun h => absurd h.2.2.1 (by decide)⟩

/-- *Lex posterior* points to the ZV-B. -/
theorem later_property_law : PrevailsBy .posterior setBoundary endProceedings :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: the markers between two building plots are gone and the neighbours dispute a strip worth far more than a small claim, with no agreement. ZVP-B čl. 169 orders the
court to end the proceedings and refer the proposer to a suit; ZV-B čl. 189 orders it to set the boundary in them. -/
theorem conflict : GenuineConflict endProceedings setBoundary := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩,
    unsettled_specialis_posterior earlier_is_special later_property_law⟩
  · intro e he
    cases he with
    | head => intro h; exact Bool.noConfusion h
    | tail _ h => cases h
  · intro o ho
    have h1 : o = .referredToSuit := ho.1
    have h2 : o = .boundarySet := ho.2
    rw [h1] at h2
    exact Outcome.noConfusion h2

/-- The reading not taken: the ZVP-B's articles on boundaries are one regime, as wide as čl. 189. -/
def asWide : Norm Boundary Outcome := { endProceedings with scope := setBoundary.scope }

/-- On that reading the later property law prevails and the collision is no defect. -/
theorem settled_if_as_wide : Settled setBoundary asWide := by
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

end BihLaw.Findings.Bih3684
