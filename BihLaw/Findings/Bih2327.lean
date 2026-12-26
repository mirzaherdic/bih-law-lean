import BihLaw.Defeasible

/-!
# BIH-2327: release of a citizen who has not fulfilled military obligations: allowed (FBiH Zakon o državljanstvu čl. 20) vs excluded (Zakon o državljanstvu BiH čl. 21 tač. e)

Formalized in MH-1758. Federal law 34/16; state law in the official consolidated text 22/16.

* Federal law čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust iz državljanstva Federacije na osnovu zahtjeva za otpust i koji ispunjava
  sljedeće uvjete:' a) 18 years; b) no criminal proceedings, or the sentence served; c) contributions, taxes and other dues paid; d) another citizenship acquired or
  guaranteed. Nothing on military obligations; nor does rulebook 85/16 čl. 35 ask for evidence of them.
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove:' the same
  four, and 'e) da je ispunio svoje vojne obaveze.'

**One release.** The federal ruling ends both citizenships (federal law čl. 2 st. 2, state law čl. 27), and the state conditions bind the entity that decides (state law čl. 26, 31
st. 2, 32 st. 2). 'Može biti odobren' to one who meets the conditions excludes one who does not.

**What the result rests on.** The state law does not say what 'vojne obaveze' are; the law on defence and the one on service in the Armed Forces are not in `corpus/`. So the condition
is an open term, and the theorem says: **if** the applicant is found not to have fulfilled them, the laws collide. If no citizen has such an obligation today the case does not
arise (`apart_if_fulfilled`). Two texts in force still reckon with one: the treaty on dual citizenship with Croatia (Međunarodni ugovori 10/11) čl. 5 st. 2, by which they are
'sve obaveze iz područja odbrane koje se izvršavaju u skladu sa zakonodavstvom ugovornih strana', and the FBiH criminal code čl. 2 st. 4, which knows persons 'u rezervnom sastavu dok
je na službi u Oružanim snagama Bosne i Hercegovine'.

**The missing condition is not read in.** Federal law čl. 1 says that it regulates 'u skladu sa … Zakonom o državljanstvu Bosne i Hercegovine'; that states an aim and adds no
condition to a list that names its own. Read in, nothing would collide (`apart_if_read_in`).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih2327

open BihLaw

/-- An adult citizen of the Federation who asks for release. -/
structure Applicant where
  /-- lives in the territory of the Federation, so also in BiH -/
  livesInFederation : Bool
  adult : Bool
  /-- tač. b of both laws is met -/
  noCriminalBar : Bool
  duesPaid : Bool
  /-- has or was guaranteed another citizenship -/
  foreignCitizenship : Bool
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- State law čl. 21 tač. e. -/
def militaryObligations : OpenTerm Applicant :=
  { term := "da je ispunio svoje vojne obaveze"
    source := stateLaw "čl. 21 tač. e"
    decidedBy := "the entity authority deciding on the release and the Ministry of Civil Affairs reviewing it, under the legislation on defence"
    why := "the law does not say which obligations are meant or who has them; the law on defence is not in the corpus" }

/-- Tač. a to d, the same in both laws (the difference in tač. b is BIH-2326). -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.noCriminalBar = true ∧ a.duesPaid = true ∧ a.foreignCitizenship = true

/-- Federal law čl. 20 (quoted above). Conditions encoded: lives in the Federation; tač. a to d. -/
def federal : Norm Applicant Bool :=
  { source := federalLaw "čl. 20"
    scope := fun a => a.livesInFederation = true ∧ Common a
    deontic := .permission fun _ granted => granted = true }

/-- State law čl. 21 (quoted above). Scope: the applicant lives in the Federation (part of BiH). Compliant: release is granted only when tač. a to e hold. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. e"
    scope := fun a => a.livesInFederation = true
    deontic := .duty fun a granted => granted = true → Common a ∧ militaryObligations.Holds a }

/-- Lives in Zenica, meets tač. a to d of both laws. -/
def zenica : Applicant := ⟨true, true, true, true, true⟩

/-- Witness: `zenica`, a man found not to have fulfilled his military obligations. The federal law lets his release be granted; the state law excludes it. -/
theorem conflict (h : ¬ militaryObligations.Holds zenica) : GenuineConflict federal state :=
  ⟨zenica, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun hs => h (hs rfl).2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where they are fulfilled, or there are none, nothing collides. -/
theorem apart_if_fulfilled (a : Applicant) (h : militaryObligations.Holds a) : ¬ Collide federal state a :=
  fun ⟨hf, _, _, _, hn⟩ => hn fun _ => ⟨hf.1.2, h⟩

/-- The federal law with the condition read in (**not** taken). -/
def federalReadIn : Norm Applicant Bool :=
  { federal with scope := fun a => a.livesInFederation = true ∧ Common a ∧ militaryObligations.Holds a }

theorem apart_if_read_in (a : Applicant) : ¬ Collide federalReadIn state a :=
  fun ⟨hf, _, _, _, hn⟩ => hn fun _ => hf.1.2

end BihLaw.Findings.Bih2327
