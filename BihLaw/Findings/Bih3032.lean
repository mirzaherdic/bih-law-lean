import BihLaw.Defeasible

/-!
# BIH-3032: full adoption in the register of personal numbers: recorded (state Pravilnik o sadržaju i načinu vođenja evidencija čl. 4 tač. t) vs the register holds the data the law lists, without adoption (state Zakon o jedinstvenom matičnom broju čl. 22 with čl. 15), and data are processed only on a ground laid down by a law (state Zakon o zaštiti ličnih podataka čl. 8 st. 1, 2)

Formalized in MH-2690.

**The rulebook** (55/15, Council of Ministers) čl. 4: 'Svaki zapis ove evidencije sadrži sljedeće podatke: … t) podaci o potpunom usvojenju'. Čl. 7 tač. t adds them to the data that may be passed on.

**The number law**, čl. 22: 'Centralna, entitetska i lokalne evidencije sadrže lične podatke navedene u članu 15. ovog zakona, kao i dodijeljene JMB.' Čl. 15 lists nineteen data, among them '16. promjena imena', '17. svi prethodni JMB', '18. promjena spola'. Adoption is
not among them. Čl. 29 has the decision on a full adoption sent to the authority, which annuls the number and gives a new one; it orders no entry of the adoption.

**Is the list closed?** The issue's question. The text does not say.
* For: čl. 22 says what the registers 'sadrže' and refers to a numbered list, with one addition ('kao i dodijeljene JMB') that would be needless if anything could be added; the list has the change of sex, the other event of čl. 29 that changes the number, and
  not the adoption; the state data protection law wants the ground for an authority's processing laid down by laws (čl. 8 st. 2).
* Against: čl. 22 has no 'samo', which the same law writes in čl. 18 and 25; čl. 21 tač. b of the law on the Agency (56/08) lets the Council of Ministers define 'sadržaj evidencije' for this very register, and čl. 1 st. 2 of the number law has the data processed in
  accordance with both the data protection law and the law on the Agency.
`addition` is that question: whether the Council may add a kind of data. Taken here: it may not (a bylaw works out the list of the law and does not lengthen it). `no_collision_if_addition_allowed` and `no_collision_with_data_law_if_addition_allowed` are the other reading. No
clause decides, so the finding is one only on the first.

**The data protection law** (12/25). Čl. 8 st. 3, which the candidate first cited, says what a law must contain and speaks to the lawmaker. The controller is bound by st. 1 ('Obrada ličnog podatka je zakonita samo ako je ispunjen najmanje jedan od sljedećih uslova') with
st. 2 ('Pravni osnov … iz stava (1) tač. c) i e) ovog člana utvrđuje se zakonima'). Tač. f is closed to public bodies; tač. b needs a contract. `conflict_data_law` is this second pair. Čl. 116 st. 2 (processing already begun, until 8. 3. 2027) is an exception there; the
number law has no such time, so `conflict` does not depend on it.

**Priority.** A bylaw against laws of the same legal order: *superior* decides and does not reconcile.
-/

namespace BihLaw.Findings.Bih3032

open BihLaw

/-- The record of a person in the central register of personal numbers. -/
structure Record where
  /-- the day of the entry, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the data protection law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- a final decision on the full adoption of the person exists -/
  fullyAdopted : Bool
  /-- another law prescribes the entry of the adoption in this register -/
  otherLaw : Bool
  /-- the person, or who represents them, consents to the entry (data law čl. 8 st. 1 tač. a) -/
  consents : Bool
  /-- the entry is necessary to protect vital interests (data law čl. 8 st. 1 tač. d) -/
  vitalInterest : Bool
  deriving Repr

/-- What is entered in the record. -/
structure Entry where
  /-- the data of čl. 15 of the number law and the assigned numbers -/
  listedData : Bool
  /-- that the person was fully adopted -/
  adoption : Bool
  deriving Repr

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o sadržaju i načinu vođenja evidencija", gazette := "Službeni glasnik BiH 55/15"
    article := "čl. 4 tač. t" }

def numberLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju", gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15"
    article := "čl. 22, čl. 15" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 4 tač. t (quoted above): the record of a fully adopted person has the data on the adoption. -/
def recordAdoption : Norm Record Entry :=
  { source := rulebook
    enacted := 20150721
    scope := fun r => r.fullyAdopted = true
    deontic := .duty fun _ e => e.adoption = true }

/-- Number law čl. 22 with čl. 15 (quoted above), for every record: it holds the listed data, and the adoption only if something may be added. -/
def listOfLaw (addition : Prop) : Norm Record Entry :=
  { source := numberLaw
    scope := fun _ => True
    exceptions := [{ source := numberLaw, holds := fun r => r.otherLaw = true }]
    deontic := .duty fun _ e => e.listedData = true ∧ (e.adoption = true → addition) }

/-- The reading taken: the list is closed for a bylaw. -/
def closedList : Norm Record Entry := listOfLaw False

/-- Čl. 116 st. 2 of the data protection law, read widely. -/
def alignment : Exception Record :=
  { source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day ≤ 20270308 }

/-- The grounds of čl. 8 st. 1 open to an authority; `addition`: the power of čl. 21 tač. b of the law on the Agency is one for this entry. -/
def Ground (addition : Prop) (r : Record) : Prop :=
  r.consents = true ∨ r.vitalInterest = true ∨ r.otherLaw = true ∨ addition

/-- Data protection law čl. 8 st. 1 with st. 2 (quoted above): the adoption is entered only on such a ground. The register is electronic (čl. 5 st. 1). -/
def lawfulOnly (addition : Prop) : Norm Record Entry :=
  { source := dataLaw "čl. 8 st. 1, 2"
    enacted := 20250308
    scope := fun r => 20251005 ≤ r.day
    exceptions := [alignment]
    deontic := .duty fun r e => e.adoption = true → Ground addition r }

def witness : Record :=
  { day := 20260601, begunBefore := false, fullyAdopted := true, otherLaw := false, consents := false, vitalInterest := false }

/-- The witness in words: a child is fully adopted in 2026; the authority annuls their number, gives a new one and sends the data to the Agency. The rulebook wants the adoption in the child's record; the law lists what the registers hold, and the
adoption is not there. If the list is closed for a bylaw, no record meets both. -/
theorem conflict : GenuineConflict recordAdoption closedList := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, ?_⟩, fun _ hc => hc.2.2 hc.1⟩,
    unsettled_of_rank_ne (by simp [recordAdoption, closedList, listOfLaw, rulebook, numberLaw]) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [closedList, listOfLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

/-- The second pair, on the same reading and the same child: nobody consented, no life is at stake, and no law lays down a ground for the entry. -/
theorem conflict_data_law : GenuineConflict recordAdoption (lawfulOnly False) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨by simp [lawfulOnly, witness], ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [recordAdoption, lawfulOnly, rulebook, dataLaw]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [lawfulOnly, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [alignment, witness]
  · intro e hc
    have h : Ground False witness := hc.2 hc.1
    simp [Ground, witness] at h

/-! ## Controls -/

/-- The other reading: čl. 22 says the least the registers hold, or the power of čl. 21 tač. b of the law on the Agency reaches further data. Then nothing collides. -/
theorem no_collision_if_addition_allowed (r : Record) : ¬ Collide recordAdoption (listOfLaw True) r :=
  fun hc => hc.2.2 { listedData := true, adoption := true } ⟨rfl, rfl, fun _ => trivial⟩

/-- Nor with the data protection law, for then a law lays the ground down. -/
theorem no_collision_with_data_law_if_addition_allowed (r : Record) : ¬ Collide recordAdoption (lawfulOnly True) r :=
  fun hc => hc.2.2 { listedData := true, adoption := true } ⟨rfl, fun _ => Or.inr (Or.inr (Or.inr trivial))⟩

/-- Nor does anything where another law prescribes the entry. -/
theorem no_collision_if_other_law (r : Record) (h : r.otherLaw = true) : ¬ Collide recordAdoption closedList r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

end BihLaw.Findings.Bih3032
