import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0973: governing board of the UKC Tuzla, seven members (TK founder law of the UKC čl. 14 st. 1, 15 st. 1) vs five (FBiH Zakon o zdravstvenoj zaštiti čl. 64 st. 4) — rejected

Canton: Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (Službene novine
Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02). Federation: Zakon o zdravstvenoj
zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-889.

On which day could both compositions govern the UKC?

* Until the founder's rights are taken over under the federal law, čl. 64 does not yet compose the board. Čl. 234 st. 3:
  "Do preuzimanja osnivačkih prava … osnivačka prava nad tim zdravstvenim ustanovama vrše organi nadležni po propisima
  koji su važili do dana stupanja na snagu ovog zakona."; st. 4: "Od dana preuzimanja osnivačkih prava … vlada kantona …
  imenovaće organe upravljanja, rukovođenja i nadzora zdravstvene ustanove u skladu s ovim zakonom". The governing board
  is the organ of management (čl. 64 st. 1; cantonal čl. 14 st. 1 "Organ upravljanja").
* After a takeover the UKC is not an institution "u svojini kantona" (čl. 64 st. 4) but one of the canton and the
  Federation together (st. 3): a university clinical hospital can be founded only by "Jedan ili više kantona i Federacija,
  zajedno" (čl. 53 st. 3; the canton's own list in st. 4 has "bolnice" only; TK Zakon o zdravstvenoj zaštiti 12/25
  čl. 49 st. (2), (3) likewise), and TK čl. 221 st. (2) gives the UKC that status. The only takeover so far (the
  Assembly's decision of 2013, repealed in 2023) was with the Federation.

So čl. 64 st. 4 governs the UKC in neither state. What the rejection rests on is shown by the controls: without čl. 234
st. 4, or if the canton alone could take the UKC over, the two compositions would collide.

The other reading, that the law of 1997 was itself the takeover, is not followed: čl. 234 st. 1 speaks of a takeover to be
made within 24 months of the federal law, by a decision under st. 2, and both the Assembly (2013) and TK čl. 221 st. (3)
("До преузимања оснивачких права") treat the rights over the UKC as still to be taken over.
-/

namespace BihLaw.Findings.Bih0973

open BihLaw

/-- The founder's rights over the UKC Tuzla under federal čl. 234, when a board is appointed. -/
inductive Rights where
  /-- Not taken over (čl. 234 st. 3): 2010–2013 and since the repeal of 2023. -/
  | notTaken
  /-- Taken over by the canton and the Federation together (2013–2023). -/
  | takenJointly
  /-- Taken over by the canton alone: not open for a university clinical hospital (čl. 53 st. 3, 4). -/
  | takenByCanton
  deriving DecidableEq, Repr

/-- A board, its members counted by whom they represent. -/
structure Board where
  /-- Members for the canton as founder. -/
  canton : Nat
  /-- Of these, from the cantonal ministry of health. -/
  ministry : Nat
  /-- Members for the Federation as founder. -/
  federation : Nat
  /-- Members from the staff of the institution. -/
  staff : Nat
  /-- Of these, health workers. -/
  healthWorkers : Nat
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02",
    article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Čl. 14 st. 1: "Organ upravljanja u Kliničkom centru je Upravni odbor, koji broji sedam članova …"; čl. 15 st. 1: "tri
člana iz reda zaposlenih u Kliničkom centru i četiri člana iz reda osnivača od kojih je jedan obavezno iz Ministarstva
zdravstva." No law repeals it; it is taken here to govern in every state, the assumption most favourable to a conflict. -/
def cantonal : Norm Rights Board :=
  { source := cantonSrc "čl. 14 st. 1, čl. 15 st. 1"
    enacted := 19970729
    scope := fun _ => True
    deontic := .duty fun _ b => b.staff = 3 ∧ b.canton + b.federation = 4 ∧ 1 ≤ b.ministry ∧ b.ministry ≤ b.canton }

/-- Čl. 64 st. 4: "Upravni odbor zdravstvene ustanove u svojini kantona ima pet članova i čine ga predstavnici: osnivača -
tri člana, od kojih jedan mora biti u ime kantonalnog ministarstva, stručnih radnika zdravstvenih ustanova - dva člana, od
kojih jedan mora biti iz reda zdravstvenih radnika." Scope: an institution not owned jointly with the Federation (st. 3).
Without the transitional clause. -/
def federalBare : Norm Rights Board :=
  { source := federalSrc "čl. 64 st. 4"
    enacted := 20100810
    scope := fun s => s ≠ .takenJointly
    deontic := .duty fun _ b => b.canton = 3 ∧ b.federation = 0 ∧ 1 ≤ b.ministry ∧ b.ministry ≤ b.canton ∧
      b.staff = 2 ∧ 1 ≤ b.healthWorkers ∧ b.healthWorkers ≤ b.staff }

/-- Čl. 234 st. 3–4: organs are appointed 'u skladu s ovim zakonom' only 'Od dana preuzimanja osnivačkih prava'. -/
def untilTakeover : Exception Rights :=
  { source := federalSrc "čl. 234 st. 3-4", holds := fun s => s = .notTaken }

/-- Čl. 64 st. 4 with the transitional clause. -/
def federal : Norm Rights Board := { federalBare with exceptions := [untilTakeover] }

/-- Čl. 64 st. 4 does not govern the UKC in any state open to a university clinical hospital. -/
theorem federal_not_applies (s : Rights) (h : s ≠ .takenByCanton) : ¬ federal.applies s := by
  intro ⟨hs, he⟩
  cases s with
  | notTaken => exact he untilTakeover (List.Mem.head _) rfl
  | takenJointly => exact hs rfl
  | takenByCanton => exact h rfl

/-- The rejection of BIH-0973: while the rights are not taken over čl. 234 st. 3–4 keeps čl. 64 from the board, and once
they are taken over with the Federation the UKC is under st. 3, not st. 4. -/
theorem not_genuine (s : Rights) (h : s ≠ .takenByCanton) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => federal_not_applies s h hg.1.2.1

/-! ## What the rejection rests on -/

theorem contents_clash (b : Board) (h1 : b.staff = 3) (h2 : b.staff = 2) : False := by omega

/-- Control: without čl. 234 st. 3–4 the compositions of three and two staff members would collide today. -/
theorem genuine_without_clause : GenuineConflict cantonal federalBare :=
  ⟨.notTaken, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (by intro h; cases h),
      fun b ⟨h1, h2⟩ => contents_clash b h1.1 h2.2.2.2.2.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: were the UKC taken over by the canton alone, and the law of 1997 left in force, they would collide. -/
theorem genuine_if_canton_alone : GenuineConflictAt cantonal federal .takenByCanton :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial,
      ⟨show Rights.takenByCanton ≠ .takenJointly by decide, by
        intro e he hh
        cases he with
        | head => exact absurd hh (show ¬ Rights.takenByCanton = .notTaken by decide)
        | tail _ h => cases h⟩,
      fun b ⟨h1, h2⟩ => contents_clash b h1.1 h2.2.2.2.2.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 64 st. 3 for a jointly owned hospital that is also the canton's general and cantonal hospital: two members for the
Federation, two for the canton, three for the professional staff, at least two of them health workers. -/
def JointBoard (b : Board) : Prop :=
  b.federation = 2 ∧ b.canton = 2 ∧ b.staff = 3 ∧ 2 ≤ b.healthWorkers ∧ b.healthWorkers ≤ b.staff

/-- Under st. 3 the numbers of 1997 can be met too, the four founders' members being two and two. -/
theorem joint_board_meets_both :
    ∃ b, JointBoard b ∧ b.staff = 3 ∧ b.canton + b.federation = 4 ∧ 1 ≤ b.ministry ∧ b.ministry ≤ b.canton :=
  ⟨⟨2, 1, 2, 3, 2⟩, by unfold JointBoard; decide, by decide⟩

end BihLaw.Findings.Bih0973
