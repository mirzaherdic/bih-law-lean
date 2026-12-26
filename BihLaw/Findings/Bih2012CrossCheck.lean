import BihLaw.Defeasible

/-!
# BIH-2012, cross-check: the worker for safety at work who has not passed the professional examination

Second formalization (MH-1782), made from the articles without sight of the first. "ZZR": Zakon o zaštiti na radu (Službene novine Federacije BiH
79/20, in force 7. 11. 2020). "P": Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu … (83/21, in force 16. 10. 2021; čl. 20 as
replaced by 78/23, published 11. 10. 2023), issued under ZZR čl. 34 st. 6.

* ZZR čl. 34 st. 4: 'Radnik za zaštitu na radu mora biti odgovarajuće osposobljen i imati položen stručni ispit koji se odnosi na sigurnost i zaštitu
  zdravlja na radu … u skladu sa ovim zakonom.'
* ZZR čl. 3 st. 1 tač. f: 'radnik za zaštitu na radu je lice kojem poslodavac povjeri izvršavanje stručnih poslova sigurnosti i zaštite zdravlja na radu'.
* ZZR čl. 34 st. 6: the minister prescribes the conditions, the programme, the costs, 'kao i uvjete pod kojim određena lica mogu biti oslobođena obaveze
  polaganja stručnog ispita'.
* P čl. 20: 'Radnici koji obavljaju poslove radnika za zaštitu na radu kod poslodavaca kod kojih postoje poslovi sa povećanim rizikom, bit će u obavezi
  da stručni ispit polože najkasnije u roku od 48 mjeseci od dana stupanja na snagu ovog pravilnika.'

**Reading.** P čl. 20 speaks of workers who do the work ('koji obavljaju poslove') and puts off their duty to pass: until 16. 10. 2025 they may go on
without the examination. The law asks for an examination already passed ('imati položen'). Its transitional part (čl. 87 to 93) grants no time for it,
and what čl. 34 st. 6 delegates is an exemption of *certain persons* on conditions (P čl. 6 st. 2, čl. 10), not a general delay. The narrower reading of
P čl. 20 is taken: only those in post when P entered into force. The window begins with the wording of 78/23.
-/

namespace BihLaw.Findings.Bih2012CrossCheck

/-- A person to whom an employer has entrusted the professional tasks of safety at work (ZZR čl. 3 st. 1 tač. f), on one day. -/
structure Case where
  /-- The day, `YYYYMMDD`. -/
  day : Nat
  /-- The employer has jobs with increased risk ('poslovi sa povećanim rizikom'). -/
  increasedRisk : Bool
  /-- The worker did these tasks when P entered into force. -/
  inPostAtEntry : Bool
  /-- 'odgovarajuće osposobljen'. -/
  trained : Bool
  /-- 'položen stručni ispit'. -/
  examPassed : Bool
  /-- Exempted by decision of the ministry (P čl. 6 st. 2, čl. 10). -/
  exempted : Bool
  /-- A member of the armed forces or the police whose service rules are contrary to the ZZR (čl. 6 st. 2). -/
  contraryServiceRules : Bool
  deriving Repr

/-- Whether the person does the tasks of the worker for safety at work on that day. -/
inductive Conduct where
  | performs
  | abstains
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article }

/-- P čl. 20 (quoted above). Conditions: an employer with jobs of increased risk; a worker doing the tasks (in post at entry into force); a day within 48
months of 16. 10. 2021, from the day after the publication of 78/23. Allowed: doing the tasks, the examination not yet passed. It relaxes no other
condition: an untrained worker is allowed nothing. -/
def rulebook : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja stručnog ispita",
        gazette := "Službene novine Federacije BiH 83/21, 78/23", article := "čl. 20" }
    enacted := 20211016
    scope := fun s => s.increasedRisk = true ∧ s.inPostAtEntry = true ∧ 20231012 ≤ s.day ∧ s.day ≤ 20251016
    deontic := .permission fun s c => c = .performs → s.trained = true }

/-- ZZR čl. 34 st. 4 (quoted above). Condition: a worker for safety at work (the situation type), since 7. 11. 2020. Compliant: the tasks are done only by
one who is trained and has passed. Exceptions: the exempted (čl. 34 st. 6) and contrary service rules (čl. 6 st. 2: 'Odredbe ovog zakona ne primjenjuju
se na pripadnike oružanih snaga i policijske službenike, ako su u suprotnosti sa propisima koji regulišu službu'). -/
def law : Norm Case Conduct :=
  { source := lawSource "čl. 34 st. 4"
    enacted := 20201107
    scope := fun s => 20201107 ≤ s.day
    exceptions :=
      [{ source := lawSource "čl. 34 st. 6", holds := fun s => s.exempted = true },
       { source := lawSource "čl. 6 st. 2", holds := fun s => s.contraryServiceRules = true }]
    deontic := .duty fun s c => c = .performs → s.trained = true ∧ s.examPassed = true }

/-- 3. 6. 2024: a trained worker in post since before October 2021 in a factory with jobs of increased risk; not examined, not exempted. -/
def witness : Case :=
  { day := 20240603, increasedRisk := true, inPostAtEntry := true, trained := true, examPassed := false, exempted := false,
    contraryServiceRules := false }

theorem law_applies : law.applies witness := by
  refine ⟨by show 20201107 ≤ 20240603; decide, ?_⟩
  intro e he
  simp [law] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem collision : Collide rulebook law witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, law_applies, .performs, fun _ => rfl,
    fun h => Bool.noConfusion (h rfl).2⟩

/-- Witness: the worker above. P čl. 20 lets them go on with the tasks until 16. 10. 2025 without the examination; ZZR čl. 34 st. 4 requires that whoever
does them has passed it. The law ranks higher and does not give way to the bylaw. -/
theorem conflict : GenuineConflict rulebook law :=
  ⟨witness, collision, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- No collision for one who has passed. -/
theorem none_if_passed (s : Case) (h : s.examPassed = true) : ¬ Collide rulebook law s := by
  rintro ⟨_, _, c, hp, hn⟩
  exact hn fun hc => ⟨hp hc, h⟩

/-- No collision for one the ministry has exempted. -/
theorem none_if_exempted (s : Case) (h : s.exempted = true) : ¬ Collide rulebook law s :=
  not_collide_of_defeated_right ⟨{ source := lawSource "čl. 34 st. 6", holds := fun s => s.exempted = true }, by simp [law], h⟩

/-- No collision once the 48 months are over. -/
theorem none_after_term (s : Case) (h : 20251016 < s.day) : ¬ Collide rulebook law s :=
  fun hc => Nat.not_le_of_lt h hc.1.1.2.2.2

end BihLaw.Findings.Bih2012CrossCheck
