import BihLaw.Defeasible

/-!
# BIH-4368, cross-check (MH-3963)

A second formalization, written from the claim and the articles alone.

The cantonal law lets a recipient of the permanent allowance use no other form of social protection under it, apart from
care. The federal law opens the services of social work to everyone, whatever form of social protection they use.
-/

namespace BihLaw.Findings.Bih4368CrossCheck

open BihLaw

def sbkAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
def sbkGazette : String :=
  "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := sbkAct, gazette := sbkGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

structure Case where
  /-- FBiH čl. 7 st. 4: who is no citizen of BiH has no right. -/
  citizenOfBiH : Bool
  /-- FBiH čl. 7 st. 1, SBK čl. 8: a final conviction for an offence against the constitutional order, humanity or
  international law. -/
  convicted : Bool
  /-- FBiH čl. 7 st. 2: 'isto pravo koristi ili može koristiti prema drugim propisima'. -/
  sameRightElsewhere : Bool
  /-- FBiH čl. 22 st. 2, SBK čl. 165: residence in a municipality of the canton. -/
  residesInCanton : Bool
  /-- FBiH čl. 46 st. 1: needs the services 'radi zaštite njihovih prava i interesa i sprečavanja pojava i ublažavanja
  posljedica socijalnih problema' (SBK čl. 56 st. 1 alike). -/
  needsServices : Bool
  /-- SBK čl. 26 st. 3: 'Korisnik stalne novčane pomoći'. -/
  receivesPermanentAllowance : Bool
  /-- SBK čl. 26 st. 3: 'ako živi sam'. -/
  livesAlone : Bool
  /-- SBK čl. 26 st. 3: 'nema primanja ni prema jednom drugom osnovu'. -/
  hasOtherReceipts : Bool
  deriving Repr, DecidableEq

/-- What the person uses beside the allowance, by the list of SBK čl. 23. -/
inductive Use where
  | nothing
  /-- čl. 23 items 6 and 7, čl. 56, 57. -/
  | socialWorkServices
  /-- The allowance for care (čl. 34) or home care (čl. 52). -/
  | care
  /-- Other material aid, training, placement: the other items of čl. 23. -/
  | otherItem
  deriving Repr, DecidableEq

/-- FBiH čl. 46 st. 1: 'Pravo na usluge socijalnog i drugog rada mogu osvariti pojedinci, porodice i društvene grupe,
neovisno od materijalnih mogućnosti i korištenja nekog od oblika socijalne zaštite, radi zaštite njihovih prava i interesa i
sprečavanja pojava i ublažavanja posljedica socijalnih problema.' With the bars of čl. 7. -/
def openServices : Norm Case Use :=
  { source := fbih "čl. 46 st. 1"
    scope := fun s =>
      s.citizenOfBiH = true ∧ s.convicted = false ∧ s.sameRightElsewhere = false ∧ s.residesInCanton = true ∧
      s.needsServices = true
    deontic := .permission fun _ c => c = .socialWorkServices }

/-- SBK čl. 26 st. 3, for a given reading of 'oblik socijalne zaštite' (`isForm`): 'Korisnik stalne novčane pomoći ne može
biti i korisnik nekog drugog oblika socijalne zaštite prema ovom zakonu, osim prava na tuđu njegu i pomoć ili kućnu njegu i
pomoć u kući ako živi sam i nema primanja ni prema jednom drugom osnovu.' -/
def barWith (isForm : Use → Prop) : Norm Case Use :=
  { source := sbk "čl. 26 st. 3; čl. 23 tač. 6"
    scope := fun s => s.residesInCanton = true ∧ s.receivesPermanentAllowance = true
    deontic := .duty fun s c =>
      isForm c → c = .care ∧ s.livesAlone = true ∧ s.hasOtherReceipts = false }

/-- The reading of the claim: every item of čl. 23 is a form of social protection, the services (item 6) among them. For it:
the exception of čl. 26 st. 3 names care, which stands in the same list, and not the services; čl. 173 st. 2 knows forms for
which income is not asked. Against it: čl. 60 st. 1 sets 'odgovarajuće oblike socijalne zaštite' beside 'usluge socijalne
zaštite', čl. 167 has a decision issued 'za svaki od oblika zaštite', and čl. 56 gives the services to every 'pojedinac'
without a word on recipients of the allowance. -/
def otherFormsBar : Norm Case Use := barWith fun c => c ≠ .nothing

/-- The other reading: the services are no form whose 'korisnik' one becomes. -/
def narrowBar : Norm Case Use := barWith fun c => c = .care ∨ c = .otherItem

def recipient : Case :=
  { citizenOfBiH := true, convicted := false, sameRightElsewhere := false, residesInCanton := true, needsServices := true,
    receivesPermanentAllowance := true, livesAlone := true, hasOtherReceipts := false }

/-- The witness: a recipient of the allowance in Travnik, living alone without other receipts, needs counselling from the
centre. Federal čl. 46 opens it whatever form of social protection is used; čl. 26 st. 3, read by the list of čl. 23, closes
it, for the exception is for care only. Two legal orders, no clause by which one gives way. -/
theorem conflict : GenuineConflict openServices otherFormsBar := by
  refine ⟨recipient, ⟨?_, ?_, .socialWorkServices, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [openServices, otherFormsBar, barWith, sbk, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [openServices, recipient])
  · exact Norm.applies_of_no_exceptions rfl (by simp [otherFormsBar, barWith, recipient])
  · intro h
    have := (h (by simp)).1
    cases this

/-- Control, the other reading: if the services are no 'oblik' in čl. 26 st. 3, nothing collides. The whole finding rests on
this word. -/
theorem no_conflict_if_services_are_no_form : ¬ GenuineConflict openServices narrowBar := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  have hc' : c = .socialWorkServices := hc
  subst hc'
  apply hn
  intro h
  rcases h with h | h <;> cases h

/-- Control: who does not receive the allowance meets no collision. -/
theorem no_collision_without_allowance (s : Case) (h : s.receivesPermanentAllowance = false) :
    ¬ Collide openServices otherFormsBar s := by
  rintro ⟨_, hb, _⟩
  have := hb.1.2
  simp [h] at this

end BihLaw.Findings.Bih4368CrossCheck
