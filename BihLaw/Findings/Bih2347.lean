import BihLaw.Defeasible

/-!
# BIH-2347: birth report completed with the parents' data: one copy goes back to the health institution (FBiH Pravilnik o obrascima prijave rođenja djeteta čl. 9 st. 2 tač. 1) vs personal data are processed only on a ground of čl. 8 (state Zakon o zaštiti ličnih podataka čl. 8 st. 1, 2)

Formalized in MH-2169.

* Rulebook čl. 7 st. 4: the registrar enters 'podatke o roditeljima djeteta (drugi dio prijave)' in the report the hospital sent. Čl. 9 st. 1: the registrar enters all data in the
  register of births. Čl. 9 st. 2 tač. 1: 'Nakon toga … jedan primjerak prijave rođenja djeteta dostavlja zdravstvenoj ustanovi koja je prijavu dostavila matičaru.'
  A report consists of both parts (čl. 4 st. 3), so a copy without the second part is not a copy of the report (`no_collision_if_first_part_suffices`: the other reading).
* Data law čl. 4 tač. c: processing is also 'otkrivanje prijenosom, širenjem ili stavljanjem na raspolaganje'. Čl. 5 st. 1: also on paper, if the data are part of a filing
  system or meant for one; the registrar keeps the third copy in the file of the entry (rulebook čl. 9 st. 2 tač. 3).
* Čl. 8 st. 1: 'Obrada ličnog podatka je zakonita samo ako je ispunjen najmanje jedan od sljedećih uslova'. Tač. f 'se ne primjenjuje na obradu koju rade javni organi pri
  obavljanju svojih poslova', and a municipal service is an executive body (čl. 4 tač. i). Tač. b needs a contract with the person; there is none.
* Čl. 8 st. 2: 'Pravni osnov za obradu ličnog podatka iz stava (1) tač. c) i e) ovog člana utvrđuje se zakonima institucija BiH, entiteta i kantona'. The rulebook is no law.

**Is there a law?** None was found that has the registrar give the parents' data to a hospital, or a hospital receive them.
* Register law (37/12): čl. 15 st. 1 and 79 st. 5 oblige the hospital to report, not the registrar to answer. Čl. 6 st. 3 and 68 st. 1, 2 give register data to bodies that decide on
  rights and duties; čl. 64 and 67 to the person and the family. Čl. 68 st. 5 leaves other uses to the data law. Čl. 79 st. 2 lets the ministers prescribe 'postupak i obrazac prijave
  rođenja djeteta': it names no processing after the entry in the register, no recipient and no purpose. That this is no ground laid down by a law is a reading, the main objection:
  `no_collision_if_delegation_suffices`.
* Law on records in health care (37/12): the record of deliveries (čl. 19) names no identity data of the parents; the basic documentation has the patient's own data and a parent's
  name (čl. 39 st. 1 a), taken from the examination, the patient's documents or a statement (čl. 40). Nothing comes from the registrar.

**Restriction by a special law.** Čl. 25 st. 1 does not list čl. 8. Register law čl. 69 leaves out only entry, correction and change of register data; the sending comes after the entry.

**Dates.** The state law applies from 5. 10. 2025 (čl. 120: after 210 days from 8. 3. 2025). Čl. 116 st. 2 gives controllers who 'su započeli obrade' two years from 8. 3. 2025: an
exception, read widely. Čl. 116 st. 1 speaks to lawmakers.

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih2347

open BihLaw

/-- A birth report completed by the registrar, with the data of one of the parents. -/
structure Report where
  /-- the day the copy is due, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- a health institution sent the report to the registrar (rulebook čl. 7 st. 1, 9 st. 2 tač. 1) -/
  sentByHospital : Bool
  /-- the parents' data are entered in the report, and all data in the register (rulebook čl. 7 st. 4, 9 st. 1) -/
  completed : Bool
  /-- the report is part of a filing system or meant for one (data law čl. 5 st. 1) -/
  inFilingSystem : Bool
  /-- the parent consents to the disclosure to the hospital (čl. 8 st. 1 tač. a) -/
  consents : Bool
  /-- the disclosure is necessary to protect vital interests (čl. 8 st. 1 tač. d) -/
  vitalInterest : Bool
  /-- a law, other than by čl. 79 st. 2 of the register law, lays down an obligation or a public task for which the disclosure is necessary (čl. 8 st. 1 tač. c, e, st. 2) -/
  groundInLaw : Bool
  deriving Repr

/-- What the registrar sends to the hospital. -/
inductive Sending where
  | wholeCopy
  | firstPartOnly
  | nothing
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
    gazette := "Službene novine Federacije BiH 68/12, 83/14", article := "čl. 9 st. 2 tač. 1" }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 9 st. 2 tač. 1 (quoted above): after the entry, one copy of the report, with both parts, goes to the hospital that sent it. -/
def returnCopy : Norm Report Sending :=
  { source := rulebook
    enacted := 20120816
    scope := fun r => r.sentByHospital = true ∧ r.completed = true
    deontic := .duty fun _ x => x = .wholeCopy }

/-- Čl. 116 st. 2 (quoted above). -/
def alignment : Exception Report :=
  { source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day < 20270308 }

/-- The grounds of čl. 8 st. 1 open to the registrar. `delegation`: whether čl. 79 st. 2 of the register law, with the rulebook made under it, is a ground 'laid down by a law' (st. 2). -/
def Ground (delegation : Prop) (r : Report) : Prop :=
  r.consents = true ∨ r.vitalInterest = true ∨ r.groundInLaw = true ∨ delegation

/-- Data law čl. 8 st. 1 with st. 2 (quoted above): the parent's data are disclosed only on such a ground. Only the whole copy discloses them. -/
def onlyOnGround (delegation : Prop) : Norm Report Sending :=
  { source := dataLaw "čl. 8 st. 1"
    enacted := 20250308
    scope := fun r => 20251005 ≤ r.day ∧ r.inFilingSystem = true
    exceptions := [alignment]
    deontic := .duty fun r x => x = .wholeCopy → Ground delegation r }

/-- The norm on the reading taken: a power to prescribe the procedure and the form of the report is no ground for this disclosure. -/
def lawfulOnly : Norm Report Sending := onlyOnGround False

def witness : Report :=
  { day := 20260601, begunBefore := false, sentByHospital := true, completed := true, inFilingSystem := true, consents := false, vitalInterest := false
    groundInLaw := false }

theorem collide_of (r : Report) (hs : returnCopy.scope r) (hd : 20251005 ≤ r.day) (hf : r.inFilingSystem = true) (ha : ¬ alignment.holds r)
    (hc : r.consents = false) (hv : r.vitalInterest = false) (hg : r.groundInLaw = false) : Collide returnCopy lawfulOnly r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨⟨hd, hf⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [lawfulOnly, onlyOnGround, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact ha
  · intro x hx
    have h : Ground False r := hx.2 hx.1
    simp [Ground, hc, hv, hg] at h

theorem unsettled : ¬ Settled returnCopy lawfulOnly ∧ ¬ Settled lawfulOnly returnCopy :=
  unsettled_of_order_ne (by simp [returnCopy, lawfulOnly, onlyOnGround, rulebook, dataLaw]) (fun h => h) (fun h => h)

/-- The witness in words: a maternity hospital opened in 2026 sends its first birth reports to the registry service of a municipality. In June 2026 the registrar adds the father's
name, personal number and address from his identity card and enters the birth. The father has not agreed that the hospital gets them, and nobody's life depends on it. The rulebook
wants a complete copy sent to the hospital; the state law lets the registrar disclose the father's data only on a ground that a law lays down, and none does. -/
theorem conflict : GenuineConflict returnCopy lawfulOnly :=
  ⟨witness, collide_of _ ⟨rfl, rfl⟩ (by simp [witness]) rfl (by simp [alignment, witness]) rfl rfl rfl, unsettled⟩

/-! ## Controls -/

/-- From 8. 3. 2027 it does not matter when the sending began. -/
theorem conflict_after_alignment (r : Report) (hs : returnCopy.scope r) (hd : 20270308 ≤ r.day) (hf : r.inFilingSystem = true)
    (hc : r.consents = false) (hv : r.vitalInterest = false) (hg : r.groundInLaw = false) : GenuineConflictAt returnCopy lawfulOnly r :=
  ⟨collide_of r hs (by omega) hf (fun h => by have := h.2; omega) hc hv hg, unsettled⟩

/-- Until then a registry service that already sent copies before collides with nothing. -/
theorem no_collision_while_aligning (r : Report) (h : alignment.holds r) : ¬ Collide returnCopy lawfulOnly r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- The other reading of čl. 8 st. 2: the power of čl. 79 st. 2 of the register law is enough. Then nothing collides. -/
theorem no_collision_if_delegation_suffices (r : Report) : ¬ Collide returnCopy (onlyOnGround True) r :=
  fun hc => hc.2.2 .wholeCopy ⟨rfl, fun _ => Or.inr (Or.inr (Or.inr trivial))⟩

/-- Nor does anything where another law gives a ground, or the parent consents. -/
theorem no_collision_if_ground (r : Report) (h : r.groundInLaw = true ∨ r.consents = true) : ¬ Collide returnCopy lawfulOnly r := by
  intro hc
  refine hc.2.2 .wholeCopy ⟨rfl, fun _ => ?_⟩
  rcases h with h | h
  · exact Or.inr (Or.inr (Or.inl h))
  · exact Or.inl h

/-- The other reading of 'primjerak prijave': the first part, which the hospital filled in itself, is enough. -/
def returnFirstPart : Norm Report Sending := { returnCopy with deontic := .duty fun _ x => x ≠ .nothing }

/-- Then the registrar can send the first part alone and nothing collides. -/
theorem no_collision_if_first_part_suffices (r : Report) : ¬ Collide returnFirstPart lawfulOnly r :=
  fun hc => hc.2.2 .firstPartOnly ⟨(by decide : Sending.firstPartOnly ≠ .nothing), fun h => nomatch h⟩

end BihLaw.Findings.Bih2347
