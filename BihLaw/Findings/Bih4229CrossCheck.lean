import BihLaw.Defeasible

/-!
# BIH-4229, cross-check (MH-3942)

Second formalization, written without reading `BihLaw.Findings.Bih4229` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/fbih/pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo/` and
`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine/`.

* House rules čl. 61 st. 8: "Ako je osuđena osoba neopravdano prekidala rad (bjekstvo, disciplinski kažnjavanje, odbijanje da radi i sl.) u
  kumulativnom trajanju dužine od tri dana, rokovi za godišnji odmor računaju se od dana kada je posljednji put ponovo počela rad." St. 7 has
  the same for breaks "duže od tri dana" ("neprekidan rad"). St. 8 begins at three days, st. 7 above three: the witness has five.
* The time limit that runs again is the six months of st. 2. Until they have passed since the last return to work there is no annual rest.
* Law čl. 79 st. 1 counts work "ukupno": in all, whatever lies between. It names one thing that does not count, treatment after deliberate
  self-injury, and no break. `no_collision_if_unbroken` is the other reading (regular work means work without such a break).
* Law čl. 79 st. 3: "Visina i način korištenja godišnjeg odmora propisuje se pravilnikom o kućnom redu ustanove"; čl. 100 st. 1 leaves the
  house rules "način korištenja neprekidnog odmora". Both speak of how long the rest is and how it is used, not of who has it or when it is
  earned, so the law's norm does not yield. `settled_if_delegated` is the other reading.
* The reasons of a break are those the text names; the witness refused to work, so no open term is needed.
* Conduct: the working days of rest the prisoner takes as of right in the year.
-/

namespace BihLaw.Findings.Bih4229CrossCheck

open BihLaw

/-- Why work was interrupted: the cases st. 8 names, or a good reason. -/
inductive Break where
  | escape
  | disciplinaryPunishment
  | refusalToWork
  | goodReason
  deriving DecidableEq

/-- A person serving a sentence in the prison in Sarajevo. -/
structure Prisoner where
  /-- months spent at regular work, in all, days of interruption left out -/
  monthsWorked : Nat
  /-- months spent in medical treatment -/
  monthsTreated : Nat
  /-- the treatment followed a deliberate self-injury -/
  selfInjury : Bool
  reason : Break
  /-- days of interruption, added up -/
  daysInterrupted : Nat
  /-- months of work and treatment since the last return to work -/
  monthsSinceReturn : Nat

/-- The months the law counts: work and treatment, but not treatment after deliberate self-injury. -/
def Prisoner.counted (p : Prisoner) : Nat :=
  p.monthsWorked + (if p.selfInjury then 0 else p.monthsTreated)

def houseRules : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
    article := "čl. 61 st. 8" }

def executionLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    article := "čl. 79 st. 1" }

/-- čl. 61 st. 8 with st. 2: after three days of unjustified interruption the six months run from the last return; before they end, no rest. -/
def noRest : Norm Prisoner Nat :=
  { source := houseRules,
    enacted := 20241004,
    scope := fun p => p.reason ≠ .goodReason ∧ 3 ≤ p.daysInterrupted ∧ p.monthsSinceReturn < 6,
    deontic := .duty fun _ days => days = 0 }

/-- čl. 79 st. 1: "Osuđeni koji su proveli na redovnom radu ukupno šest mjeseci, uključujući i vrijeme provedeno na liječenju, osim u slučaju
namjernog samopovređivanja, imaju pravo na neprekidni odmor najmanje 18, a najviše do 30 radnih dana tokom jedne godine." -/
def lawRest : Norm Prisoner Nat :=
  { source := executionLaw,
    enacted := 19981201,
    scope := fun p => 6 ≤ p.counted,
    deontic := .permission fun _ days => 18 ≤ days ∧ days ≤ 30 }

/-- Worked four months, refused to work for five days, then worked three months more: seven in all, three since the return. -/
def witness : Prisoner := ⟨7, 0, false, .refusalToWork, 5, 3⟩

theorem collide : Collide noRest lawRest witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl (by decide : 6 ≤ witness.counted),
    18, ⟨by decide, by decide⟩, (by decide : ¬ (18 : Nat) = 0)⟩

/-- A prisoner worked four months, refused to work for five days and worked three months more. The law counts seven months in all and gives
18 to 30 working days of rest; the house rules count three and give none yet. The house rules are a bylaw and neither text gives way to the
other: the conflict is genuine. -/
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

/-- The law's right if "redovni rad" meant work without an unjustified break of three days. -/
def lawRestUnbroken : Norm Prisoner Nat :=
  { lawRest with scope := fun p => 6 ≤ p.counted ∧ ¬ (p.reason ≠ .goodReason ∧ 3 ≤ p.daysInterrupted ∧ p.monthsSinceReturn < 6) }

theorem no_collision_if_unbroken : ¬ GenuineConflict noRest lawRestUnbroken :=
  fun ⟨_, hg⟩ => hg.1.2.1.1.2 hg.1.1.1

/-- Six months after the return the house rules give the rest too. -/
theorem no_collision_after_six_months (p : Prisoner) (h : 6 ≤ p.monthsSinceReturn) : ¬ Collide noRest lawRest p :=
  fun hc => Nat.not_lt.2 h hc.1.1.2.2

end BihLaw.Findings.Bih4229CrossCheck
