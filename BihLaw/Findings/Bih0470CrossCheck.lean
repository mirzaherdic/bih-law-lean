import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0470, cross-check (MH-582)

Second formalization, written without reading `BihLaw.Findings.Bih0470` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20):

* čl. 5 st. 2: "Nerezidentom se smatra pravno lice čije je sjedište van granica Bosne i Hercegovine i/ili čije
  se mjesto stvarne uprave i nadzora poslovanja nalazi van granica Bosne i Hercegovine."
* čl. 6 st. 1: "Poslovnom jedinicom nerezidenta smatra se stalno mjesto poslovanja putem kojeg nerezidentno
  pravno lice obavlja poslovanje u cijelosti ili djelimično."
* čl. 6 st. 4: "Pojam stalno mjesto poslovanja obuhvaća i pružanje usluga, uključujući i savjetodavne usluge od
  pravnog lica putem zaposlenih ili drugog lica koje je u tu svrhu angažiralo pravno lice, ukoliko se djelatnost
  odnosi na isti ili povezani projekt u Federaciji u periodu ili periodima koji ukupno traju duže od tri mjeseca
  u bilo kojem dvanaestomjesečnom periodu."
* čl. 6 st. 5: "Izuzetno od odredbi st. od (1) do (4) ovog člana, stalnim mjestom poslovanja ne smatra se: …
  e) održavanje stalnog mjesta poslovanja isključivo u svrhu obavljanja drugih sličnih pripremnih ili pomoćnih
  djelatnosti za pravno lice; f) … kombinacije djelatnosti … pripremnog ili pomoćnog karaktera." An exception.
* čl. 6 st. 6 and 7 (dependent and independent agents) are about acting through agents, not about services
  provided through the legal person's own employees; they do not touch the witness.

*Reading.* St. 4 with st. 1: services a non-resident legal person provides in the Federation through its
employees on one (or a connected) project for more than three months in some twelve-month period are a
permanent establishment and so a business unit of the non-resident. Encoded as a duty of classification: the
activity is treated as a business unit (the conduct below). "Duže od tri mjeseca" is kept as a yes/no fact
(months are not converted to days).

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26), čl. 11 st. 10: "Ne smatra se poslovnom
jedinicom nerezidenta iz člana 6. stava (4) Zakona obavljanje poslova osoba upućenih iz inozemstva, koji su
obveznici poreza na dohodak prema propisima koji uređuju oporezivanje fizičkih osoba."

*Reading.* Where the persons through whom the čl. 6 st. 4 services are provided are seconded from abroad and
are income tax payers, the activity is not a business unit. Encoded as a permission to treat the activity as no
business unit (read as a duty, "ne smatra se", it clashes the same way). No exception, no clause on priority.

*Added after the comparison (MH-582).* Čl. 35 st. 1: "Ugovori o izbjegavanju dvostrukog oporezivanja koje je
ratifikovala ili na bazi notifikacije prihvatila Bosna i Hercegovina primjenjuju se kod oporezivanja dobiti ili prihoda
nerezidenta i imaju prioritet u odnosu na odredbe ovog zakona." The first module has it as an exception of the law's
norm; this module left it out when written blind and now carries it the same way (`treatyPriority`). The witness
is a non-resident of a state without such a treaty, as in the first module.

**Who is an income tax payer.** Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11,
7/13, 65/13), čl. 2 st. 1: "Obveznik poreza na dohodak je rezident Federacije i nerezident koji ostvaruje
dohodak, i to: 1) rezident koji ostvaruje dohodak na teritoriji Federacije i izvan teritorije Federacije, … 3)
nerezident koji obavlja nesamostalnu djelatnost na teritoriji Federacije, …"; čl. 10 st. 1: income from
"nesamostalne djelatnosti" is the "brutoplaća koju zaposleniku isplaćuje poslodavac na osnovu ugovora o radu,
odnosno radnog odnosa …"; čl. 2 st. 5: a non-resident is a natural person with no domicile or permanent residence
in the Federation who stays there fewer than 183 days. Čl. 3 st. 1 frees from the tax certain diplomatic and
consular staff "koja imaju prebivalište na teritoriji Federacije" (a resident's exemption).

So an employee of the non-resident who works in the Federation is an income tax payer: under tač. 3 if a
non-resident, under tač. 1 if a resident not exempt under čl. 3 (`taxpayer_of_employee`). The bylaw's condition
therefore holds for every čl. 6 st. 4 case run through seconded employees: the bylaw empties st. 4 for them.

**Conduct.** Whether the activity is treated as a business unit of the non-resident (and so taxed as one).
-/

namespace BihLaw.Findings.Bih0470CrossCheck

open BihLaw

/-- Services a legal person provides in the Federation, and the persons who carry them out. -/
structure Situation where
  /-- the legal person is a non-resident (ZPDobit čl. 5 st. 2) -/
  nonresident : Bool
  /-- it provides services, advisory services included (čl. 6 st. 4) -/
  providesServices : Bool
  /-- through its employees ("putem zaposlenih", čl. 6 st. 4) -/
  throughEmployees : Bool
  /-- or through another person it engaged for that purpose (čl. 6 st. 4) -/
  throughOtherEngaged : Bool
  /-- the activity relates to the same or a connected project in the Federation (čl. 6 st. 4) -/
  projectInFederation : Bool
  /-- in a period or periods totalling more than three months in some twelve-month period (čl. 6 st. 4) -/
  moreThanThreeMonths : Bool
  /-- the place is kept only for preparatory or auxiliary activities (čl. 6 st. 5 tač. e, f) -/
  onlyPreparatoryOrAuxiliary : Bool
  /-- BiH has a double-tax treaty with the non-resident's state (ZPDobit čl. 35 st. 1; added after the
  comparison) -/
  treaty : Bool
  /-- the persons who carry out the work are sent from abroad ("osoba upućenih iz inozemstva",
  Pravilnik čl. 11 st. 10) -/
  secondedFromAbroad : Bool
  /-- they carry out the work on the territory of the Federation -/
  workInFederation : Bool
  /-- they are residents of the Federation for the income tax (ZPDohodak čl. 2 st. 3) -/
  personsResident : Bool
  /-- they fall under the residents' exemption of ZPDohodak čl. 3 st. 1 (diplomatic and consular staff) -/
  exemptArt3 : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the activity is treated as a business unit of the non-resident -/
  businessUnit : Bool
  deriving Repr, DecidableEq

/-- ZPDohodak čl. 2 st. 1 tač. 1 and 3, for the persons carrying out the work: a resident not exempt under
čl. 3, or a non-resident doing dependent work (as an employee) in the Federation. -/
def IncomeTaxPayers (s : Situation) : Prop :=
  (s.personsResident = true ∧ s.exemptArt3 = false) ∨
    (s.personsResident = false ∧ s.throughEmployees = true ∧ s.workInFederation = true)

/-- "Such employees are always income tax payers": employees working in the Federation are income tax payers
unless they are residents exempt under čl. 3. -/
theorem taxpayer_of_employee (s : Situation) (he : s.throughEmployees = true)
    (hw : s.workInFederation = true) (hx : s.exemptArt3 = false) : IncomeTaxPayers s := by
  cases hr : s.personsResident
  · exact Or.inr ⟨hr, he, hw⟩
  · exact Or.inl ⟨hr, hx⟩

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, " ++
      "101/24, 43/25, 75/25, 39/26", article }

/-- ZPDobit čl. 6 st. 5 (tač. e, f): "Izuzetno od odredbi st. od (1) do (4) ovog člana, stalnim mjestom
poslovanja ne smatra se: … isključivo u svrhu obavljanja drugih sličnih pripremnih ili pomoćnih djelatnosti". -/
def auxiliaryOnly : Exception Situation :=
  { source := zpd "čl. 6 st. 5", holds := fun s => s.onlyPreparatoryOrAuxiliary = true }

/-- ZPDobit čl. 35 st. 1: treaties "imaju prioritet u odnosu na odredbe ovog zakona" (added after the
comparison). -/
def treatyPriority : Exception Situation :=
  { source := zpd "čl. 35 st. 1", holds := fun s => s.treaty = true }

/-- ZPDobit čl. 6 st. 4 with st. 1: services of a non-resident legal person "putem zaposlenih ili drugog lica
koje je u tu svrhu angažiralo pravno lice", on "isti ili povezani projekt u Federaciji", "duže od tri mjeseca u
bilo kojem dvanaestomjesečnom periodu", are a permanent establishment, so a business unit. Exceptions: st. 5,
čl. 35 st. 1. -/
def lawBusinessUnit : Norm Situation Conduct :=
  { source := zpd "čl. 6 st. 4",
    scope := fun s => s.nonresident = true ∧ s.providesServices = true ∧
      (s.throughEmployees = true ∨ s.throughOtherEngaged = true) ∧
      s.projectInFederation = true ∧ s.moreThanThreeMonths = true,
    exceptions := [auxiliaryOnly, treatyPriority],
    deontic := .duty fun _ c => c.businessUnit = true }

/-- Pravilnik čl. 11 st. 10: the work of "osoba upućenih iz inozemstva, koji su obveznici poreza na dohodak" is
not a business unit of the non-resident "iz člana 6. stava (4) Zakona". Conditions: a čl. 6 st. 4 kind of
activity of a non-resident (services), carried out by persons seconded from abroad who are income tax payers.
Permission: not to treat it as a business unit. -/
def bylawNoBusinessUnit : Norm Situation Conduct :=
  { source := pravilnik "čl. 11 st. 10",
    scope := fun s => s.nonresident = true ∧ s.providesServices = true ∧
      s.secondedFromAbroad = true ∧ IncomeTaxPayers s,
    deontic := .permission fun _ c => c.businessUnit = false }

/-- A foreign consultancy (of a state without a double-tax treaty with BiH) sends two of its employees to work for five months on one project in the Federation;
they stay under 183 days and are non-residents for the income tax. -/
def witness : Situation :=
  { nonresident := true, providesServices := true, throughEmployees := true, throughOtherEngaged := false,
    projectInFederation := true, moreThanThreeMonths := true, onlyPreparatoryOrAuxiliary := false, treaty := false,
    secondedFromAbroad := true, workInFederation := true, personsResident := false, exemptArt3 := false }

theorem law_applies (s : Situation) (h : lawBusinessUnit.scope s)
    (ha : s.onlyPreparatoryOrAuxiliary = false) (ht : s.treaty = false) : lawBusinessUnit.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [lawBusinessUnit, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [auxiliaryOnly, ha]
  · simp [treatyPriority, ht]

theorem bylaw_applies (s : Situation) (h : bylawNoBusinessUnit.scope s) :
    bylawNoBusinessUnit.applies s :=
  Norm.applies_of_no_exceptions rfl h

/-- The bylaw lets the activity go untreated as a business unit; the law requires it. -/
theorem clash (s : Situation) :
    Deontic.Clash lawBusinessUnit.deontic bylawNoBusinessUnit.deontic s :=
  ⟨⟨false⟩, rfl, Bool.false_ne_true⟩

/-- A law and its bylaw, neither yielding: no reconciling rule (specialis and posterior do not reach across
ranks). -/
theorem unsettled :
    ¬ Settled lawBusinessUnit bylawNoBusinessUnit ∧ ¬ Settled bylawNoBusinessUnit lawBusinessUnit :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a non-resident consultancy provides services on one project in the Federation through two
employees sent from abroad for five months (more than three months in a twelve-month period), not merely
preparatory or auxiliary work. ZPDobit čl. 6 st. 4 makes it a permanent establishment and a business unit. The
employees are non-residents doing dependent work in the Federation, so income tax payers (ZPDohodak čl. 2 st. 1
tač. 3), and Pravilnik čl. 11 st. 10 says the activity is not a business unit. Bylaw against law: genuine. -/
theorem conflict : GenuineConflict lawBusinessUnit bylawNoBusinessUnit :=
  ⟨witness,
    ⟨law_applies witness ⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩ rfl rfl,
      bylaw_applies witness ⟨rfl, rfl, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, clash witness⟩,
    unsettled⟩

/-- The bylaw reaches every čl. 6 st. 4 case run through seconded employees (none exempt under ZPDohodak
čl. 3): wherever the law makes such services a business unit, the bylaw says they are not one. -/
theorem bylaw_covers_seconded_employees (s : Situation) (hl : lawBusinessUnit.scope s)
    (he : s.throughEmployees = true) (hs : s.secondedFromAbroad = true)
    (hw : s.workInFederation = true) (hx : s.exemptArt3 = false) :
    bylawNoBusinessUnit.scope s :=
  ⟨hl.1, hl.2.1, hs, taxpayer_of_employee s he hw hx⟩

/-- Control: services kept to preparatory or auxiliary work fall under the exception of čl. 6 st. 5; no
collision. -/
theorem no_collision_auxiliary :
    ¬ Collide lawBusinessUnit bylawNoBusinessUnit { witness with onlyPreparatoryOrAuxiliary := true } :=
  fun h => h.1.2 auxiliaryOnly (by simp [lawBusinessUnit]) rfl

/-- Control: services of three months or less are no permanent establishment under čl. 6 st. 4; no collision. -/
theorem no_collision_short :
    ¬ Collide lawBusinessUnit bylawNoBusinessUnit { witness with moreThanThreeMonths := false } := by
  intro ⟨⟨⟨_, _, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control (added after the comparison): for a non-resident of a treaty state the law's paragraph gives way
to the treaty (čl. 35 st. 1); no collision. -/
theorem no_collision_treaty :
    ¬ Collide lawBusinessUnit bylawNoBusinessUnit { witness with treaty := true } :=
  fun h => h.1.2 treatyPriority (by simp [lawBusinessUnit]) rfl

end BihLaw.Findings.Bih0470CrossCheck
