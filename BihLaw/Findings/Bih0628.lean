import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0628 (rejected): minors and the classic games of chance, FBiH Zakon o igrama na sreću čl. 5 st. 2 and čl. 132 st. 4

Zakon o igrama na sreću (Službene novine Federacije BiH 48/15, 60/15; the correction 60/15 did not touch
čl. 5 or 132):

* čl. 5 st. 2: "Licima mlađim od 18 godina zabranjeno je zaprimanje uplata i učestvovanje u svim igrama na
  sreću u kazinima, kladionicama i automat klubovima, kao i igrama na sreću koje se priređuju putem interneta."
* čl. 132 st. 4: "Novčanom kaznom u iznosu od 500,00 KM kaznit će se stariji maloljetnik koji ima od 16 do 18
  godina, a koji se zatekne u sudjelovanju u igrama na sreću."

**The candidate's reading.** Read *a contrario*, čl. 5 st. 2 allows a person under 18 to take part in the
games it does not list, the classic games of čl. 4 st. 2 (lottery tickets, loto, keno, toto, tombola-bingo)
played other than over the internet; čl. 132 st. 4 makes the participation of a minor of 16 or 17 in any game of
chance an offence. On that reading the two collide for a 17-year-old buying a lottery ticket in a shop
(`collide_a_contrario`).

**The reading taken.** Čl. 5 st. 2 is a prohibition and nothing more: it states no permission, and the act
grants one in words where it means to ("Posjeta kasinu i učestvovanje u igri dopušteno je samo punoljetnim
osobama", čl. 62 st. 1). A permission for the games left out could come only from an *a contrario* argument,
and the act read whole blocks it: čl. 132 st. 3 fines the parent, guardian or adoptive parent of a minor up to
16 "koji se zatekne u sudjelovanju u igrama na sreću", and st. 4 fines the minor of 16 to 18 found so, both
without restriction to a kind of game. The act therefore does not leave the classic games open to minors; čl. 5
st. 2 names the places and the internet where receiving their stakes is also barred, and čl. 132 st. 3-4 make
any participation of a minor an offence. Read so, both provisions are prohibitions on the same conduct, the
minor's taking part, and a minor who does not take part honours both in every case (`no_collision`,
`not_genuine`): čl. 132 st. 4 is the wider ban, not a conflicting one.

Not modelled: the parent's fine of čl. 132 st. 3 (another addressee, a minor up to 16) and the organiser-side
duties (čl. 62, 88, 97, 112, 129).
-/

namespace BihLaw.Findings.Bih0628

open BihLaw

/-- The kinds of games of chance of čl. 4: the classic games of st. 2 and the special games of st. 3 (casino
games, played only in a casino, čl. 3 tač. 5; slot-machine games in slot clubs; betting games). -/
inductive Game where
  | classic
  | casino
  | slot
  | betting
  deriving DecidableEq

/-- A person and the game of chance in question. -/
structure Case where
  /-- the person's age in completed years -/
  age : Nat
  /-- the kind of game (čl. 4) -/
  game : Game
  /-- "igre na sreću koje se priređuju putem interneta" -/
  online : Bool

/-- The person's conduct. -/
structure Conduct where
  /-- "učestvovanje" / "sudjelovanje u igrama na sreću" -/
  takesPart : Bool

/-- The games čl. 5 st. 2 lists: "u kazinima, kladionicama i automat klubovima, kao i igrama na sreću koje se
priređuju putem interneta" (every special game, and any game over the internet). -/
def Listed (s : Case) : Prop := s.game ≠ .classic ∨ s.online = true

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o igrama na sreću",
    gazette := "Službene novine Federacije BiH 48/15, 60/15", article }

/-- čl. 5 st. 2, as written: "Licima mlađim od 18 godina zabranjeno je … učestvovanje u svim igrama na sreću u
kazinima, kladionicama i automat klubovima, kao i igrama na sreću koje se priređuju putem interneta."

Conditions encoded: the person is under 18, and the game is one listed (`Listed`). Compliant: not taking part. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 5 st. 2",
    scope := fun s => s.age < 18 ∧ Listed s,
    deontic := .duty fun _ c => c.takesPart = false }

/-- čl. 5 st. 2 read *a contrario* (the candidate's reading, not taken): a person under 18 may take part in a
game the paragraph does not list.

Conditions encoded: under 18, and the game not listed. Allowed: taking part. -/
def aContrario : Norm Case Conduct :=
  { source := src "čl. 5 st. 2",
    scope := fun s => s.age < 18 ∧ ¬ Listed s,
    deontic := .permission fun _ c => c.takesPart = true }

/-- čl. 132 st. 4: "Novčanom kaznom u iznosu od 500,00 KM kaznit će se stariji maloljetnik koji ima od 16 do 18
godina, a koji se zatekne u sudjelovanju u igrama na sreću."

Conditions encoded: the person is 16 or older and under 18; any game of chance. The offence makes taking part
unlawful. Compliant: not taking part. -/
def fine : Norm Case Conduct :=
  { source := src "čl. 132 st. 4",
    scope := fun s => 16 ≤ s.age ∧ s.age < 18,
    deontic := .duty fun _ c => c.takesPart = false }

/-- A 17-year-old and a lottery ticket bought in a shop (a classic game, not over the internet). -/
def lotteryTicket : Case := { age := 17, game := .classic, online := false }

/-- What the candidate rests on: with the *a contrario* permission, the 17-year-old buying a lottery ticket is
allowed by čl. 5 st. 2 to take part and commits the offence of čl. 132 st. 4. -/
theorem collide_a_contrario : Collide aContrario fine lotteryTicket := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ⟨⟨true⟩, rfl, by decide⟩⟩
  intro h
  cases h with
  | inl h => exact h rfl
  | inr h => cases h

/-- As written, both provisions forbid the same conduct: not taking part honours both in every case. -/
theorem no_collision (s : Case) : ¬ Collide ban fine s := by
  intro ⟨_, _, h⟩
  exact h ⟨false⟩ ⟨rfl, rfl⟩

/-- The rejection: no genuine conflict between čl. 5 st. 2 and čl. 132 st. 4 as written. -/
theorem not_genuine : ¬ GenuineConflict ban fine :=
  fun ⟨s, h, _⟩ => no_collision s h

end BihLaw.Findings.Bih0628
