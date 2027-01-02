import BihLaw.Defeasible

/-!
# BIH-4477: pay compensation of an employed mother in Zapadnohercegovački kanton, both parents resident for less than a year

Law ("FL"): Zakon o zaštiti obitelji s djecom, 22/22, 14/23, 2/25. Instruction ("N"): Naputak o postupku ostvarivanja prava iz Zakona o zaštiti
obitelji s djecom, 24/22, 16/23, issued under FL čl. 36.

* FL čl. 21 st. 2: 'Naknadu umjesto plaće ostvaruje žena-majka u radnom odnosu za vrijeme odsutnosti s posla radi trudnoće, poroda i njege djeteta …
  ako je prije otvaranja porodiljnog dopusta ostvarila radni staž u trajanju od najmanje devet mjeseci.' FL čl. 4 st. 1: 'Prava po ovom Zakonu ostvaruje
  osoba koja je državljanin Bosne i Hercegovine i koja ima prebivalište na području Županije.' No length of residence.
* N čl. 13 st. 3: 'Uz zahtjev iz stavka (2) ovog članka prilaže se sljedeće: … f) dokaz o prebivalištu žene-majke na području Županije najmanje godinu
  dana prije otvaranja porodiljnog dopusta …, a ukoliko žena-majka ima prebivalište kraće od godinu dana, potrebno je dostaviti dokaz o prebivalištu
  bračnog druga, odnosno oca djeteta, na području Županije najmanje godinu dana'.

**A condition, not only a list of papers.** The reading taken is that the centre may not grant the compensation without one of the two proofs. Ground: item
f) has a fallback. Where the mother has not lived there for a year, the father's year 'je potrebno' to prove. A paper that only showed residence (the
law's condition) would need neither a length nor a fallback. The same pair of tests is a condition of another right, the support of a mother not in
employment (FL čl. 30 st. 4, 6), and FL čl. 21 does not have it. Where the law wants a length of residence it says so (also čl. 13 st. 3, 15 st. 1 a).
This is an inference, and the other reading has grounds too: N čl. 9 st. 1 gives the compensation 'u skladu s člankom 21. Zakona', N čl. 21 st. 2 has the
centre decide 'u skladu sa Zakonom', and under FBiH Zakon o upravnom postupku čl. 135 st. 3 (applied by FL čl. 38) missing evidence does not by itself
defeat a request: the body decides 'prema materijalnom propisu'. On that reading nothing collides (`apart_if_only_a_list`). No clause decides.

**FL čl. 36** lets the minister 'bliže regulirati sva pitanja koja se odnose na ostvarivanje prava'. It does not say that the law gives way to what he
lays down, so it sets no `yields`; `settled_if_law_gives_way` shows what such a clause would do.
-/

namespace BihLaw.Findings.Bih4477

open BihLaw

/-- A mother who asks for the pay compensation. Residence in full months, counted back from the opening of the leave. -/
structure Mother where
  /-- Citizen of BiH (FL čl. 4 st. 1). -/
  citizen : Bool
  /-- Has residence in the canton (FL čl. 4 st. 1). -/
  resident : Bool
  /-- Employed, and absent from work for pregnancy, birth and care of the child (FL čl. 21 st. 2). -/
  onLeave : Bool
  /-- The employer is a natural person or a legal person of private law (FL čl. 27 st. 1; N čl. 1 tač. c). -/
  privateEmployer : Bool
  /-- Months of service before the opening of the leave. -/
  serviceMonths : Nat
  /-- Uses the same right under other rules (FL čl. 4 st. 5). -/
  sameRightElsewhere : Bool
  /-- The request reached the centre within 30 days of the opening of the leave (FL čl. 28 st. 1; N čl. 13 st. 2). -/
  inTime : Bool
  motherMonths : Nat
  fatherMonths : Nat
  deriving Repr

/-- The centre's decision on the request. -/
structure Decision where
  grants : Bool
  deriving Repr

def lawSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := art }

def instructionSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23", article := art }

/-- FL čl. 21 st. 2 with čl. 4 st. 1, 27 st. 1 and 28 (quoted above). Conditions: citizen, resident, on maternity leave from a private employer, nine
months of service, request in time. Exception: the same right is used under other rules (čl. 4 st. 5). Compliant: the centre grants it. -/
def compensation : Norm Mother Decision :=
  { source := lawSource "čl. 21 st. 2, čl. 4 st. 1"
    scope := fun m => m.citizen = true ∧ m.resident = true ∧ m.onLeave = true ∧ m.privateEmployer = true ∧ 9 ≤ m.serviceMonths ∧ m.inTime = true
    exceptions := [{ source := lawSource "čl. 4 st. 5", holds := fun m => m.sameRightElsewhere = true }]
    deontic := .duty fun _ d => d.grants = true }

/-- N čl. 13 st. 3 tač. f (quoted above), read as a condition. Conditions: a request of a mother on leave from a private employer (st. 2), neither
she nor the father resident for a year, so neither proof exists. Compliant: the compensation is not granted. -/
def yearOfResidence : Norm Mother Decision :=
  { source := instructionSource "čl. 13 st. 3 tač. f"
    scope := fun m => m.onLeave = true ∧ m.privateEmployer = true ∧ m.motherMonths < 12 ∧ m.fatherMonths < 12
    deontic := .duty fun _ d => d.grants = false }

def witness : Mother :=
  { citizen := true, resident := true, onLeave := true, privateEmployer := true, serviceMonths := 24, sameRightElsewhere := false, inTime := true,
    motherMonths := 8, fatherMonths := 8 }

theorem collide : Collide compensation yearOfResidence witness := by
  refine ⟨⟨by simp [compensation, witness], ?_⟩, Norm.applies_of_no_exceptions rfl (by simp [yearOfResidence, witness]), ?_⟩
  · intro e he
    simp only [compensation, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro d ⟨h1, h2⟩
    exact Bool.noConfusion (h1.symm.trans h2)

/-- The witness in words: an employee of a private firm with two years of service, a citizen, moved to the canton with the child's father eight months
before her leave opened, and files the request in time. FL gives her the compensation; under N she and the father both lack the year whose proof the
request needs. A bylaw against the law it executes, and neither gives way by a clause. -/
theorem conflict : GenuineConflict compensation yearOfResidence :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails compensation yearOfResidence witness :=
  (superior_beats_posterior (a := compensation) (b := yearOfResidence) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- N čl. 13 st. 3 tač. f under the reading **not** taken: a list of papers. What a missing one means for the right is left to the law. -/
def listOnly : Norm Mother Decision :=
  { yearOfResidence with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem apart_if_only_a_list (m : Mother) : ¬ Collide compensation listOnly m :=
  fun ⟨_, _, h⟩ => h { grants := true } ⟨rfl, trivial⟩

/-- Control: if FL čl. 36 made the law give way to the instruction, the pair would be settled. -/
theorem settled_if_law_gives_way :
    Settled yearOfResidence { compensation with yields := fun src => src.act = yearOfResidence.source.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a year of residence of either parent takes the case out of the instruction's bar. -/
theorem apart_with_a_year (m : Mother) (h : 12 ≤ m.motherMonths ∨ 12 ≤ m.fatherMonths) : ¬ Collide compensation yearOfResidence m := by
  intro ⟨_, hb, _⟩
  have h1 := hb.1.2.2.1
  have h2 := hb.1.2.2.2
  omega

end BihLaw.Findings.Bih4477
