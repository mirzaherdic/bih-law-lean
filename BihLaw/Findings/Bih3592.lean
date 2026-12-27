import BihLaw.Findings.Bih3591

/-!
# BIH-3592: contribution base of a textile worker employed in RS by a non-resident: 25% of the average gross wage (RS Zakon o doprinosima čl. 16 st. 1) vs at least the average gross wage (čl. 13 st. 2)

Formalized in MH-2441. Source, `Worker` and `cl16`: `BihLaw/Findings/Bih3591.lean`.

* čl. 13 st. 2: 'Osnovica doprinosa za obveznike doprinosa iz člana 3. stav 1. tačka 4) ovog zakona iznosi najmanje prosječnu bruto platu u Republici za prethodnu godinu …'
* čl. 3 st. 1 tač. 4: 'koje je na teritoriji Republike zaposleno kod pravnog ili fizičkog lica – nerezidenta Republike, međunarodne organizacije i ustanove ili stranog
  diplomatskog ili konzularnog predstavništva, ako međunarodnim ugovorom nije drugačije određeno'.

**Does tač. 12 take the worker out of tač. 4?** The act does not say so. Tač. 1 and 4 divide employees by the employer, tač. 12 by trade and wage, and it names no employer.
It has its use without excluding anybody: čl. 10 st. 2 already puts the 25% in the place of the general base. That clause orders a special base and the general one; čl. 13 st. 2
and 16 st. 1 are both special, and čl. 24 gives them different days of payment (st. 1 and 4). What decides BIH-3591, a floor of the general base only, does not reach čl. 13 st. 2,
which is a base of its own. The two readings that remove the case are proved as controls.
-/

namespace BihLaw.Findings.Bih3592

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3591

/-- Čl. 3 st. 1 tač. 4, for employees of a non-resident person: employed in the Republic by a non-resident, no treaty that rules otherwise. A worker posted abroad by an RS
employer is not in it, since the employer is then a resident. -/
def item4 (w : Worker) : Prop := w.employer = .nonResident ∧ w.treatyOtherwise = false

/-- Čl. 13 st. 2 (quoted above). Conditions: the person of čl. 3 st. 1 tač. 4. -/
def cl13 : Norm Worker Base :=
  { source := zd "čl. 13 st. 2", scope := item4, deontic := .duty fun w b => w.average ≤ b }

/-- A worker sewing clothes in RS for a foreign company, paid less than the average (example amounts). -/
def witness : Worker :=
  { employer := .nonResident, textile := true, wage := 120000, average := 200000, lowest := 100000, posted := false, treatyOtherwise := false }

/-- Every person in both points is such a case, whatever the amounts. -/
theorem collide_always (w : Worker) (h12 : item12 w) (h4 : item4 w) : Collide cl16 cl13 w := by
  refine ⟨Norm.applies_of_no_exceptions rfl h12, Norm.applies_of_no_exceptions rfl h4, ?_⟩
  intro (b : Nat) ⟨h, h'⟩
  have h1 : 4 * b = w.average := h
  have h2 : w.average ≤ b := h'
  have h3 := h12.2
  omega

/-- The witness in words: a worker sews clothes in RS for a foreign company, for less than the average gross wage; no treaty rules on their insurance. They are a person of tač. 12
(base: a quarter of the average) and of tač. 4 (base: at least the whole). No amount is both. A textile worker of a resident falls under čl. 16 alone, another worker of a non-resident
under čl. 13 alone, so neither rule is the special one. -/
theorem conflict : GenuineConflict cl16 cl13 :=
  genuine_of_one_act (collide_always witness ⟨rfl, by decide⟩ ⟨rfl, rfl⟩) rfl
    (t₁ := { witness with employer := .resident }) (t₂ := { witness with textile := false })
    ⟨rfl, by decide⟩ (fun h => Employer.noConfusion h.1) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 13 st. 2 if tač. 12 took its persons out of tač. 4. -/
def cl13IfExclusive : Norm Worker Base :=
  { cl13 with exceptions := [{ source := zd "čl. 3 st. 1 tač. 12", holds := item12 }] }

/-- Control: then nothing collides. -/
theorem no_conflict_if_item12_exclusive : ¬ GenuineConflict cl16 cl13IfExclusive :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1

/-- Čl. 16 st. 1 if tač. 12 meant only employees of residents. -/
def cl16IfResidentsOnly : Norm Worker Base := { cl16 with scope := fun w => item12 w ∧ w.employer = .resident }

/-- Control: then nobody is in both. -/
theorem no_conflict_if_item12_residents_only : ¬ GenuineConflict cl16IfResidentsOnly cl13 := by
  rintro ⟨w, hc, _⟩
  have h1 : w.employer = .resident := hc.1.1.2
  have h2 : w.employer = .nonResident := hc.2.1.1.1
  exact Employer.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih3592
