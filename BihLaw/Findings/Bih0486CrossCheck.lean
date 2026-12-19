import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0486, cross-check (MH-612)

Second formalization, written without reading `BihLaw.Findings.Bih0486` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22), čl. 96:

* st. 1: "Porezna uprava dužna je, na zahtjev poreznih obveznika, davati mišljenja i odgovore na pitanja u vezi sa
  primjenom propisa kojima se reguliraju porezi, doprinosi i takse, a za čiju naplatu i kontrolu je nadležna."
* st. 2: "Način i postupak davanja mišljenja iz prethodnog stava propisat će ministar podzakonskim aktom …".
* čl. 95 st. 3: "Podzakonski akti Ministarstva ne mogu biti u suprotnosti sa poreznim zakonima …".

*Reading.* St. 1: a request by a taxpayer, on the application of the regulations on taxes, contributions or fees
the Tax Administration collects and controls; no exception, in the article or elsewhere in the law. Duty: give the
opinion or answer. St. 2 delegates the manner and the procedure ("način i postupak"), read as not a power to
withhold the opinion in a class of cases.

**Bylaw.** Pravilnik o mišljenjima Porezne uprave (Službene novine Federacije BiH 32/24, 67/24):

* čl. 5: "Porezno mišljenje predstavlja svaki savjet, informaciju ili uputu koja se daje određenom poreznom
  obvezniku … u vezi sa njihovom poreznom situacijom."
* čl. 24 st. 1: "Porezna uprava izdaje specifično porezno mišljenje po zahtjevu poreznog obveznika u slučaju
  predočenog specifičnog pitanja iz nadležnosti Porezne uprave …"; st. 2: "Specifično porezno mišljenje predstavlja
  odgovor Porezne uprave …"; st. 3: "Specifično porezno mišljenje ne može biti izdato ako: … b) je u toku ili
  inspekcijski nadzor ili postupak pred drugostepenim organom ili sudom." Čl. 28 st. 1 ties the proceeding to the
  question ("a koje se odnose na pitanje za koje se traži mišljenje").
* čl. 17 st. 1: "Porezna uprava ne izdaje mišljenje ako: … b) se Zahtjev za prethodno porezno mišljenje odnosi na
  predmet započetog nadzora ili razreza ili predmet sudskog postupka, ili postupka povodom pravnih lijekova u kojem
  sudjeluje podnosilac zahtjeva kao stranka;".

*Reading.* Any advice given to a taxpayer on its own concrete question is a tax opinion (čl. 5), and the bylaw's
answer to such a question is the specific opinion (čl. 24 st. 1–2), or for an intended transaction the advance
opinion (čl. 6 st. 1, čl. 16); the general opinion is the Ministry's, not an answer to a taxpayer (čl. 6 st. 2,
čl. 31). So where an inspection on the question is under way, the bylaw leaves no form in which the Tax
Administration may answer. Duty (prohibition): do not answer.

**Priority.** Law and its implementing bylaw (law čl. 96 st. 2), FBiH; no yielding clause in either. Different
ranks: genuine.

**Conduct.** Whether the Tax Administration gives the taxpayer an opinion or answer on the question.
-/

namespace BihLaw.Findings.Bih0486CrossCheck

open BihLaw

/-- A taxpayer's request for an opinion. -/
structure Situation where
  /-- the requester is a taxpayer (law; bylaw čl. 3 tač. a) -/
  taxpayer : Bool
  /-- the request concerns the application of regulations on taxes, contributions or fees the Tax
  Administration collects and controls -/
  onItsRegulations : Bool
  /-- a concrete question about the requester's own tax situation (bylaw čl. 24 st. 1, čl. 5) -/
  concreteQuestion : Bool
  /-- the question concerns an intended (future) transaction (bylaw čl. 16 st. 1, čl. 17 st. 1 tač. a) -/
  futureTransaction : Bool
  /-- an inspection on the question is under way, the requester a party to it -/
  inspectionOnQuestion : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the Tax Administration gives an opinion or answer on the question -/
  answers : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o mišljenjima Porezne uprave",
    gazette := "Službene novine Federacije BiH 32/24, 67/24", article }

/-- Law čl. 96 st. 1: "Porezna uprava dužna je, na zahtjev poreznih obveznika, davati mišljenja i odgovore na
pitanja u vezi sa primjenom propisa kojima se reguliraju porezi, doprinosi i takse, a za čiju naplatu i kontrolu je
nadležna." Conditions: a taxpayer's request on those regulations. Duty: answer. -/
def lawAnswer : Norm Situation Conduct :=
  { source := zakon "čl. 96 st. 1",
    scope := fun s => s.taxpayer = true ∧ s.onItsRegulations = true,
    deontic := .duty fun _ c => c.answers = true }

/-- Bylaw čl. 24 st. 3 tač. b (with st. 1, st. 2, čl. 28 st. 1): "Specifično porezno mišljenje ne može biti
izdato ako: … b) je u toku ili inspekcijski nadzor ili postupak pred drugostepenim organom ili sudom." Conditions:
a taxpayer's concrete question within the Administration's competence, an inspection on it under way. Duty: do
not answer. -/
def bylawSpecificBar : Norm Situation Conduct :=
  { source := pravilnik "čl. 24 st. 3 tač. b",
    scope := fun s => s.taxpayer = true ∧ s.onItsRegulations = true ∧ s.concreteQuestion = true ∧
      s.inspectionOnQuestion = true,
    deontic := .duty fun _ c => c.answers = false }

/-- Bylaw čl. 17 st. 1 tač. b: "Porezna uprava ne izdaje mišljenje ako: … b) se Zahtjev za prethodno porezno
mišljenje odnosi na predmet započetog nadzora …". Conditions: a taxpayer's question on an intended transaction,
the subject of a started inspection in which the requester is a party. Duty: do not answer. -/
def bylawAdvanceBar : Norm Situation Conduct :=
  { source := pravilnik "čl. 17 st. 1 tač. b",
    scope := fun s => s.taxpayer = true ∧ s.onItsRegulations = true ∧ s.concreteQuestion = true ∧
      s.futureTransaction = true ∧ s.inspectionOnQuestion = true,
    deontic := .duty fun _ c => c.answers = false }

/-- A company under a corporate-income-tax inspection asks how the deduction under inspection is to be treated. -/
def witness : Situation :=
  { taxpayer := true, onItsRegulations := true, concreteQuestion := true, futureTransaction := false,
    inspectionOnQuestion := true }

theorem clash_duties {s : Situation} {a b : Norm Situation Conduct}
    (ha : a.deontic = .duty fun _ c => c.answers = true) (hb : b.deontic = .duty fun _ c => c.answers = false) :
    Deontic.Clash a.deontic b.deontic s := by
  rw [ha, hb]
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

theorem unsettled : ¬ Settled lawAnswer bylawSpecificBar ∧ ¬ Settled bylawSpecificBar lawAnswer :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a company, a taxpayer of the corporate income tax the Tax Administration collects and controls,
asks for an opinion on the tax treatment of an item while an inspection of that very item is under way. Law
čl. 96 st. 1 obliges the Administration to answer; bylaw čl. 24 st. 3 tač. b says the specific opinion, the
bylaw's answer to such a question, cannot be issued. Law against bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict lawAnswer bylawSpecificBar :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash_duties rfl rfl⟩,
    unsettled⟩

/-- The same for an advance opinion on an intended transaction that is the subject of a started inspection
(bylaw čl. 17 st. 1 tač. b). This one rests on the reading that čl. 17 st. 1 tač. b bars any answer: on such a
question a specific opinion is also a form of answer, and čl. 24 st. 3 tač. b bars it too, so in substance it is the
law against both bars together (noted at the comparison, MH-612; the finding is certified on `conflict`). -/
theorem conflict_advance : GenuineConflict lawAnswer bylawAdvanceBar :=
  ⟨{ witness with futureTransaction := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, clash_duties rfl rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with no inspection on the question, the bar does not apply; no collision. -/
theorem no_collision_no_inspection :
    ¬ Collide lawAnswer bylawSpecificBar { witness with inspectionOnQuestion := false } := by
  intro ⟨_, ⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0486CrossCheck
