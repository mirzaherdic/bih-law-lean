import BihLaw.Defeasible

/-!
# BIH-2447, cross-check (MH-2274)

Second formalization, written without reading `BihLaw.Findings.Bih2447` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2274 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 12 st. 3: "Sedmično radno vrijeme uposlenika je 40 sati." Čl. 13 st. 1: a break of 30 minutes on each working day; st. 2:
  "Odmor u toku rada ne ulazi u radno vrijeme."
* Agreement čl. 3 st. 2: "Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu
  radno-pravne odnose za uposlenike se primjenjuje najpovoljnije pravo."
* Law čl. 109 st. 2: "Sedmično radno vrijeme policijskog službenika u pravilu se raspoređuje na pet radnih dana i traje 40 sati, što
  uključuje odmor u toku radnog dana i sedmice propisan Zakonom o radu."
* FBiH Zakon o radu čl. 44 st. 1: at least 30 minutes; st. 3: not counted into working time. By čl. 108 of the police law it applies to the
  officer only where that law does not provide otherwise, and čl. 109 st. 2 does.

**Conduct.** The minutes of work proper the officer has to do in the week beside the breaks. Under the agreement alone they are 2400;
under the law 2400 less the breaks.

**Priority.**
* Law čl. 108: "Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom." The law does not give way to the agreement; where it speaks, it is the norm to apply.
  The agreement is made for these very officers, so the clause does not make its rule lawful (`docs/method/conflicts--pay-and-collective-agreements.md`).
* The agreement's own clause, čl. 3 st. 2, decides the pair. The law gives more: the officer works the length of the breaks less for the
  same salary. So the agreement itself has the law's rule applied, and its čl. 13 st. 2 does not govern the officer. The clause is an
  `Exception` of the agreement's norm. It does not empty čl. 13 st. 2, which covers all employees of the ministry. Method: where 'the law
  gives more than the agreement, nothing collides'. That working time is a 'pravo iz radnog odnosa' in the sense of čl. 3 is an
  inference; without the clause the two collide (`conflict_without_clause`).

-/

namespace BihLaw.Findings.Bih2447CrossCheck

open BihLaw

/-- The collective agreement of the ministry and the police of Bosansko-podrinjski kanton Goražde. It is to be 'u skladu sa zakonom i
drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so it stands below a law: rank `bylaw`, the lowest the schema has. In force from
4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days longer (čl. 71, 73). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The police officers' law of the canton. -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := article }

structure Situation where
  /-- a police officer of the Uprava policije of the canton, in full-time work (law čl. 2, 109; agreement čl. 1, 13 st. 1) -/
  officer : Bool
  /-- the week falls in the time the agreement is applied (čl. 71, 73) -/
  agreementApplied : Bool
  /-- the ordinary week of five working days ('u pravilu'), no other schedule ordered under čl. 109 st. 4 or 110 -/
  ordinaryWeek : Bool
  /-- minutes of break the officer has in the week under the Zakon o radu -/
  breaks : Nat
  deriving DecidableEq, Repr

/-- Forty hours in minutes. -/
def fortyHours : Nat := 40 * 60

/-- The agreement's rule without its čl. 3 st. 2: forty hours of work beside the breaks. -/
def agreementAlone : Norm Situation Nat where
  source := kuSource "čl. 13 st. 2, čl. 12 st. 3"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧ s.ordinaryWeek = true ∧ 0 < s.breaks
  deontic := .duty fun _ work => work = fortyHours

/-- Law čl. 109 st. 2: work and breaks together are forty hours. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 109 st. 2"
  scope s := s.officer = true ∧ s.ordinaryWeek = true
  deontic := .duty fun s work => work + s.breaks = fortyHours

/-- Agreement čl. 13 st. 2 with its own čl. 3 st. 2: it gives way where the law asks for less work (`fortyHours - breaks`). -/
def agreement : Norm Situation Nat :=
  { agreementAlone with exceptions := [⟨kuSource "čl. 3 st. 2", fun s => fortyHours - s.breaks < fortyHours⟩] }

/-- Wherever there is a break to count, the law is the more favourable and the agreement gives way: no conflict. -/
theorem no_conflict : ¬ GenuineConflict agreement law := by
  intro ⟨s, ⟨⟨hs, he⟩, _, _⟩, _⟩
  have hb : 0 < s.breaks := hs.2.2.2
  refine he _ (List.mem_singleton.2 rfl) ?_
  show fortyHours - s.breaks < fortyHours
  unfold fortyHours
  omega

/-- Control: without čl. 3 st. 2 an ordinary week with five breaks of 30 minutes is 40 hours of work in the agreement and 37.5 in the law. -/
theorem conflict_without_clause : GenuineConflict agreementAlone law := by
  refine ⟨⟨true, true, true, 150⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c h
  have h₁ : c = 2400 := h.1
  have h₂ : c + 150 = 2400 := h.2
  omega

end BihLaw.Findings.Bih2447CrossCheck
