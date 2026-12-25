import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1991 (rejected): acting director of the legal aid institute of Zapadnohercegovački kanton (Zakon o Županijskom zavodu za pravnu pomoć čl. 10 st. 4) and the canton's own appointments law (čl. 4, 6 st. 1)

Examined in MH-1435. "ZPP" is the law on the institute, "ZIM" the canton's appointments law, "ZDS" its civil service law.

* ZPP čl. 10 st. 4: 'Do postavljenja ravnatelja, Vlada može imenovati vršitelja dužnosti ravnatelja, koji će obavljati funkciju
  ravnatelja.' St. 2: the director is appointed by the Government after a public competition 'sukladno Zakonu o ministarskim, vladinim i
  drugim imenovanjima u Županiji Zapadnohercegovačkoj'.
* ZIM čl. 6 st. 1: the responsible official ensures 'da se sva imenovanja izvrše sukladno odredbama ovog zakona', and 'da se nijedno konačno
  imenovanje u regulirano tijelo ne izvrši ukoliko nisu primijenjene odredbe ovog Zakona'.
* ZIM čl. 4: 'Ovaj zakon se ne primjenjuje na imenovanja kraća od šest mjeseci, kao i na imenovanja obuhvaćena zakonom kojim se regulira
  status državnih službenika …, izuzev imenovanja koja su izričito izuzeta navedenim zakonom.'
* ZIM čl. 2 st. 1 tač. 1.5: a 'regulirano tijelo' is a) one in which the authorities have a legal interest, c) to which they have the lawful
  right to appoint. (17/20 deleted b.)
* ZIM čl. 17 st. 1: 'Ovaj Zakon čitat će se zajedno s i kao dopuna postojećim zakonima …', unless they are contrary to it; it does not change
  who appoints.
* ZDS čl. 5 st. 1: the director of the institute is no civil servant (named).

**Why nothing collides.** ZPP čl. 10 st. 4 says who may appoint an acting director (the Government) and when (while there is no director). It
does not say that this may be done without a competition, and it names no length. TK's law did say it ('може без конкурса', BIH-1400), and the
canton's preschool law names a length ('do godinu dana', BIH-1873); st. 4 does neither. Silence on the procedure excludes none, as decided
for BIH-1338 and the police boards. The ZIM fills the gap, as its čl. 17 st. 1 says ('dopuna'). The Government can use the whole of the
power of st. 4 and honour the ZIM, in two ways:

1. by the open procedure, for any length (`by_open_procedure`);
2. by appointments each shorter than six months, one after another until the director is appointed (`by_short_terms`). ZIM čl. 4 does not
   forbid repeating them; the federal law does ('koja se ne mogu ponoviti'), and the canton's law has no such words.

To make the result robust st. 4 is written here as a *duty* to have an acting director for the whole vacancy (`wholeVacancy`). That is more
than its 'može' says; if even that can be honoured with the ZIM, the power can. The candidate's witness, one appointment for eight months
without the procedure, breaches the ZIM, but st. 4 does not say it is allowed.

**The questions of the issue.**
* Whether an acting appointment is a 'konačno imenovanje' (tač. 1.3) is not decided: it is counted as an appointment under čl. 6 st. 1,
  the reading most favourable to the candidate. If it is none, the ZIM asks less and nothing collides either.
* Čl. 10 st. 4 is an exception to st. 2 as to the person: without a director the function may be given to an acting one. It does not say
  that the ZIM stays out, and čl. 6 st. 1 applies of its own force, not through st. 2.
* ZIM čl. 9 st. 3 ('poseban postupak izbora') is not used: st. 4 lays down no procedure at all. Its reach stays open (BIH-0399).
* The 'odgovorni javni službenik' is the founder of the body (tač. 1.6), and the institute was founded by a law of the Assembly (ZPP čl. 1), so
  čl. 6 st. 1 may address the Assembly and not the Government. It is taken here to bind the Government too, again in the candidate's favour.
* Priority matters only on the reading not taken: if st. 4 did permit an appointment for the whole vacancy without the procedure, the pair would be
  a genuine conflict, special and earlier against general and later (`conflict_if_permission`), and the finding should be reopened.
-/

namespace BihLaw.Findings.Bih1991

open BihLaw

def zppSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o Županijskom zavodu za pravnu pomoć",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/08, 4/09, 20/13, 10/17, 26/24",
    article := "čl. 10 st. 4" }

def zimSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20", article }

/-- The post to be filled. -/
inductive Office where
  /-- the director of the institute -/
  | instituteDirector
  /-- another post: ZIM tač. 1.5 a) and c), and what the ZDS says of the appointment -/
  | other (legalInterest rightToAppoint coveredByZds exemptedByZds : Bool)
  deriving DecidableEq, Repr

/-- ZIM čl. 2 st. 1 tač. 1.5 a) and c). The institute is such a body: a cantonal administrative organisation answerable to the Government
(ZPP čl. 2, 5), which appoints its director (čl. 10 st. 2, 4). -/
def Office.regulated : Office → Prop
  | .instituteDirector => True
  | .other i r _ _ => i = true ∧ r = true

/-- ZIM čl. 4, second half: covered by the ZDS and not expressly exempted there. The director of the institute is exempted by name (ZDS čl. 5
st. 1). -/
def Office.leftToZds : Office → Prop
  | .instituteDirector => False
  | .other _ _ c e => c = true ∧ e = false

/-- A post without a holder. -/
structure Case where
  office : Office
  /-- how many months pass until the holder is appointed -/
  vacancyMonths : Nat

/-- One appointment to the post, or to act in it. -/
structure Term where
  months : Nat
  /-- by the open procedure of the ZIM (čl. 3, 8 to 12) -/
  openProcedure : Bool

/-- How the authority fills the post until the holder is appointed: appointments one after another. -/
abbrev Conduct := List Term

def Conduct.months (c : Conduct) : Nat := (c.map Term.months).foldr (· + ·) 0

/-- ZPP čl. 10 st. 4 (quoted above), written stronger than it is: an acting director for the *whole* time until the director is appointed.
Condition: the institute has no director. -/
def wholeVacancy : Norm Case Conduct :=
  { source := zppSource
    enacted := 20080408
    scope := fun k => k.office = .instituteDirector ∧ 0 < k.vacancyMonths
    deontic := .duty fun k c => c.months = k.vacancyMonths }

/-- What the ZIM asks: every appointment by the open procedure, unless shorter than six months (čl. 6 st. 1, čl. 4). -/
def openUnlessShort (c : Conduct) : Prop :=
  ∀ t ∈ c, t.openProcedure = true ∨ t.months < 6

/-- ZIM čl. 6 st. 1 (quoted above). Condition: a vacant post in a regulated body. Exception: čl. 4, second half. The first half of čl. 4 depends
on the length the authority chooses, so it stands in `openUnlessShort`. In force since 8. 7. 2020 as 17/20 wrote čl. 4 and tač. 1.5. -/
def appointmentsLaw : Norm Case Conduct :=
  { source := zimSource "čl. 6 st. 1"
    enacted := 20200708
    scope := fun k => k.office.regulated ∧ 0 < k.vacancyMonths
    exceptions := [{ source := zimSource "čl. 4", holds := fun k => k.office.leftToZds }]
    deontic := .duty fun _ c => openUnlessShort c }

/-- First way: one acting director chosen by the open procedure, for any length. -/
theorem by_open_procedure (n : Nat) : ∃ c : Conduct, c.months = n ∧ openUnlessShort c :=
  ⟨[⟨n, true⟩], by simp [Conduct.months], by intro t ht; simp at ht; subst ht; exact Or.inl rfl⟩

/-- Second way: without the open procedure, appointments shorter than six months one after another, for any length. -/
theorem by_short_terms (n : Nat) :
    ∃ c : Conduct, c.months = n ∧ openUnlessShort c ∧ ∀ t ∈ c, t.openProcedure = false := by
  induction n with
  | zero => exact ⟨[], rfl, (by intro t ht; cases ht), (by intro t ht; cases ht)⟩
  | succ n ih =>
    obtain ⟨c, hm, ho, hp⟩ := ih
    refine ⟨⟨1, false⟩ :: c, ?_, ?_, ?_⟩
    · simp only [Conduct.months, List.map_cons, List.foldr_cons] at hm ⊢
      omega
    · intro t ht
      rcases List.mem_cons.mp ht with h | h
      · subst h; exact Or.inr (by decide)
      · exact ho t h
    · intro t ht
      rcases List.mem_cons.mp ht with h | h
      · subst h; rfl
      · exact hp t h

/-- The candidate's eight months, lawfully: five months and three. -/
example : Conduct.months [⟨5, false⟩, ⟨3, false⟩] = 8 ∧ openUnlessShort [⟨5, false⟩, ⟨3, false⟩] := by
  refine ⟨rfl, ?_⟩
  intro t ht
  simp at ht
  rcases ht with h | h <;> subst h <;> exact Or.inr (by decide)

/-- Whatever the length of the vacancy, an acting director for all of it honours both laws. -/
theorem no_collision (k : Case) : ¬ Collide wholeVacancy appointmentsLaw k := by
  intro ⟨_, _, h⟩
  obtain ⟨c, hm, ho⟩ := by_open_procedure k.vacancyMonths
  exact h c ⟨hm, ho⟩

/-- The rejection of BIH-1991. -/
theorem not_genuine : ¬ GenuineConflict wholeVacancy appointmentsLaw :=
  fun ⟨k, h⟩ => no_collision k h.1

/-- The appointments law does govern the vacancy of the institute's director. -/
theorem zim_applies (n : Nat) (h : 0 < n) : appointmentsLaw.applies ⟨.instituteDirector, n⟩ := by
  refine ⟨⟨trivial, h⟩, ?_⟩
  intro e he
  have he' := List.mem_singleton.mp he
  subst he'
  exact id

/-- Both norms govern every such vacancy (the theorem above is not vacuous). -/
theorem both_apply (n : Nat) (h : 0 < n) :
    wholeVacancy.applies ⟨.instituteDirector, n⟩ ∧ appointmentsLaw.applies ⟨.instituteDirector, n⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, zim_applies n h⟩

/-- The reading not taken: st. 4 permits an acting director for the whole vacancy in any manner, also by one appointment without the open
procedure. -/
def asPermission : Norm Case Conduct :=
  { wholeVacancy with deontic := .permission fun k c => c.months ≤ k.vacancyMonths }

theorem special : PrevailsBy .specialis asPermission appointmentsLaw :=
  ⟨rfl, rfl, fun k h => ⟨by rw [show k.office = .instituteDirector from h.1]; trivial, h.2⟩,
    ⟨.other true true false false, 1⟩, ⟨⟨rfl, rfl⟩, by decide⟩, fun h => Office.noConfusion h.1⟩

theorem later : PrevailsBy .posterior appointmentsLaw asPermission :=
  ⟨rfl, rfl, by decide, (by decide : 0 < 20080408), (by decide : 20080408 < 20200708)⟩

/-- On that reading one acting director appointed for eight months without the procedure is allowed by one law and barred by the other, and
specialis and posterior point opposite ways. -/
theorem conflict_if_permission : GenuineConflict asPermission appointmentsLaw := by
  refine ⟨⟨.instituteDirector, 8⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, zim_applies 8 (by decide),
    [⟨8, false⟩], Nat.le_refl 8, ?_⟩, unsettled_specialis_posterior special later⟩
  intro h
  rcases h ⟨8, false⟩ (List.Mem.head _) with h | h
  · exact Bool.noConfusion h
  · exact absurd h (by decide)

end BihLaw.Findings.Bih1991
