import BihLaw.Defeasible

/-!
# BIH-2573, cross-check (MH-2751)

Second formalization, written without reading `BihLaw.Findings.Bih2573` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2751 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 22 st. 4 tač. b: "po svakom darivanju krvi 2 slijedeća radna dana ili 2 dana po želji djelatnika u roku od 30 dana,
  uz njegov pismeni zahtjev."
* Agreement čl. 22 st. 7: "Ukupan zbroj dana plaćenog dopusta iz prethodnih stavaka, u jednoj kalendarskoj godini ne može preći 7
  (sedam) dana, osim iz slučaja iz stavka (5)." St. 5 is the award of two days for exceptional results.
* Zakon o radu čl. 53 st. 4: "Radnik dragovoljni davatelj krvi, za svako darivanje ima pravo na najmanje jedan dan plaćenog
  odsustva." Its seven days (st. 1) are for marriage, childbirth, serious illness and death in the family; st. 4 stands beside them.
* Zakon o radu čl. 19 st. 1: "Kolektivnim ugovorom, … ne mogu se utvrditi nepovoljnija prava od prava utvrđenih ovim Zakonom."

**How the Zakon o radu reaches the ministry's staff.** Each only as far as the staff law does not say otherwise:
* civil servants, čl. 54: "primjenjuju se Zakon o radu, … osim ako ovim Zakonom nije drugačije utvrđeno";
* employees ('namještenici'), čl. 2: "Na radno-pravni status namještenika … koji nije uređen ovim zakonom primjenjuju se županijski
  propisi o radu i kolektivni ugovori";
* police officers, čl. 97: "ukoliko nije drugačije određeno ovim Zakonom".

**What the staff laws say on paid leave.**
* Police, čl. 102 st. 1: up to five working days a year "u sljedećim slučajevima", the last "selidba i drugi razlozi: do dva radna
  dana". 'Other reasons' can take in a donation, so the police law is read here as saying otherwise: an exception.
* Civil servants, čl. 55 st. 1 and 2: "na plaćeno odsustvo do sedam radnih dana u jednoj kalendarskoj godini"; employees, čl. 50
  st. 1: the same, under conditions the Government sets. Neither names a ground or the donation of blood. `conflict` reads them as the
  counterpart of the seven days of Zakon o radu čl. 53 st. 1, which stand there beside the day for a donation. If they are instead
  the whole of the paid leave these persons can have, the day of st. 4 does not reach them and nothing collides
  (`no_conflict_if_staff_laws_exhaust`). No words of the two laws decide it.

**Priority.** The agreement is below the law. Zakon o radu čl. 19 st. 3 gives the worker the most favourable right: it names the norm
to apply and does not make the agreement's lower rule lawful, which čl. 19 st. 1 forbids. The agreement's own sentence, čl. 3 st. 3
("Ugovorom ili drugim pojedinačnim aktima, primjenjuje se za uposlenika najpovoljnije pravo"), speaks of contracts and individual acts
and not of a law; read as giving way to the law it would remove the collision (`no_conflict_if_agreement_gives_way`).
-/

namespace BihLaw.Findings.Bih2573CrossCheck

open BihLaw

/-- The three groups of the ministry's staff (agreement čl. 1 st. 1; Zakon o unutarnjim poslovima čl. 30). -/
inductive Status where
  | police
  | civilServant
  | employee
  deriving DecidableEq, Repr

/-- One donation of blood by a person, and the paid leave for it. -/
structure Situation where
  /-- employed in the interior ministry of the canton (agreement čl. 1 st. 2) -/
  inMinistry : Bool
  status : Status
  /-- the agreement is applied: from 11. 9. 2024 (čl. 67), for 24 months and at most 90 days more (čl. 62) -/
  agreementApplied : Bool
  /-- a voluntary donor who has given blood ('dragovoljni davatelj krvi', 'za svako darivanje') -/
  donated : Bool
  /-- the person asks in writing for the leave ('uz njegov pismeni zahtjev') -/
  requested : Bool
  /-- the days asked for fall in the calendar year whose days are counted (čl. 22 st. 7) -/
  sameYear : Bool
  /-- days of paid leave already used in that year under čl. 22 st. 1, 4 and 6; the award of st. 5 is not counted -/
  used : Nat
  deriving DecidableEq, Repr

/-- The collective agreement; the corpus gives it the rank `bylaw`, below the law (Zakon o radu čl. 140 st. 1: 'sukladno zakonu'). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24"
    article := article }

def labourSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o radu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25"
    article := article }

def policeSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25"
    article := article }

def civilServantSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
    article := article }

def employeeSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)"
    article := article }

/-- Agreement čl. 22 st. 7 with st. 4 tač. b: the days granted for the donation (the conduct) and those already used in the calendar
year are at most seven together. St. 4 is a 'prethodni stavak' and only st. 5 is left out of the sum, so 'neovisno od stavka (1)' in
st. 4 does not take the donor's days out of it. -/
def cap : Norm Situation Nat where
  source := kuSource "čl. 22 st. 7"
  enacted := 20240911
  scope s := s.inMinistry = true ∧ s.agreementApplied = true ∧ s.sameYear = true
  deontic := .duty fun s days => s.used + days ≤ 7

/-- Police law čl. 97 with čl. 102 st. 1: that law has its own list of paid leave, with 'drugi razlozi'. -/
def policeOwnRule : Exception Situation :=
  ⟨policeSource "čl. 97; čl. 102 st. 1", fun s => s.status = .police⟩

/-- Zakon o radu čl. 53 st. 4, for the staff to whom the staff laws extend it: at least one day for the donation. -/
def donorDay : Norm Situation Nat where
  source := labourSource "čl. 53 st. 4"
  enacted := 20170811
  scope s := s.donated = true ∧ s.requested = true
  exceptions := [policeOwnRule]
  deontic := .duty fun _ days => 1 ≤ days

/-- Any civil servant or employee of the ministry who has used the seven days. -/
theorem conflict_at (s : Situation) (hm : s.inMinistry = true) (ha : s.agreementApplied = true) (hd : s.donated = true)
    (hr : s.requested = true) (hy : s.sameYear = true) (hst : s.status ≠ .police) (hu : 7 ≤ s.used) :
    GenuineConflictAt cap donorDay s := by
  refine ⟨⟨⟨⟨hm, ha, hy⟩, ?_⟩, ⟨⟨hd, hr⟩, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he; cases he
  · intro e he
    simp only [donorDay, List.mem_singleton] at he
    subst he
    exact hst
  · intro days h
    have h₁ : s.used + days ≤ 7 := h.1
    have h₂ : 1 ≤ days := h.2
    omega

/-- An employee ('namještenik') of the ministry uses five days for the birth of a child in March 2026 and two for moving house in
April, gives blood in May 2026 and asks for the next day. The agreement allows no further day in the year; the labour law gives at
least one. -/
theorem conflict : GenuineConflict cap donorDay :=
  ⟨⟨true, .employee, true, true, true, true, 7⟩, conflict_at _ rfl rfl rfl rfl rfl (by decide) (by decide)⟩

/-- The same for a civil servant. -/
theorem conflict_civil_servant : GenuineConflictAt cap donorDay ⟨true, .civilServant, true, true, true, true, 7⟩ :=
  conflict_at _ rfl rfl rfl rfl rfl (by decide) (by decide)

/-- The higher norm, the labour law, is the one to apply; that does not make the agreement's rule lawful. -/
theorem law_prevails : PrevailsBy .superior donorDay cap := ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Boundary: while a day of the seven is left, one day honours both. -/
theorem no_collision_with_a_day_left (s : Situation) (hu : s.used < 7) : ¬ Collide cap donorDay s := by
  intro h
  exact h.2.2 1 ⟨(by show s.used + 1 ≤ 7; omega), Nat.le_refl 1⟩

/-- A police officer is outside the finding as read here: the police law has its own rule. -/
theorem no_collision_for_police (s : Situation) (hp : s.status = .police) : ¬ Collide cap donorDay s :=
  not_collide_of_defeated_right ⟨policeOwnRule, List.mem_singleton.mpr rfl, hp⟩

/-! ## The other readings -/

/-- The day for a donation if the seven days of the staff laws are all the paid leave their staff can have, so that each staff law
'says otherwise' (čl. 54 with 55) or 'regulates' the matter (čl. 2 with 50). -/
def donorDayIfExhausted : Norm Situation Nat :=
  { donorDay with
    exceptions := [policeOwnRule,
      ⟨civilServantSource "čl. 54; čl. 55 st. 1, 2", fun s => s.status = .civilServant⟩,
      ⟨employeeSource "čl. 2; čl. 50 st. 1", fun s => s.status = .employee⟩] }

/-- On that reading the labour law's day reaches nobody the agreement covers, and there is no conflict. -/
theorem no_conflict_if_staff_laws_exhaust : ¬ GenuineConflict cap donorDayIfExhausted := by
  intro ⟨s, hg⟩
  have hex := hg.1.2.1.2
  cases hs : s.status with
  | police => exact hex policeOwnRule (by simp [donorDayIfExhausted]) hs
  | civilServant =>
    exact hex ⟨civilServantSource "čl. 54; čl. 55 st. 1, 2", fun s => s.status = .civilServant⟩ (by simp [donorDayIfExhausted]) hs
  | employee =>
    exact hex ⟨employeeSource "čl. 2; čl. 50 st. 1", fun s => s.status = .employee⟩ (by simp [donorDayIfExhausted]) hs

/-- The ceiling if čl. 3 st. 3 of the agreement makes it give way to a law that gives the donor a day the ceiling refuses. -/
def capGivingWay : Norm Situation Nat :=
  { cap with exceptions := [⟨kuSource "čl. 3 st. 3", fun s => s.donated = true ∧ s.requested = true ∧ 7 ≤ s.used⟩] }

theorem no_conflict_if_agreement_gives_way : ¬ GenuineConflict capGivingWay donorDay := by
  intro ⟨s, hg⟩
  have hdon := hg.1.2.1.1
  by_cases hu : 7 ≤ s.used
  · exact hg.1.1.2 _ (List.mem_singleton.mpr rfl) ⟨hdon.1, hdon.2, hu⟩
  · exact hg.1.2.2 1 ⟨(by show s.used + 1 ≤ 7; omega), Nat.le_refl 1⟩

end BihLaw.Findings.Bih2573CrossCheck
