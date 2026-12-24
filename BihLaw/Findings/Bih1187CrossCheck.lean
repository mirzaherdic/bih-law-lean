import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1187, cross-check (MH-1237)

Second formalization, written without reading `BihLaw.Findings.Bih1187` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1237 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi/`,
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton čl. 31 st. 2: "Upravno vijeće ima od 5 do 7 članova"; st. 3: "Najmanje polovicu članova upravnog vijeća
  imenuje osnivač iz vlastitih redova i redova roditelja djece korisnika usluga, a ostali članovi upravnog vijeća
  biraju se tajnim glasovanjem iz reda odgojitelja i stručnih suradnika dječjeg vrtića."; st. 5: "Sastav i broj
  članova upravnog vijeća … utvrđuje se aktom o osnivanju i statutom dječjeg vrtića." Čl. 35 lifts the provisions on
  'način izbora' and 'trajanje mandata' of the board for a kindergarten founded by a domestic person.
* State čl. 36 st. 1: "Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor."; st. 2: "Članovi upravnog
  odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i
  stručnog osoblja predškolske ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne
  obrazovne vlasti i predškolske ustanove."

**The cantonal norm is a permission here.** Within its limits it leaves size and make-up to the founding act and the
statute (st. 5): any board of 5 to 7 with at least half from the founder's and the parents' ranks, and the rest from
the staff, is lawful. 'Iz vlastitih redova i redova roditelja' is read as at least one of each; the rest ('ostali',
'biraju se') as at least one member of the staff. The stricter the reading, the fewer boards allowed, so this favours
no conflict.

**Parity.** 'Paritetna zastupljenost' of three is equal numbers of each. What is left to the regulations is the
procedure ('procedura'), not the principle, so it is no `yields` clause. Since 'po principu' could be thought to leave
room for the odd member, `conflict_near_parity` proves the conflict also where parity only asks that no two groups
differ by more than one. `odd_boards_never_equal`: no board of 5 or 7 has equal parts. `board_of_six`: six members, two
of each, honour both, so the two are no duty conflict; the permission is what collides.

**Scope.** State čl. 36 st. 1 speaks of the public institution, so st. 2 is read for it alone. A municipal kindergarten
is one: it is not founded by a person (čl. 18 st. 3), and cantonal čl. 1 st. 3 calls it a public institution. The
canton's Zakon o ustanovama (čl. 34 st. 2 and 5: three to nine members, composition as set by law) adds nothing.
The election on a public competition (state st. 2) against appointment (canton st. 3) is not used.

**The state law binds the canton.** Čl. 3: the education authorities of the cantons "obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom"; čl. 51: the cantons must within six months "donijeti svoje
zakone i uskladiti ih s ovim zakonom". That is a duty to align, not a clause by which the unaligned cantonal
provision gives way, so neither norm `yields`. The laws belong to two legal orders: *specialis* and *posterior*
do not reach across.

**Dates.** The cantonal law entered into force on the eighth day after 16 June 1998 (čl. 53), the state law on
the day after 20 November 2007 (čl. 55).
-/

namespace BihLaw.Findings.Bih1187CrossCheck

open BihLaw

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Who founded the kindergarten (cantonal čl. 6 st. 1). Joint founding by a municipality and a domestic person
(čl. 6 st. 2) is left out of the type, for both norms alike: neither law says on which side of its public/private
line such a kindergarten falls. -/
inductive Founder where
  /-- "općine" -/
  | municipality
  /-- "domaće pravne i fizičke osobe": a private institution under state čl. 18 st. 3 -/
  | domesticPerson
  deriving DecidableEq

/-- A kindergarten sets up its governing board. -/
structure Situation where
  founder : Founder

/-- The board set up: how many members come from each group. -/
structure Conduct where
  fromFounder : Nat
  fromParents : Nat
  fromStaff : Nat

def Conduct.size (c : Conduct) : Nat := c.fromFounder + c.fromParents + c.fromStaff

/-- The boards cantonal čl. 31 st. 2 and 3 allow. -/
def CantonalBoard (c : Conduct) : Prop :=
  5 ≤ c.size ∧ c.size ≤ 7 ∧ c.size ≤ 2 * (c.fromFounder + c.fromParents) ∧
    1 ≤ c.fromFounder ∧ 1 ≤ c.fromParents ∧ 1 ≤ c.fromStaff

/-- "paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja": as many of each. -/
def Parity (c : Conduct) : Prop :=
  c.fromFounder = c.fromParents ∧ c.fromParents = c.fromStaff

/-- A looser reading: no two groups differ by more than one member. -/
def NearParity (c : Conduct) : Prop :=
  c.fromFounder ≤ c.fromParents + 1 ∧ c.fromParents ≤ c.fromFounder + 1 ∧
  c.fromParents ≤ c.fromStaff + 1 ∧ c.fromStaff ≤ c.fromParents + 1 ∧
  c.fromFounder ≤ c.fromStaff + 1 ∧ c.fromStaff ≤ c.fromFounder + 1

/-- Cantonal čl. 35: the manner of choosing the board is not prescribed where a domestic person is the founder. -/
def privatelyFounded : Exception Situation :=
  { source := cantonalLaw "čl. 35", holds := fun s => s.founder = .domesticPerson }

/-- Cantonal čl. 31 st. 2, 3 and 5: the founding act and the statute may set up any such board. -/
def cantonalBoard : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 31 st. 3"
    enacted := 19980624
    scope := fun _ => True
    exceptions := [privatelyFounded]
    deontic := .permission fun _ c => CantonalBoard c }

/-- State čl. 36 st. 2 with st. 1: the board of a public institution, under a reading `P` of parity. -/
def stateBoard (P : Conduct → Prop) : Norm Situation Conduct :=
  { source := stateLaw "čl. 36 st. 2"
    enacted := 20071121
    scope := fun s => s.founder = .municipality
    deontic := .duty fun _ c => P c }

theorem unsettled (P : Conduct → Prop) :
    ¬ Settled cantonalBoard (stateBoard P) ∧ ¬ Settled (stateBoard P) cantonalBoard :=
  unsettled_of_order_ne (by simp [cantonalBoard, stateBoard, cantonalLaw, stateLaw]) (fun h => h) (fun h => h)

/-- In a municipal kindergarten the norms conflict as soon as the canton allows one board without parity. -/
theorem conflict_of_board {P : Conduct → Prop} (c : Conduct) (hc : CantonalBoard c) (hp : ¬ P c) :
    GenuineConflict cantonalBoard (stateBoard P) := by
  refine ⟨⟨.municipality⟩, ⟨⟨trivial, ?_⟩, ⟨rfl, ?_⟩, c, hc, hp⟩, unsettled P⟩
  · intro e he
    simp only [cantonalBoard, List.mem_singleton] at he
    subst he
    simp [privatelyFounded]
  · intro e he
    cases he

/-- The witness: the founding act of a municipal kindergarten sets a board of five, two from the founder, one from
the parents and two from the staff. The founder appoints three of five, at least half, as the canton allows; the
three groups are not equally represented, as the state law requires for a public institution. -/
theorem conflict : GenuineConflict cantonalBoard (stateBoard Parity) :=
  conflict_of_board ⟨2, 1, 2⟩ (by simp [CantonalBoard, Conduct.size]) (by simp [Parity])

/-- The same on the looser reading of parity: seven members, four from the founder, one from the parents, two from
the staff. -/
theorem conflict_near_parity : GenuineConflict cantonalBoard (stateBoard NearParity) :=
  conflict_of_board ⟨4, 1, 2⟩ (by simp [CantonalBoard, Conduct.size]) (by simp [NearParity])

/-- No board of five or seven has equal parts. -/
theorem odd_boards_never_equal (c : Conduct) (h : c.size = 5 ∨ c.size = 7) : ¬ Parity c := by
  intro ⟨h1, h2⟩
  simp only [Conduct.size] at h
  omega

/-- The control: six members, two of each, honour both laws. -/
theorem board_of_six : CantonalBoard ⟨2, 2, 2⟩ ∧ Parity ⟨2, 2, 2⟩ := by
  simp [CantonalBoard, Parity, Conduct.size]

end BihLaw.Findings.Bih1187CrossCheck
