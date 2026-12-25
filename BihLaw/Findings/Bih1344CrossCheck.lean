import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1344, cross-check (MH-1327): filling a vacant employee post without an internal advertisement

Second formalization, written without reading `BihLaw.Findings.Bih1344` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/`.

* Posavina čl. 61 st. 1: the head "prvo razmatra može li na to radno mjesto premjestiti namještenika koji se nalazi u
  istom tijelu državne službe". Čl. 62 st. 1: "Ako se upražnjeno radno mjesto namještenika ne popuni na način
  predviđen člankom 61. ovog Zakona, popunjavanje upražnjenog radnog mjesta obavit će se putem javnog natječaja."
  Čl. 62 st. 3: before publishing it, the head of a cantonal body "dužan je pribaviti prethodnu suglasnost Vlade".
* FBiH čl. 19 st. 1 has the same first step (transfer within the body). Čl. 21 st. 1: "Popuna upražnjenog radnog mjesta u
  organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog organa državne službe o čemu se objavljuje
  interni oglas." Čl. 23 st. 1: "Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda
  se popuna tog radnog mjesta vrši putem javnog oglašavanja."

Posavina čl. 72 also extends the agreed take-over of čl. 25 to employees, but it needs no advertisement and čl. 62 st. 1
does not make it a step before the competition.

Priority: the norms are of different legal orders and neither gives way to the other (Posavina čl. 72 "ako ovim
Zakonom nije drugačije propisano" speaks of its own articles only; the special laws of Posavina čl. 81 and FBiH čl. 73
concern other services), so nothing settles the collision (`unsettled_of_order_ne`). FBiH čl. 79 told the cantons to
repeal their laws on employees ("staviti van snage svoje zakone kojima su uređeni radni odnosi namještenika u
kantonalnim, općinskim i gradskim organima državne službe"); it is no clause on which of two norms to apply.
-/

namespace BihLaw.Findings.Bih1344CrossCheck

open BihLaw

/-- Where the employee works. Posavina čl. 1 st. 2: "Pod tijelima državne službe … podrazumjevaju se županijska i
općinska tijela uprave." FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i
općina". The services to which both laws apply only correspondingly (Posavina čl. 81, FBiH čl. 73) are left out of
the type, so of both norms alike. -/
inductive Body where
  | posavinaCanton
  | posavinaMunicipality
  | elsewhereInFederation
  deriving Repr, DecidableEq

/-- Posavina čl. 1 st. 1 and 3 and 4, čl. 6 st. 4 ("Ovaj Zakon se ne primjenjuje na policijske službenike
Županije."); FBiH čl. 3 ("Namještenici su osobe koje u organima državne službe obavljaju poslove utvrđene u popisu
iz člana 6. ovog Zakona."). -/
inductive Status where
  | employee
  | civilServant
  | police
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of one of its municipalities. -/
def Body.inPosavina : Body → Bool
  | .elsewhereInFederation => false
  | _ => true

def posavinaSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A vacant post in an administrative body that is to be filled.
`transferFailed`: it was not filled by transfer within the body. `openEnded`: for an indefinite term.
`governmentConsent`: the canton's Government consented to the filling. The last three fields are the cases in which the
federal law fills a post without advertisement. -/
structure Vacancy where
  body : Body
  status : Status
  transferFailed : Bool
  openEnded : Bool
  governmentConsent : Bool
  reserveListAfterFailedProbation : Bool
  traineePassedExam : Bool
  redundantEmployeePlaced : Bool
  deriving Repr, DecidableEq

/-- How the post is filled: `takeoverByInternalAd`, or `publicCompetition` with whether an internal advertisement was
published before it and did not fill the post. -/
inductive Filling where
  | takeoverByInternalAd
  | publicCompetition (internalAdFailedBefore : Bool)
  deriving Repr, DecidableEq

/-- Posavina čl. 62 st. 1 (quoted above), with čl. 1 (employees of cantonal and municipal bodies) and čl. 62 st. 3 (the
Government's consent, only for cantonal bodies). Once the transfer of čl. 61 has not filled the post, the public
competition may be held, with or without an earlier internal advertisement: the law asks for none. -/
def posavina : Norm Vacancy Filling :=
  { source := posavinaSrc "čl. 62 st. 1", enacted := 20131128,
    scope := fun v => v.body.inPosavina = true ∧ v.status = .employee ∧ v.transferFailed = true ∧
      (v.body = .posavinaCanton → v.governmentConsent = true),
    deontic := .permission fun _ c => ∃ b, c = .publicCompetition b }

/-- FBiH čl. 21 st. 1 and čl. 23 st. 1 (quoted above), with čl. 1 and 3 (employees in bodies of every level) and čl. 19
st. 1 (transfer first). Fixed-term posts are outside: čl. 30 st. 7 sends them to čl. 23 to 26, not to čl. 21.
Exceptions: čl. 29 st. 1 (next candidate of the reserve list after an unsatisfactory probation), čl. 38 (a trainee who
passed the exam is appointed "bez javnog oglasa"), čl. 39 st. 3 tač. 1 and 2 (placing a redundant employee). -/
def fbih : Norm Vacancy Filling :=
  { source := fbihSrc "čl. 21 st. 1", enacted := 20050816,
    scope := fun v => v.status = .employee ∧ v.transferFailed = true ∧ v.openEnded = true,
    exceptions :=
      [{ source := fbihSrc "čl. 29 st. 1", holds := fun v => v.reserveListAfterFailedProbation = true },
       { source := fbihSrc "čl. 38", holds := fun v => v.traineePassedExam = true },
       { source := fbihSrc "čl. 39 st. 3", holds := fun v => v.redundantEmployeePlaced = true }],
    deontic := .duty fun _ c => c = .takeoverByInternalAd ∨ c = .publicCompetition true }

/-- A permanent employee post in a cantonal administrative body, not filled by internal transfer; the Government has
consented to filling it, and none of the federal exceptions is present. -/
def witness : Vacancy :=
  { body := .posavinaCanton, status := .employee, transferFailed := true, openEnded := true,
    governmentConsent := true, reserveListAfterFailedProbation := false, traineePassedExam := false,
    redundantEmployeePlaced := false }

/-- In the witness the head may, under Posavina čl. 62 st. 1, go straight to the public competition; FBiH čl. 21 st. 1
and 23 st. 1 allow it only after an internal advertisement has failed. Both laws govern a cantonal employee post. -/
theorem conflict : GenuineConflict posavina fbih := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun _ => rfl⟩
  · exact ⟨⟨rfl, rfl, rfl⟩, by simp [fbih, witness]⟩
  · exact ⟨.publicCompetition false, ⟨false, rfl⟩, by simp⟩

/-- A control: a public competition held after a failed internal advertisement honours both laws. The conflict is about
the omitted step, not about the competition. -/
theorem competition_after_internal_ad_honours_both :
    (∃ b, Filling.publicCompetition true = .publicCompetition b) ∧
      (Filling.publicCompetition true = .takeoverByInternalAd ∨
        Filling.publicCompetition true = .publicCompetition true) :=
  ⟨⟨true, rfl⟩, Or.inr rfl⟩

end BihLaw.Findings.Bih1344CrossCheck
