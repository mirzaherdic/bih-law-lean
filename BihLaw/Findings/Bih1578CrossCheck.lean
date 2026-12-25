import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1578, cross-check (MH-1436)

Second formalization, written without reading `BihLaw.Findings.Bih1578` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1436 and the texts in `corpus/`.

**The texts.**

* Izborni zakon BiH čl. 2.12 st. 4: "Član općinske izborne komisije može biti predsjednik ili sudija redovnog suda,
  pravobranilac, sekretar općinskog vijeća, … i druge osobe, ako ispunjavaju uvjete određene članom 2.2 ovog zakona, a
  nemaju smetnji iz člana 2.3. ovog zakona."
* čl. 2.2 st. 1: "lice sa pravom glasa"; st. 2: "lice s odgovarajućom stručnom spremom i iskustvom u provođenju izbora".
* čl. 2.3 st. 1: the bars (ineligible under čl. 1.6, 1.7, 1.7a; member of a party's highest executive body; holder of an
  elected mandate or member of an executive body, "osim u slučajevima predviđenim članom 2.12 stav (4)"; candidate;
  sanctioned for a serious breach).
* čl. 2.12 st. 5: members are appointed by the municipal council with the consent of the Central Election Commission;
  st. 7: not a representative of a political subject taking part in the elections, nor a person sentenced to six
  months of prison or more; st. 9: members have "pravo na stalnu mjesečnu naknadu za svoj rad". Čl. 2.4 st. 1: the
  term is seven years.
* Zakon o Federalnom pravobranilaštvu čl. 26 st. 3: "Federalni pravobranilac i njegov zamjenik ne mogu obavljati drugu
  službu ili posao." The article has no exception, and no other article of the law read (čl. 1 to 49) makes one.

**Readings.**

* "Pravobranilac" in čl. 2.12 st. 4 is not limited to the municipal attorney: the same list writes "općinskog vijeća" and
  "u općinskim organima uprave" where it means a municipal office, and čl. 1.8 st. 1 of the same law uses "pravobranioci"
  for all levels. So the federal attorney is named by it. The deputy is not ("pravobranioci i njihovi zamjenici" in
  čl. 1.8), but falls under "i druge osobe".
* "Može biti" is read as a permission to be a member while holding the office named: the list names office-holders so that
  their office is no obstacle. If it were read only as eligibility that leaves other laws' incompatibilities
  untouched, there would be no collision; the conflict rests on the first reading.
* Membership is "drugu službu ili posao": a seven-year appointed duty with a permanent monthly payment "za svoj rad".
  `conflict`, written blind, takes this as settled. **After the comparison:** the first module treats the words as an open
  term, and rightly: the law does not define them. `conflict_if_determined`, added then, is the theorem the finding cites;
  it is conditional on that determination.

**Priority.** A state law and a law of the Federation: different legal orders, no clause of either yields. The state
election law binds municipal election commissions in the whole country. No reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1578CrossCheck

open BihLaw

/-- The office the person holds. -/
inductive Office where
  | federalAttorney
  | federalDeputy
  /-- an attorney of another level (state, canton, municipality) -/
  | otherAttorney
  | other
  deriving DecidableEq, Repr

/-- A person whom a municipal council appoints to the municipal election commission. -/
structure Situation where
  office : Office
  /-- čl. 2.2 st. 1: has the right to vote -/
  hasVote : Bool
  /-- čl. 2.2 st. 2, 3: the required education and experience in conducting elections -/
  qualified : Bool
  /-- čl. 2.3 st. 1: some bar of items 1 to 5 stands -/
  barred : Bool
  /-- čl. 2.12 st. 7: represents a political subject taking part in the elections -/
  representsPoliticalSubject : Bool
  /-- čl. 2.12 st. 7: finally sentenced to six months of prison or more -/
  sentencedSixMonths : Bool
  /-- čl. 2.12 st. 5: appointed by the council after a public notice, with the Central Election Commission's consent -/
  appointed : Bool
  deriving DecidableEq, Repr

/-- What the person does. -/
structure Conduct where
  /-- performs the duty of a member of the municipal election commission -/
  sitsOnCommission : Bool
  /-- does any other service or job beside the office, apart from the commission -/
  otherJob : Bool
  deriving DecidableEq, Repr

/-- Izborni zakon čl. 2.12 st. 4, with the conditions of čl. 2.2, 2.3 and 2.12 st. 5 and 7. "I druge osobe" leaves no
office outside, so the scope does not restrict it. It allows sitting on the commission and says nothing of other jobs. -/
def mayBeMember : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, \
          11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
        article := "čl. 2.12 st. 4" }
    scope := fun s => s.hasVote = true ∧ s.qualified = true ∧ s.barred = false ∧
      s.representsPoliticalSubject = false ∧ s.sentencedSixMonths = false ∧ s.appointed = true
    deontic := .permission fun _ c => c.sitsOnCommission = true ∧ c.otherJob = false }

/-- Zakon o Federalnom pravobranilaštvu čl. 26 st. 3: "Federalni pravobranilac i njegov zamjenik ne mogu obavljati drugu
službu ili posao." -/
def noOtherJob : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu"
        gazette := "Službene novine Federacije BiH 2/95, 12/98, 18/00, 61/06"
        article := "čl. 26 st. 3" }
    scope := fun s => s.office = .federalAttorney ∨ s.office = .federalDeputy
    deontic := .duty fun _ c => c.sitsOnCommission = false ∧ c.otherJob = false }

/-- A qualified person holding `o`, without bars, appointed to the commission. -/
def appointee (o : Office) : Situation :=
  { office := o, hasVote := true, qualified := true, barred := false
    representsPoliticalSubject := false, sentencedSixMonths := false, appointed := true }

/-- Different legal orders, neither norm yielding. -/
theorem unsettled : ¬ Settled mayBeMember noOtherJob ∧ ¬ Settled noOtherJob mayBeMember :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem conflict_of {o : Office} (h : o = .federalAttorney ∨ o = .federalDeputy) :
    GenuineConflictAt mayBeMember noOtherJob (appointee o) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl h, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro hc
  exact absurd hc.1 (by decide)

/-- The federal attorney, a voter with the required education and election experience and no bar of čl. 2.3 or 2.12
st. 7, is appointed to a municipal election commission and sits on it. The state law names an attorney among those who
may be members; the federal law forbids the federal attorney any other service or job. -/
theorem conflict : GenuineConflict mayBeMember noOtherJob :=
  ⟨appointee .federalAttorney, conflict_of (Or.inl rfl)⟩

/-- Added after the comparison: the words of čl. 26 st. 3, which the law does not define. -/
def otherServiceOrJob : OpenTerm Situation :=
  { term := "drugu službu ili posao"
    source := noOtherJob.source
    decidedBy := "the minister of justice, who proposes a removal (čl. 29 st. 1), and the Premier, who decides on it (čl. 21), under court review"
    why := "the law neither defines it nor says whether a paid public duty in an election body is one" }

/-- Čl. 26 st. 3 with the open term: sitting on the commission is forbidden where it is held to be another service or job. -/
def noOtherJobOpen : Norm Situation Conduct :=
  { noOtherJob with
    deontic := .duty fun s c => (otherServiceOrJob.Holds s → c.sitsOnCommission = false) ∧ c.otherJob = false }

/-- Added after the comparison: the witness of `conflict`, if the membership is held to be another service or job. -/
theorem conflict_if_determined (h : Determined [otherServiceOrJob] (appointee .federalAttorney)) :
    GenuineConflict mayBeMember noOtherJobOpen := by
  refine ⟨appointee .federalAttorney, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro hc
  exact absurd (hc.1 (h _ (List.mem_singleton.mpr rfl))) (by decide)

/-- The deputy, whom čl. 2.12 st. 4 reaches only through "i druge osobe". -/
theorem conflict_deputy : GenuineConflictAt mayBeMember noOtherJob (appointee .federalDeputy) :=
  conflict_of (Or.inr rfl)

/-- Control: an attorney of another level is outside čl. 26 st. 3 of the federal law. -/
theorem no_conflict_other_attorney : ¬ Collide mayBeMember noOtherJob (appointee .otherAttorney) := by
  intro h
  rcases h.2.1.1 with h | h <;> cases h

end BihLaw.Findings.Bih1578CrossCheck
