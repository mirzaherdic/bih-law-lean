import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1192, cross-check (MH-1242)

Second formalization, written from the claim and the text in `corpus/` without reading `BihLaw.Findings.Bih1192` or the
finding's explanation (`docs/method/cross-check.md`).

**Cantonal law.** Zakon o obrazovanju odraslih (Narodne novine Županije Zapadnohercegovačke 17/15):

* čl. 2 st. 2, čl. 14 st. 2: an adult (and a participant) is a person "starij[a] od 15 godina" who is no regular pupil.
* čl. 5 st. 3 tač. a: formal adult education includes "osnovno obrazovanje odraslih".
* čl. 30 st. 1: "Troškove pohađanja obrazovanja odraslih snose polaznici, poslodavac kod kojega je uposlen ili Zavod za
  zapošljavanje, a mogu i drugi subjekti sukladno mogućnostima …"
* čl. 31 st. 1: the budget covers "troškove izvođenja programa osnovnog obrazovanja odraslih za sve polaznike do 18 godina
  života, koji imaju prebivalište u Županiji Zapadnohercegovačkoj najmanje godinu dana". Read as an exception to čl. 30
  st. 1: where the budget pays, the participant is not charged. This is the reading that leaves the least conflict.

Čl. 28 of the cantonal primary school law sends the primary education of adults to this law, so it adds no free place.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju (Službeni glasnik BiH 18/03):

* čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci."
* čl. 16 st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života."
* čl. 1: the cantons and the institutions registered for "obrazovanj[e] odraslih" (which it counts among the 'škole') must
  apply the law's norms, and its principles and standards "ne mogu se smanjivati". Čl. 20 st. 3: adult education is
  regulated by cantonal laws "u skladu s principima i standardima definiranim ovim zakonom".

**The reading the result needs.** Čl. 16 st. 5 covers the primary education of a child outside regular school. Its second
sentence says 'every child' and names no form of schooling, and čl. 1 and 20 bring adult education under the law. If it
covered regular pupils only, nobody would fall under both norms (`no_overlap_if_regular_only`).
-/

namespace BihLaw.Findings.Bih1192CrossCheck

open BihLaw

/-- A person attending a programme of education in Županija Zapadnohercegovačka. -/
structure Situation where
  /-- age in completed months -/
  ageMonths : Nat
  /-- a regular pupil ('redoviti učenik') -/
  regularPupil : Bool
  /-- enrolled in a programme of adult education under the cantonal law (čl. 14 st. 1) -/
  adultProgramme : Bool
  /-- the programme is one of primary education (cantonal čl. 5 st. 3 tač. a) -/
  primaryEducation : Bool
  /-- completed months of 'prebivalište' in the canton, 0 when there is none -/
  residenceMonths : Nat
  /-- the programme is held by a public institution -/
  publicInstitution : Bool
  deriving Repr, DecidableEq

/-- Who bears the cost of attending. -/
inductive Payer where
  | participant
  | employerOrOther
  | budget
  deriving Repr, DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := article }

/-- Cantonal čl. 31 st. 1: the budget pays for participants in primary education "do 18 godina života, koji imaju
prebivalište u Županiji Zapadnohercegovačkoj najmanje godinu dana". -/
def budgetFunded : Exception Situation :=
  { source := cantonal "čl. 31 st. 1"
    holds := fun s => s.primaryEducation = true ∧ s.ageMonths < 18 * 12 ∧ 12 ≤ s.residenceMonths }

/-- Cantonal čl. 30 st. 1: "Troškove pohađanja obrazovanja odraslih snose polaznici, …". Conditions: an adult of čl. 2 st. 2
(older than 15, no regular pupil) in a programme of adult education. It lets the participant be charged; it does not insist,
since an employer, the employment office or others may pay. Čl. 40 st. 2 ("U slučaju sukoba odredbi ovoga zakona i drugog
zakona, primijenit će se odredbe ovog zakona") is `overrides`; it cannot reach a law of another legal order. In force on
the eighth day after 16 July 2015 (čl. 41). -/
def participantsPay : Norm Situation Payer :=
  { source := cantonal "čl. 30 st. 1"
    enacted := 20150724
    scope := fun s => s.adultProgramme = true ∧ 15 * 12 < s.ageMonths ∧ s.regularPupil = false
    exceptions := [budgetFunded]
    overrides := fun src => src.rank = .law
    deontic := .permission fun _ c => c = .participant }

/-- State čl. 16 st. 5: "Besplatno osnovno obrazovanje osigurava se svoj djeci", with st. 6 (a child is a person under 18).
Conditions: primary education, a child. `publicInstitution` is added to the text's conditions: whether a private school may
charge (čl. 26) is left out, which only narrows the norm. Honoured when the child does not pay. In force on publication,
1 July 2003 (čl. 61). -/
def freeForEveryChild : Norm Situation Payer :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }
    enacted := 20030701
    scope := fun s => s.primaryEducation = true ∧ s.ageMonths < 18 * 12 ∧ s.publicInstitution = true
    deontic := .duty fun _ c => c ≠ .participant }

/-- The witness: aged 16, no regular pupil, in a public institution's programme of primary education for adults, with
three months of residence in the canton. -/
def witness : Situation :=
  { ageMonths := 16 * 12, regularPupil := false, adultProgramme := true, primaryEducation := true, residenceMonths := 3,
    publicInstitution := true }

/-- A 16-year-old who moved to the canton three months ago finishes primary school in a public institution's programme for
adults. Cantonal čl. 30 st. 1 lets the institution charge the participant, and čl. 31 st. 1 does not help before a year of
residence. State čl. 16 st. 5 and 6 make the primary education of anyone under 18 free. Different legal orders, neither
norm yields: genuine. -/
theorem conflict : GenuineConflict participantsPay freeForEveryChild :=
  ⟨witness,
    ⟨⟨⟨rfl, by decide, rfl⟩, by
        intro e he
        cases he with
        | head => intro h; exact absurd h.2.2 (by decide)
        | tail _ h => cases h⟩,
      ⟨⟨rfl, by decide, rfl⟩, by intro e he; cases he⟩,
      .participant, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The limit of the conflict: after a year of residence the budget pays, and the two norms do not collide. -/
theorem no_collision_after_a_year {s : Situation} (h : 12 ≤ s.residenceMonths) :
    ¬ Collide participantsPay freeForEveryChild s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 budgetFunded (List.mem_singleton.2 rfl) ⟨hb.1.1, hb.1.2.1, h⟩

/-- If čl. 16 st. 5 covered regular pupils only, nobody would fall under both norms. -/
theorem no_overlap_if_regular_only {s : Situation} (h : s.regularPupil = true) : ¬ participantsPay.applies s := by
  intro ⟨hs, _⟩
  have := hs.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1192CrossCheck
