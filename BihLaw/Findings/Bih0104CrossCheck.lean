import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0104, cross-check (MH-337)

Second formalization, written without reading `BihLaw.Findings.Bih0104` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/odluka-o-sistemu-internog-upravljanja-u-banci/` (39/21 with 35/25 applied by the
project; čl. 1, 2 and 39 are not amended) and `corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26).

**The texts.**

* Odluka o sistemu internog upravljanja u banci (Službene novine Federacije BiH 39/21, 35/25) čl. 39
  st. (2): "Lica koja obavlјaju poslove kontrolnih funkcija ne mogu biti lica u posebnom odnosu sa
  bankom, niti lica kod kojih postoji sukob interesa, kako bi se u obavlјanju njihovih poslova
  osigurala nezavisnost i objektivnost."
* čl. 39 st. (3): "Banka je obavezna imenovati lica odgovorna za rad kontrolnih funkcija, odnosno
  rukovodioce. Rukovodioca organizacione jedinice kontrolne funkcije imenuje i razrješava nadzorni
  odbor, …"
* čl. 2 st. (1) tač. mm): "Nosioci ključnih funkcija su lica koja nisu članovi organa banke, ali imaju
  značajan utjecaj na poslovanje banke i uključuju rukovodioce kontrolnih funkcija, …"; tač. a):
  "Organi banke u smislu ove odluke su „nadzorni odbor“ i „uprava banke“."
* čl. 2 st. (2): "Pojmovi koji se koriste u ovoj odluci, a nisu definirani u istoj, imaju značenje
  kao u Zakonu o bankama (u daljem tekstu: Zakon) …"
* Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26) čl. 2 tač. v): "Lica u
  posebnom odnosu sa bankom su: … 5) član nadzornog odbora, član uprave banke, nosilac klјučnih
  funkcija banke, prokurista banke i članovi uže porodice tih lica, …"; tač. aa): "Nosioci ključnih
  funkcija su lica koja obavljaju one funkcije u banci koje omogućavaju značajan uticaj na poslovanje
  banke, a koji nisu ni članovi uprave ni nadzornog odbora."
* Odluka čl. 1 st. (2): "Ova odluka primjenjuje se na banke sa sjedištem u Federaciji Bosne i
  Hercegovine … koje imaju dozvolu za rad Agencije za bankarstvo Federacije Bosne i Hercegovine".

**The collision.** Every bank the Odluka binds must appoint a head of each control function (st. 3).
Whoever it appoints performs the work of that control function (the head is the person "odgovorno
za rad" of the function; st. 5 and 8 describe the head's own control work), and is a person in a
special relationship with the bank: if not a member of the management or supervisory board, a key
function holder (Odluka tač. mm names the heads of control functions; that also meets the Law's
tač. aa, a function with significant influence held by a non-member of the boards), and so a person
under ZoB čl. 2 tač. v podtač. 5; if a member of either board, a person under podtač. 5 as such. So
st. 2 forbids every appointment st. 3 requires (`conflict`).

**Readings.**

* *"lica u posebnom odnosu sa bankom" in st. 2.* The Odluka does not define it; by its čl. 2 st. 2 it
  has the Law's meaning, čl. 2 tač. v. Podtač. 5 names "nosilac klјučnih funkcija banke", a term the
  Law defines in tač. aa; the Odluka's own definition (tač. mm) says the heads of control functions
  are such holders and have "značajan utjecaj na poslovanje banke", the Law's criterion. Both
  definitions are read as putting the head in podtač. 5 (`headSpecial`). Whether a head's influence is
  "značajan" is not left open: the Agency's decision itself determines it for heads.
* *Board members as heads.* Not excluded by the texts read; they are in podtač. 5 directly
  (`headIsBoardMember`), so the conflict does not depend on it.
* *Other staff.* St. 2 binds all "lica koja obavlјaju poslove kontrolnih funkcija"; whether other staff
  are in a special relationship is a field of the conduct (`otherStaffSpecial`), which the witness
  needs no assumption about: no conduct complies with both.
* *No reconciling rule.* Both paragraphs are of one article of one decision, with the same scope (the
  banks of čl. 1 st. 2) and no clause on priority: `unsettled_within_act`. The Law is only the source
  of a definition here, not a colliding norm.
-/

namespace BihLaw.Findings.Bih0104CrossCheck

open BihLaw

/-- A bank. -/
structure Situation where
  /-- seat in the Federation of BiH -/
  seatInFBiH : Bool
  /-- licence of the Banking Agency of the FBiH -/
  agencyLicence : Bool
  deriving Repr, DecidableEq

/-- How the bank staffs a control function. -/
structure Conduct where
  /-- it appoints a person responsible for the work of the control function (its head) -/
  headAppointed : Bool
  /-- the head is a member of the management or supervisory board -/
  headIsBoardMember : Bool
  /-- some other person performing work of the control function is in a special relationship with
  the bank -/
  otherStaffSpecial : Bool
  deriving Repr, DecidableEq

/-- Odluka čl. 2 st. 1 tač. mm (and ZoB čl. 2 tač. aa): an appointed head who is not a member of a
bank organ is a key function holder. -/
def headIsKeyFunctionHolder (c : Conduct) : Prop :=
  c.headAppointed = true ∧ c.headIsBoardMember = false

/-- ZoB čl. 2 tač. v podtač. 5: "član nadzornog odbora, član uprave banke, nosilac klјučnih funkcija
banke": the appointed head is a person in a special relationship with the bank. -/
def headSpecial (c : Conduct) : Prop :=
  headIsKeyFunctionHolder c ∨ (c.headAppointed = true ∧ c.headIsBoardMember = true)

/-- Some person performing the work of the control function (the head, or other staff) is in a
special relationship with the bank. -/
def controlStaffSpecial (c : Conduct) : Prop :=
  headSpecial c ∨ c.otherStaffSpecial = true

theorem headSpecial_of_appointed {c : Conduct} (h : c.headAppointed = true) : headSpecial c := by
  cases hb : c.headIsBoardMember
  · exact Or.inl ⟨h, hb⟩
  · exact Or.inr ⟨h, hb⟩

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o sistemu internog upravljanja u banci",
    gazette := "Službene novine Federacije BiH 39/21, 35/25", article }

/-- In force on the eighth day after publication in 39/21 (19 May 2021), čl. 90. -/
def enactedOdluka : Nat := 20210527

/-- čl. 1 st. 2: the banks the Odluka binds. -/
def bound (s : Situation) : Prop := s.seatInFBiH = true ∧ s.agencyLicence = true

/-- čl. 39 st. 2 (with čl. 1 st. 2, čl. 2 st. 2 and ZoB čl. 2 tač. v podtač. 5): "Lica koja obavlјaju
poslove kontrolnih funkcija ne mogu biti lica u posebnom odnosu sa bankom". -/
def noSpecialRelationship : Norm Situation Conduct :=
  { source := odluka "čl. 39 st. 2", enacted := enactedOdluka, scope := bound,
    deontic := .duty fun _ c => ¬ controlStaffSpecial c }

/-- čl. 39 st. 3 (with čl. 1 st. 2): "Banka je obavezna imenovati lica odgovorna za rad kontrolnih
funkcija, odnosno rukovodioce." -/
def appointHeads : Norm Situation Conduct :=
  { source := odluka "čl. 39 st. 3", enacted := enactedOdluka, scope := bound,
    deontic := .duty fun _ c => c.headAppointed = true }

/-- A bank with its seat in the FBiH and the Agency's licence. -/
def witness : Situation := { seatInFBiH := true, agencyLicence := true }

theorem unsettled :
    ¬ Settled noSpecialRelationship appointHeads ∧ ¬ Settled appointHeads noSpecialRelationship :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Any bank the Odluka binds must appoint a head of each control function (st. 3); whoever it
appoints performs that function's work and is a person in a special relationship with the bank (a key
function holder, or a board member: ZoB čl. 2 tač. v podtač. 5), which st. 2 forbids. No staffing
complies with both. -/
theorem conflict : GenuineConflict noSpecialRelationship appointHeads := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨hno, happ⟩
  exact hno (Or.inl (headSpecial_of_appointed happ))

/-- The same as two `Duty`s of `BihLaw.Core`. -/
theorem dutyConflict :
    DutyConflict
      { source := odluka "čl. 39 st. 2", applies := bound,
        compliant := fun (_ : Situation) c => ¬ controlStaffSpecial c }
      { source := odluka "čl. 39 st. 3", applies := bound,
        compliant := fun (_ : Situation) (c : Conduct) => c.headAppointed = true } :=
  ⟨witness, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, fun _ ⟨hno, happ⟩ => hno (Or.inl (headSpecial_of_appointed happ))⟩

end BihLaw.Findings.Bih0104CrossCheck
