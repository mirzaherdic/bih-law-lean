import BihLaw.Defeasible

/-!
# BIH-2013, cross-check: the worker of an authorised organisation who has not passed the professional examination

Second formalization (MH-1782), made from the articles without sight of the first. "ZZR": Zakon o zaštiti na radu (Službene novine Federacije BiH
79/20, in force 7. 11. 2020). "PI": Pravilnik o sadržaju, programu, načinu i troškovima polaganja stručnog ispita radnika koji obavljaju stručne poslove
… (83/21, in force 16. 10. 2021; čl. 16 as replaced by 78/23, published 11. 10. 2023). "PO": Pravilnik o uvjetima koje moraju ispunjavati ovlaštene
organizacije … (23/21, in force 25. 3. 2021). Both rulebooks are issued under ZZR čl. 66 st. 3.

* ZZR čl. 66 st. 1: 'Radnik koji u ovlaštenoj organizaciji obavlja stručne poslove iz člana 64. stav (1) ovog zakona mora imati odgovarajuću stručnu
  spremu i položen stručni ispit koji se odnosi na obavljanje tih poslova, u skladu sa ovim zakonom.' Čl. 64 st. 1: the authorised organisation is the
  company or institution that meets the conditions and to which the minister issues the licence ('dozvolu') for the tasks of tač. a to d.
* PI čl. 16: 'Radnici koji obavljaju stručne poslove iz oblasti zaštite na radu u organizacijama o čijim se zahtjevima bude rješavalo u skladu sa
  Pravilnikom o uvjetima koje moraju ispunjavati ovlaštene organizacije …, bit će u obavezi da stručni ispit polože najkasnije u roku od 48 mjeseci od
  dana stupanja na snagu ovog pravilnika.'
* PO čl. 24: the same sentence with 'u roku od 24 mjeseca od dana stupanja na snagu posebnog pravilnika', that is of PI: until 16. 10. 2023.

**Reading.** An organisation licensed under PO is one whose request was decided under it, so its workers fall under the term of PI čl. 16, and until
16. 10. 2025 may do the tasks without the examination. The law requires it passed. Čl. 88 st. 2 ZZR keeps the *old* authorisation of organisations
authorised under the law of 1990 until their request is decided; it says nothing of a worker in an organisation already licensed under čl. 64, the only
case taken here. ZZR čl. 66 st. 3 delegates the content, programme, manner and costs of the examination, no delay and (unlike čl. 34 st. 6) no exemption.
-/

namespace BihLaw.Findings.Bih2013CrossCheck

/-- A worker of an organisation for safety at work and the tasks of ZZR čl. 64 st. 1 tač. a to d, on one day. -/
structure Case where
  /-- The day, `YYYYMMDD`. -/
  day : Nat
  /-- The organisation holds the minister's licence of ZZR čl. 64 st. 1. -/
  licensed : Bool
  /-- Its request is one decided under PO. -/
  decidedUnderPO : Bool
  /-- 'odgovarajuću stručnu spremu'. -/
  qualified : Bool
  /-- 'položen stručni ispit'. -/
  examPassed : Bool
  deriving Repr

/-- Whether the worker does the licensed professional tasks on that day. -/
inductive Conduct where
  | performs
  | abstains
  deriving DecidableEq, Repr

/-- The term of the rulebooks. Conditions: a worker doing the tasks in an organisation whose request is decided under PO; a day from `first` to `last`.
Allowed: doing the tasks, the examination not yet passed; the qualification is still required. -/
def termNorm (source : Source) (enacted first last : Nat) : Norm Case Conduct :=
  { source, enacted
    scope := fun s => s.decidedUnderPO = true ∧ first ≤ s.day ∧ s.day ≤ last
    deontic := .permission fun s c => c = .performs → s.qualified = true }

/-- PI čl. 16 (quoted above): 48 months from 16. 10. 2021, in the wording of 78/23 (from the day after its publication). -/
def rulebook : Norm Case Conduct :=
  termNorm
    { jurisdiction := .fbih, rank := .bylaw,
      act := "Pravilnik o sadržaju, programu, načinu i troškovima polaganja stručnog ispita radnika koji obavljaju stručne poslove iz oblasti zaštite na radu",
      gazette := "Službene novine Federacije BiH 83/21, 78/23", article := "čl. 16" }
    20211016 20231012 20251016

/-- PO čl. 24 (quoted above): 24 months from 16. 10. 2021. -/
def organisationsRulebook : Norm Case Conduct :=
  termNorm
    { jurisdiction := .fbih, rank := .bylaw,
      act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
      gazette := "Službene novine Federacije BiH 23/21", article := "čl. 24" }
    20210325 20211016 20231016

/-- ZZR čl. 66 st. 1 (quoted above). Conditions: the organisation is authorised (licensed, čl. 64 st. 1), since 7. 11. 2020. Compliant: the tasks are done
only by a worker with the qualification and the examination passed. The law writes no exception. -/
def law : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 66 st. 1" }
    enacted := 20201107
    scope := fun s => s.licensed = true ∧ 20201107 ≤ s.day
    deontic := .duty fun s c => c = .performs → s.qualified = true ∧ s.examPassed = true }

/-- 3. 6. 2024: a qualified engineer tests work equipment for a company licensed in 2022 under PO; the examination is not passed. -/
def witness : Case := { day := 20240603, licensed := true, decidedUnderPO := true, qualified := true, examPassed := false }

theorem collision : Collide rulebook law witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, .performs, fun _ => rfl,
    fun h => Bool.noConfusion (h rfl).2⟩

/-- Witness: the engineer above. PI čl. 16 leaves them until 16. 10. 2025 to pass the examination and lets them do the tasks meanwhile; ZZR čl. 66 st. 1
requires that they have passed it. The law ranks higher and does not give way to the bylaw. -/
theorem conflict : GenuineConflict rulebook law :=
  ⟨witness, collision, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The shorter term of PO čl. 24 collides with the law too, while it ran (the same worker on 5. 6. 2023). -/
theorem conflict_organisations : GenuineConflict organisationsRulebook law :=
  ⟨{ witness with day := 20230605 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, .performs, fun _ => rfl,
      fun h => Bool.noConfusion (h rfl).2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- No collision for one who has passed. -/
theorem none_if_passed (s : Case) (h : s.examPassed = true) : ¬ Collide rulebook law s := by
  rintro ⟨_, _, c, hp, hn⟩
  exact hn fun hc => ⟨hp hc, h⟩

/-- No collision in an organisation without the licence of čl. 64 (also one that keeps its old authorisation, čl. 88 st. 2). -/
theorem none_if_unlicensed (s : Case) (h : s.licensed = false) : ¬ Collide rulebook law s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih2013CrossCheck
