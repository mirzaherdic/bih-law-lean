import BihLaw.Defeasible

/-!
# BIH-3132: citizen of Republika Srpska living in the Federation or the Brčko Distrikt who has acquired a foreign citizenship: release only for residents of Republika Srpska (Zakon o državljanstvu RS čl. 20) vs for anyone living in BiH (Zakon o državljanstvu BiH čl. 21)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 20: 'Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz
  odgovarajuće priložene dokumente kojima dokazuje: ' a) to đ) age, dues, obligations, no criminal bar, another citizenship.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: ' the same (differences: BIH-3128 to 3130) and e) military obligations.

**The RS law refuses, it is not silent.** Release is one of the four ways citizenship ends (čl. 19), and čl. 20 opens it to residents of Republika Srpska; the ministry has to decide
every proper request and to give reasons where it refuses a release (čl. 32 st. 1). Čl. 31 st. 2, on where the request is filed, names the municipal bodies of the ministry and, for
those abroad, the missions of BiH; it knows no applicant from the Federation or Brčko. Read as silent on other residents, nothing collides (`apart_if_silent`), and the state law alone
would govern them. The RS law has no rulebook on release (86/14 covers evidence for acquiring and the records only), so this rests on the law itself.

**No other way.** Renunciation is for those who live abroad (RS law čl. 23 st. 1, state law čl. 19 st. 1). The release has to come from the entity (state law čl. 31 st. 2). The Federation
releases only its own citizens who live there (FBiH law 34/16 čl. 20). A citizen of Republika Srpska living there may first take its citizenship, but is then no longer the applicant of
this situation; for one living in Brčko that way does not lead to a release either. The law of the Brčko Distrikt on entity citizenship gives no power to release (BIH-2328).

**'Može biti odobren'** gives no right to release; the clash is between what the state law lets the entity's authority grant and what the RS law forbids it to grant. The reading by which
an entity law may add conditions is stated in BIH-3129 (`apart_if_minimum` there and here); it is not taken.

**No statelessness.** State law čl. 17 is carried as an exception; the witness already has another citizenship.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih3132

open BihLaw

inductive Residence where
  | republikaSrpska
  | federation
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A citizen of Republika Srpska who asks for release. -/
structure Applicant where
  lives : Residence
  adult : Bool
  /-- the criminal condition of both laws is met -/
  noCriminalBar : Bool
  /-- the dues and obligations of both laws are settled -/
  obligationsSettled : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  /-- state law čl. 21 tač. e -/
  militaryObligationsFulfilled : Bool
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The conditions both laws share. -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.noCriminalBar = true ∧ a.obligationsSettled = true ∧ (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- State law čl. 21 (quoted above). Conditions encoded: lives in BiH; tač. a to e. Exception: čl. 17. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21"
    scope := fun a => a.lives ≠ .abroad ∧ Common a ∧ a.militaryObligationsFulfilled = true
    exceptions := [{ source := stateLaw "čl. 17", holds := fun a => a.holdsForeign = false }]
    deontic := .permission fun _ granted => granted = true }

/-- RS law čl. 20 (quoted above). Scope: every request for release by a citizen of Republika Srpska. Compliant: granted only to one who lives there and meets tač. a to đ. -/
def rs : Norm Applicant Bool :=
  { source := rsLaw "čl. 20"
    scope := fun _ => True
    deontic := .duty fun a granted => granted = true → a.lives = .republikaSrpska ∧ Common a }

def applicant (r : Residence) : Applicant := ⟨r, true, true, true, true, false, true⟩

theorem collide {r : Residence} (h₁ : r ≠ .abroad) (h₂ : r ≠ .republikaSrpska) : Collide state rs (applicant r) :=
  ⟨⟨⟨h₁, ⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩, fun e he hh => by
      cases he with
      | head => exact Bool.noConfusion hh
      | tail _ h' => cases h'⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, fun h => h₂ (h rfl).1⟩

/-- Witness: a woman living in Brčko, a citizen of Republika Srpska who has acquired Serbian citizenship and meets every condition of the state law. That law lets her release be granted;
the RS law has the request refused because she does not live in Republika Srpska. -/
theorem conflict : GenuineConflict state rs :=
  ⟨applicant .brcko, collide (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for one who lives in the Federation. -/
theorem conflict_federation : GenuineConflictAt state rs (applicant .federation) :=
  ⟨collide (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a resident of Republika Srpska the two agree on this point. -/
theorem apart_for_republika_srpska (a : Applicant) (h : a.lives = .republikaSrpska) : ¬ Collide state rs a :=
  fun ⟨hs, _, _, _, hn⟩ => hn fun _ => ⟨h, hs.1.2.1⟩

/-- The RS law read as speaking of residents of Republika Srpska only (**not** taken). -/
def rsSilent : Norm Applicant Bool :=
  { rs with scope := fun a => a.lives = .republikaSrpska }

theorem apart_if_silent (a : Applicant) : ¬ Collide state rsSilent a :=
  fun ⟨hs, hr, _, _, hn⟩ => hn fun _ => ⟨hr.1, hs.1.2.1⟩

/-- The state list read as the least that must be met (**not** taken): a limit on granting, and no permission. -/
def stateMinimum : Norm Applicant Bool :=
  { source := stateLaw "čl. 21"
    scope := fun a => a.lives ≠ .abroad
    deontic := .duty fun a granted => granted = true → Common a ∧ a.militaryObligationsFulfilled = true ∧ a.holdsForeign = true }

theorem apart_if_minimum (a : Applicant) : ¬ Collide stateMinimum rs a :=
  fun ⟨_, _, hc⟩ => hc false ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih3132
