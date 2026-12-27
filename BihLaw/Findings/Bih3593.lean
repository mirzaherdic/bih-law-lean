import BihLaw.Findings.Bih3591

/-!
# BIH-3593: contribution base of a textile worker sent abroad by an RS employer: 25% of the average gross wage (RS Zakon o doprinosima čl. 16 st. 1) vs the lowest wage (čl. 16a)

Formalized in MH-2441. Source, `Worker` and `cl16`: `BihLaw/Findings/Bih3591.lean`.

* čl. 16a: 'Osnovica doprinosa za lica iz člana 3. stav 1. tačka 13) ovog zakona je najniža plata u Republici koja je utvrđena za mjesec za koji se doprinosi obračunavaju.'
* čl. 3 st. 1 tač. 13: 'lica koja su zaposlena kod poslodavca sa sjedištem u Republici Srpskoj, prijavljena u Jedinstveni sistem registracije, kontrole i naplate doprinosa i
  od strane tog poslodavca upućena na rad u inostranstvo, dok traje upućivanje'.

**Does tač. 12 or 13 take the worker out of the other?** The act does not say so. Each names a group of employees by a mark the other does not mention (trade and wage; posting), and
each has one fixed base of its own. Čl. 10 st. 2 orders special bases and the general one only; čl. 24 st. 1 and 2 name 'člana 16. stav 1' and 'člana 16a' side by side. Čl. 16a is
later (56/22), but both stand in one act, where *lex posterior* does not order provisions. 'Dok traje upućivanje' limits tač. 13 in time and does not say that the other point rests
meanwhile. Both exclusive readings are proved as controls.

The amounts of the average and the lowest wage are set by acts not in corpus/. The collision needs only that the lowest wage is not exactly a quarter of the average.
-/

namespace BihLaw.Findings.Bih3593

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3591

/-- Čl. 3 st. 1 tač. 13 (quoted above): employer with its seat in RS; registered and posted, while the posting lasts. -/
def item13 (w : Worker) : Prop := w.employer = .resident ∧ w.posted = true

/-- Čl. 16a (quoted above). Conditions: the person of čl. 3 st. 1 tač. 13. The base is exactly the lowest wage. -/
def cl16a : Norm Worker Base :=
  { source := zd "čl. 16a", scope := item13, deontic := .duty fun w b => b = w.lowest }

/-- A leather worker of an RS company posted to a plant abroad, paid less than the average (example amounts). -/
def witness : Worker :=
  { employer := .resident, textile := true, wage := 120000, average := 200000, lowest := 100000, posted := true, treatyOtherwise := false }

/-- Every person in both points is such a case in each month in which the lowest wage is not a quarter of the average. -/
theorem collide_of_ne (w : Worker) (h12 : item12 w) (h13 : item13 w) (hne : 4 * w.lowest ≠ w.average) : Collide cl16 cl16a w := by
  refine ⟨Norm.applies_of_no_exceptions rfl h12, Norm.applies_of_no_exceptions rfl h13, ?_⟩
  intro (b : Nat) ⟨h, h'⟩
  have h1 : 4 * b = w.average := h
  have h2 : b = w.lowest := h'
  subst h2
  exact hne h1

/-- The witness in words: a leather worker of an RS company, paid less than the average gross wage and registered in the single system, is sent by it to a plant abroad. Čl. 16 st. 1 fixes
their base at a quarter of the average, čl. 16a at the lowest wage; the two amounts differ. A textile worker at home falls under čl. 16 alone, a posted builder under čl. 16a alone. -/
theorem conflict : GenuineConflict cl16 cl16a :=
  genuine_of_one_act (collide_of_ne witness ⟨rfl, by decide⟩ ⟨rfl, rfl⟩ (by decide)) rfl
    (t₁ := { witness with posted := false }) (t₂ := { witness with textile := false })
    ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: in a month in which the two amounts are equal nothing collides. -/
theorem no_collision_if_equal (w : Worker) (h : 4 * w.lowest = w.average) : ¬ Collide cl16 cl16a w :=
  fun hc => hc.2.2 w.lowest ⟨h, rfl⟩

/-- Control: if tač. 13 took its persons out of tač. 12 while the posting lasts, nothing collides. -/
theorem no_conflict_if_item13_exclusive :
    ¬ GenuineConflict { cl16 with exceptions := [{ source := zd "čl. 3 st. 1 tač. 13", holds := item13 }] } cl16a :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_cons_self ..) hc.2.1.1

/-- Control: nor if tač. 12 took its persons out of tač. 13. -/
theorem no_conflict_if_item12_exclusive :
    ¬ GenuineConflict cl16 { cl16a with exceptions := [{ source := zd "čl. 3 st. 1 tač. 12", holds := item12 }] } :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1

end BihLaw.Findings.Bih3593
