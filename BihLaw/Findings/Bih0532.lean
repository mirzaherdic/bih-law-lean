import BihLaw.Defects

/-!
# BIH-0532: the deputy of an independent candidate has powers only "u slučaju kada naslijedi mandat izabranog kandidata, u skladu sa članom 9.10" (Izborni zakon BiH čl. 10.3 st. 2, 11.3 st. 2)

Izborni zakon Bosne i Hercegovine (Službeni glasnik BiH 23/01 … 24/24). Rejected candidate, proved here (MH-560).

čl. 10.3 st. 2: "Svaki nezavisni kandidat za mandat u izbornoj jedinici kandidira se sa zamjenikom na jednoj
kandidatskoj listi. Zamjenik nema nikakvih ovlaštenja ili nadležnosti, osim u slučaju kada naslijedi mandat
izabranog kandidata, u skladu sa članom 9.10 ovog zakona." (čl. 11.3 st. 2, National Assembly of RS, the same.)
The candidate claimed the exception has no case: čl. 9.10 st. 1 governs only "Ako mandat kandidata političke stranke
ili koalicije prestane u skladu s odredbama člana 1.10", and an independent's mandate that ends stays vacant (čl. 9.9,
10.8 st. 1, 11.8 st. 1).

**Why the claim fails.** čl. 4.20 sends to čl. 9.10 a mandate that is refused, not ended: "Ako је kandidat u
potpunosti lišen poslovne sposobnosti, ili оdbiје mandat nakon ovjere izbornih rezultata od Centralne izborne
komisije BiH, ime tog kandidata briše se s kandidatske liste i mandat se dodjeljuje u skladu s članom 9.10, osim za
liste u kantonima i općinama gdje se mandati dodjeljuju u skladu s članom 13.5 ovog zakona." A refusal after the
results are certified is not one of the grounds of čl. 1.10 st. 1 (the mandate never ran), so čl. 9.9 and 10.8 st. 1
do not reach it. An elected independent candidate stands "sa zamjenikom na jednoj kandidatskoj listi" (čl. 10.3 st.
2); if he refuses the mandate, his name is struck from that list and the mandate is allocated "u skladu s članom
9.10", whose st. 1 gives it to "sljedećem kandidatu sa liste iste izborne jedinice": the deputy, the only other name
on the list. The House of Representatives of the Federation and the National Assembly of RS are not the cantonal and
municipal lists of the exception. So the deputy does succeed to the elected candidate's mandate in accordance with čl.
9.10 (`live`, on the reading with čl. 4.20). Only if čl. 9.10 is read with its own condition alone, leaving čl. 4.20
out, is the exception dead (`dead_without_4_20`): a candidate stands on one list only (čl. 4.2 tač. 2 "pojaviti se na
samo jednoj listi političke stranke, koalicije ili listi nezavisnih kandidata"), so the deputy is on no party's list.

History, from the Central Election Commission's copy of 23/01 (izbori.ba): the 2001 čl. 9.10 read "Ako mandat
nezavisnog kandidata prestane, u skladu s odredbama člana 1.10 ovog zakona, njegov zamjenik preuzima mandat koji je
imao nezavisni kandidat."; 24/06 replaced that rule (now čl. 9.9: the seat stays vacant) and renumbered čl. 9.11 (party
seats) as 9.10, leaving čl. 10.3 st. 2 and 11.3 st. 2 as written. The reference now names the party-seat article, but
through čl. 4.20 it still has a case.

Modelling choices. A situation is a person and a mandate allocated to them. The rule's condition is that the person
is the deputy of an independent candidate and succeeds to an elected candidate's mandate in accordance with čl. 9.10;
what "in accordance with čl. 9.10" covers is the reading.
-/

namespace BihLaw.Findings.Bih0532

open BihLaw

/-- How the elected candidate's mandate became free. -/
inductive Route where
  /-- it ended under čl. 1.10 -/
  | ended
  /-- the candidate refused it after the results were certified, or was wholly deprived of legal capacity (čl. 4.20) -/
  | refused
  deriving DecidableEq

/-- A person and an elected candidate's mandate allocated to them. -/
structure Situation where
  /-- the person runs as the deputy of an independent candidate (čl. 10.3 st. 2 first sentence) -/
  deputyOfIndependent : Bool
  /-- the elected candidate whose mandate is allocated is a candidate of a political party or coalition -/
  electedIsParty : Bool
  route : Route
  /-- the person is the next candidate on the elected candidate's list (čl. 9.10 st. 1 "sljedećem kandidatu sa liste
  iste izborne jedinice") -/
  nextOnList : Bool
  /-- one list (čl. 10.3 st. 2 with čl. 4.2 tač. 2): the deputy stands only on the independent candidate's list, so an
  elected candidate on whose list the deputy is next is that independent, not a party or coalition candidate -/
  oneList : deputyOfIndependent = true → nextOnList = true → electedIsParty = false

/-- What "u skladu sa članom 9.10" covers. -/
inductive Reading where
  /-- čl. 9.10 with its own condition only: a party or coalition candidate's mandate ended under čl. 1.10 -/
  | ownCondition
  /-- also the refused mandates čl. 4.20 allocates "u skladu s članom 9.10" -/
  | withCl420
  deriving DecidableEq

/-- The mandate is allocated to the person in accordance with čl. 9.10, on each reading. -/
def AllocatedUnder910 : Reading → Situation → Prop
  | .ownCondition, s => s.route = .ended ∧ s.electedIsParty = true ∧ s.nextOnList = true
  | .withCl420, s => (s.route = .ended ∧ s.electedIsParty = true ∧ s.nextOnList = true) ∨
      (s.route = .refused ∧ s.nextOnList = true)

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- čl. 10.3 st. 2, second sentence (quoted above), read as the power it grants by its exception.

Conditions encoded, joined: the person is the deputy of an independent candidate, and succeeds to the mandate of an
elected candidate in accordance with čl. 9.10. Allowed: exercising the powers of the mandate. -/
def powersAt (r : Reading) : Norm Situation Bool :=
  { source := src "čl. 10.3 st. 2",
    enacted := 20010927,
    scope := fun s => s.deputyOfIndependent = true ∧ AllocatedUnder910 r s,
    deontic := .permission fun _ _ => True }

/-- With čl. 4.20: an elected independent candidate refuses the mandate after certification, and it goes to his
deputy, next on their list. -/
def witness : Situation :=
  { deputyOfIndependent := true, electedIsParty := false, route := .refused, nextOnList := true,
    oneList := fun _ _ => rfl }

/-- The rejection of BIH-0532, proved: the exception has a case. -/
theorem live : ¬ DeadRule (powersAt .withCl420) :=
  not_deadRule_of_scope (s := witness) ⟨rfl, .inr ⟨rfl, rfl⟩⟩

/-- Control: read with čl. 9.10's own condition alone, the exception would have no case. -/
theorem dead_without_4_20 : DeadRule (powersAt .ownCondition) := by
  intro s ⟨hd, _, hp, hn⟩
  have := s.oneList hd hn
  rw [this] at hp
  exact Bool.noConfusion hp

end BihLaw.Findings.Bih0532
