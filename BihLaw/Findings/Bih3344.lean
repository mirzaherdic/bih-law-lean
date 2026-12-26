import BihLaw.Defects

/-!
# BIH-3344: decision on an appeal filed less than 12 hours before the assembly (KS Zakon o javnom okupljanju čl. 17 st. 4)

Formalized in MH-2367. The act: Službene novine Kantona Sarajevo 32/09 with 11/11 (no consolidated text; 11/11 does not touch these articles).

* Čl. 17 st. 4: 'Postupak rješavanja po žalbi je hitan, a rješenje po žalbi se mora donijeti i dostaviti podnosiocu žalbe u roku od najmanje 12 sati prije održavanja mirnog okupljanja.'
* Čl. 17 st. 1: the organiser 'može izjaviti žalbu najkasnije u roku od 24 sata po prijemu rješenja'.
* Čl. 16 st. 2: the ban is due 'najkasnije 48 sati, a ukoliko se radi o slučaju iz člana 10. stav (4) ovog Zakona najkasnije 24 sata prije prijavljenog početka'.
* Čl. 10 st. 4: 'iz naročito opravdanih razloga' notice may be given 48 hours before.

Modelling choices.
* **Who is bound**: the minister, who decides (st. 2). Another body, the police, chooses when the ban is issued, so the minister cannot avoid the situation.
* **'Mora … najmanje 12 sati prije'** is a duty with a last hour, not the limit of a power: st. 4 has the appeal decided. (BIH-1707 was rejected because there the body need not act.)
* **The condition** is an appeal in time, whenever the ban was issued. Whether the reasons for a late notice were 'naročito opravdani' plays no part: the minister
  must decide the appeal in any case, and `defect_after_ordinary_notice` has a witness with an ordinary notice.
* The appeal does not suspend the ban (st. 3), so a decision after the 12th hour still matters to the organiser; it is late all the same.
-/

namespace BihLaw.Findings.Bih3344

open BihLaw

/-- A ban of a peaceful assembly and the organiser's appeal. Every time is counted in hours before the assembly begins, so a larger number is earlier. -/
structure Appeal where
  /-- the ban is issued -/
  banIssued : Nat
  /-- the organiser receives it -/
  banReceived : Nat
  /-- the organiser files the appeal -/
  appeal : Nat
  deriving Repr

/-- The decision on the appeal, in hours before the assembly. -/
structure Decision where
  /-- the decision on the appeal is issued ('donijeti') -/
  issued : Nat
  /-- … and served on the appellant ('dostaviti podnosiocu žalbe') -/
  served : Nat
  deriving Repr

/-- čl. 17 st. 4 (quoted above). Conditions: an appeal under st. 1, that is against a ban, filed after its receipt and within 24 hours of it, before the assembly.
Compliant: the decision is not issued before the appeal it decides exists, is not served before it is issued, and is served at least 12 hours before the assembly. -/
def decideInTime : Norm Appeal Decision :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
        gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 17 st. 4" }
    scope := fun s => s.banReceived ≤ s.banIssued ∧ s.appeal ≤ s.banReceived ∧ s.banReceived ≤ s.appeal + 24 ∧ 0 < s.appeal
    deontic := .duty fun s c => c.issued ≤ s.appeal ∧ c.served ≤ c.issued ∧ 12 ≤ c.served }

/-- Where the duty governs, it cannot be met exactly when the appeal is filed less than 12 hours before the assembly. -/
theorem impossible_iff (s : Appeal) (h : decideInTime.scope s) : ImpossibleDutyAt decideInTime s ↔ s.appeal < 12 := by
  constructor
  · intro hi
    refine Nat.lt_of_not_le fun h => hi.2 ⟨s.appeal, s.appeal⟩ ?_
    exact ⟨Nat.le_refl _, Nat.le_refl _, h⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun c hc => ?_⟩
    have hc : c.issued ≤ s.appeal ∧ c.served ≤ c.issued ∧ 12 ≤ c.served := hc
    omega

/-- The finding's case: late notice, the ban issued and received 24 hours before the assembly, the appeal 14 hours later. -/
def witness : Appeal := { banIssued := 24, banReceived := 24, appeal := 10 }

/-- An assembly notified 48 hours before is banned 24 hours before it, the last hour čl. 16 st. 2 allows for such a notice. The organiser appeals 14 hours after receipt, in time.
The decision was due two hours before the appeal was filed. -/
theorem defect : ImpossibleDuty decideInTime :=
  ⟨witness, (impossible_iff witness (by simp [decideInTime, witness])).2 (by decide)⟩

/-- The same after an ordinary notice: the ban is issued 48 hours before the assembly, as čl. 16 st. 2 asks, received 30 hours before it, and appealed 10 hours before it. -/
theorem defect_after_ordinary_notice : ImpossibleDutyAt decideInTime { banIssued := 48, banReceived := 30, appeal := 10 } :=
  (impossible_iff _ (by simp [decideInTime])).2 (by decide)


/-! ## Controls -/

/-- A ban issued and received at least 48 hours before the assembly leaves time: the last hour for the appeal is 24 hours before it. -/
theorem met_if_received_48 (s : Appeal) (h : 48 ≤ s.banReceived) : ¬ ImpossibleDutyAt decideInTime s := by
  intro hi
  have ha : s.banReceived ≤ s.appeal + 24 := hi.1.1.2.2.1
  have := (impossible_iff s hi.1.1).1 hi
  omega

/-- After a ban received 24 hours before the assembly, an appeal within the first 12 hours can still be decided in time. -/
theorem met_if_appealed_early (s : Appeal) (h : 12 ≤ s.appeal) : ¬ ImpossibleDutyAt decideInTime s := by
  intro hi
  have := (impossible_iff s hi.1.1).1 hi
  omega

/-- The reading not taken: the time limit is meant only for appeals filed while it can still be kept. The article has no such words. -/
def onlyEarlyAppeals : Norm Appeal Decision :=
  { decideInTime with scope := fun s => decideInTime.scope s ∧ 12 ≤ s.appeal }

theorem met_if_only_early_appeals : ¬ ImpossibleDuty onlyEarlyAppeals := by
  intro ⟨s, ha, hu⟩
  have h : 12 ≤ s.appeal := ha.1.2
  exact hu ⟨s.appeal, s.appeal⟩ ⟨Nat.le_refl _, Nat.le_refl _, h⟩

end BihLaw.Findings.Bih3344
