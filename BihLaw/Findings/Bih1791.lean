import BihLaw.Defeasible

/-!
# BIH-1791: a registered association of a national minority that campaigns for the candidate it proposed for the seat reserved for minorities

* Izborni zakon Bosne i Hercegovine (IZ; Službeni glasnik BiH 23/01 to 24/24) čl. 13.14 st. 4 tač. a: 'Pravo prijave za učešće na izborima za popunu
  garantiranih mandata za pripadnike nacionalnih manjina ima i: a) registrirano udruženje …'; st. 5: the candidates it proposes have the status of an
  independent candidate; st. 18: the general provisions of the law apply to the rest.
* IZ čl. 7.1a: 'Kandidati političkih stranaka, koalicija, liste nezavisnih kandidata, kao i nezavisni kandidati i drugi učesnici u izbornom procesu,
  imaju potpunu slobodu da tokom izborne kampanje vrše izborne aktivnosti na teritoriji cijele Bosne i Hercegovine.'
* FBiH Zakon o udruženjima i fondacijama (ZUF; Službene novine Federacije BiH 45/02) čl. 3 st. 3: 'Ciljevi i djelatnost udruženja ili fondacije ne mogu
  uključivati angažiranje u predizbornoj kampanji političkih stranaka i kandidata, …'

**Whether the right to propose reaches a campaign** (the question of the issue): not by čl. 13.14 alone, which speaks of the application and the proposal
(`no_collision_if_only_application`). It does by čl. 7.1a. An association that has applied 'za učešće na izborima' is a participant in the election
process, one of the 'drugi učesnici' beside the parties and candidates, and during the campaign it has full freedom of election activity. The
activity proper to the campaign is presenting the candidates to the voters (čl. 1.1a tač. 7, 33).

**The readings not followed.** (1) Čl. 7.1b st. 1 gives the right to 'voditi izbornu kampanju' to parties, coalitions, lists and independent candidates and
does not name associations; it does not limit the wider čl. 7.1a. (2) 'Kandidata' in ZUF čl. 3 st. 3 could mean only the candidates of others; the text
makes no such difference, and the next words forbid 'finansiranje kandidata' without one either.

**Priority.** Two legal orders, neither law yielding to the other.
-/

namespace BihLaw.Findings.Bih1791

open BihLaw

/-- An association in the days of the campaign for a municipal council (IZ čl. 1.1a tač. 7). -/
structure Association where
  /-- Entered in a register of associations under the ZUF. -/
  registeredInFederation : Bool
  /-- It is an association of a national minority (IZ čl. 13.14 st. 4 tač. a). -/
  ofNationalMinority : Bool
  /-- It applied to take part in the election to the guaranteed seat, and its candidate was approved (IZ čl. 13.14 st. 4 to 7). -/
  takesPart : Bool

inductive Act where
  /-- It presents the candidate it proposed to the voters and asks for their votes. -/
  | campaignForOwnCandidate
  /-- It leaves the campaign to the candidate. -/
  | noCampaign
  deriving DecidableEq, Repr

/-- IZ čl. 7.1a with čl. 13.14 st. 4 tač. a and st. 18 (quoted above). Conditions encoded: a registered association of a national minority that takes part in
the election; the days of the campaign are in the situation type. `enacted` is left out: the act that wrote the article was not traced, and the date decides
nothing between two legal orders. -/
def electionActivity : Norm Association Act :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
        article := "čl. 7.1a" }
    scope := fun s => s.registeredInFederation = true ∧ s.ofNationalMinority = true ∧ s.takesPart = true
    deontic := .permission fun _ _ => True }

/-- ZUF čl. 3 st. 3 (quoted above). Condition encoded: an association under the ZUF. In force 28. 9. 2002 (čl. 57). -/
def noCampaigning : Norm Association Act :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
        gazette := "Službene novine Federacije BiH 45/02", article := "čl. 3 st. 3" }
    enacted := 20020928
    scope := fun s => s.registeredInFederation = true
    deontic := .duty fun _ a => a = .noCampaign }

/-- Witness: an association of Roma registered in the Federation applied for the guaranteed seat in a municipal council; its candidate is on the special
list, and in the campaign it presents the candidate to the voters. -/
def witness : Association := { registeredInFederation := true, ofNationalMinority := true, takesPart := true }

/-- The state law leaves the association, as a participant in the election, free to campaign; the federal law forbids it as an association. -/
theorem conflict : GenuineConflict electionActivity noCampaigning :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .campaignForOwnCandidate, trivial, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The narrower reading: associations are no 'drugi učesnici' of čl. 7.1a, and čl. 13.14 gives them the application and the proposal only, with no word
on a campaign. -/
def applicationOnly : Norm Association Act :=
  { electionActivity with deontic := .permission fun _ a => a = .noCampaign }

theorem no_collision_if_only_application (s : Association) : ¬ Collide applicationOnly noCampaigning s :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha

end BihLaw.Findings.Bih1791
