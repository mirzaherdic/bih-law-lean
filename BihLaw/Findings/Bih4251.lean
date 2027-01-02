import BihLaw.Defeasible

/-!
# BIH-4251: proceedings to be started up to five years after a breach of the Kanton Sarajevo law on officials' property (čl. 22 st. 1) vs none after two or three years (FBiH Zakon o prekršajima čl. 50)

Formalized in MH-3687.

**The cantonal law** (18/19, 12/22; 12/22 in force 1. 4. 2022).
* čl. 22 ('Zastarijevanje') st. 1: 'Postupak za primjenu sankcija koji se odnosi na kršenje ovog zakona obavezno se pokreće u roku od 30 dana od dana saznanja o slučajevima kršenja ovog zakona, a najkasnije u roku od pet godina od dana
  kršenja ovog zakona.'
* čl. 21 st. 1: 1.000 to 3.000 KM for no declaration on taking office, yearly, after office or on request; st. 2: 3.000 to 6.000 KM 'Za ponovljeni prekršaj iz stava (1) tačka b)' (the yearly one). St. 3: 'Ured pokreće prekršajni postupak za prekršaje
  iz ovog člana, u skladu sa Zakonom o prekršajima'.

**The federal law** (63/14, 19/25, in force 14. 8. 2014).
* čl. 50: 'Prekršajni postupak ne može se pokrenuti ni voditi za: 1) prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM kad prođu dvije godine od dana kada je prekršaj izvršen, ako ovim zakonom nije drugačije propisano; 2) …
  u iznosu većem od 3.000,00 KM kad prođu tri godine …; 3) prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina …'. 'Ovim zakonom' is the federal law itself.
* čl. 52 st. 2, 3: every procedural act of prosecution interrupts the time, which then runs anew, but ends in any case after twice the period.

**Reading of čl. 22 st. 1.** A duty to start proceedings within 30 days of learning of the breach, as long as five years have not passed: 'obavezno se pokreće'. Read only as an outer limit it asks for nothing once the federal time is over, and
nothing collides (`no_conflict_if_only_limit`).

**The reference in čl. 21 st. 3.** Were it to bring in čl. 50, čl. 22 would give way (`no_conflict_if_reference_decides`). Not taken: čl. 22 is the law's own article on limitation and follows the reference at once; its five years would then
have no case among the misdemeanours. In the wording of 18/19 the same st. 1 stood beside a st. 2 that left crimes to the Krivični zakon, so it was written for misdemeanours. But 12/22 deleted that st. 2 and added an offence (čl. 20a), for which
five years also fit, so the reference no longer leaves the five years wholly empty. No words decide.

**Model.** Time is counted in full months since the breach; the omission is complete when the last day for declaring has passed ('od dana kada je prekršaj izvršen'). 'Conduct' is whether the Office starts proceedings in the 30 days after it learned.
-/

namespace BihLaw.Findings.Bih4251

/-- A breach of čl. 21 of the cantonal law of which the Office has just learned. -/
structure Case where
  /-- a misdemeanour of čl. 21 (not the offence of čl. 20a) -/
  misdemeanour : Bool
  /-- čl. 21 st. 2: a repeated missed yearly declaration, 3.000 to 6.000 KM; otherwise st. 1, up to 3.000 KM -/
  repeatedYearly : Bool
  /-- full months since the breach -/
  sinceBreach : Nat
  /-- full months since the last procedural act of prosecution, or since the breach where there was none (ZP čl. 52) -/
  sinceLastStep : Nat
  /-- a misdemeanour 'u oblasti … finansija' (ZP čl. 50 tač. 3) -/
  financeField : Bool
  deriving Repr, DecidableEq

/-- The highest fine laid down for the breach, in KM (čl. 21 st. 1, 2). -/
def highestFine (s : Case) : Nat := if s.repeatedYearly then 6000 else 3000

/-- ZP čl. 50: the period in months. -/
def period (s : Case) : Nat :=
  if s.financeField then 60 else if highestFine s ≤ 3000 then 24 else 36

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 18/19, 12/22", article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 50 tač. 1, 2" }

/-- Law čl. 22 st. 1, quoted above. Conditions: a breach of the law with a sanction, which the Office has learned of, not five years old. It covers misdemeanours and the offence of čl. 20a. Compliant: proceedings are started (`true`) in the 30
days. -/
def mustStart : Norm Case Bool :=
  { source := cantonalSource "čl. 22 st. 1"
    enacted := 20190511
    scope := fun s => s.sinceBreach < 60
    deontic := .duty fun _ c => c = true }

/-- ZP čl. 50 with čl. 52 st. 3 and 113 st. 2, quoted above. Conditions: a misdemeanour; the period has passed since the breach or the last procedural act, or twice the period since the breach. Compliant: no proceedings. -/
def barred : Norm Case Bool :=
  { source := federalSource
    enacted := 20140814
    scope := fun s => s.misdemeanour = true ∧ (period s ≤ s.sinceLastStep ∨ 2 * period s ≤ s.sinceBreach)
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ c => c = false }

/-- Property not declared on taking office in May 2022, the last day in June 2022; the Office learns of it in November 2025, 40 full months later, with no procedural act before. -/
def witness : Case :=
  { misdemeanour := true, repeatedYearly := false, sinceBreach := 40, sinceLastStep := 40, financeField := false }

theorem unsettled : ¬ Settled mustStart barred ∧ ¬ Settled barred mustStart :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Starting and not starting: no conduct honours both wherever both apply. -/
theorem collide_of_applies {s : Case} (ha : mustStart.applies s) (hb : barred.applies s) : Collide mustStart barred s :=
  ⟨ha, hb, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- An official did not declare property on taking office in May 2022 and the Office learns of it in November 2025. The cantonal law obliges it to start proceedings within 30 days, since five years have not passed; the federal law forbids it, since
the fine is up to 3.000 KM and two years have passed. -/
theorem conflict : GenuineConflict mustStart barred :=
  ⟨witness,
    collide_of_applies (Norm.applies_of_no_exceptions rfl (by decide : (40 : Nat) < 60))
      (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide)⟩),
    unsettled⟩

/-- The same for a repeated missed yearly declaration (up to 6.000 KM), for which the federal period is three years. -/
theorem collide_repeated : Collide mustStart barred { witness with repeatedYearly := true } :=
  collide_of_applies (Norm.applies_of_no_exceptions rfl (by decide : (40 : Nat) < 60))
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide)⟩)

/-! ## Controls -/

/-- Before the federal period has passed, proceedings may be started and nothing collides. -/
theorem no_collision_in_time (s : Case) (h1 : s.sinceLastStep < period s) (h2 : s.sinceBreach < 2 * period s) :
    ¬ Collide mustStart barred s := by
  intro h
  rcases h.2.1.1.2 with e | e <;> omega

/-- The offence of čl. 20a is no misdemeanour: čl. 50 does not reach it. -/
theorem no_collision_crime (s : Case) (h : s.misdemeanour = false) : ¬ Collide mustStart barred s :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.2.1.1.1)

/-- Čl. 22 st. 1 if the reference of čl. 21 st. 3 brought in čl. 50 for misdemeanours whose federal period is over. -/
def mustStartUnlessReferred : Norm Case Bool :=
  { mustStart with exceptions := [{ source := cantonalSource "čl. 21 st. 3", holds := barred.scope }] }

theorem no_conflict_if_reference_decides : ¬ GenuineConflict mustStartUnlessReferred barred :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- Čl. 22 st. 1 as an outer limit only: after five years no proceedings, before that nothing is ordered. -/
def onlyLimit : Norm Case Bool :=
  { mustStart with scope := fun s => 60 ≤ s.sinceBreach, deontic := .duty fun _ c => c = false }

theorem no_conflict_if_only_limit : ¬ GenuineConflict onlyLimit barred :=
  fun ⟨_, h, _⟩ => h.2.2 false ⟨rfl, rfl⟩

/-- If the law were on 'finansije', the federal period would be five years too, and nothing collides where no more time has passed since the last step than since the breach. The law's purpose is the integrity of public office (čl. 3). -/
theorem no_collision_if_finance (s : Case) (hf : s.financeField = true) (hs : s.sinceLastStep ≤ s.sinceBreach) :
    ¬ Collide mustStart barred s := by
  intro h
  have h1 : s.sinceBreach < 60 := h.1.1
  have hp : period s = 60 := by simp [period, hf]
  have h2 := h.2.1.1.2
  rw [hp] at h2
  omega

end BihLaw.Findings.Bih4251
