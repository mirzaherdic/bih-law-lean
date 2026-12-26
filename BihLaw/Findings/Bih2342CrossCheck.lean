import BihLaw.Defeasible

/-!
# BIH-2342, cross-check (MH-2167)

Second formalization, written from the claim and the articles in `corpus/` only.

A municipality enters, corrects or changes data in a register of births, marriages, deaths or citizens. The law of the
Federation confines the state law on personal data protection to issuing, using and keeping the data, so these operations
may be done without any of its duties (čl. 69). The state law applies to all such processing and wants every controller to keep a
record of its processing activities (čl. 5 st. 1, čl. 32 st. 1).

`no_conflict_outside_entry`: nothing collides over issuing, use and keeping.
`no_conflict_in_transition`: nor for processing begun before the state law, until its two years to align end.
-/

namespace BihLaw.Findings.Bih2342CrossCheck

inductive Operation where
  | entry
  | correction
  | change
  | issuing
  | use
  | keeping
  deriving DecidableEq

structure Situation where
  /-- What is done with the personal data in the registers kept under the law of the Federation. -/
  operation : Operation
  automated : Bool
  /-- The data are, or are meant to be, part of a filing system (state čl. 4 tač. g). -/
  filingSystem : Bool
  /-- By a natural person for personal or household activities only (state čl. 5 st. 2). -/
  household : Bool
  /-- By a competent authority to prevent or prosecute crime (state čl. 5 st. 3). -/
  crimePrevention : Bool
  /-- Persons employed by the controller. -/
  employed : Nat
  highRisk : Bool
  occasional : Bool
  /-- Special categories of čl. 11 st. 1 or data on convictions. -/
  specialCategories : Bool
  /-- The processing had begun before the state law entered into force (8. 3. 2025). -/
  begunBefore : Bool
  /-- `YYYYMMDD`. -/
  date : Nat

structure Conduct where
  /-- Done on a decision of the competent authority in an administrative procedure (FBiH čl. 2 st. 3). -/
  byDecision : Bool
  /-- The controller keeps a record of processing activities that covers the operation. -/
  recordKept : Bool

/-- FBiH čl. 69: 'Primjena Zakona o zaštiti ličnih podataka odnosi se samo na slučajeve izdavanja, korištenja i čuvanja ličnih podataka
iz matičnih knjiga, a upis, ispravka i promjena podataka u matičnim knjigama po zahtjevu stranaka ili po službenoj dužnosti obavljaju se
isključivo na način utvrđen u članu 2. stav 3. ovog zakona u okviru provedenog upravnog postupka.' 'Samo' takes entry, correction and
change out of the protection law, whatever duty that law sets: a decision in the administrative procedure is enough. -/
def outsideProtectionLaw : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o matičnim knjigama"
        gazette := "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)"
        article := "čl. 69" }
    scope := fun s => s.operation = .entry ∨ s.operation = .correction ∨ s.operation = .change
    deontic := .permission fun _ c => c.byDecision = true }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- State čl. 5 st. 1: 'Ovaj zakon primjenjuje se na obradu ličnog podatka koja se u potpunosti obavlja automatizirano te na neautomatiziranu
obradu ličnog podatka koji čini dio zbirke ličnih podataka ili je namijenjen da bude dio zbirke'; 'obrada' includes 'evidentiranje' and
'prilagođavanje ili izmjena' (čl. 4 tač. c), a controller may be a 'javni organ' (tač. h, i). Čl. 32 st. 1: 'Svaki kontrolor podataka …
vodi evidenciju aktivnosti obrade za koje je odgovoran.' It applies after 210 days from its entry into force (čl. 120).

Exceptions: čl. 5 st. 2 and st. 3 (Part Two, with čl. 32, not for crime prevention); čl. 32 st. 5, fewer than 250 employed, 'osim kada postoji
vjerovatnoća da će obrada … predstavljati visok rizik …, ako obrada nije povremena ili ako obrada obuhvata posebne kategorije';
čl. 116 st. 2, two years to align processing already begun. Čl. 25 lets a special law restrict čl. 7, 14 to 24 and 36, not čl. 32. -/
def recordOfProcessing : Norm Situation Conduct :=
  { source := protectionLaw "čl. 5 st. 1, čl. 32 st. 1"
    scope := fun s => (s.automated = true ∨ s.filingSystem = true) ∧ 20251005 ≤ s.date
    exceptions :=
      [ { source := protectionLaw "čl. 5 st. 2", holds := fun s => s.household = true },
        { source := protectionLaw "čl. 5 st. 3", holds := fun s => s.crimePrevention = true },
        { source := protectionLaw "čl. 32 st. 5"
          holds := fun s => s.employed < 250 ∧
            ¬ (s.highRisk = true ∨ s.occasional = false ∨ s.specialCategories = true) },
        { source := protectionLaw "čl. 116 st. 2"
          holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
    deontic := .duty fun _ c => c.recordKept = true }

/-- A municipality of 80 employees enters births in an electronic register it began to run in 2026. -/
def witness : Situation :=
  { operation := .entry, automated := true, filingSystem := true, household := false, crimePrevention := false,
    employed := 80, highRisk := false, occasional := false, specialCategories := false, begunBefore := false,
    date := 20261201 }

/-- The registrar enters a birth on a decision, and the municipality keeps no record of that processing activity. By čl. 69 the
protection law, and so its duty to keep the record, does not reach the entry. By the state law it does: the register is a
filing system, and small size does not excuse a controller whose processing is regular. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict outsideProtectionLaw recordOfProcessing := by
  refine ⟨witness, ⟨⟨Or.inl rfl, ?_⟩, ⟨⟨Or.inl rfl, by decide⟩, ?_⟩, ⟨true, false⟩, rfl, by simp⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [recordOfProcessing, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · exact unsettled_of_order_ne (by simp [outsideProtectionLaw, recordOfProcessing, protectionLaw]) (fun h => h) (fun h => h)

/-- Control: čl. 69 leaves issuing, use and keeping to the protection law. -/
theorem no_conflict_outside_entry (s : Situation)
    (h : s.operation = .issuing ∨ s.operation = .use ∨ s.operation = .keeping) :
    ¬ Collide outsideProtectionLaw recordOfProcessing s := by
  rintro ⟨⟨hs, _⟩, _⟩
  rcases h with h | h | h <;> simp [outsideProtectionLaw, h] at hs

/-- Control: processing begun before the state law need not be aligned before 8. 3. 2027. -/
theorem no_conflict_in_transition (s : Situation) (hb : s.begunBefore = true) (hd : s.date ≤ 20270308) :
    ¬ Collide outsideProtectionLaw recordOfProcessing s :=
  not_collide_of_defeated_right (a := outsideProtectionLaw) (b := recordOfProcessing)
    ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))), hb, hd⟩

end BihLaw.Findings.Bih2342CrossCheck
