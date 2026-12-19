import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0276, cross-check (MH-634)

Second formalization, written without reading `BihLaw.Findings.Bih0276` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 26/24, no amending law) and
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07 with 59/09
applied by hand; 59/09 changed only čl. 6 and čl. 61).

**The cantonal law.** Zakon o visokom obrazovanju na području USK (26/24):

* čl. 96 st. 1 tač. e: "Period na koji se bira akademsko osoblje na univerzitetu je: … e) lektor – na period od
  pet godina s mogućnošću ponovnog izbora bez ograničavanja broja izbora;"
* čl. 90 st. 5 tač. a: lektor is an associate title (saradničko zvanje) at a university; čl. 91 st. 1 tač. c: "za
  lektora može biti biran kandidat koji ima završen drugi ciklus studija, odnosno naučni stepen magistra nauka";
  čl. 95 st. 3: "Prilikom izbora u isto zvanje nastavnik i saradnik moraju ispuniti minimalno 50% uslova koji su
  propisani za izbor u više zvanje …".
* čl. 139 st. 1: those holding a title on the day the law entered into force keep it until their period ends;
  st. 2: "Započeti izbor u zvanje … prema propisima koji su važili do dana stupanja na snagu ovog Zakona okončat
  će se prema tim propisima, …" (`Exception`).
* čl. 1 st. 2: the law sets the principles and standards "u skladu sa relevantnim odredbama i principima Okvirnog
  zakona" — a statement of purpose, not a clause by which čl. 96 yields to the framework law.

**The state law.** Okvirni zakon o visokom obrazovanju u BiH (59/07, 59/09):

* čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: … lektor na period od pet godina
  bez mogućnosti reizbora;"
* čl. 27 st. 2: the university awards the title lektor; čl. 28: "lektor: stepen drugog ciklusa (magisterij)".
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s
  odredbama ovog zakona …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom" — the
  lektor's period is regulated.

**Readings.**

* "s mogućnošću ponovnog izbora" is a permission: a lektor whose five-year period ends may lawfully be elected
  again to the title; "bez mogućnosti reizbora" a prohibition of that re-election.
* "reizbor" / "ponovni izbor" mean the same thing: election to the same title on the expiry of the period.
* The cantonal re-election is subject to the conditions for the title and to čl. 95 st. 3 (a fact of the
  situation, met in the witness); the state prohibition applies whatever conditions are met.

**The collision.** A lektor at a university in the canton, elected for five years under the 2024 law, whose
period ends; a re-election procedure begun under that law; the lektor meets the conditions for re-election. USK
čl. 96 st. 1 tač. e allows the re-election; state čl. 33 st. 1 forbids it (`conflict`).

**Priority.** Cantonal against state law; neither yields: genuine (`unsettled_of_order_ne`).

**Controls.** An election begun under the earlier law is taken out of the cantonal norm by čl. 139 st. 2
(`no_collision_old_procedure`); a first election as lektor is no re-election and falls under neither
(`no_collision_first_election`).
-/

namespace BihLaw.Findings.Bih0276CrossCheck

open BihLaw

/-- Academic titles at a university, as far as they matter here. -/
inductive Title where
  | lektor
  | other
  deriving Repr, DecidableEq

/-- An election of a member of the academic staff. -/
structure Situation where
  title : Title
  atUniversity : Bool
  /-- the election is a re-election to the same title on the expiry of the period ("reizbor") -/
  reelection : Bool
  /-- the candidate meets the conditions for (re-)election (čl. 91 st. 1 tač. c, čl. 95 st. 3) -/
  meetsConditions : Bool
  /-- the election began under the regulations in force before the 2024 law (čl. 139 st. 2) -/
  begunUnderEarlierLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is elected. -/
structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- USK čl. 96 st. 1 tač. e: "lektor – na period od pet godina s mogućnošću ponovnog izbora bez ograničavanja
broja izbora". Conditions: a lektor at a university; re-election to the title; the conditions for it are met.
Allows the election. Exception (čl. 139 st. 2): an election begun under the earlier regulations. -/
def uskReelection : Norm Situation Conduct :=
  { source := uskSrc "čl. 96 st. 1 tač. e",
    scope := fun s => s.title = .lektor ∧ s.atUniversity = true ∧ s.reelection = true ∧
      s.meetsConditions = true,
    exceptions := [{ source := uskSrc "čl. 139 st. 2", holds := fun s => s.begunUnderEarlierLaw = true }],
    deontic := .permission fun _ c => c.elect = true }

/-- State čl. 33 st. 1: "lektor na period od pet godina bez mogućnosti reizbora". Conditions: a lektor at a
university; re-election to the title. Duty: not elected. -/
def stateNoReelection : Norm Situation Conduct :=
  { source := stateSrc "čl. 33 st. 1",
    scope := fun s => s.title = .lektor ∧ s.atUniversity = true ∧ s.reelection = true,
    deontic := .duty fun _ c => c.elect = false }

/-- The witness: the re-election of a lektor at a university in the canton whose five-year period under the 2024
law ends, begun under that law, the conditions met. -/
def witness : Situation :=
  { title := .lektor, atUniversity := true, reelection := true, meetsConditions := true,
    begunUnderEarlierLaw := false }

theorem collide : Collide uskReelection stateNoReelection witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, fun e he => by cases he⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · intro e he
    simp [uskReelection] at he
    subst he
    intro h; cases h
  · intro h; cases h

theorem unsettled : ¬ Settled uskReelection stateNoReelection ∧ ¬ Settled stateNoReelection uskReelection :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The re-election of a lektor at a university in the canton on the expiry of the five-year period, begun
under the 2024 law, the conditions met: USK čl. 96 st. 1 tač. e allows it, state čl. 33 st. 1 forbids it.
Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskReelection stateNoReelection :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- An election begun under the earlier law is excepted from the cantonal norm (čl. 139 st. 2). -/
theorem no_collision_old_procedure :
    ¬ Collide uskReelection stateNoReelection { witness with begunUnderEarlierLaw := true } := by
  intro ⟨ha, _, _⟩
  exact ha.2 _ (List.Mem.head _) rfl

/-- A first election as lektor is no re-election: neither norm governs. -/
theorem no_collision_first_election :
    ¬ Collide uskReelection stateNoReelection { witness with reelection := false } := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2.2.1 (by decide)

end BihLaw.Findings.Bih0276CrossCheck
