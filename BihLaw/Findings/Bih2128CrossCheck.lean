import BihLaw.Defeasible

/-!
# BIH-2128, cross-check (MH-3084)

A second formalization, written from the claim and the articles alone.

Kanton Sarajevo lets a home admit persons resident elsewhere in the Federation up to 3 % of its places. The federal law
orders a home to admit whoever a centre for social work refers while it has room and can serve the person (čl. 43), and
forbids it any limit by the beneficiaries' territory (čl. 50).
-/

namespace BihLaw.Findings.Bih2128CrossCheck

open BihLaw

def ksAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
def ksGazette : String :=
  "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := ksAct, gazette := ksGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

structure Case where
  /-- Federal čl. 7 st. 1, 2, 4: a citizen of BiH, without the convictions named there, and without the same right under
  other rules. -/
  notBarredArt7 : Bool
  /-- Federal čl. 41: needs constant care and cannot have it in a family or otherwise. -/
  needsPlacement : Bool
  /-- Federal čl. 42 st. 1, čl. 43 st. 2: referred by the centre for social work of the place of residence. -/
  referredByCentre : Bool
  /-- KS čl. 58b st. 1: residence on the territory of the Federation (outside the canton, or there for less than the year
  of čl. 7 st. 1: for who meets čl. 7 no exception from it is needed). -/
  residesInFederation : Bool
  meetsYearInKanton : Bool
  /-- KS čl. 7 st. 2: resident in the canton on 30 April 1992 and with the status of a returnee. -/
  returneeResident1992 : Bool
  /-- KS čl. 58c: placed under a private contract (own limit, 30 %). -/
  privateContract : Bool
  /-- Places of the home, places taken, and places taken by persons under čl. 58b. -/
  capacity : Nat
  occupied : Nat
  occupiedArt58b : Nat
  /-- Federal čl. 43 st. 3: the home can provide the services the person needs. -/
  canProvideServices : Bool
  deriving Repr, DecidableEq

inductive Decision where
  | takeIn
  | refuse
  deriving Repr, DecidableEq

/-- KS čl. 7 st. 2: the returnee has the rights of the law without the year of residence, so not by way of čl. 58b. -/
def returnees : Exception Case :=
  { source := ks "čl. 7 st. 2", holds := fun s => s.returneeResident1992 = true }

/-- KS čl. 58b st. 1: 'Izuzetno od člana 7. ovog zakona, ustanova može na smještaj primiti i osobu koja ima prebivalište na
teritoriji Federacije Bosne i Hercegovine, a najviše do 3% smještajnog kapaciteta ustanove.' One more such person may be
admitted only if they then hold at most 3 % of the places. -/
def threePercent : Norm Case Decision :=
  { source := ks "čl. 58b st. 1"
    scope := fun s => s.residesInFederation = true ∧ s.meetsYearInKanton = false ∧ s.privateContract = false
    exceptions := [returnees]
    deontic := .duty fun s c => c = .takeIn → 100 * (s.occupiedArt58b + 1) ≤ 3 * s.capacity }

/-- FBiH čl. 43 st. 3, first case: 'ustanova može uskratiti prijem upućenog lica u slučaju popunjenosti kapaciteta'. -/
def full : Exception Case :=
  { source := fbih "čl. 43 st. 3", holds := fun s => s.capacity ≤ s.occupied }

/-- FBiH čl. 43 st. 3, second case: 's obzirom na svoju djelatnost, nije u mogućnosti pružiti odgovarajuće usluge'. -/
def unsuitable : Exception Case :=
  { source := fbih "čl. 43 st. 3", holds := fun s => s.canProvideServices = false }

/-- FBiH čl. 43 st. 2: 'Ustanova je dužna primiti na smještaj lice koje uputi centar za socijalni rad', for the persons of
čl. 41. Čl. 49 st. 1 leaves 'osnivanje i rad ustanova' to the canton, but admission (čl. 43) and the ban on limits by
territory (čl. 50) are laid down by the federal law itself, so nothing here yields. -/
def dutyToAdmit : Norm Case Decision :=
  { source := fbih "čl. 43 st. 2, 3; čl. 50"
    scope := fun s => s.notBarredArt7 = true ∧ s.needsPlacement = true ∧ s.referredByCentre = true
    exceptions := [full, unsuitable]
    deontic := .duty fun _ c => c = .takeIn }

/-- FBiH čl. 50: 'U obavljanju djelatnosti ustanove ne smiju uspostavljati nikakva ograničenja u pogledu teritorijalne …
pripadnosti korisnika tih ustanova'. A person who needs the placement, for whom there is room and service, may not be
refused: no reason is left but where the person belongs. -/
def noTerritorialLimit : Norm Case Decision :=
  { source := fbih "čl. 50"
    scope := fun s => s.notBarredArt7 = true ∧ s.needsPlacement = true ∧ s.referredByCentre = true ∧
      s.occupied < s.capacity ∧ s.canProvideServices = true
    deontic := .duty fun _ c => c ≠ .refuse }

def fromZenica : Case :=
  { notBarredArt7 := true, needsPlacement := true, referredByCentre := true, residesInFederation := true,
    meetsYearInKanton := false, returneeResident1992 := false, privateContract := false,
    capacity := 100, occupied := 80, occupiedArt58b := 3, canProvideServices := true }

theorem threePercent_applies : threePercent.applies fromZenica :=
  ⟨by simp [threePercent, fromZenica], by simp [threePercent, returnees, fromZenica]⟩

/-- The witness: a home in Sarajevo with 100 places, 80 taken, 3 of them by persons from other cantons. The centre for
social work of Zenica refers a resident of Zenica who needs constant care the home can give. Federal čl. 43 orders the
admission; cantonal čl. 58b forbids a fourth. -/
theorem conflict : GenuineConflict threePercent dutyToAdmit := by
  refine ⟨fromZenica, ⟨threePercent_applies, ?_, ?_⟩, unsettled_of_order_ne (by simp [threePercent, dutyToAdmit, ks, fbih]) (fun h => h) (fun h => h)⟩
  · refine ⟨by simp [dutyToAdmit, fromZenica], ?_⟩
    intro e he
    simp [dutyToAdmit] at he
    rcases he with rfl | rfl <;> simp [full, unsuitable, fromZenica]
  · rintro c ⟨h, hc⟩
    have := h hc
    simp [fromZenica] at this

/-- The same against čl. 50 alone. -/
theorem conflict_territory : GenuineConflict threePercent noTerritorialLimit := by
  refine ⟨fromZenica, ⟨threePercent_applies, ?_, ?_⟩, unsettled_of_order_ne (by simp [threePercent, noTerritorialLimit, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [noTerritorialLimit, fromZenica])
  · rintro c ⟨h, hc⟩
    cases c with
    | takeIn => have := h rfl; simp [fromZenica] at this
    | refuse => exact hc rfl

/-- Control: while the share is not used up, nothing collides. -/
theorem no_collision_below_three_percent (s : Case) (h : 100 * (s.occupiedArt58b + 1) ≤ 3 * s.capacity) :
    ¬ Collide threePercent dutyToAdmit s :=
  fun hc => hc.2.2 .takeIn ⟨fun _ => h, rfl⟩

/-- Control: if only a referral counted that the Sarajevo Centre makes within the 3 % (čl. 58b st. 2), the duty of čl. 43
would never meet a used-up share. Federal čl. 42 st. 1 gives the decision to the centre of the place of residence, so this
reading is not taken. -/
theorem no_collision_if_referral_keeps_limit (s : Case)
    (h : s.referredByCentre = true → 100 * (s.occupiedArt58b + 1) ≤ 3 * s.capacity) :
    ¬ Collide threePercent dutyToAdmit s :=
  fun hc => no_collision_below_three_percent s (h hc.2.1.1.2.2) hc

/-- Control, the reading not taken: if čl. 49 st. 1 (the canton regulates the work of homes) let the canton depart from čl. 43
and 50, the federal norm would yield to the cantonal one and the pair would be settled. -/
theorem settled_if_canton_may_depart :
    Settled threePercent { dutyToAdmit with yields := fun src => src.act = ksAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, dutyToAdmit, threePercent, ks, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, dutyToAdmit, threePercent, ks, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, dutyToAdmit, threePercent, ks, fbih])
    · exact absurd h (by simp [dutyToAdmit, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2128CrossCheck
