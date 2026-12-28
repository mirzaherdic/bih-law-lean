import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3966 (rejected): contributions to a building's reserve by the key of a contract that the owners of more than half made (RS Zakon o stvarnim pravima čl. 338 st. 2 tač. d, st. 3) vs by shares unless all agree in writing (čl. 101 st. 2, st. 3 tač. b)

Decided in MH-2779. Act: Zakon o stvarnim pravima (Službeni glasnik Republike Srpske 124/08 to 21/26; the corpus's consolidation, not an official
one; quoted here in Latin letters). Both articles have their text of 124/08.

* Čl. 338 st. 2 tač. d: the contract has data on 'uslovima i načinu prikupljanja i raspolaganja sredstvima zajedničke rezerve'.
* Čl. 338 st. 3: 'Odluke koje proizlaze iz međusuvlasničkog ugovora obavezuju sve suvlasnike ako su ugovor sklopili suvlasnici čiji suvlasnički
  dijelovi čine više od polovine vrijednosti svih posebnih dijelova nepokretnosti.'
* Čl. 101 st. 2: 'Doprinose za zajedničku rezervu … snose svi suvlasnici srazmjerno svojim suvlasničkim dijelovima, ako nije drugačije određeno.'
* Čl. 101 st. 3 tač. b: 'Suvlasnici mogu odrediti drugačiji način raspodjele troškova i doprinosa zajedničke rezerve …, i to: … saglasnom odlukom
  svih suvlasnika, u pisanom obliku, u pogledu svih ostalih troškova … ili doprinosa zajedničkoj rezervi'.

**Collecting is not sharing out.** The act has its own words for the key: 'način raspodjele troškova i doprinosa' (čl. 101 st. 3; 'način raspodjele
troškova' in st. 4 and 5) and 'veličine doprinosa pojedinih suvlasnika' (čl. 100 st. 1 tač. b). Čl. 338 uses neither. It speaks of the
conditions and manner of collecting and of using the money: when, how and to whom it is paid, what it is spent on. So the majority's
contract binds the owner who did not sign to pay on its day and to its account, and čl. 101 says how much of the total falls on that owner.

**Čl. 338 st. 2 tač. d and st. 3 are not empty so read.** A majority also decides on the reserve itself (čl. 98 tač. b; čl. 102 st. 1 'na osnovu odluke
donesene većinom suvlasničkih dijelova'), while čl. 101 st. 3 asks for all where the key is changed and keeps the majority for devices of unequal
use (tač. a). And a written contract that all co-owners make may hold another key: it is then the decision of čl. 101 st. 3 tač. b.

This is an inference from the words of the act, no clause. The other readings are kept as controls. If the contract could also set the key against the
owner who did not sign, the two articles read side by side would collide and their conditions cross (`conflict_if_collecting_covers_key`). *Specialis*
then turns on what is compared: čl. 101 is the narrower rule among the matters of such a contract (`settled_for_shares`), čl. 338 among contributions
to the reserve (`settled_for_contract`). Čl. 337 st. 1 ('Na međusobne odnose suvlasnika primjenjuju se odredbe ovog zakona o etažnoj svojini, ukoliko
ovi odnosi nisu uređeni drugim propisima') does not say that čl. 101 goes before čl. 338; if it did, nothing would collide (`no_collision_if_337_decides`).
-/

namespace BihLaw.Findings.Bih3966

open BihLaw

/-- A matter between the co-owners of a building with unit ownership, and one co-owner whose conduct is judged. -/
structure Matter where
  /-- the matter is a contribution to the common reserve for upkeep, improvement or a loan for them (čl. 101 st. 2); else another matter of
  management or use, such as the use of common rooms (čl. 338 st. 2 tač. e) -/
  reserveContribution : Bool
  /-- a co-owners' contract in writing governs the matter (čl. 338 st. 1, 2) -/
  writtenContract : Bool
  /-- the shares of those who made it are more than half of the value of all separate parts (čl. 338 st. 3) -/
  moreThanHalf : Bool
  /-- all co-owners set the key by an agreed decision in writing (čl. 101 st. 3 tač. b) -/
  allAgreedInWriting : Bool
  /-- a court set the contributions at a co-owner's request (čl. 100 st. 1 tač. b, 102 st. 1) -/
  courtSet : Bool
  /-- what is to be collected from all co-owners for the month, in fening -/
  total : Nat
  /-- the co-owner's share, in hundredths of the building -/
  share : Nat
  /-- what the contract's own key would have this co-owner pay, in fening -/
  contractAmount : Nat
  /-- the day of the month and the account the contract names -/
  contractDay : Nat
  contractAccount : Nat
  deriving DecidableEq, Repr

/-- The co-owner's payment. -/
structure Payment where
  amount : Nat
  day : Nat
  account : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- 'način prikupljanja' is how the money is collected -/
  | collecting
  /-- it is also how the contributions are shared out -/
  | collectingAndKey
  deriving DecidableEq, Repr

def zsp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26", article }

/-- Čl. 338 st. 3 with st. 1 and st. 2 tač. d (quoted above). Conditions encoded: a contract in writing; made by owners of more than half of the
value. It binds every co-owner; only what it orders on contributions to the reserve is modelled. -/
def contract (r : Reading) : Norm Matter Payment :=
  { source := zsp "čl. 338 st. 2 tač. d, st. 3"
    scope := fun s => s.writtenContract = true ∧ s.moreThanHalf = true
    deontic := .duty fun s c => s.reserveContribution = true →
      c.day = s.contractDay ∧ c.account = s.contractAccount ∧ (r = .collectingAndKey → c.amount = s.contractAmount) }

/-- Čl. 101 st. 3 tač. b: another key by an agreed decision of all in writing. -/
def agreedByAll : Exception Matter :=
  { source := zsp "čl. 101 st. 3 tač. b", holds := fun s => s.allAgreedInWriting = true }

/-- Čl. 100 st. 1 tač. b with čl. 102 st. 1: a court sets the reserve and the contributions, with regard to the means of the co-owners. -/
def setByCourt : Exception Matter :=
  { source := zsp "čl. 100 st. 1 tač. b", holds := fun s => s.courtSet = true }

/-- Čl. 101 st. 2 (quoted above). Condition encoded: a contribution to the reserve. 'Ako nije drugačije određeno' is written as the two exceptions.
A part of a fening is dropped; how to round is no part of the claim. -/
def shares : Norm Matter Payment :=
  { source := zsp "čl. 101 st. 2"
    scope := fun s => s.reserveContribution = true
    exceptions := [agreedByAll, setByCourt]
    deontic := .duty fun s c => c.amount = s.total * s.share / 100 }

/-- In every matter the co-owner honours both: the amount by shares, on the day and to the account of the contract. -/
theorem no_collision (s : Matter) : ¬ Collide (contract .collecting) shares s := by
  rintro ⟨_, _, h⟩
  exact h ⟨s.total * s.share / 100, s.contractDay, s.contractAccount⟩
    ⟨fun _ => ⟨rfl, rfl, fun e => Reading.noConfusion e⟩, rfl⟩

theorem not_genuine : ¬ GenuineConflict (contract .collecting) shares :=
  fun ⟨s, hg⟩ => no_collision s hg.1

/-! ## Controls: the readings not taken -/

/-- Ten flats and 1,000 KM a month. The owners of 60 % of the value contracted for 100 KM from every flat; the owner of a flat with 5 % did not sign
and owes 50 KM by shares. -/
def smallFlat : Matter := ⟨true, true, true, false, false, 100000, 5, 10000, 10, 1⟩

theorem shares_apply : shares.applies smallFlat := by
  refine ⟨rfl, fun e he => ?_⟩
  simp only [shares, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

theorem collide_if_collecting_covers_key : Collide (contract .collectingAndKey) shares smallFlat := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, shares_apply, ?_⟩
  rintro c ⟨h₁, h₂⟩
  have h₃ : c.amount = 10000 := (h₁ rfl).2.2 rfl
  have h₄ : c.amount = 100000 * 5 / 100 := h₂
  omega

/-- A contract on another matter, the use of common rooms. -/
def commonRooms : Matter := { smallFlat with reserveContribution := false }

/-- A contribution where the co-owners made no contract. -/
def noContract : Matter := { smallFlat with writtenContract := false }

/-- If the contract could set the key too, the claim as filed would hold with the articles read side by side: the conditions cross. -/
theorem conflict_if_collecting_covers_key : GenuineConflict (contract .collectingAndKey) shares :=
  ⟨smallFlat, collide_if_collecting_covers_key,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := commonRooms) ⟨rfl, rfl⟩ (fun e => Bool.noConfusion e))
      (not_moreSpecific_of (t := noContract) rfl (fun e => Bool.noConfusion e.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 101 st. 2 compared for the matters of such a contract alone. -/
def sharesUnderContract : Norm Matter Payment :=
  { shares with scope := fun s => (contract .collectingAndKey).scope s ∧ shares.scope s }

/-- Compared so, the rule on contributions is the narrower one and prevails: the small flat owes 50 KM. -/
theorem settled_for_shares : Settled sharesUnderContract (contract .collectingAndKey) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, commonRooms, ⟨rfl, rfl⟩, fun e => Bool.noConfusion e.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 338 compared for contributions to the reserve alone. -/
def contractOnReserve : Norm Matter Payment :=
  { contract .collectingAndKey with scope := fun s => shares.scope s ∧ (contract .collectingAndKey).scope s }

/-- Compared so, the rule on the contract is the narrower one and prevails: the small flat owes 100 KM. *Specialis* alone thus decides nothing. -/
theorem settled_for_contract : Settled contractOnReserve shares :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, noContract, rfl, fun e => Bool.noConfusion e.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 337 st. 1 read as putting the articles on unit ownership, so čl. 101, before čl. 338 where they govern the matter. -/
def unitOwnershipFirst : Exception Matter :=
  { source := zsp "čl. 337 st. 1", holds := fun s => s.reserveContribution = true }

theorem no_collision_if_337_decides (r : Reading) :
    ¬ GenuineConflict { contract r with exceptions := [unitOwnershipFirst] } shares := by
  rintro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact ha.2 unitOwnershipFirst (List.mem_singleton.2 rfl) hb.1

end BihLaw.Findings.Bih3966
