import BihLaw.Defeasible

/-!
# BIH-4361: who bears the cost of the medical commission in the procedure of a civilian victim of war, Srednjobosanski kanton

Formalized in MH-3774.

* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* SZ čl. 172 st. 1: 'Lica koja se, radi ostvarivanja … prava u statusu civilne žrtve rata prema članu 103. Zakona, komisijski obrađuju u prvom ili drugom
  stepenu, učestvuju u troškovima naknade za rad liječničke komisije u visini od 30% pune cijene troškova rada po jednom predmetu.' St. 2: 'Ako bude
  pozitivno riješen zahtjev lica … tome licu vraćaju se uplaćena sredstva.'
* FZ čl. 42 st. 1: 'Troškovi postupka za ostvarivanje prava po ovom zakonu padaju na teret organa koji vodi postupak.' St. 2: 'Troškovi postupka za osobe iz
  člana 19. stav (3) ovog zakona padaju na teret podnosioca zahtjeva, izuzev ukoliko mu nakon provedenog postupka bude utvđeno pogoršanje zdravstvenog stanja'.
  Čl. 19 st. 3, 4: a new request for the percentage because of a later change, also of a victim who did not reach the percentage for cash benefits.

**Refused claims.** A successful applicant gets the money back, and FZ st. 1 says who bears the costs in the end, not that nothing may be paid in advance
(FBiH Zakon o upravnom postupku čl. 114 knows a deposit). So nothing collides there (`no_collision_if_granted`), unless 'padaju na teret' also bars the
advance (`conflict_if_advance_barred`). FZ st. 1 does not ask how the claim ended, while st. 2 does for its own case.

**The commission's fee is a cost of the procedure.** Zakon o upravnom postupku čl. 111 st. 1 counts 'izdaci za … vještake' among the outlays of the body that
conducts the procedure, and applies here (FZ čl. 5). The law on the Institut čl. 11 st. 2 too puts the examination in the first instance in this field on the
cantonal ministries. If the fee were no such cost, nothing would collide (`no_collision_if_fee_is_no_cost`).

**The reference to čl. 103.** SZ ties the contribution to the status 'prema članu 103. Zakona', its own definition (damage from 60 %). That is an argument for
the separate reading below and is weighed there; one request opens one procedure before one centre, and SZ has no second one for the federal benefit.

**One right, not two (the reading taken).** SZ speaks of the benefits FZ gives. For it: SZ čl. 1 'bliže' regulates 'osnovna prava civilnih žrtava rata', so
rights that exist; the benefits have the same names and grounds (SZ čl. 107, FZ čl. 11 st. 1); the same centre decides (SZ čl. 130, FZ čl. 12 st. 6, 38); FZ
čl. 4 has the cantons secure and widen 'prava utvrđenih ovim zakonom', and čl. 56 has them align their rules. Against it: FZ čl. 11 st. 2 has its benefits
exercised 'po ovom zakonu', and SZ čl. 122 st. 1 gives no right to whoever meets the conditions 'prema nekim drugim propisima'. No clause decides; on the
other reading nothing collides (`no_collision_if_separate`).

**Priority.** Two legal orders and no clause by which one norm yields. FZ čl. 56 says which law was to follow, not that SZ gives way.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced the provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4361

/-- A person examined by the commission on a request as a civilian victim of war. -/
structure Applicant where
  /-- day of the decision, `YYYYMMDD` -/
  decided : Nat
  /-- a medical commission examined the person for the status or its rights, in the canton -/
  examined : Bool
  /-- the procedure is one for a right under FZ, not for one the canton gives of its own -/
  underFederalLaw : Bool
  /-- a new request because of a later change (FZ čl. 19 st. 3, 4) -/
  newRequestForChange : Bool
  /-- the request is granted -/
  granted : Bool

/-- What the applicant pays and gets back, in percent of the full price of the commission's work on the case; and of the other costs of the procedure. -/
structure Bill where
  paid : Nat
  returned : Nat
  otherCosts : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- SZ čl. 172 st. 1, 2 (quoted above), for the requests it reaches (`reach`). Condition: examined by the commission for the status. Compliant: 30 % is paid,
and returned exactly where the request is granted. -/
def contributesFor (reach : Applicant → Prop) : Norm Applicant Bill :=
  { source := cantonal "čl. 172 st. 1, 2"
    scope := fun s => s.examined = true ∧ reach s
    deontic := .duty fun s b => b.paid = 30 ∧ b.returned = if s.granted = true then 30 else 0 }

/-- The reading taken: the article reaches every request of a civilian victim. -/
def contributes : Norm Applicant Bill := contributesFor fun _ => True

/-- FZ čl. 42 st. 1 with čl. 58 (quoted above). Conditions: a procedure for a right under FZ, decided since the law is applied (also one begun before, čl. 55).
Exception: st. 2, a new request because of a change. Compliant: in the end the applicant bears nothing. -/
def bodyBearsCosts : Norm Applicant Bill :=
  { source := federal "čl. 42 st. 1"
    enacted := 20230817
    scope := fun s => s.examined = true ∧ s.underFederalLaw = true ∧ 20240101 ≤ s.decided
    exceptions := [{ source := federal "čl. 42 st. 2", holds := fun s => s.newRequestForChange = true }]
    deontic := .duty fun _ b => b.paid ≤ b.returned ∧ b.otherCosts = 0 }

/-- A first request of January 2024 in Bugojno, decided in September 2024: the examination finds damage of 10 %, too little for the status under FZ čl. 10 and SZ
čl. 103 alike, and the request is refused. -/
def witness : Applicant := ⟨20240920, true, true, false, false⟩

theorem body_bears_applies (s : Applicant) (h : bodyBearsCosts.scope s) (hn : s.newRequestForChange = false) : bodyBearsCosts.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [bodyBearsCosts, List.mem_singleton] at he
  subst he
  simp [hn]

/-- SZ leaves 30 % with the refused applicant, FZ nothing. -/
theorem conflict : GenuineConflict contributes bodyBearsCosts :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩,
      body_bears_applies witness ⟨rfl, rfl, (by decide : 20240101 ≤ 20240920)⟩ rfl, fun b ⟨⟨h1, h2⟩, h3, _⟩ => by
        have h2' : b.returned = 0 := h2
        omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a granted request gets the money back, and both laws are honoured. -/
theorem no_collision_if_granted (s : Applicant) (h : s.granted = true) : ¬ Collide contributes bodyBearsCosts s :=
  fun ⟨_, _, hc⟩ => hc ⟨30, 30, 0⟩ ⟨⟨rfl, (if_pos h).symm⟩, Nat.le_refl _, rfl⟩

/-- Control: a new request because of a change is outside čl. 42 st. 1. -/
theorem no_collision_for_new_request (s : Applicant) (h : s.newRequestForChange = true) : ¬ Collide contributes bodyBearsCosts s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- A wider reading not taken: FZ bars the advance too. -/
def noAdvance : Norm Applicant Bill :=
  { bodyBearsCosts with deontic := .duty fun _ b => b.paid = 0 }

/-- Then the laws collide for a granted request as well. -/
theorem conflict_if_advance_barred : GenuineConflictAt contributes noAdvance { witness with granted := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩,
      body_bears_applies { witness with granted := true } ⟨rfl, rfl, (by decide : 20240101 ≤ 20240920)⟩ rfl,
      fun _ ⟨⟨h1, _⟩, h3⟩ => absurd (h1.symm.trans h3) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A reading not taken: the fee of the commission is none of the 'troškovi postupka'. -/
def bodyBearsOtherCosts : Norm Applicant Bill :=
  { bodyBearsCosts with deontic := .duty fun _ b => b.otherCosts = 0 }

/-- Control: then nothing collides. -/
theorem no_collision_if_fee_is_no_cost (s : Applicant) : ¬ Collide contributes bodyBearsOtherCosts s :=
  fun ⟨_, _, hc⟩ => hc ⟨30, if s.granted = true then 30 else 0, 0⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- Control, the reading not taken: if SZ spoke only of benefits of the canton's own, no request would fall under both. -/
theorem no_collision_if_separate (s : Applicant) : ¬ Collide (contributesFor fun s => s.underFederalLaw = false) bodyBearsCosts s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih4361
