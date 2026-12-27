import BihLaw.Defeasible

/-!
# BIH-3865, cross-check (MH-2592)

Second formalization, written without reading `BihLaw.Findings.Bih3865` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2592 and the text in `corpus/`.

**Zakon o unutarnjim poslovima Kantona Središnja Bosna**, chapter V, on the police officers of the canton:

* čl. 31 st. 2: they may bring in and hold a person where there is a "osnovana sumnja" that the person committed or meant to commit an offence;
  čl. 32 st. 1: the police may hold a person in custody to bring them before the competent bodies, for an offence for which the criminal procedure
  law allows custody.
* čl. 32 st. 2: "Policija će sve osobe pritvorene primjereno člancima 31 i 32 stavke 1 odmah izvesti pred suca koji će odrediti da li trebaju biti zadržane u pritvoru. Ukoliko je neka osoba
  u pritvoru 24 sata, a nije izvedena pred suca, policija će je osloboditi."
* čl. 33 st. 1: persons so held are secured "prava koja imaju u skladu sa Zakonom o kaznenom postupku Federacije" and the two constitutions. It gives the person rights; it does not say
  that the time of čl. 32 st. 2 gives way to a longer one.

**Zakon o krivičnom postupku FBiH, čl. 153**:

* st. 1: the police may deprive a person of liberty on "osnovi sumnje" and a ground of čl. 146, and must "bez odlaganja, a najkasnije u roku od 24 sata
  sprovesti tužitelju"; st. 2: 72 hours for terrorism; st. 4: the person is released if not brought to the prosecutor in that time.
* st. 5: "Tužitelj je dužan osobu kojoj je oduzeta sloboda ispitati bez odlaganja, a najkasnije u roku od 24 sata i u tom roku odlučiti da li će se osoba kojoj je
  oduzeta sloboda pustiti na slobodu ili će dostaviti obrazloženi prijedlog za određivanje pritvora osiguravajući izvođenje osobe pred sudiju za prethodni postupak."

**Readings.**

* St. 1, 4 and 5 together allow the person to stay deprived of liberty while the prosecutor's 24 hours run: st. 4 orders release only where the person was not brought
  to the prosecutor, and st. 5 has the prosecutor decide on release within that time. An inference: no sentence says "may be held".
* The cantonal rule names the judge, not the prosecutor, so handing the person to the prosecutor does not stop its 24 hours while the police still hold them.
  `no_conflict_if_custody_ends_at_handover` is the reading that the custody of čl. 32 ends there.
* "u skladu sa Zakonom o kaznenom postupku" in čl. 32 st. 1 belongs to the offences for which custody is possible; st. 2 has no such words. `settled_if_canton_yields` is the
  reading that the whole article gives way.
* A prosecutor who has the person before a judge within the first 24 hours honours both, so this is no conflict of duties.
* The federal norm prevails or not by the division of powers in the Constitution of the Federation (čl. IV.C.3: rules of court procedure are laid down by federal laws; čl. III.4 a: police
  forces are the cantons' matter). That names the norm to apply and does not reconcile the two, so no priority is set.
-/

namespace BihLaw.Findings.Bih3865CrossCheck

open BihLaw

/-- A person deprived of liberty by the canton's police, at one moment. Hours are counted from the deprivation of liberty. -/
structure Situation where
  /-- ZKP čl. 153 st. 1: "osnovi sumnje" that the person committed an offence -/
  groundsForSuspicion : Bool
  /-- cantonal čl. 31 st. 2, 32 st. 1: "osnovana sumnja" -/
  reasonableSuspicion : Bool
  /-- a ground for detention of ZKP čl. 146 -/
  detentionGround : Bool
  /-- ZKP čl. 153 st. 2 -/
  terrorism : Bool
  /-- the hour the person was brought to the prosecutor, if they were -/
  toProsecutor : Option Nat
  /-- the prosecutor has decided on release or on proposing detention -/
  prosecutorDecided : Bool
  /-- the person was brought before a judge -/
  beforeJudge : Bool
  /-- the person is in the hands of the police now, also for the prosecutor -/
  heldByPolice : Bool
  /-- hours in custody so far -/
  hours : Nat

inductive Conduct where
  | keep
  | release
  deriving DecidableEq

/-- st. 1 and 2: the time for bringing the person to the prosecutor. -/
def timeToProsecutor (s : Situation) : Nat := if s.terrorism then 72 else 24

/-- The person was brought to the prosecutor in time, and the prosecutor's 24 hours still run. -/
def ProsecutorsTime (s : Situation) : Prop :=
  ∃ h, s.toProsecutor = some h ∧ h ≤ timeToProsecutor s ∧ h ≤ s.hours ∧ s.hours ≤ h + 24 ∧ s.prosecutorDecided = false

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 153 st. 1, 2, 4, 5" }

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 32 st. 2" }

/-- ZKP FBiH čl. 153 st. 1, 2, 4 and 5: the person may be kept while the prosecutor's time runs. -/
def keepForProsecutor : Norm Situation Conduct :=
  { source := federalSource, enacted := 20030801,
    scope := fun s => s.groundsForSuspicion = true ∧ s.detentionGround = true ∧ ProsecutorsTime s,
    deontic := .permission fun _ c => c = .keep }

/-- Cantonal čl. 32 st. 2: a person held by the police under čl. 31 or 32 st. 1 for 24 hours and not brought before a judge is released. -/
def releaseAfter24 : Norm Situation Conduct :=
  { source := cantonSource,
    scope := fun s => s.reasonableSuspicion = true ∧ s.heldByPolice = true ∧ 24 ≤ s.hours ∧ s.beforeJudge = false,
    deontic := .duty fun _ c => c = .release }

/-- A burglary suspect who may flee, brought to the prosecutor after 20 hours; at hour 30 the prosecutor has not yet decided, no judge has seen the suspect, and
the police still hold them. -/
def witness : Situation :=
  { groundsForSuspicion := true, reasonableSuspicion := true, detentionGround := true, terrorism := false, toProsecutor := some 20,
    prosecutorDecided := false, beforeJudge := false, heldByPolice := true, hours := 30 }

theorem collide : Collide keepForProsecutor releaseAfter24 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, 20, rfl, by decide, by decide, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, .keep, rfl, ?_⟩
  intro h
  cases h

/-- The suspect of `witness` falls under both articles: the federal law lets them be kept until the prosecutor's 24 hours end (hour 44), the cantonal law has the police
release them from hour 24. A federal and a cantonal law are of two legal orders, and neither gives way by its words. -/
theorem conflict : GenuineConflict keepForProsecutor releaseAfter24 :=
  ⟨witness, collide, unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- čl. 32 st. 2 read as speaking only of the custody before the person is handed to the prosecutor. -/
def releaseBeforeHandover : Norm Situation Conduct :=
  { releaseAfter24 with scope := fun s => releaseAfter24.scope s ∧ s.toProsecutor = none }

/-- On that reading no situation falls under both norms. -/
theorem no_conflict_if_custody_ends_at_handover : ¬ GenuineConflict keepForProsecutor releaseBeforeHandover := by
  intro ⟨_, hg, _⟩
  obtain ⟨_, _, h, hsome, _⟩ := hg.1.1
  have hnone := hg.2.1.1.2
  rw [hsome] at hnone
  cases hnone

/-- čl. 32 read as a whole as giving way to the criminal procedure law. -/
def releaseYielding : Norm Situation Conduct :=
  { releaseAfter24 with yields := fun src => src.act = federalSource.act }

/-- On that reading the pair is settled for the federal law. -/
theorem settled_if_canton_yields : Settled keepForProsecutor releaseYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => cases hp.1
  | posterior => cases hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · cases h.1
    · cases h.1
    · exact h

/-- A person brought before a judge falls outside the cantonal rule. -/
theorem no_collision_if_before_judge (s : Situation) (h : s.beforeJudge = true) : ¬ Collide keepForProsecutor releaseAfter24 s := by
  intro hc
  have hn := hc.2.1.1.2.2.2
  rw [h] at hn
  cases hn

/-! ## Added after the comparison with the first module

`conflict` above was written blind. It leaves out that the police and the prosecutor must act "bez odlaganja" within their hours (čl. 153 st. 1 and 5), a condition
the first module rightly has as an open term. With it: -/

def withoutDelay : OpenTerm Situation :=
  { term := "bez odlaganja", source := federalSource,
    decidedBy := "the judge for the preliminary proceedings, and the court that hears a claim for compensation",
    why := "the law gives an outer limit of 24 hours for each step and no measure of the delay inside it" }

def keepWithoutDelay : Norm Situation Conduct :=
  { keepForProsecutor with scope := fun s => keepForProsecutor.scope s ∧ withoutDelay.Holds s }

/-- The conflict of `witness`, if the steps so far were taken without delay. -/
theorem conflict_without_delay (h : Determined [withoutDelay] witness) : GenuineConflict keepWithoutDelay releaseAfter24 :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨collide.1.1, h _ (List.mem_singleton.2 rfl)⟩, collide.2.1, collide.2.2⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- ZKP FBiH čl. 153 st. 2 and 4: in a terrorism case the police may keep the person up to 72 hours before bringing them to the prosecutor; st. 2 does not say "bez odlaganja". -/
def keepTerrorismSuspect : Norm Situation Conduct :=
  { source := federalSource, enacted := 20030801,
    scope := fun s => s.groundsForSuspicion = true ∧ s.detentionGround = true ∧ s.terrorism = true ∧ s.toProsecutor = none ∧ s.hours ≤ 72,
    deontic := .permission fun _ c => c = .keep }

/-- A terrorism suspect at hour 30, still with the police and not yet before the prosecutor or a judge. No open term is needed, and nobody has taken the person over. -/
theorem conflict_terrorism : GenuineConflict keepTerrorismSuspect releaseAfter24 := by
  refine ⟨{ witness with terrorism := true, toProsecutor := none },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, .keep, rfl, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro h
  cases h

end BihLaw.Findings.Bih3865CrossCheck
