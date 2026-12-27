import BihLaw.Defeasible

/-!
# BIH-3884: a movable thing in the home of a couple, the partner silent: the debtor is deemed the sole owner (Brčko Zakon o izvršnom postupku čl. 138 st. 3) vs both are deemed co-owners in equal shares (čl. 138 st. 5)

Formalized and rejected in MH-2590 (`not_genuine`).

* Čl. 138 st. 3: 'Ako treća lica ne obavijeste sud o svojim pravima na pokretnoj stvari u posjedu izvršenika koja je predmet izvršenja niti dokažu svoja prava na njoj smatra se da takva prava trećih lica ne postoje i da je izvršenik vlasnik stvari koja se nalazi u njegovom posjedu.'
* Čl. 138 st. 5: 'Smatra se da su bračni ili vanbračni drugovi suvlasnici u jednakim dijelovima svih pokretnih stvari koje se zateknu u njihovoj kući, stanu, poslovnoj prostoriji ili drugoj nepokretnosti.'
* Čl. 23 st. 1: the law on civil procedure applies 'na odgovarajući način', unless this or another law provides otherwise.
* Brčko Zakon o parničnom postupku čl. 248 st. 3: 'Činjenice čije postojanje zakon pretpostavlja ne treba dokazivati, ali se može dokazivati da te činjenice ne postoje, ako zakonom nije šta drugo propisano.'

**Why nothing collides.** St. 3 speaks only where the third person's right was neither notified nor proved. St. 5 presumes the partner's half, and what the law presumes needs no proof. So for things found in the couple's home the condition 'niti dokažu svoja
prava' is not met, and st. 3 leaves the half alone. If the presumption is disproved, st. 5 falls away and st. 3 is free to apply (`sole_owner_once_rebutted`). St. 3 keeps every other third person and every thing found elsewhere (`st3_keeps_a_use`).

**This is an inference, not a clause**: neither paragraph names the other. The reading not taken: st. 3 demands proof or notice from the partner as from anyone. Then the two collide and nothing orders them, because their conditions cross (`conflict_if_partner_must_prove`).
On that reading st. 5 would help only a partner who had come forward; but it speaks of all things found in the home, in the article that tells the bailiff what may be seized.

**St. 4** (things in the debtor's flat or premises are deemed the debtor's) is a third presumption; st. 5 is its narrower case, a couple's home, and is left out of the model.
The FBiH twin is BIH-3883, decided alike.
-/

namespace BihLaw.Findings.Bih3884

/-- A right that somebody other than the debtor may have in a movable thing. -/
structure Claim where
  /-- the thing is in the debtor's possession and is the object of enforcement -/
  heldAndSeized : Bool
  /-- the other person is the debtor's spouse or unmarried partner, and the thing was found in their house, flat, business premises or other immovable -/
  coupleHome : Bool
  /-- the other person has told the court of the right -/
  notified : Bool
  /-- the other person has proved the right -/
  proved : Bool
  /-- it has been proved that the two are not co-owners in equal shares -/
  disproved : Bool
  deriving Repr

/-- Whose the thing is taken to be. -/
inductive Holding where
  | debtorAlone
  | equalShares
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

def cp : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article := "čl. 248 st. 3" }

/-- Civil procedure čl. 248 st. 3, first half, through čl. 23 st. 1: the right that čl. 138 st. 5 presumes needs no proof, as long as the presumption stands. -/
def presumedRight : Exception Claim :=
  { source := cp
    holds := fun s => s.coupleHome = true ∧ s.disproved = false }

/-- Čl. 138 st. 3 (quoted above). Conditions: in the debtor's possession, object of enforcement; right not notified and not proved. -/
def soleOwner : Norm Claim Holding :=
  { source := law "čl. 138 st. 3"
    scope := fun s => s.heldAndSeized = true ∧ s.notified = false ∧ s.proved = false
    exceptions := [presumedRight]
    deontic := .duty fun _ c => c = .debtorAlone }

/-- Čl. 138 st. 5 (quoted above). Exception: the contrary was proved (civil procedure čl. 248 st. 3, second half). -/
def coOwners : Norm Claim Holding :=
  { source := law "čl. 138 st. 5"
    scope := fun s => s.coupleHome = true
    exceptions := [{ source := cp, holds := fun s => s.disproved = true }]
    deontic := .duty fun _ c => c = .equalShares }

/-- Wherever st. 5 governs, st. 3 does not. -/
theorem no_collision (s : Claim) : ¬ Collide soleOwner coOwners s := by
  intro ⟨ha, hb, _⟩
  have h1 := ha.2 _ (List.mem_singleton.2 rfl)
  have h2 := hb.2 _ (List.mem_singleton.2 rfl)
  exact h1 ⟨hb.1, by simpa using h2⟩

theorem not_genuine : ¬ GenuineConflict soleOwner coOwners :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Controls -/

/-- A silent stranger's right is still deemed not to exist. -/
theorem st3_keeps_a_use : soleOwner.applies ⟨true, false, false, false, false⟩ := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [soleOwner, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- Once the presumption is disproved, st. 3 governs the partner too. -/
theorem sole_owner_once_rebutted : soleOwner.applies ⟨true, true, false, false, true⟩ := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [soleOwner, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.2

/-- The reading not taken: st. 3 without regard to the presumption. -/
def soleOwnerLiteral : Norm Claim Holding := { soleOwner with exceptions := [] }

/-- A television set in the couple's flat, in the debtor's possession; the partner has said nothing. -/
def witness : Claim := ⟨true, true, false, false, false⟩

theorem conflict_if_partner_must_prove : GenuineConflict soleOwnerLiteral coOwners := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨rfl, fun e he => ?_⟩, ?_⟩, ?_⟩
  · simp only [coOwners, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro c ⟨h1, h2⟩
    exact Holding.noConfusion (h1.symm.trans h2)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, false, false, false⟩) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨false, true, false, false, false⟩) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3884
