import BihLaw.Defeasible

/-!
# BIH-2550: appeal against the ruling that takes an insured person off the insurance: 15 days (FBiH law on the unified system of contributions čl. 22 st. 2) or eight (FBiH Zakon o Poreznoj upravi čl. 79 st. 2, 76 st. 2) (rejected)

"ZJS": Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09 to 96/21). "ZPU": Zakon o Poreznoj upravi Federacije BiH (33/02 to 44/22).

* ZJS čl. 22 st. 1: 'Porezna uprava rješenjem odjavljuje osiguranika sa osiguranja po službenoj dužnosti ili na njegov zahtjev u slučajevima: …'. St. 2: 'Protiv
  rješenja iz stava 1. ovog člana može se izjaviti žalba Federalnom ministarstvu finansija u roku od 15 dana od dana dostavljanja rješenja.'
* ZPU čl. 76 st. 2: 'Žalba se neposredno predaje ili šalje poštom organu koji je donio prvostepeno rješenje u roku od osam (8) dana od dana prijema prvostepenog
  rješenja.' It governs, by st. 1, rulings on additionally assessed tax.
* ZPU čl. 79 st. 1: '… porezni obveznik ima pravo žalbe i na sva druga rješenja Porezne uprave koja se izdaju u skladu sa odredbama ovog zakona.' St. 2: 'Žalbe na
  sva rješenja kojim se ne utvrđuje dodatno razrezana porezna obaveza u postupku kontrole … podnose [se] po istom postupku utvrđenom u članovima 76. do člana 78.'

**The eight days do not reach this ruling.** Čl. 79 st. 1 names the rulings it adds by the law they are issued under: 'u skladu sa odredbama ovog zakona'. If it covered
rulings under every law, these words would say nothing. St. 2 sets the procedure for the appeals st. 1 gives; its 'sva rješenja' stands against the rulings of čl. 76.
The deregistration is issued under ZJS čl. 22, which gives the power and the grounds; no article of the ZPU speaks of taking anyone off an insurance, and ZPU čl. 7
counts duties 'utvrđena i drugim zakonima' apart. ZPU čl. 1 st. 1 (since 40/10) says that the law regulates the basis for applying the ZJS too; that describes its
subject and does not turn a ruling under the ZJS into one under the ZPU. ZPU čl. 2 st. 1 gives its provisions priority where another law regulates the same matter
otherwise; it does not widen what they cover. So no ruling falls under both limits (`never_both`, `not_genuine`). This is a reading of čl. 79, not a clause.

**The date of the eight days.** Unlike čl. 78 st. 2 in BIH-1850, čl. 76 st. 2 is a rule of 2010. The text of 33/02 had eight *working* days from the *making* of the ruling, for a
first appeal that the Tax Administration itself decided, and a second appeal to the Ministry (čl. 77). 40/10 čl. 39 and 40 (in force 22. 7. 2010) replaced this with one appeal
and a new limit: not a change of a name.

**The other reading of čl. 79** (every ruling of the Tax Administration) has no single result; it depends on whom čl. 79 covers:
* whoever the ruling concerns: the ZJS rule is the narrower, the ZPU rule the later one with a clause: genuine (`conflict_if_every_ruling`);
* only a 'porezni obveznik' (the word of st. 1), while ZJS čl. 22 st. 2 names no person: the conditions cross, and *posterior* and *express* both point to the ZPU
  (`settled_if_every_ruling_of_taxpayers`).
-/

namespace BihLaw.Findings.Bih2550

open BihLaw

/-- The provision a ruling of the Tax Administration is issued under. -/
inductive Basis where
  /-- the ZPU -/
  | zpu
  /-- ZJS čl. 22 st. 1: taking an insured person off the insurance -/
  | deregistration
  deriving DecidableEq, Repr

/-- An appeal against a first-instance ruling of the Tax Administration. -/
structure Appeal where
  basis : Basis
  /-- the ruling concerns a 'porezni obveznik' (ZPU čl. 3 tač. (2)) -/
  taxpayer : Bool
  /-- days from the delivery of the ruling to the appeal -/
  day : Nat
  /-- days by which the end of the eight days moves when the last one is not a working day (ZPU čl. 3 tač. (11)) -/
  shift8 : Nat := 0
  /-- the same for the 15 days -/
  shift15 : Nat := 0
  deriving Repr

/-- What the authority does about the time of the appeal; the appellant can meet both limits by appealing early. -/
inductive Ruling where
  | rejectsAsLate
  | takesUp
  deriving DecidableEq, Repr

/-- Which rulings ZPU čl. 79 covers. -/
inductive Reach where
  /-- those issued under the ZPU: the reading taken -/
  | underThisLaw
  /-- all, whomever they concern: not taken -/
  | everyRuling
  /-- all that concern a taxpayer: not taken -/
  | everyRulingOfTaxpayers
  deriving DecidableEq, Repr

def Covers : Reach → Appeal → Prop
  | .underThisLaw, s => s.basis = .zpu ∧ s.taxpayer = true
  | .everyRuling, _ => True
  | .everyRulingOfTaxpayers, s => s.taxpayer = true

def zjsAct : String := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa"

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

/-- ZJS čl. 22 st. 2 (quoted above). Condition: a ruling of st. 1. Compliant: rejected as late exactly when more than 15 days have passed. In force 14. 7. 2009. -/
def fifteenDays : Norm Appeal Ruling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zjsAct,
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 22 st. 2" }
    enacted := 20090714
    scope := fun s => s.basis = .deregistration
    deontic := .duty fun s c => c = .rejectsAsLate ↔ 15 + s.shift15 < s.day }

/-- ZPU čl. 76 st. 2 with čl. 79 (quoted above), on the reading `r`. Compliant: rejected as late exactly when more than eight days have passed. `enacted`: 40/10, which
wrote the limit. `overrides`: čl. 2 st. 1, '… žalbe na porezna rješenja … drugačije uređene drugim zakonima u Federaciji, tada će odredbe ovog zakona imati prioritet';
given at full strength although a deregistration is hardly a 'porezno rješenje'. The reading taken does not depend on it. -/
def eightDays (r : Reach) : Norm Appeal Ruling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zpuAct,
        gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article := "čl. 76 st. 2, čl. 79" }
    enacted := 20100722
    scope := Covers r
    overrides := fun src => src.act = zjsAct
    deontic := .duty fun s c => c = .rejectsAsLate ↔ 8 + s.shift8 < s.day }

/-- No ruling falls under both limits. -/
theorem never_both (s : Appeal) : ¬ ((eightDays .underThisLaw).applies s ∧ fifteenDays.applies s) := by
  intro ⟨h1, h2⟩
  have e1 : s.basis = .zpu := h1.1.1
  have e2 : s.basis = .deregistration := h2.1
  rw [e1] at e2
  cases e2

/-- The rejection: the two limits are in no conflict. -/
theorem not_genuine : ¬ GenuineConflict (eightDays .underThisLaw) fifteenDays :=
  fun ⟨s, h, _⟩ => never_both s ⟨h.1, h.2.1⟩

/-- An entrepreneur is taken off the insurance ex officio and appeals on the twelfth day. -/
def twelfthDay : Appeal := { basis := .deregistration, taxpayer := true, day := 12 }

/-- On a reading of čl. 79 that covers that ruling, the authority could not honour both limits. -/
theorem collide_if_covered (r : Reach) (h : Covers r twelfthDay) : Collide (eightDays r) fifteenDays twelfthDay := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h1, h2⟩
  have hr : c = .rejectsAsLate := h1.2 (by decide)
  exact absurd (h2.1 hr) (by decide)

theorem posterior_eight (r : Reach) : PrevailsBy .posterior (eightDays r) fifteenDays :=
  ⟨rfl, rfl, show zpuAct ≠ zjsAct by decide, show 0 < 20090714 by decide, show 20090714 < 20100722 by decide⟩

/-- Reading not taken: čl. 79 covers every ruling, whomever it concerns. The earlier rule is then the special one, and the conflict genuine. -/
theorem conflict_if_every_ruling : GenuineConflict (eightDays .everyRuling) fifteenDays := by
  have h := unsettled_specialis_posterior (a := fifteenDays) (b := eightDays .everyRuling)
    ⟨rfl, rfl, fun _ _ => trivial, ⟨.zpu, true, 0, 0, 0⟩, trivial, fun e => Basis.noConfusion e⟩ (posterior_eight _)
  exact ⟨twelfthDay, collide_if_covered _ trivial, h.2, h.1⟩

/-- Reading not taken: čl. 79 covers every ruling that concerns a taxpayer. The conditions cross, and the later rule with the priority clause prevails. -/
theorem settled_if_every_ruling_of_taxpayers : Settled (eightDays .everyRulingOfTaxpayers) fifteenDays := by
  refine ⟨⟨.posterior, rfl, posterior_eight _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : false = true := hp.2.2.1 ⟨.deregistration, false, 0, 0, 0⟩ rfl
    cases h
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20100722 < 20090714 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, eightDays, fifteenDays])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2550
