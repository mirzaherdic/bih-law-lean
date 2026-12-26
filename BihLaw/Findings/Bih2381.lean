import BihLaw.Defeasible

/-!
# BIH-2381: persons who can work but have a right from disability insurance may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs no discrimination by disability or state of health in the conditions for a job (Zakon o radu čl. 8, 10)

Formalized in MH-1787. The conflict rests on a reading the text leaves open, so `conflict` takes it as a hypothesis (`anyRight`).

**The open reading.** The rulebooks bar 'lice koje je u skladu sa propisima iz oblasti radnih odnosa i penzijskog i invalidskog osiguranja ispunilo uvjete za
prestanak radnog odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja'.
* Wide: every right of the insurance. For it: the sentence sends the reader to the pension rules, and these define the words: 'Prava iz penzijskog i
  invalidskog osiguranja su' the five of čl. 4 st. 1, among them those for physical impairment and for changed working capacity. It does not say 'penzija'.
* Narrow: only the rights that go with the end of work, the old-age and the disability pension. For it: 'odnosno' ties the words to 'uvjete za prestanak radnog odnosa',
  each half answering to one of the two fields of law named before; and the wide reading also bars a widow with a family pension, and a worker whose
  right is precisely to be placed in another suitable job (čl. 52, 53), for which no reason is apparent.
The words favour the first, the connection and the results the second. Neither is excluded. On the narrow reading nothing collides (`no_collision_narrow`).

**Other modelling choices.**
* Who acts: an authorised organisation, as employer, choosing a person for the licensed work.
* Physical impairment need not be 'invalidnost' in the sense of the pension law (čl. 67 st. 1). The Zakon o radu names 'invalidnost' and 'zdravstveni status', so the
  loss or injury of an organ is within its grounds either way.
* A family pension rests on no ground of health and is left out of the ban, though the wide reading bars it.
* Čl. 11 st. 1 of the Zakon o radu is an exception of the ban and an open term, as in BIH-2380: the conflict stands only if it does **not** hold.
-/

namespace BihLaw.Findings.Bih2381

open BihLaw

/-- A person who seeks the licensed work with an authorised organisation, or already works there. -/
structure Person where
  /-- Conditions for the end of employment, or for an old-age or disability pension, are met. -/
  pensionOrEndOfWork : Bool
  /-- 'Fizička onesposobljenost' in per cent (pension law čl. 67). -/
  impairmentPercent : Nat
  /-- It arose from an injury at work or an illness caused by work. -/
  causedByWork : Bool
  /-- 'Promijenjena radna sposobnost' has been found (čl. 48 st. 2, 52). -/
  changedCapacity : Bool
  familyPension : Bool
  /-- A director elsewhere, or insured through employment in Republika Srpska. -/
  otherwiseBarred : Bool
  /-- Education, experience and examination are met, and the organisation would choose this person but for the bar. -/
  chosenButForBar : Bool
  deriving Repr

def labourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def organisationsSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2" }

def shorterHoursSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
    gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9" }

/-- A right that rests on health and does not suppose that the person cannot work. Pension law čl. 67 st. 2: 'fizička onesposobljenost u iznosu od najmanje 30%
nastala kao rezultat povrede na radu ili bolesti uzrokovane radom'; čl. 52 st. 1: changed working capacity. -/
def HealthRight (p : Person) : Prop := (30 ≤ p.impairmentPercent ∧ p.causedByWork = true) ∨ p.changedCapacity = true

/-- The disputed reading. `Holds`: the words cover every right of čl. 4 st. 1 of the pension law, not only the old-age and disability pensions. -/
def anyRight : OpenTerm Person :=
  { term := "odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja"
    source := organisationsSource
    decidedBy := "the federal minister issuing or withdrawing the licence, then the court in the administrative dispute"
    why := "the words are those of the pension law for all five rights, but 'odnosno' ties them to the conditions for the end of employment" }

/-- The bar of the rulebooks, whose words are the same in both. -/
def Barred (p : Person) : Prop :=
  p.pensionOrEndOfWork = true ∨ (anyRight.Holds p ∧ (HealthRight p ∨ p.familyPension = true)) ∨ p.otherwiseBarred = true

/-- 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo …'. The organisation may not give the work to a barred person. -/
def workBar (src : Source) (inForce : Nat) : Norm Person Bool :=
  { source := src
    enacted := inForce
    scope := Barred
    deontic := .duty fun _ given => given = false }

/-- 23/21, in force on the day after its publication on 24. 3. 2021 (čl. 26). -/
def organisations : Norm Person Bool := workBar organisationsSource 20210325

/-- 24/21, in force on the day after its publication on 26. 3. 2021 (čl. 25). -/
def shorterHours : Norm Person Bool := workBar shorterHoursSource 20210327

/-- Zakon o radu čl. 11 st. 1. `Holds`: the absence of the impairment is such a condition of this work, and the aim is justified. -/
def genuineRequirement : OpenTerm Person :=
  { term := "stvarni i odlučujući uvjet obavljanja posla, te da je svrha koja se time želi postići opravdana"
    source := labourSource "čl. 11 st. 1"
    decidedBy := "the employer first, then the court in the suit of čl. 12"
    why := "whether the nature of the work makes the state of health decisive is a judgment; the rulebooks test no ability to do the work" }

/-- Čl. 11 st. 1: 'Ne smatraju se diskriminacijom pravljenje razlike, isključenje … kada je priroda posla takva …'. -/
def requirementException : Exception Person :=
  { source := labourSource "čl. 11 st. 1", holds := fun p => genuineRequirement.Holds p }

/-- Čl. 8 st. 1: 'Zabranjena je diskriminacija radnika kao i lica koje traži zaposlenje, s obzirom na … invalidnost, … zdravstveni status'; čl. 10 st. 1
tač. a: 'uvjete za zapošljavanje i izbor kandidata za obavljanje određenog posla'. Conditions encoded: the person would be chosen but for the bar, and
nothing but a right that rests on health brings the person under it. Then refusing the work is discrimination. -/
def noHealthDiscrimination : Norm Person Bool :=
  { source := labourSource "čl. 8 st. 1, čl. 10 st. 1 tač. a"
    scope := fun p => p.chosenButForBar = true ∧ HealthRight p ∧ p.pensionOrEndOfWork = false ∧ p.familyPension = false ∧ p.otherwiseBarred = false
    exceptions := [requirementException]
    deontic := .duty fun _ given => given = true }

/-- A chemist with a physical impairment of 30 % from an injury at work, able to work, who would be chosen but for the bar. -/
def chemist : Person :=
  { pensionOrEndOfWork := false, impairmentPercent := 30, causedByWork := true, changedCapacity := false, familyPension := false
    otherwiseBarred := false, chosenButForBar := true }

theorem chemist_right : HealthRight chemist := Or.inl (by decide)

theorem genuine_of_workBar (src : Source) (d : Nat) (hr : src.rank = .bylaw) (hw : Determined [anyRight] chemist)
    (h : ¬ genuineRequirement.Holds chemist) : GenuineConflict (workBar src d) noHealthDiscrimination := by
  refine ⟨chemist, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨⟨rfl, chemist_right, rfl, rfl, rfl⟩, ?_⟩, ?_⟩, ?_⟩
  · exact Or.inr (Or.inl ⟨hw anyRight (List.mem_singleton.mpr rfl), Or.inl chemist_right⟩)
  · intro e he hh
    cases List.mem_singleton.mp he
    exact h hh
  · intro c hc
    exact Bool.noConfusion (hc.1.symm.trans hc.2)
  · exact unsettled_of_rank_ne (by simp [workBar, noHealthDiscrimination, labourSource, hr]) (fun h => h) (fun h => h)

/-- If the bar covers every right of the insurance, the rulebook has the organisation refuse the chemist because of the injury; the Zakon o radu forbids it,
unless the state of health is a genuine and decisive requirement of the work. -/
theorem conflict (hw : Determined [anyRight] chemist) (h : ¬ genuineRequirement.Holds chemist) :
    GenuineConflict organisations noHealthDiscrimination :=
  genuine_of_workBar _ _ rfl hw h

/-- The same for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (hw : Determined [anyRight] chemist) (h : ¬ genuineRequirement.Holds chemist) :
    GenuineConflict shorterHours noHealthDiscrimination :=
  genuine_of_workBar _ _ rfl hw h

/-- On the narrow reading nothing collides: whoever the ban protects here is not barred. -/
theorem no_collision_narrow (src : Source) (d : Nat) (p : Person) (hn : ¬ anyRight.Holds p) :
    ¬ Collide (workBar src d) noHealthDiscrimination p := by
  intro ⟨hb, hd, _⟩
  obtain ⟨_, _, h1, _, h3⟩ := hd.1
  rcases hb.1 with h | h | h
  · exact Bool.noConfusion (h.symm.trans h1)
  · exact hn h.1
  · exact Bool.noConfusion (h.symm.trans h3)

/-- The law is the norm to apply; this does not reconcile the two. -/
theorem law_superior : PrevailsBy .superior noHealthDiscrimination organisations :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

end BihLaw.Findings.Bih2381
