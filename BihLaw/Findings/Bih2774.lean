import BihLaw.Defeasible

/-!
# BIH-2774: emergency slaughter of a sick cow that cannot be brought to a slaughterhouse, FBiH Zakon o veterinarstvu čl. 75: allowed outside it (st. 2), allowed only in a slaughterhouse (st. 3)

Formalized in MH-1991. Službene novine Federacije BiH 46/00, not amended (`meta.json`).

**The text.**
* čl. 75 st. 1: 'Klanje životinja iz člana 2. stav 1. tačka 2. ovog zakona, … namijenjenih ishrani ljudi putem javne potrošnje, …, dopušteno je samo u objektima iz člana 19. stav 1. ovog zakona.'
* st. 2: 'Iznimno od odredbe stava 1. ovog člana, klanje životinja dopušteno je i izvan klaonice samo u slučaju klanja iz nužde koje nije moguće obaviti u klaonici.'
* st. 3: 'Klanje kopitara i papkara oboljelih od bolesti zbog kojih klanje nije zabranjeno, dopušteno je samo u klaonici, bez obzira da li je njihovo meso namijenjeno javnoj potrošnji ili potrošnji u vlastitom
  domaćinstvu.'
* čl. 2 st. 1 tač. 1, 2: 'papkari (goveda, bivoli, ovce, koze i svinje)'; 'Životinje za klanje - kopitari, papkari, perad, kunići, te divljač iz uzgajališta čije meso je namijenjeno za ishranu ljudi'.

**Modelling choices.**
* St. 2 is an exception from st. 1, so it is encoded for the cases of st. 1 only: an animal for slaughter whose meat goes to public consumption.
* 'Klanje iz nužde' is not defined in the act: an `OpenTerm`. That the slaughter cannot be done in a slaughterhouse is a fact.
* **Does emergency slaughter reach sick animals at all?** Čl. 45 st. 1 says so for infectious diseases ('klanja iz nužde zaraženih ili na zaraznu bolest sumnjivih životinja'). Čl. 74 st. 3 sets 'bolesnu životinju' received for
  slaughter beside 'iz nužde zaklanu životinju' received for processing, which can be read the other way (`no_collision_if_injuries_only`).
* **Specialis.** Each paragraph compared whole: st. 2 also covers injured animals, poultry and rabbits; st. 3 also slaughter that is not urgent and meat for the household. The conditions cross.
* **The other readings** (no word of the act chooses one): st. 2 is an exception of st. 3 too; st. 3 is a limit of st. 2; st. 2 for the sick hoofed animals alone is the special rule. St. 2 names st. 1 alone as the rule it departs
  from. The 'bez obzira' of st. 3 speaks of where the meat goes, not of the emergency, so it is no `overrides`.
-/

namespace BihLaw.Findings.Bih2774

inductive Species where
  /-- 'kopitari i papkari' -/
  | hoofed
  /-- poultry, rabbits, farmed game -/
  | otherForSlaughter
  deriving DecidableEq, Repr

inductive Health where
  | healthy
  | injured
  /-- ill with a disease for which slaughter is not forbidden -/
  | ill
  /-- ill with a disease for which slaughter is forbidden -/
  | illSlaughterForbidden
  deriving DecidableEq, Repr

structure Case where
  species : Species
  health : Health
  /-- The meat is meant for public consumption (else for the own household). -/
  publicConsumption : Bool
  /-- The slaughter can be done in a slaughterhouse. -/
  slaughterhousePossible : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | slaughterInSlaughterhouse
  | slaughterOutside
  | noSlaughter
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

def nuzda : OpenTerm Case :=
  { term := "klanja iz nužde", source := src "čl. 75 st. 2"
    decidedBy := "the veterinary inspector who supervises the slaughter, under court review"
    why := "the act uses the term in čl. 45, 72, 74 and 75 and defines it nowhere" }

/-- čl. 75 st. 2 with st. 1 (quoted above). Conditions encoded: an animal for slaughter (every `Species`) with meat for public consumption, no disease for which slaughter is forbidden, an emergency, and slaughter in a
slaughterhouse not possible. Allowed: to slaughter outside. -/
def permission : Norm Case Conduct :=
  { source := src "čl. 75 st. 2"
    scope := fun s => s.publicConsumption = true ∧ s.health ≠ .illSlaughterForbidden ∧ s.slaughterhousePossible = false ∧ nuzda.Holds s
    deontic := .permission fun _ c => c = .slaughterOutside }

/-- čl. 75 st. 3 (quoted above). Conditions encoded: a hoofed animal, ill with a disease for which slaughter is not forbidden; wherever the meat goes. Compliant: not to slaughter it outside a slaughterhouse. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 75 st. 3"
    scope := fun s => s.species = .hoofed ∧ s.health = .ill
    deontic := .duty fun _ c => c ≠ .slaughterOutside }

/-- A cow, ill with a disease for which slaughter is not forbidden, about to die and not fit to be moved to a slaughterhouse; the meat is for sale. -/
def witness : Case := { species := .hoofed, health := .ill, publicConsumption := true, slaughterhousePossible := false }

/-- The same case with a broken leg and no disease. -/
def injuredCow : Case := { witness with health := .injured }

theorem collide (h : Determined [nuzda] witness) : Collide permission ban witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, h nuzda (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.slaughterOutside, rfl, fun hn => hn rfl⟩⟩

/-- The witness in words: a cow is ill with a disease for which slaughter is not forbidden, is about to die and cannot be moved. If that is an emergency, st. 2 allows slaughter on the spot; st. 3 allows the slaughter of sick
hoofed animals only in a slaughterhouse. St. 3 also covers slaughter that is not urgent, st. 2 also an injured cow (`injuredCow`, an emergency too: second hypothesis, used only to show that st. 2 is not the narrower
rule). One article, no clause that orders the two: the conflict is genuine. -/
theorem conflict (h : Determined [nuzda] witness) (h' : Determined [nuzda] injuredCow) : GenuineConflict permission ban :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := injuredCow) ⟨rfl, by decide, rfl, h' nuzda (List.mem_singleton.mpr rfl)⟩ (fun hb => Health.noConfusion hb.2))
      (not_moreSpecific_of (t := { witness with publicConsumption := false }) ⟨rfl, rfl⟩ (fun hp => Bool.noConfusion hp.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- St. 3 if the exception of st. 2 held for it too. -/
def banWithException : Norm Case Conduct :=
  { ban with exceptions := [{ source := src "čl. 75 st. 2", holds := permission.scope }] }

/-- Then the sick cow may be slaughtered on the spot and nothing collides. -/
theorem not_genuine_if_exception_reaches_sick : ¬ GenuineConflict permission banWithException :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1.1

/-- St. 2 if st. 3 took the sick hoofed animals out of it. -/
def permissionLimited : Norm Case Conduct :=
  { permission with exceptions := [{ source := src "čl. 75 st. 3", holds := ban.scope }] }

/-- Then the sick cow may not be slaughtered on the spot and nothing collides. -/
theorem not_genuine_if_ban_limits_permission : ¬ GenuineConflict permissionLimited ban :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

/-- If emergency slaughter meant injured animals only, no case would fall under both. -/
theorem no_collision_if_injuries_only (s : Case) :
    ¬ Collide { permission with scope := fun s => permission.scope s ∧ s.health = .injured } ban s :=
  fun h => Health.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-- St. 2 taken for the sick hoofed animals alone is the special rule and prevails. -/
theorem settled_if_sick_hoofed_alone : Settled { permission with scope := fun s => permission.scope s ∧ ban.scope s } ban :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with publicConsumption := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Where a slaughterhouse can be reached, st. 2 allows nothing and the two agree. -/
theorem no_collision_if_slaughterhouse_possible (s : Case) (h : s.slaughterhousePossible = true) : ¬ Collide permission ban s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

end BihLaw.Findings.Bih2774
