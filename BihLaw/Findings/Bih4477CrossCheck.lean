import BihLaw.Defeasible

/-!
# BIH-4477, cross-check (MH-3974)

Second formalization, from the claim and the corpus text (`docs/method/cross-check.md`). Seen before it was written: the method module
`docs/method/conflicts--lists-of-documents.md`, which says that the first session proved the finding once and left open whether the item is a
condition or only an item of a list. Read: the law čl. 1 to 55; the whole Naputak; FBiH Zakon o upravnom postupku čl. 1 to 3, 134, 135, 158.

**Readings.**

* *The law.* Čl. 10 st. 2 has the compensation realized 'pod uvjetima … utvrđenim ovim Zakonom'; these are nine months of service before the leave
  (čl. 21 st. 2), citizenship and residence in the canton, with no period (čl. 4 st. 1), and no use of the same right elsewhere (čl. 4 st. 5).
  Where the law wants a year of residence it writes it (čl. 30 st. 4, the support of a mother who is not employed).
* *The Naputak.* Čl. 13 st. 3 tač. f asks for proof of a year of the mother's residence and, 'ukoliko žena-majka ima prebivalište kraće od godinu
  dana, potrebno je dostaviti' proof of a year of the father's. As a condition: without either the centre does not grant the compensation. As an
  item of a list: the centre asks for the proof and, when it is missing, decides under the law (Zakon o upravnom postupku čl. 135 st. 3).
  The fallback speaks for the first; for the second, čl. 9 of the Naputak names the service alone as a condition and sends to čl. 21 of the law.
* No clause decides between the two. Both are proved below.
* *Čl. 36 of the law* lets the minister 'bliže regulirati sva pitanja koja se odnose na ostvarivanje prava'. Read with čl. 10 st. 2 it allows no
  new condition; `settled_if_delegated` proves the other reading.
-/

namespace BihLaw.Findings.Bih4477CrossCheck

/-- The request of a mother for compensation instead of pay. Periods in months, counted back from the opening of the maternity leave. -/
structure Situation where
  /-- she is employed -/
  employed : Bool
  /-- her employer is a natural person or a private-law entity (Naputak čl. 1 tač. c, čl. 13 st. 2, 3) -/
  privateEmployer : Bool
  /-- absent from work for pregnancy, birth and care of the child -/
  onLeave : Bool
  /-- service before the leave -/
  service : Nat
  citizen : Bool
  /-- she has her residence in the canton -/
  resident : Bool
  motherResidence : Nat
  fatherResidence : Nat
  /-- she uses the same right under other rules (law čl. 4 st. 5) -/
  sameRightElsewhere : Bool
  /-- request filed with the centre in time (law čl. 28 st. 1, Naputak čl. 13 st. 2) -/
  requestInTime : Bool
  deriving DecidableEq

/-- What the centre does with the request. -/
structure Conduct where
  asksForProof : Bool
  grants : Bool
  deriving DecidableEq

def lawAct : String := "Zakon o zaštiti obitelji s djecom"

def law : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := lawAct
  gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
  article := "čl. 21 st. 2, čl. 4 st. 1"

def naputak : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .bylaw
  act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23"
  article := "čl. 13 st. 3 tač. f"

/-- Čl. 21 st. 2: 'Naknadu umjesto plaće ostvaruje žena-majka u radnom odnosu za vrijeme odsutnosti s posla radi trudnoće, poroda i njege djeteta …
ako je prije otvaranja porodiljnog dopusta ostvarila radni staž u trajanju od najmanje devet mjeseci.' Čl. 4 st. 1: 'osoba koja je državljanin
Bosne i Hercegovine i koja ima prebivalište na području Županije'. Čl. 4 st. 5 is an exception. Foreign mothers (čl. 4 st. 2) are left out. -/
def due : Norm Situation Conduct where
  source := law
  enacted := 20220810
  scope := fun s => s.employed = true ∧ s.onLeave = true ∧ 9 ≤ s.service ∧ s.citizen = true ∧ s.resident = true ∧ s.requestInTime = true
  exceptions := [{ source := { law with article := "čl. 4 st. 5" }, holds := fun s => s.sameRightElsewhere = true }]
  deontic := .duty fun _ c => c.grants = true

/-- Čl. 13 st. 3: 'Uz zahtjev iz stavka (2) ovog članka prilaže se … f) dokaz o prebivalištu žene-majke na području Županije najmanje godinu dana
prije otvaranja porodiljnog dopusta …, a ukoliko žena-majka ima prebivalište kraće od godinu dana, potrebno je dostaviti dokaz o prebivalištu
bračnog druga, odnosno oca djeteta, na području Županije najmanje godinu dana'. Read as a condition: the proof is asked for, and the compensation
is granted only where one of the two can have it. -/
def yearOfResidence : Norm Situation Conduct where
  source := naputak
  enacted := 20220825
  scope := fun s => s.employed = true ∧ s.privateEmployer = true ∧ s.onLeave = true ∧ s.requestInTime = true
  deontic := .duty fun s c => c.asksForProof = true ∧ (c.grants = true → 12 ≤ s.motherResidence ∨ 12 ≤ s.fatherResidence)

theorem unsettled : ¬ Settled due yearOfResidence ∧ ¬ Settled yearOfResidence due :=
  unsettled_of_rank_ne (fun h => by cases h) id id

/-- Nine months of service with a private employer; the family moved to the canton ten months before the leave. -/
def witness : Situation where
  employed := true
  privateEmployer := true
  onLeave := true
  service := 9
  citizen := true
  resident := true
  motherResidence := 10
  fatherResidence := 10
  sameRightElsewhere := false
  requestInTime := true

theorem due_applies : due.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [due] at he
  subst he
  intro h; cases h

/-- She has every condition of the law, so the centre must grant the compensation; neither she nor the father can have proof of a year of residence,
so under the Naputak, read as a condition, it must not. -/
theorem conflict : GenuineConflict due yearOfResidence := by
  refine ⟨witness, ⟨due_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  rcases h2.2 h1 with h | h
  · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails due yearOfResidence witness := by
  refine ⟨due_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, id⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun h => by cases h)
  | posterior => exact absurd hp.2.1 (fun h => by cases h)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (fun h => by cases h)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-! ## Controls -/

/-- The item read as an item of a list: the centre asks for the proof, and decides under the law when it is missing. -/
def listItem : Norm Situation Conduct := { yearOfResidence with deontic := .duty fun _ c => c.asksForProof = true }

/-- Then nothing collides: the centre asks for the proof and grants the compensation. -/
theorem no_collision_if_list (s : Situation) : ¬ Collide due listItem s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Nothing collides either where the mother or the father has lived in the canton for a year. -/
theorem no_collision_with_a_year {s : Situation} (h : 12 ≤ s.motherResidence ∨ 12 ≤ s.fatherResidence) :
    ¬ Collide due yearOfResidence s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨rfl, rfl, fun _ => h⟩

/-- If čl. 36 of the law let the minister add conditions, the law would give way to the Naputak. -/
theorem settled_if_delegated : Settled yearOfResidence { due with yields := fun src => src.act = naputak.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun h => by cases h)
  | posterior => exact absurd hp.2.1 (fun h => by cases h)
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4477CrossCheck
