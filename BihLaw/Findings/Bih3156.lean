import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3156 (rejected): a gift worth up to 300 KM given for performing the office: may be kept (state Zakon o sprečavanju sukoba interesa čl. 15 st. 2) vs may not be received (čl. 14 tač. a)

Formalized in MH-2178.

**The law**: Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine, Službeni glasnik BiH 18/24.
* čl. 4 tač. h: '"poklon" je novac, stvar, pravo i usluga izvršena bez odgovarajuće naknade i svaka druga korist koja je data nosiocu javne funkcije ili povezanom licu u vezi s obavljanjem javne funkcije;'
* čl. 14: 'Nosiocu javne funkcije … zabranjeno je: a) primiti ili zahtijevati poklon ili drugu korist ili obećanje poklona ili druge koristi radi obavljanja javne funkcije;' Tač. c has the same purpose word: 'radi glasanja o bilo kojem pitanju'.
* čl. 15 st. 2: 'Poklon u vrijednosti do 300 KM nosilac javne funkcije može zadržati i ne treba ga prijaviti.' St. 4: a gift above 300 KM 'ne može zadržati'. St. 6: money, a cheque or another security never.

**Why it is rejected.** 'Radi obavljanja' is either the same as 'u vezi s obavljanjem' or narrower.
* *Narrower* (the reading taken): the act uses both phrases, and if they meant the same, čl. 15 st. 2 would allow nothing. Čl. 15 is then one rule on every gift connected with the office, divided by value (st. 2 and 4) and by kind (st. 6), and čl. 14 tač. a
  the special rule for the gift that is the price of the official's work. It prevails, also below 300 KM (`settled`, `not_genuine`). Each keeps a use: the courtesy gift stays under čl. 15. The other order would allow a gift of 300 KM for a vote too (tač. c).
* *The same*: then čl. 15 st. 2 is the narrower rule, for small gifts that are not money, and prevails (`settled_if_every_connected_gift`).

**This is an inference**: no clause orders the two. The reading not taken compares čl. 14 tač. a with st. 2 of čl. 15 alone; then the conditions cross and the conflict is genuine (`genuine_if_paragraph_alone`).
-/

namespace BihLaw.Findings.Bih3156

/-- How the benefit relates to the public office. -/
inductive Link where
  /-- a private gift, no 'poklon' of the act -/
  | none
  /-- given 'u vezi s obavljanjem javne funkcije', not for it: a courtesy gift on a visit -/
  | connected
  /-- given 'radi obavljanja javne funkcije' -/
  | forPerforming
  deriving Repr, DecidableEq

structure Gift where
  /-- the receiver is a public office-holder (čl. 4 tač. a) -/
  holder : Bool
  link : Link
  /-- money, a cheque or another security (čl. 15 st. 6) -/
  money : Bool
  /-- market value in KM, with the other gifts of the same giver within a year (čl. 15 st. 1 and 3) -/
  value : Nat
  deriving Repr

inductive Act where
  | receiveAndKeep
  | refuse
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

/-- A 'poklon' of čl. 4 tač. h received by an office-holder. What is given for the office is also given in connection with it. -/
def IsGift (g : Gift) : Prop := g.holder = true ∧ g.link ≠ .none

/-- The cases of čl. 15 st. 2, with st. 6 taken out. -/
def Small (g : Gift) : Prop := g.value ≤ 300 ∧ g.money = false

/-- čl. 14 tač. a (quoted above). Conditions: an office-holder; a gift given for performing the office. Compliant: not to receive it. -/
def ban : Norm Gift Act :=
  { source := src "čl. 14 tač. a"
    enacted := 20240323
    scope := fun g => g.holder = true ∧ g.link = .forPerforming
    deontic := .duty fun _ a => a = .refuse }

/-- čl. 15 as the rule on receiving gifts (st. 1, 2, 4 and 6 together). Conditions: a gift of čl. 4 tač. h. Allowed: to receive and keep it if it is small and not money. -/
def giftRule : Norm Gift Act :=
  { source := src "čl. 15 st. 2"
    enacted := 20240323
    scope := IsGift
    deontic := .permission fun g a => a = .receiveAndKeep ∧ Small g }

/-- A visitor gives the office-holder a pen worth 100 KM for handling the visitor's case. -/
def pen : Gift := { holder := true, link := .forPerforming, money := false, value := 100 }

/-- The same pen from a delegation on a visit. -/
def courtesyPen : Gift := { pen with link := .connected }

/-- A watch worth 500 KM for handling the case. -/
def watch : Gift := { pen with value := 500 }

/-- The two texts do collide on the pen. -/
theorem collide : Collide ban giftRule pen :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .receiveAndKeep, ⟨rfl, by decide, rfl⟩, fun h => Act.noConfusion h⟩

theorem more_specific : MoreSpecific ban giftRule :=
  ⟨fun _ h => ⟨h.1, by rw [h.2]; decide⟩, courtesyPen, ⟨rfl, by decide⟩, fun h => Link.noConfusion h.2⟩

/-- *Lex specialis* within the act: the gift for performing the office is forbidden whatever it is worth. -/
theorem settled : Settled ban giftRule :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict ban giftRule :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The courtesy gift stays under čl. 15 alone. -/
theorem courtesy_gift_allowed : giftRule.applies courtesyPen ∧ ¬ ban.applies courtesyPen :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, fun h => Link.noConfusion h.1.2⟩

/-! ## 'Radi obavljanja' as any connection with the office -/

/-- čl. 15 st. 2 alone, the small gift. -/
def smallGift : Norm Gift Act := { giftRule with scope := fun g => IsGift g ∧ Small g }

/-- čl. 14 tač. a if it reached every gift connected with the office. -/
def wideBan : Norm Gift Act := { ban with scope := IsGift }

theorem settled_if_every_connected_gift : Settled smallGift wideBan :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, watch, ⟨rfl, by decide⟩, fun h => absurd h.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The reading not taken -/

/-- čl. 14 tač. a against st. 2 alone: the watch is under the first only, the courtesy pen under the second only. -/
theorem genuine_if_paragraph_alone : GenuineConflict ban smallGift :=
  ⟨pen,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, by decide⟩, by decide, rfl⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := watch) ⟨rfl, rfl⟩ fun h => absurd h.2.1 (by decide))
      (not_moreSpecific_of (t := courtesyPen) ⟨⟨rfl, by decide⟩, by decide, rfl⟩ fun h => Link.noConfusion h.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3156
