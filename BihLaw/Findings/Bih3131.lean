import BihLaw.Defeasible

/-!
# BIH-3131: release of a citizen who has not fulfilled military obligations: allowed (Zakon o državljanstvu RS čl. 20) vs excluded (Zakon o državljanstvu BiH čl. 21 tač. e)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 20: 'Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz
  odgovarajuće priložene dokumente kojima dokazuje: ' a) age; b) contributions, taxes and other legal obligations 'prema fizičkim i pravnim licima za koje postoji
  izvršna isprava'; v) social insurance and employment; g) marriage and parenthood; d) no criminal bar; đ) another citizenship. Nothing on military obligations.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: ' a) to d) age, no criminal bar, dues, another citizenship, and 'e) da je ispunio
  svoje vojne obaveze.'

**What the result rests on.** The state law does not say what 'vojne obaveze' are; the laws on defence and on service in the Armed Forces are not in `corpus/`. So the condition is an
open term, and the theorem says: **if** the applicant is found not to have fulfilled them, the laws collide. If no citizen has such an obligation today the case does not arise
(`apart_if_fulfilled`). Texts in force still reckon with one: the treaty on dual citizenship with SR Yugoslavia, now Serbia (Međunarodni ugovori 4/03) čl. 7, by which a dual citizen
'vojnu obavezu … izvršava u onoj državi ugovornici u kojoj ima prebivalište', and those named in the twin BIH-2327.

**The missing condition is not read in.** Tač. b speaks of debts to persons for which there is an enforceable instrument. The RS law, unlike the FBiH law, does not even say that it
follows the state law; čl. 33 st. 2 only has a decision not in accord with it sent back. Read in, nothing would collide (`apart_if_read_in`).

**One release.** The ruling of the RS ministry ends both citizenships (RS law čl. 2 st. 2, state law čl. 27), and the state conditions bind the entity that decides (state law čl. 26,
31 st. 2, 32 st. 2). 'Može biti odobren' to one who meets the conditions excludes one who does not.

**No statelessness.** RS law čl. 18 and state law čl. 17 bar the end of citizenship if the person is left with none. Both norms carry it; the witness already has another citizenship
(one with only a guarantee is BIH-3111).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih3131

open BihLaw

/-- A citizen of Republika Srpska who asks for release. -/
structure Applicant where
  /-- lives in the territory of Republika Srpska, so also in BiH -/
  livesInRs : Bool
  adult : Bool
  /-- the criminal condition of both laws is met (the difference is BIH-3130) -/
  noCriminalBar : Bool
  /-- the dues and obligations of both laws are settled (the difference is BIH-3129) -/
  obligationsSettled : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- State law čl. 21 tač. e. -/
def militaryObligations : OpenTerm Applicant :=
  { term := "da je ispunio svoje vojne obaveze"
    source := stateLaw "čl. 21 tač. e"
    decidedBy := "the entity authority deciding on the release and the Ministry of Civil Affairs reviewing it, under the legislation on defence"
    why := "the law does not say which obligations are meant or who has them; the law on defence is not in the corpus" }

/-- The conditions both laws share. -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.noCriminalBar = true ∧ a.obligationsSettled = true ∧ (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- RS law čl. 18: 'Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju utvrđenom članom 26. tačka a) ovog zakona.' -/
def noStatelessness : Exception Applicant := { source := rsLaw "čl. 18", holds := fun a => a.holdsForeign = false }

theorem not_stateless {a : Applicant} (h : a.holdsForeign = true) : ∀ e ∈ [noStatelessness], ¬ e.holds a := by
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans hh)
  | tail _ h' => cases h'

/-- RS law čl. 20 (quoted above). Conditions encoded: lives in Republika Srpska; tač. a to đ. Exception: čl. 18. -/
def rs : Norm Applicant Bool :=
  { source := rsLaw "čl. 20"
    scope := fun a => a.livesInRs = true ∧ Common a
    exceptions := [noStatelessness]
    deontic := .permission fun _ granted => granted = true }

/-- State law čl. 21 with čl. 17 (quoted above). Scope: the applicant lives in Republika Srpska (part of BiH). Compliant: release is granted only when tač. a to e hold and nobody is left
stateless. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. e"
    scope := fun a => a.livesInRs = true
    deontic := .duty fun a granted => granted = true → Common a ∧ militaryObligations.Holds a ∧ a.holdsForeign = true }

/-- Lives in Doboj, has acquired Serbian citizenship and meets the conditions both laws share. -/
def doboj : Applicant := ⟨true, true, true, true, true, false⟩

/-- Witness: `doboj`, a man found not to have fulfilled his military obligations. The RS law lets his release be granted; the state law excludes it. -/
theorem conflict (h : ¬ militaryObligations.Holds doboj) : GenuineConflict rs state :=
  ⟨doboj, ⟨⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, not_stateless rfl⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun hs => h (hs rfl).2.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem holds_foreign {a : Applicant} (h : rs.applies a) : a.holdsForeign = true := by
  cases hf : a.holdsForeign with
  | true => rfl
  | false => exact absurd hf (h.2 _ (List.Mem.head _))

/-- Control: where they are fulfilled, or there are none, nothing collides. -/
theorem apart_if_fulfilled (a : Applicant) (h : militaryObligations.Holds a) : ¬ Collide rs state a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨hr.1.2, h, holds_foreign hr⟩

/-- The RS law with the condition read in (**not** taken). -/
def rsReadIn : Norm Applicant Bool :=
  { rs with scope := fun a => a.livesInRs = true ∧ Common a ∧ militaryObligations.Holds a }

theorem apart_if_read_in (a : Applicant) : ¬ Collide rsReadIn state a :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => ⟨hr.1.2.1, hr.1.2.2, holds_foreign ⟨⟨hr.1.1, hr.1.2.1⟩, hr.2⟩⟩

end BihLaw.Findings.Bih3131
