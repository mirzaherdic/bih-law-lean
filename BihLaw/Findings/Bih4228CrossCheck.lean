import BihLaw.Defeasible

/-!
# BIH-4228, cross-check (MH-3942)

Second formalization, written without reading `BihLaw.Findings.Bih4228` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/fbih/pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo/` and
`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine/`.

* House rules čl. 61 st. 12: "Osobe osuđene na kaznu zatvora do jedne godine nemaju pravo na godišnji odmor." No exception. St. 2 repeats
  the law's right; st. 12 takes it from these prisoners.
* The "godišnji odmor" of the house rules and of čl. 79 st. 3 of the law is the "neprekidni odmor" of čl. 79 st. 1: one article, one rest.
* Law čl. 79 st. 3: "Visina i način korištenja godišnjeg odmora propisuje se pravilnikom o kućnom redu ustanove"; čl. 100 st. 1 leaves the
  house rules "način korištenja neprekidnog odmora". Both speak of how long the rest is and how it is used, not of who has it or when it is
  earned, so the law's norm does not yield. `settled_if_delegated` is the other reading.
* The law has no condition on the length of the sentence.
* Conduct: the working days of rest the prisoner takes as of right in the year.
-/

namespace BihLaw.Findings.Bih4228CrossCheck

open BihLaw

/-- A person serving a sentence in the prison in Sarajevo. -/
structure Prisoner where
  /-- length of the prison sentence, in months -/
  sentenceMonths : Nat
  /-- months spent at regular work, in all -/
  monthsWorked : Nat
  /-- months spent in medical treatment -/
  monthsTreated : Nat
  /-- the treatment followed a deliberate self-injury -/
  selfInjury : Bool

/-- The months the law counts: work and treatment, but not treatment after deliberate self-injury. -/
def Prisoner.counted (p : Prisoner) : Nat :=
  p.monthsWorked + (if p.selfInjury then 0 else p.monthsTreated)

def houseRules : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
    article := "čl. 61 st. 12" }

def executionLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    article := "čl. 79 st. 1" }

/-- čl. 61 st. 12: a sentence "do jedne godine" (one year included) gives no annual rest. -/
def noRest : Norm Prisoner Nat :=
  { source := houseRules,
    enacted := 20241004,
    scope := fun p => p.sentenceMonths ≤ 12,
    deontic := .duty fun _ days => days = 0 }

/-- čl. 79 st. 1: "Osuđeni koji su proveli na redovnom radu ukupno šest mjeseci, uključujući i vrijeme provedeno na liječenju, osim u slučaju
namjernog samopovređivanja, imaju pravo na neprekidni odmor najmanje 18, a najviše do 30 radnih dana tokom jedne godine." -/
def lawRest : Norm Prisoner Nat :=
  { source := executionLaw,
    enacted := 19981201,
    scope := fun p => 6 ≤ p.counted,
    deontic := .permission fun _ days => 18 ≤ days ∧ days ≤ 30 }

/-- Sentenced to ten months, seven of them worked, none in treatment. -/
def witness : Prisoner := ⟨10, 7, 0, false⟩

theorem collide : Collide noRest lawRest witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : (10 : Nat) ≤ 12), Norm.applies_of_no_exceptions rfl (by decide : 6 ≤ witness.counted),
    18, ⟨by decide, by decide⟩, (by decide : ¬ (18 : Nat) = 0)⟩

/-- A prisoner sentenced to ten months has worked seven. The law gives them 18 to 30 working days of rest; the house rules none. The house
rules are a bylaw and neither text gives way to the other: the conflict is genuine. -/
theorem conflict : GenuineConflict noRest lawRest :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails lawRest noRest witness :=
  (superior_beats_posterior (a := lawRest) (b := noRest) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- The law's right if čl. 79 st. 3 left the house rules also the conditions of the right. -/
def lawRestDelegating : Norm Prisoner Nat :=
  { lawRest with yields := fun src => src.act = houseRules.act }

theorem settled_if_delegated : Settled noRest lawRestDelegating := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun e => nomatch (show Rank.law = Rank.bylaw from e))
  | posterior => exact absurd hp.2.1 (fun e => nomatch (show Rank.law = Rank.bylaw from e))
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- With less than six counted months the law gives nothing, and nothing collides. -/
theorem no_collision_before_six_months (p : Prisoner) (h : p.counted < 6) : ¬ Collide noRest lawRest p :=
  fun hc => Nat.not_le.2 h hc.2.1.1

end BihLaw.Findings.Bih4228CrossCheck
