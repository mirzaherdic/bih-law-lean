import BihLaw.Defeasible

/-!
# BIH-3128: release from citizenship at 16 after emancipation: allowed (Zakon o državljanstvu RS čl. 20 tač. a) vs only from 18 (Zakon o državljanstvu BiH čl. 21 tač. a)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 20: 'Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz
  odgovarajuće priložene dokumente kojima dokazuje: a) da je napunio 18 godina života ili da je navršenjem 16 godina života stekao poslovnu sposobnost
  emancipacijom'; b) to d) dues, obligations of work and family, no criminal bar; đ) another citizenship acquired or guaranteed.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: a) da ima 18 godina'; b) to e) no criminal bar, dues, another citizenship,
  military obligations.

**Emancipation.** RS Porodični zakon (17/23, last amended 61/25) čl. 35 st. 2: a court may allow a minor over 16 to marry; čl. 94 st. 3: by such a marriage 'stiče se potpuna
poslovna sposobnost'; čl. 94 st. 4: majority comes at 18.

**The state age is an age.** It is written as a number of years, as in čl. 19 st. 1 and 22 st. 1. Read as standing for full legal capacity, nothing would collide
(`apart_if_capacity`); that reading is **not** taken: the law names no capacity. Below 18 the state law has another way, čl. 22, on the request of a released parent and not of the child.

**One release.** The ruling of the RS ministry ends both citizenships (RS law čl. 2 st. 2, state law čl. 27), and the state conditions bind the entity that decides (state law čl. 26,
31 st. 2, 32 st. 2). 'Može biti odobren' to one who meets the conditions excludes one who does not.

**No statelessness.** RS law čl. 18 and state law čl. 17 bar the end of citizenship if the person is left with none. Both norms carry it; the witness already has another citizenship
(one with only a guarantee is BIH-3111).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted on the applicant's own request.
-/

namespace BihLaw.Findings.Bih3128

open BihLaw

/-- A citizen of Republika Srpska who asks for his or her own release. -/
structure Applicant where
  /-- lives in the territory of Republika Srpska, so also in BiH -/
  livesInRs : Bool
  /-- completed years -/
  age : Nat
  /-- acquired legal capacity by emancipation -/
  emancipated : Bool
  /-- the criminal condition of both laws is met (the difference is BIH-3130) -/
  noCriminalBar : Bool
  /-- the dues and obligations of both laws are settled (the difference is BIH-3129) -/
  obligationsSettled : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  /-- state law čl. 21 tač. e (BIH-3131) -/
  militaryObligationsFulfilled : Bool
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The conditions of both laws other than age. -/
def Common (a : Applicant) : Prop :=
  a.noCriminalBar = true ∧ a.obligationsSettled = true ∧ (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- RS law čl. 18: 'Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju utvrđenom članom 26. tačka a) ovog zakona.' -/
def noStatelessness : Exception Applicant := { source := rsLaw "čl. 18", holds := fun a => a.holdsForeign = false }

theorem not_stateless {a : Applicant} (h : a.holdsForeign = true) : ∀ e ∈ [noStatelessness], ¬ e.holds a := by
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans hh)
  | tail _ h' => cases h'

/-- RS law čl. 20 (quoted above). Conditions encoded: lives in Republika Srpska; tač. a, 18 years, or 16 and emancipated; tač. b to đ. Exception: čl. 18. -/
def rs : Norm Applicant Bool :=
  { source := rsLaw "čl. 20 tač. a"
    scope := fun a => a.livesInRs = true ∧ (18 ≤ a.age ∨ (16 ≤ a.age ∧ a.emancipated = true)) ∧ Common a
    exceptions := [noStatelessness]
    deontic := .permission fun _ granted => granted = true }

/-- State law čl. 21 with čl. 17 (quoted above), `ageMet` for tač. a. Scope: the applicant lives in Republika Srpska (part of BiH). Compliant: release is granted only when tač. a to e
hold and nobody is left stateless. -/
def stateWith (ageMet : Applicant → Prop) : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. a"
    scope := fun a => a.livesInRs = true
    deontic := .duty fun a granted => granted = true →
      ageMet a ∧ Common a ∧ a.militaryObligationsFulfilled = true ∧ a.holdsForeign = true }

/-- As written: 18 years. -/
def state : Norm Applicant Bool := stateWith fun a => 18 ≤ a.age

/-- Lives in Bijeljina, 17, emancipated by marriage, has acquired Serbian citizenship and meets every other condition. -/
def bijeljina : Applicant := ⟨true, 17, true, true, true, true, false, true⟩

/-- Witness: `bijeljina`. The RS law lets her release be granted; the state law excludes it until she is 18. -/
theorem conflict : GenuineConflict rs state :=
  ⟨bijeljina, ⟨⟨⟨rfl, Or.inr ⟨by decide, rfl⟩, rfl, rfl, Or.inl rfl⟩, not_stateless rfl⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl,
    fun h => absurd (h rfl).1 (by decide)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: from 18 on the two agree, the military obligations (BIH-3131) aside. -/
theorem apart_from_18 (a : Applicant) (h : 18 ≤ a.age) (hm : a.militaryObligationsFulfilled = true) : ¬ Collide rs state a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨h, hr.1.2.2, hm, by
    cases hf : a.holdsForeign with
    | true => rfl
    | false => exact absurd hf (hr.2 _ (List.Mem.head _))⟩

/-- The state age read as full legal capacity (**not** taken). -/
theorem apart_if_capacity (a : Applicant) (hm : a.militaryObligationsFulfilled = true) :
    ¬ Collide rs (stateWith fun a => 18 ≤ a.age ∨ a.emancipated = true) a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨hr.1.2.1.imp id And.right, hr.1.2.2, hm, by
    cases hf : a.holdsForeign with
    | true => rfl
    | false => exact absurd hf (hr.2 _ (List.Mem.head _))⟩

end BihLaw.Findings.Bih3128
