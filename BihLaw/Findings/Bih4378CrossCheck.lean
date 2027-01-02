import BihLaw.Defeasible

/-!
# BIH-4378, cross-check (MH-3981)

Second formalization, written without reading `BihLaw.Findings.Bih4378` or the finding's explanation (`docs/method/cross-check.md`).

* Canton čl. 178 st. 1: "Ako se i pored kriterija regulisanih članom 173. ovoga zakona bude ostvarivalo pravo, centar ima pravo na cjelokupnu
  korisnikovu imovinu nakon smrti korisnika koji nema nasljednika, …"
* Canton čl. 178 st. 2: "Udjel imovine koja pripada centru ravan je visini sredstava uloženih za izdržavanje umrloga korisnika i centar ga može
  izdati pod zakup, prodati ili na drugi način staviti u promet uz prethodno danu saglasnost resornoga ministarstva."
* Federation čl. 7: "Smrću ostavitelja koji nema nasljednika ostavinu stiče općina, odnosno grad određen ovim zakonom koji time dobivaju jednak
  položaj kao da su nasljednici ostaviteljevi, …" Čl. 21 st. 1 (immovables) and 2 (movables): they "prelaze na općinu, odnosno grad".
  Čl. 160 st. 2: "ostavina prešla u vlasništvo općine, odnosno grada".

**Readings.**
* St. 2 caps what st. 1 gives: the centre's part is worth what was spent on the beneficiary. The witness cost more than the estate is worth, so
  the whole estate is claimed with the cap or without it (`conflict_without_cap`).
* St. 1 and 2 are read as giving the property itself: it "pripada" to the centre, which may lease and sell it. The other reading is a claim
  against whoever takes the estate; the municipality, in the position of an heir, answers for debts up to the value of what it took (čl. 172
  st. 1), and nothing collides (`no_collision_if_claim`). For that reading: st. 2 ties the part to the money spent, čl. 177 speaks of "povrat
  sredstava", and čl. 173 st. 4 has the centre inherit only by contract and "u skladu s važećim Zakonom o nasljeđivanju".
* The centre is a legal person of its own (canton čl. 4), so what it owns is not the municipality's.

**Priority.** Two legal orders, and no clause by which either yields. Čl. 275 st. 2 of the federal law keeps special rules on inheritance only
where they are not contrary to it.
-/

namespace BihLaw.Findings.Bih4378CrossCheck

open BihLaw

/-- A person who died with residence and property in Srednjobosanski kanton. Values in KM. -/
structure Deceased where
  /-- held a right of the cantonal law although the property criteria of čl. 173 stood against it -/
  hadRightDespiteCriteria : Bool
  /-- no heir by law, testament or contract -/
  noHeirs : Bool
  /-- what is left at death; property that passed by a contract on lifelong maintenance is not in it -/
  estate : Nat
  /-- spent on the person's maintenance -/
  spent : Nat

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 80/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 178 st. 1, first case, with st. 2: all of the estate, up to what was spent.  Conduct: the value of the
part of the estate that the centre owns; the rest is the municipality's. -/
def centreTakes : Norm Deceased Nat :=
  { source := cantonLaw "čl. 178 st. 1 i 2"
    scope := fun s => s.hadRightDespiteCriteria = true ∧ s.noHeirs = true
    deontic := .duty fun s c => c = min s.estate s.spent }

/-- Čl. 7 with čl. 21: the estate of a person without heirs is the municipality's, all of it. -/
def municipalityTakes : Norm Deceased Nat :=
  { source := federalLaw "čl. 7, čl. 21 st. 1 i 2"
    scope := fun s => s.noHeirs = true
    deontic := .duty fun _ c => c = 0 }

/-- A woman placed in an institution for years although she owned a house (60,000 KM); 80,000 KM were spent on her, and she left no heir. -/
def witness : Deceased := { hadRightDespiteCriteria := true, noHeirs := true, estate := 60000, spent := 80000 }

/-- The collision does not depend on the figures: it is there wherever something was left and something was spent. -/
theorem collide_of (s : Deceased) (hr : s.hadRightDespiteCriteria = true) (hn : s.noHeirs = true) (he : 0 < s.estate) (hs : 0 < s.spent) :
    Collide centreTakes municipalityTakes s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hn⟩, Norm.applies_of_no_exceptions rfl hn, fun c h => by
    have h1 : c = min s.estate s.spent := h.1
    have h2 : c = 0 := h.2
    omega⟩

/-- The house of the witness belongs to the centre by the cantonal law and to the municipality by the federal law. -/
theorem conflict : GenuineConflict centreTakes municipalityTakes :=
  ⟨witness, collide_of witness rfl rfl (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- St. 1 taken alone: the whole estate, whatever was spent. -/
def centreTakesAll : Norm Deceased Nat := { centreTakes with deontic := .duty fun s c => c = s.estate }

theorem conflict_without_cap : GenuineConflict centreTakesAll municipalityTakes :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, fun c h => by
      have h1 : c = 60000 := h.1
      have h2 : c = 0 := h.2
      omega⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The estate passes to the municipality, and the centre may have a claim against it. -/
structure Outcome where
  centreOwns : Nat
  centreIsOwed : Nat

/-- If čl. 178 gives the centre a claim and not the property, the municipality takes the estate with that debt: both laws are kept. -/
theorem no_collision_if_claim (s : Deceased) :
    ¬ Collide
      ({ source := cantonLaw "čl. 178", scope := centreTakes.scope, deontic := .duty fun s o => o.centreIsOwed = min s.estate s.spent } :
        Norm Deceased Outcome)
      { source := federalLaw "čl. 7, 21, 172 st. 1", scope := municipalityTakes.scope, deontic := .duty fun _ o => o.centreOwns = 0 } s :=
  fun h => h.2.2 ⟨0, min s.estate s.spent⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4378CrossCheck
