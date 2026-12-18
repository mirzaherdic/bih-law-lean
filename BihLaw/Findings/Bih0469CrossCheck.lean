import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0469, cross-check (MH-576)

Second formalization, written without reading `BihLaw.Findings.Bih0469` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-576 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (the Tax Administration's unofficial consolidation of 15/16 and 15/20)
and `corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (its unofficial consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 6 st. 1: "Poslovnom jedinicom nerezidenta smatra se stalno mjesto poslovanja putem
  kojeg nerezidentno pravno lice obavlja poslovanje u cijelosti ili djelimično." St. 4: "Pojam stalno mjesto
  poslovanja obuhvaća i pružanje usluga, uključujući i savjetodavne usluge od pravnog lica putem zaposlenih ili
  drugog lica koje je u tu svrhu angažiralo pravno lice, ukoliko se djelatnost odnosi na isti ili povezani projekt
  u Federaciji u periodu ili periodima koji ukupno traju duže od tri mjeseca u bilo kojem dvanaestomjesečnom
  periodu." St. 5 ("Izuzetno od odredbi st. od (1) do (4)") takes out storage, display, delivery, purchasing,
  collecting information and other preparatory or auxiliary activities. St. 9: "Ako pravna lica iz stava (1) ovog
  člana ne podnose prijave kao obveznici poreza na dobit, Porezna uprava će … rješenjem utvrditi da su ta pravna
  lica obveznici poreza na dobit." čl. 3 st. 3 makes the business unit of a non-resident a taxpayer.
* čl. 35 st. 1: double-tax treaties "primjenjuju se kod oporezivanja dobiti ili prihoda nerezidenta i imaju
  prioritet u odnosu na odredbe ovog zakona".
* Pravilnik o primjeni Zakona o porezu na dobit čl. 11 st. 2 tač. c repeats the law's words ("u razdoblju ili
  razdobljima koji ukupno traju dulje od tri mjeseca u bilo kojem dvanaestomjesečnom razdoblju"), and st. 7 says
  how to count: "Razdoblje od tri mjeseca iz stava (2) tačka c) ovoga člana smatra se kontinuirano razdoblje u
  kojem jedan mjesec slijedi drugi, pri čemu se prekidi do sedam dana ne smatraju prekidom kontinuiteta." St. 10
  (persons posted from abroad who pay income tax are no business unit) only adds a case of no business unit; it
  does not take a case out of the Pravilnik's permission below, so it is not modelled.

**Reading.** Under the law a non-resident whose service activity on one project lasts in periods that total more
than three months within twelve months has a business unit and is a taxpayer for it: it must file as one (st. 4
with st. 9 and čl. 3 st. 3; the duty below). Under the Pravilnik the three months are counted only as one
continuous run (breaks of up to seven days aside); where there is no such run, st. 2 tač. c does not reach the
service activity, and the non-resident is allowed not to file as a taxpayer for it (the permission, read *a
contrario* from st. 2 tač. c with st. 7). The permission needs that no other ground of a business unit holds (a
fixed place, st. 2 tač. a; construction, tač. b; a dependent agent, st. 8); the law's duty here rests on st. 4
alone. čl. 3 st. 3 adds "i koja je rezident Federacije", a term čl. 5 defines for legal persons only; čl. 6 st. 9
makes the non-resident a taxpayer for its business unit without those words, so the duty does not rest on it.

**The witness.** A legal person from a state without a double-tax treaty with BiH sends its engineers to advise
on one project in the Federation from 1 January to 28 February and again from 1 April to 31 May of one year: two
periods totalling four months within twelve months, the longest continuous run two months (the break of 31 days is
longer than seven). The law: a business unit, the company must file as a taxpayer; the Pravilnik: no three-month
run, no business unit, it need not.
-/

namespace BihLaw.Findings.Bih0469CrossCheck

open BihLaw

/-- A non-resident's service activity in the Federation in one twelve-month period. -/
structure Situation where
  /-- "nerezidentno pravno lice" (čl. 5 st. 2) -/
  nonResidentLegalPerson : Bool
  /-- it provides services, consulting included, through its employees or persons it engaged for that purpose -/
  servicesThroughStaff : Bool
  /-- the activity relates to the same or a connected project in the Federation -/
  sameOrConnectedProject : Bool
  /-- the periods of the activity total more than three months in a twelve-month period -/
  totalOverThreeMonths : Bool
  /-- the activity has a continuous run of three months, breaks of up to seven days not counted as breaks -/
  continuousThreeMonths : Bool
  /-- the activity is only of a kind listed in čl. 6 st. 5 (preparatory or auxiliary) -/
  preparatoryOrAuxiliaryOnly : Bool
  /-- another ground of a business unit holds (fixed place, construction, dependent agent) -/
  otherGround : Bool
  /-- BiH has a double-tax treaty with the non-resident's state of residence -/
  treatyState : Bool

/-- What the non-resident does. -/
structure Conduct where
  /-- files profit tax returns as a taxpayer for a business unit in the Federation -/
  filesAsTaxpayer : Bool

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- čl. 6 st. 5: "Izuzetno od odredbi st. od (1) do (4) ovog člana, stalnim mjestom poslovanja ne smatra se: …"
(preparatory or auxiliary activities). -/
def preparatory : Exception Situation :=
  { source := zpd "čl. 6 st. 5", holds := fun s => s.preparatoryOrAuxiliaryOnly = true }

/-- čl. 35 st. 1: a treaty applies to a non-resident's profit with priority over the law. -/
def treaty : Exception Situation :=
  { source := zpd "čl. 35 st. 1", holds := fun s => s.treatyState = true }

/-- Zakon o porezu na dobit čl. 6 st. 4 with st. 9 (and čl. 3 st. 3): a non-resident legal person providing
services through its staff on the same or a connected project in the Federation "u periodu ili periodima koji
ukupno traju duže od tri mjeseca u bilo kojem dvanaestomjesečnom periodu" has a business unit and must file as a
taxpayer. Exceptions: čl. 6 st. 5, čl. 35 st. 1. -/
def lawMustFile : Norm Situation Conduct :=
  { source := zpd "čl. 6 st. 4"
    scope := fun s => s.nonResidentLegalPerson = true ∧ s.servicesThroughStaff = true ∧
      s.sameOrConnectedProject = true ∧ s.totalOverThreeMonths = true
    exceptions := [preparatory, treaty]
    deontic := .duty fun _ c => c.filesAsTaxpayer = true }

/-- Pravilnik čl. 11 st. 2 tač. c with st. 7, read *a contrario*: where the service activity has no continuous
three-month run ("smatra se kontinuirano razdoblje u kojem jedan mjesec slijedi drugi, pri čemu se prekidi do
sedam dana ne smatraju prekidom kontinuiteta") and no other ground of a business unit holds, there is no business
unit, and the non-resident may leave it out of its returns. The law's exceptions apply alike. -/
def bylawMayNotFile : Norm Situation Conduct :=
  { source := pravilnik "čl. 11 st. 2 tač. c, st. 7"
    scope := fun s => s.nonResidentLegalPerson = true ∧ s.servicesThroughStaff = true ∧
      s.sameOrConnectedProject = true ∧ s.continuousThreeMonths = false ∧ s.otherGround = false
    exceptions := [preparatory, treaty]
    deontic := .permission fun _ c => c.filesAsTaxpayer = false }

/-- Engineers of a company from a state without a treaty with BiH, advising on one project 1 January–28 February
and 1 April–31 May: four months in total, no continuous three-month run. -/
def witness : Situation :=
  { nonResidentLegalPerson := true, servicesThroughStaff := true, sameOrConnectedProject := true,
    totalOverThreeMonths := true, continuousThreeMonths := false, preparatoryOrAuxiliaryOnly := false,
    otherGround := false, treatyState := false }

theorem noException : ∀ e ∈ [preparatory, treaty], ¬ e.holds witness := by
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h =>
    cases h with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h

theorem collide : Collide bylawMayNotFile lawMustFile witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, noException⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, noException⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem rank_ne : bylawMayNotFile.source.rank ≠ lawMustFile.source.rank := by decide

/-- In the witness the Pravilnik lets the company leave its service activity out as a business unit and the law
makes it a taxpayer for it; a bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict bylawMayNotFile lawMustFile :=
  ⟨witness, collide, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- Where the activity has a continuous three-month run the two agree: the Pravilnik's permission does not
govern. -/
theorem agree_of_continuous (s : Situation) (h : s.continuousThreeMonths = true) :
    ¬ Collide bylawMayNotFile lawMustFile s := by
  intro ⟨⟨⟨_, _, _, hc, _⟩, _⟩, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

end BihLaw.Findings.Bih0469CrossCheck
