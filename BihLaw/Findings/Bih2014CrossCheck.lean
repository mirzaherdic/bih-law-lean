import BihLaw.Defeasible

/-!
# BIH-2014, cross-check: who pays the examination of the safety worker the employer registers

Second formalization (MH-1782), made from the articles without sight of the first. "ZZR": Zakon o zaštiti na radu (Službene novine Federacije BiH
79/20, in force 7. 11. 2020). "P": Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu … (83/21, in force 16. 10. 2021), issued
under ZZR čl. 34 st. 6.

* P čl. 17 st. 1: 'Troškovi polaganja stručnog ispita u vidu naknade za polaganje stručnog ispita iznose 200,00 KM. Troškove polaganja stručnog ispita
  snosi kandidat koji se sam prijavi. Ukoliko poslodavac prijavi kandidata za polaganje stručnog ispita, poslodavac može da snosi troškove polaganja
  stručnog ispita.' St. 4: half, 100 KM, where only the special part is taken.
* ZZR čl. 31: 'Mjere zaštite koje provodi poslodavac i koje se odnose na sigurnost i zaštitu zdravlja na radu ne smiju radnicima prouzrokovati
  finansijske obaveze.' Čl. 85 st. 2 tač. 5: a fine for the employer 'ako od radnika zahtijeva sudjelovanje u troškovima provođenja mjera zaštite na radu'.
* ZZR čl. 34 st. 1: 'Poslodavac kod kojeg postoje poslovi sa povećanim rizikom određuje jednog ili više radnika koji će obavljati poslove vezane za
  sprječavanje rizika na radu i zaštitu zdravlja radnika.' St. 4: that worker must have passed the examination.

**Reading.** 'Može da snosi' leaves the choice to the employer. The fee must be paid before the examination (P čl. 8 st. 3), so where the employer does
not bear it, it falls on the candidate. Is the examination a protective measure the employer carries out? For the worker it designates under čl. 34 st. 1,
yes: the designation is a duty of the employer (part three, 'Obaveze poslodavca'), the law requires the examination for exactly that function (st. 4), and
čl. 9 st. 1 counts among the rules and measures of protection 'načine i postupke osposobljavanja' (tač. d) and 'ostale mjere za sprječavanje rizika na
radu' (tač. g). A candidate who is not the employer's worker, or whom it did not designate, is outside čl. 31 here. One could object that the
examination is the worker's own qualification; the text of čl. 31 draws no such line, and the worker sits it for the employer's duty.
-/

namespace BihLaw.Findings.Bih2014CrossCheck

/-- A candidate for the professional examination of the worker for safety at work, since P is in force. -/
structure Case where
  /-- The employer registered the candidate ('poslodavac prijavi kandidata'), not the candidate themself. -/
  registeredByEmployer : Bool
  /-- The candidate is a worker of that employer (ZZR čl. 3 st. 1 tač. b). -/
  worker : Bool
  /-- The employer has jobs with increased risk (ZZR čl. 34 st. 1). -/
  increasedRisk : Bool
  /-- The employer has designated the candidate as its worker for safety at work (ZZR čl. 34 st. 1). -/
  designated : Bool
  /-- The fee in KM: 200, or 100 for the special part only (P čl. 17 st. 1, 4). -/
  fee : Nat
  /-- A member of the armed forces or the police whose service rules are contrary to the ZZR (čl. 6 st. 2). -/
  contraryServiceRules : Bool
  deriving Repr

/-- The part of the fee, in KM, the employer bears; the candidate bears the rest. -/
structure Payment where
  byEmployer : Nat
  deriving Repr

def byCandidate (s : Case) (c : Payment) : Nat := s.fee - c.byEmployer

/-- P čl. 17 st. 1, third sentence (quoted above). Condition: the employer registered the candidate. Allowed: the employer bears any part of the fee, also
none ('može'). -/
def rulebook : Norm Case Payment :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja stručnog ispita",
        gazette := "Službene novine Federacije BiH 83/21, 78/23", article := "čl. 17 st. 1" }
    enacted := 20211016
    scope := fun s => s.registeredByEmployer = true
    deontic := .permission fun s c => c.byEmployer ≤ s.fee }

/-- ZZR čl. 31 with čl. 34 st. 1 (quoted above). Conditions: a worker of the employer; the measure is carried out by the employer (it registers the worker
it has designated for safety at work, having jobs with increased risk). Compliant: nothing of the fee falls on the worker. Exception: contrary service
rules of the armed forces and the police (čl. 6 st. 2). -/
def law : Norm Case Payment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20",
        article := "čl. 31, čl. 34 st. 1, čl. 85 st. 2 tač. 5" }
    enacted := 20201107
    scope := fun s => s.worker = true ∧ s.increasedRisk = true ∧ s.designated = true ∧ s.registeredByEmployer = true
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 6 st. 2" }
         holds := fun s => s.contraryServiceRules = true }]
    deontic := .duty fun s c => byCandidate s c = 0 }

/-- A factory with jobs of increased risk registers the worker it has designated for safety at work; the fee is 200 KM. -/
def witness : Case :=
  { registeredByEmployer := true, worker := true, increasedRisk := true, designated := true, fee := 200, contraryServiceRules := false }

theorem law_applies : law.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [law] at he
  subst he
  simp [witness]

theorem collision : Collide rulebook law witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, law_applies, ⟨0⟩, Nat.zero_le _, by show ¬ (200 - 0 = 0); decide⟩

/-- Witness: the factory above bears nothing. P čl. 17 st. 1 allows it ('može da snosi'), and the 200 KM fall on the worker; ZZR čl. 31 forbids that a
protective measure of the employer causes the worker a financial obligation. The law ranks higher and does not give way to the bylaw. -/
theorem conflict : GenuineConflict rulebook law :=
  ⟨witness, collision, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- An employer that bears the whole fee honours the law, and P allows it. -/
theorem full_payment_lawful (s : Case) : (⟨s.fee⟩ : Payment).byEmployer ≤ s.fee ∧ byCandidate s ⟨s.fee⟩ = 0 :=
  ⟨Nat.le_refl _, Nat.sub_self _⟩

/-- No collision for a candidate who registers on their own: there the candidate pays (P čl. 17 st. 1, second sentence). -/
theorem none_if_self_registered (s : Case) (h : s.registeredByEmployer = false) : ¬ Collide rulebook law s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

end BihLaw.Findings.Bih2014CrossCheck
