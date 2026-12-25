import BihLaw.Defeasible

/-!
# BIH-2010: an employer with jobs with increased risk may engage an authorised organisation only for the licensed tasks (FBiH rulebook 34/21 čl. 9) vs engages it for the safety work it cannot organise for want of staff (Zakon o zaštiti na radu čl. 33 st. 2)

Formalized in MH-1441. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu i uvjetima
obavljanja poslova zaštite na radu kod poslodavca, 34/21, issued under ZZNR čl. 33 st. 5, published 30. 4. 2021, in force the next day (čl. 10).

* Rulebook čl. 9: 'Poslodavac kod kojeg postoje poslovi sa povećanim rizikom može angažovati ovlaštenu organizaciju za zaštitu na radu samo za obavljanje
  stručnih poslova iz oblasti zaštite na radu za koje se izdaje posebno ovlaštenje u skladu sa Zakonom.'
* ZZNR čl. 33 st. 2: 'Ako se u nedostatku stručnog osoblja poslovi zaštite i prevencije ne mogu organizovati kod poslodavca, poslodavac će angažovati
  ovlaštenu organizaciju za zaštitu na radu.'
* ZZNR čl. 64 st. 1: the licensed tasks: periodic inspections (tač. a, b), training of workers (c), risk assessment (d).
* ZZNR čl. 34 st. 1: 'Poslodavac kod kojeg postoje poslovi sa povećanim rizikom određuje jednog ili više radnika koji će obavljati poslove vezane za
  sprječavanje rizika na radu i zaštitu zdravlja radnika.'

**Čl. 33 and 34 of the law.** BIH-1994 concerned čl. 33 st. 4, a permission to which the minister may add a condition of risk (st. 5). Here the
question is whether čl. 34 st. 1 shuts out the duty of čl. 33 st. 2. It does not: st. 2 names no exception for risk; the conditions of the two cross
(`articles_33_34_cross`), so neither is the special rule; and an employer can designate a worker and engage an organisation (`articles_33_34_compatible`). The
rest of the law speaks of engagement without that limit (čl. 20 st. 3: 'u skladu sa članom 33.'; čl. 43 tač. d: 'tamo gdje je potrebno'). If čl. 34 did shut
st. 2 out, čl. 9 would only draw the consequence (`no_conflict_if_article_34_special`).

**For which work.** St. 2 has the organisation engaged because 'poslovi zaštite i prevencije' cannot be organised, so for that work. These are the tasks of
čl. 35, most of which need no licence (internal supervision, plans, instructions). The rulebook reads the same words so for the other employers (čl. 6 st. 1, 3). If
engagement for some licensed task were enough, both could be honoured (`no_conflict_if_any_engagement`).

**The open term.** When the work 'cannot be organised' for want of staff is not defined; the theorem takes it as a hypothesis. That the employer is also bound to
designate a worker (čl. 34) does not end the duty of st. 2 while there is nobody.

**The minister's power (čl. 33 st. 5)** covers the manner and conditions of the work, also by risk. A prohibition of what st. 2 orders is not a condition of doing it.
If the clause allowed it, st. 2 would yield for these employers, and the result is that of `no_conflict_if_article_34_special`.
-/

namespace BihLaw.Findings.Bih2010

open BihLaw

structure Employer where
  /-- jobs with increased risk, found by the risk assessment (ZZNR čl. 3 st. 1 tač. m) -/
  riskJobs : Bool
  /-- has professional staff for safety at work -/
  professionalStaff : Bool
  /-- a listed activity with up to 30 workers (ZZNR čl. 33 st. 4) -/
  freedByParagraph4 : Bool
  deriving Repr

/-- What the employer does. -/
structure Conduct where
  /-- engages an authorised organisation for licensed tasks (ZZNR čl. 64 st. 1) -/
  engagedForLicensed : Bool
  /-- engages it for the general work of protection and prevention, which needs no licence -/
  engagedForGeneral : Bool
  /-- designates a worker of its own (ZZNR čl. 34 st. 1) -/
  designatesWorker : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

/-- Čl. 33 st. 2, for the general work: for want of professional staff it cannot be organised at the employer's. -/
def cannotOrganise : OpenTerm Employer :=
  { term := "poslovi zaštite i prevencije ne mogu organizovati kod poslodavca"
    source := law "čl. 33 st. 2"
    decidedBy := "the labour inspectorate, under court review"
    why := "the law does not say when the work cannot be organised at an employer that has no professional staff" }

/-- Rulebook čl. 9 (quoted above). Condition: there are jobs with increased risk. Compliant: no engagement for work that needs no licence. -/
def licensedOnly : Norm Employer Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca",
        gazette := "Službene novine Federacije BiH 34/21", article := "čl. 9" }
    enacted := 20210501
    scope := fun s => s.riskJobs = true
    deontic := .duty fun _ c => c.engagedForGeneral = false }

/-- ZZNR čl. 33 st. 4: the small employers in the listed activities, who may do the work themselves (with the rulebook's condition of risk the case is narrower
still; it is left whole here). -/
def paragraph4 : Exception Employer :=
  { source := law "čl. 33 st. 4", holds := fun s => s.freedByParagraph4 = true }

/-- ZZNR čl. 33 st. 2 (quoted above). Conditions: no professional staff; for want of it the general work cannot be organised at the employer's (open term).
Compliant: an organisation is engaged for that work. -/
def engage : Norm Employer Conduct :=
  { source := law "čl. 33 st. 2"
    enacted := 20201107
    scope := fun s => s.professionalStaff = false ∧ cannotOrganise.Holds s
    exceptions := [paragraph4]
    deontic := .duty fun _ c => c.engagedForGeneral = true }

/-- ZZNR čl. 34 st. 1 (quoted above). -/
def designate : Norm Employer Conduct :=
  { source := law "čl. 34 st. 1"
    enacted := 20201107
    scope := fun s => s.riskJobs = true
    deontic := .duty fun _ c => c.designatesWorker = true }

/-- A sawmill with jobs with increased risk whose safety worker has left. -/
def witness : Employer := { riskJobs := true, professionalStaff := false, freedByParagraph4 := false }

theorem unsettled : ¬ Settled licensedOnly engage ∧ ¬ Settled engage licensedOnly :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: a sawmill with jobs with increased risk has lost its only safety worker and has no other professional staff. If the internal
supervision, the plans and the instructions cannot be organised there for want of staff, the law orders it to engage an authorised organisation for them; the
rulebook allows engagement only for the inspections, training and risk assessment that need a licence. -/
theorem conflict (h : Determined [cannotOrganise] witness) : GenuineConflict licensedOnly engage :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, fun e he => by
        cases List.mem_singleton.1 he
        exact fun hx => Bool.false_ne_true hx⟩,
      fun _ hc => Bool.false_ne_true (Eq.trans (Eq.symm hc.1) hc.2)⟩,
    unsettled⟩

/-! ## Čl. 33 st. 2 and čl. 34 st. 1 of the law -/

/-- One conduct honours both, in every situation. -/
theorem articles_33_34_compatible (s : Employer) : ¬ Collide engage designate s :=
  fun h => h.2.2 { engagedForLicensed := false, engagedForGeneral := true, designatesWorker := true } ⟨rfl, rfl⟩

/-- Neither is the special rule: a sawmill with its own staff is under čl. 34 only, an office without staff under čl. 33 st. 2 only (if the work cannot be
organised there). -/
theorem articles_33_34_cross (h : cannotOrganise.Holds { witness with riskJobs := false }) :
    ¬ MoreSpecific designate engage ∧ ¬ MoreSpecific engage designate :=
  ⟨not_moreSpecific_of (t := { witness with professionalStaff := true }) rfl (fun hs => Bool.false_ne_true (Eq.symm hs.1)),
    not_moreSpecific_of (t := { witness with riskJobs := false }) ⟨rfl, h⟩ (fun hs => Bool.false_ne_true hs)⟩

/-! ## Readings not taken -/

/-- Čl. 33 st. 2 if čl. 34 st. 1 shut it out for employers with jobs with increased risk. -/
def engageUnlessRisk : Norm Employer Conduct :=
  { engage with exceptions := [paragraph4, { source := law "čl. 34 st. 1", holds := fun s => s.riskJobs = true }] }

theorem no_conflict_if_article_34_special : ¬ GenuineConflict licensedOnly engageUnlessRisk :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1.1

/-- Čl. 33 st. 2 if it were met by engaging an organisation for whatever task. -/
def engageForAnything : Norm Employer Conduct :=
  { engage with deontic := .duty fun _ c => c.engagedForLicensed = true ∨ c.engagedForGeneral = true }

theorem no_conflict_if_any_engagement : ¬ GenuineConflict licensedOnly engageForAnything :=
  fun ⟨_, h, _⟩ => h.2.2 { engagedForLicensed := true, engagedForGeneral := false, designatesWorker := true } ⟨rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih2010
