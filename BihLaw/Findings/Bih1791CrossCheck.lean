import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1791, cross-check (MH-1588)

Second formalization, written without reading `BihLaw.Findings.Bih1791` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/state/izborni-zakon-bosne-i-hercegovine/` and `corpus/fbih/zakon-o-udruzenjima-i-fondacijama/`.

**The state law** (Izborni zakon BiH):

* čl. 7.1a: "Kandidati političkih stranaka, koalicija, liste nezavisnih kandidata, kao i nezavisni kandidati i drugi
  učesnici u izbornom procesu, imaju potpunu slobodu da tokom izborne kampanje vrše izborne aktivnosti na teritoriji
  cijele Bosne i Hercegovine."
* čl. 13.14 st. 4 tač. a: "Pravo prijave za učešće na izborima za popunu garantiranih mandata za pripadnike nacionalnih
  manjina ima i: a) registrirano udruženje ili drugi registrirani organizirani oblik djelovanja nacionalnih manjina".
* čl. 13.14 st. 5: the candidates it proposes "imaju status nezavisnog kandidata". St. 7: the Central Election Commission
  certifies each candidacy. St. 18: the general provisions of the law apply to the rest.
* čl. 1.13: the application for certification to take part includes a statement signed for the registered association.
* čl. 1.1a tač. 7: the campaign runs from 30 days before the election to 24 hours before the polls open.

**The federal law** (45/02):

* čl. 3 st. 3: "Ciljevi i djelatnost udruženja ili fondacije ne mogu uključivati angažiranje u predizbornoj kampanji
  političkih stranaka i kandidata, prikupljanje sredstava za političke stranke i njihove kandidate i finansiranje
  kandidata, odnosno političkih stranaka."
* čl. 31 st. 3: aims or activity against čl. 3 st. 3 are a ground to refuse registration. Čl. 51 st. 1 tač. 1: a fine.

**Readings.**

* 'drugi učesnici u izbornom procesu': an association that has applied under čl. 13.14 st. 4 and whose candidate is
  certified takes part in the election in its own name ('prijava za učešće na izborima'), so it is one of them. The
  definition of the campaign (čl. 1.1a tač. 7) names political subjects, and an association is not in the list
  of tač. 1; its candidate is, as an independent candidate. Čl. 7.1a is wider than that list by its own words 'i drugi
  učesnici'. `no_collision_if_not_participant` shows that the conflict rests on this reading.
* 'kandidata' in čl. 3 st. 3 is any candidate, not only one of a party: the next words speak of parties 'i njihove
  kandidate', these do not. The minority candidate is an independent candidate.
* 'Djelatnost' covers what the association does, not only what its statute says: čl. 51 st. 1 tač. 1 fines an
  association that *carries out* ('obavlja') activities contrary to čl. 3 st. 3.
* Čl. 3 st. 3 does not forbid the application itself; only the campaign is part of the collision.

**Priority.** Two legal orders. Neither article yields. The election law has no clause on entity laws. That the entity must
respect state law on elections may tell which norm to apply; it does not settle the pair.
-/

namespace BihLaw.Findings.Bih1791CrossCheck

open BihLaw

/-- One association at one moment of a municipal election. -/
structure Situation where
  /-- entered in a register of associations under the federal law -/
  registriranoUFBiH : Bool
  /-- an association of a national minority (čl. 13.14 st. 4 tač. a) -/
  nacionalneManjine : Bool
  /-- a seat reserved for national minorities is filled at this election (čl. 13.14 st. 2) -/
  garantiraniMandat : Bool
  /-- the association has applied to take part (čl. 13.14 st. 4, čl. 1.13) -/
  prijava : Bool
  /-- the Central Election Commission has certified its candidate (čl. 13.14 st. 7) -/
  kandidatOvjeren : Bool
  /-- the campaign period is running (čl. 1.1a tač. 7) -/
  kampanjaTraje : Bool

/-- What the association does. -/
inductive Postupak where
  /-- campaigns for the candidate it proposed: meetings, posters, calls to vote -/
  | vodiKampanju
  | suzdrzavaSe
  deriving Repr, DecidableEq

/-- The association takes part in the election: it has the right to apply, has applied, and its candidate is certified
(čl. 13.14 st. 4 tač. a and st. 7). -/
def ucesnik (s : Situation) : Prop :=
  s.registriranoUFBiH = true ∧ s.nacionalneManjine = true ∧ s.garantiraniMandat = true ∧ s.prijava = true ∧
    s.kandidatOvjeren = true

def stateSource : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := "čl. 7.1a, čl. 13.14 st. 4 tač. a" }

def federalSource : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o udruženjima i fondacijama"
    gazette := "Službene novine Federacije BiH 45/02"
    article := "čl. 3 st. 3" }

/-- State čl. 7.1a with čl. 13.14 st. 4 tač. a: a participant in the election is free to carry out election activities
while the campaign lasts. -/
def freeToCampaign : Norm Situation Postupak :=
  { source := stateSource
    scope := fun s => ucesnik s ∧ s.kampanjaTraje = true
    deontic := .permission fun _ _ => True }

/-- Federal čl. 3 st. 3: the activity of an association may not include engagement in the campaign of a candidate. It
applies to every association under the federal law. -/
def noCampaign : Norm Situation Postupak :=
  { source := federalSource
    enacted := 20020928
    scope := fun s => s.registriranoUFBiH = true
    deontic := .duty fun _ c => c ≠ .vodiKampanju }

/-- An association of a national minority registered in the Federation has applied for the reserved seat in a municipal
council, its candidate is certified, and the campaign is running. -/
def witness : Situation :=
  { registriranoUFBiH := true
    nacionalneManjine := true
    garantiraniMandat := true
    prijava := true
    kandidatOvjeren := true
    kampanjaTraje := true }

/-- **The conflict.** In `witness` the association takes part in the election under čl. 13.14 st. 4 tač. a, so čl. 7.1a of
the state law leaves it free to campaign for its candidate. It is an association under the federal law, whose čl. 3
st. 3 forbids engagement in the campaign of candidates. -/
theorem conflict : GenuineConflict freeToCampaign noCampaign :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .vodiKampanju, trivial, fun h => h rfl⟩,
    unsettled_of_order_ne (by simp [freeToCampaign, noCampaign, stateSource, federalSource]) (fun h => h) (fun h => h)⟩

/-- Control: an association that does not take part in the election has no freedom under čl. 7.1a, and nothing
collides. -/
theorem no_collision_if_not_participant (s : Situation) (h : ¬ ucesnik s) : ¬ Collide freeToCampaign noCampaign s :=
  fun hc => h hc.1.1.1

end BihLaw.Findings.Bih1791CrossCheck
