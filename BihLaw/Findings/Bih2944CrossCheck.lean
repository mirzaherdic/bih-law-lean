import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2944, cross-check (MH-2738)

Second formalization, written without reading `BihLaw.Findings.Bih2944` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o oružju i streljivu Hercegbosanske županije (Narodne novine Hercegbosanske županije 7/26) čl. 82:

* st. 1: "Na sva pitanja postupka koja nisu uređena ovim zakonom primjenjuju se odredbe Zakona o upravnom postupku."
* st. 2: "U slučajevima kada vlasnik oružja ne obavijesti nadležnu policijsku postaju o promjeni adrese ili ga na adresi na
  kojoj je prijavljen nije moguće pronaći ili odbija prijem pismena i u svim drugim slučajevima u kojima nije moguće
  uručenje, dostavljanje pismena obavlja se putem oglasne table nadležne policijske postaje u kojoj se vodi postupak."
* st. 3: "Dostavljanje se smatra izvršenim poslije isteka 15 dana od dana stavljanja pismena na oglasnu tablu."

**Federal law.** Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22):

* čl. 93 st. 1: "Ako osoba kojoj je pismeno upućeno … bez zakonskog razloga odbije da primi pismeno, … dostavljač će
  pismeno ostaviti u stanu ili na radnom mjestu gdje je ta osoba zaposlena ili će pismeno pribiti na vrata stana ili
  prostorije gdje je zaposlena."
* čl. 93 st. 2: "… dostavljač će zabilježiti na dostavnici datum, sat i razlog odbijanja prijema, kao i mjesto gdje je
  pismeno ostavio, i time se smatra da je dostavljanje izvršeno."
* čl. 1 st. 1: the cantonal administration must act under this law in administrative matters; st. 2: the canton's
  "dopunska pravila … moraju biti sukladna ovom zakonu".
* čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti
  drukčije …". So only a law of the Federation makes room for another rule.

*Readings.*

* The authority could leave the document at the home and also post it (`acts_alone_can_be_joined`). The collision is in the
  day of service, from which the time for an appeal runs: the day of the refusal, or after 15 days on the board.
* "Poslije isteka 15 dana" is taken as day 15 after the posting or later, the reading nearest to the federal rule.
* The board is used because the owner refused, so the posting does not come before the refusal. The server leaves the
  document when it is refused.
* `settled_if_any_special_law`: if čl. 2 let any special law depart (it says "federalnim"), the cantonal rule would prevail.

*After the comparison with the first module (MH-2738).* `canLeave` (a home or workplace where the document can be left or fixed) was
added; the blind version (the commit before) only named the home in the witness. It does not change the result.
-/

namespace BihLaw.Findings.Bih2944CrossCheck

open BihLaw

/-- A police station of the canton has a document to serve in a procedure under the weapons law. -/
structure Situation where
  /-- the procedure is an administrative matter under the cantonal weapons law (čl. 82 st. 1; ZUP čl. 1 st. 1) -/
  weaponsProcedure : Bool
  /-- the addressee is the owner of the weapon -/
  owner : Bool
  /-- the addressee refuses to receive the document -/
  refuses : Bool
  /-- there is a home or workplace where the document can be left or fixed to the door -/
  canLeave : Bool
  /-- the refusal has a lawful reason (service at night or on a holiday, ZUP čl. 81) -/
  lawfulReason : Bool
  /-- another case of čl. 82 st. 2: change of address not reported, not found, service otherwise impossible -/
  otherCase : Bool
  /-- the day of the refusal -/
  refusalDay : Nat
  /-- a special law of the Federation regulates the point otherwise (ZUP čl. 2, 3) -/
  federalSpecialLaw : Bool
  /-- service goes another way under the ZUP itself: abroad, or on a detained person (čl. 91) -/
  zupOtherWay : Bool
  deriving Repr, DecidableEq

/-- What the police station does with the document, and the day it counts as the day of service. -/
structure Conduct where
  /-- the day the document is put on the notice board, if it is -/
  postedOn : Option Nat
  /-- the day it is left at the home or workplace or fixed to the door, if it is -/
  leftOn : Option Nat
  servedOn : Nat
  deriving Repr, DecidableEq

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article := article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := article }

/-- Čl. 82 st. 2: the document goes on the notice board, once the owner has refused it. -/
def Posted (s : Situation) (c : Conduct) (d : Nat) : Prop := c.postedOn = some d ∧ s.refusalDay ≤ d

/-- Čl. 82 st. 2 and 3: by the notice board, and served only when 15 days from the posting have passed. -/
def byBoard : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 82 st. 2 i 3",
    scope := fun s => s.weaponsProcedure = true ∧ s.owner = true ∧ (s.refuses = true ∨ s.otherCase = true),
    deontic := .duty fun s c => ∃ d, Posted s c d ∧ d + 15 ≤ c.servedOn }

/-- ZUP čl. 2 and 3: a special law of the Federation. -/
def specialFederalLaw : Exception Situation :=
  { source := zup "čl. 2", holds := fun s => s.federalSpecialLaw = true }

/-- ZUP čl. 91: service through another body. -/
def otherWay : Exception Situation :=
  { source := zup "čl. 91", holds := fun s => s.zupOtherWay = true }

/-- ZUP čl. 93 st. 1 and 2: left or fixed to the door when refused, and served with that. The article covers every addressee
and every administrative matter. -/
def leftAtHome : Norm Situation Conduct :=
  { source := zup "čl. 93 st. 1 i 2",
    scope := fun s => s.refuses = true ∧ s.lawfulReason = false ∧ s.canLeave = true,
    exceptions := [specialFederalLaw, otherWay],
    deontic := .duty fun s c => c.leftOn = some s.refusalDay ∧ c.servedOn = s.refusalDay }

/-- Wherever an owner refuses without a lawful reason, the day of service cannot be both. -/
theorem collide_of (s : Situation) (hw : s.weaponsProcedure = true) (ho : s.owner = true) (hr : s.refuses = true)
    (hl : s.lawfulReason = false) (hp : s.canLeave = true) (hf : s.federalSpecialLaw = false) (hz : s.zupOtherWay = false) :
    Collide byBoard leftAtHome s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hw, ho, Or.inl hr⟩, ⟨⟨hr, hl, hp⟩, ?_⟩, ?_⟩
  · intro e hm
    simp only [leftAtHome, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl <;> simp [specialFederalLaw, otherWay, hf, hz]
  · intro c ⟨⟨d, ⟨_, hd⟩, h15⟩, _, hs⟩
    omega

/-- Two legal orders; čl. 2 of the ZUP makes room only for a law of the Federation. -/
theorem unsettled : ¬ Settled byBoard leftAtHome ∧ ¬ Settled leftAtHome byBoard :=
  unsettled_of_order_ne (by simp [byBoard, leftAtHome, cantonalLaw, zup]) (fun h => h) (fun h => h)

/-- An owner refuses on day 1. -/
def witness : Situation :=
  { weaponsProcedure := true, owner := true, refuses := true, canLeave := true, lawfulReason := false, otherCase := false,
    refusalDay := 1, federalSpecialLaw := false, zupOtherWay := false }

/-- The witness: on a working day the server brings the owner of a hunting rifle, at home, the decision that takes the
weapon away, and the owner refuses it without a reason. Čl. 82 st. 2 and 3 send it to the notice board and count it as served
after 15 days; ZUP čl. 93 has it left there or fixed to the door and served at once. -/
theorem conflict : GenuineConflict byBoard leftAtHome :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl rfl rfl, unsettled⟩

/-- Control: the two acts alone could be done together. Only the day of service divides the rules. -/
theorem acts_alone_can_be_joined (s : Situation) :
    ∃ c : Conduct, Posted s c s.refusalDay ∧ c.leftOn = some s.refusalDay :=
  ⟨⟨some s.refusalDay, some s.refusalDay, 0⟩, ⟨rfl, Nat.le_refl _⟩, rfl⟩

/-- Control: a refusal with a lawful reason is no case of čl. 93. -/
theorem no_collision_with_lawful_reason (s : Situation) (hl : s.lawfulReason = true) : ¬ Collide byBoard leftAtHome s := by
  intro h
  have := h.2.1.1.2.1
  rw [hl] at this
  cases this

/-- Čl. 2 read as if any special law could depart. -/
def leftAtHomeAnyLaw : Norm Situation Conduct :=
  { leftAtHome with yields := fun src => src.rank = .law }

/-- Control, the reading the word "federalnim" excludes. -/
theorem settled_if_any_special_law : Settled byBoard leftAtHomeAnyLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, leftAtHomeAnyLaw, byBoard, leftAtHome, cantonalLaw, zup])
  | posterior => exact absurd h.1 (by simp [SameOrder, leftAtHomeAnyLaw, byBoard, leftAtHome, cantonalLaw, zup])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, leftAtHomeAnyLaw, byBoard, leftAtHome, cantonalLaw, zup])
    · exact absurd h.1 (by simp [leftAtHomeAnyLaw, leftAtHome, zup])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2944CrossCheck
