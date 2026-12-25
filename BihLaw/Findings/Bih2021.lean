import BihLaw.Defeasible

/-!
# BIH-2021: two copies of the certificate on the preliminary medical examination, none for the employer (FBiH rulebook 9/23 čl. 7 st. 6), and the report to the employer within 15 days (Zakon o zaštiti na radu čl. 58 st. 2): no conflict

Formalized in MH-1444. **Rejected.** "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o
postupku raspoređivanja radnika na poslove sa povećanim rizikom i o postupku prethodnih i periodičnih ljekarskih pregleda …, Službene novine Federacije
BiH 9/23, 29/25, in force 9. 2. 2023.

* ZZNR čl. 58 st. 2: 'O rezultatima odgovarajućeg ljekarskog pregleda radnika, ovlaštena zdravstvena ustanova vodi evidenciju i u roku od 15 dana od
  izvršenog pregleda o tome dostavlja izvještaj poslodavcu.' The examinations are those of čl. 57 st. 1 (čl. 58 st. 1): the preliminary and the periodic one.
* Rulebook čl. 7 st. 5: 'Izvještaj o izvršenom prethodnom ljekarskom pregledu sa ocjenom radne sposobnosti – ljekarsko uvjerenje sačinjava doktor medicine …'
* Rulebook čl. 7 st. 6: 'Izvještaj iz stava (5) … sačinjava se u dva primjerka, od kojih se jedan izdaje licu upućenom na obavljanje prethodnog
  ljekarskog pregleda, dok drugi primjerak zadržava odjeljenje za medicinu rada …'

**The reading.** St. 6 says how many copies of one document are made and where those two go. It does not say that the employer gets nothing else.
1. The document of čl. 7 st. 5 is the 'ljekarsko uvjerenje', the certificate on which ZZNR čl. 24 st. 3 and rulebook čl. 6 st. 1 rest the assignment to the job.
   ZZNR čl. 58 st. 2 asks for something it describes by its subject: a report 'o rezultatima' of the examination. The law sets no form or number of copies for it.
2. No word of čl. 7 forbids a further report ('samo', 'isključivo', 'ne dostavlja se'). The rulebook itself knows reports to the employer
   beside the two-copy form: the group report of čl. 8 st. 8.
3. A bylaw made to carry out the law is read, where its words allow, so that both apply.
So the institution gives the person one copy, keeps the other and reports the results to the employer within 15 days (`both_honoured`).

**What the rejection rests on.** If the report of čl. 58 st. 2 had to be one of the original copies of the form itself, the conflict would be genuine
(`conflict_if_same_document`). For that reading speaks čl. 8 st. 6 and 7, which send the employer a copy of the form after a periodic examination and
repeat the 15 days, and that both texts say 'izvještaj'. It is not taken, because the law does not name the form. What remains is that the
rulebook does not mention the employer's report on the preliminary examination: an omission, which the law fills.
-/

namespace BihLaw.Findings.Bih2021

open BihLaw

inductive Kind where
  /-- 'prethodni ljekarski pregled' -/
  | preliminary
  /-- 'periodični ljekarski pregled' -/
  | periodic
  deriving DecidableEq, Repr

/-- An examination of čl. 57 st. 1 of the law, carried out by the authorised health institution. Days are calendar days from any common start. -/
structure Examination where
  kind : Kind
  /-- the job is one with increased risk -/
  increasedRisk : Bool
  carriedOut : Nat
  deriving Repr

/-- What the institution does with the results. -/
structure Handling where
  /-- original copies of the prescribed form made -/
  copies : Nat
  toPerson : Nat
  kept : Nat
  toEmployer : Nat
  /-- the results are entered in the institution's records -/
  recorded : Bool
  /-- the day a report on the results, in whatever form, reaches the employer -/
  employerInformed : Option Nat
  deriving Repr

/-- Which document čl. 58 st. 2 of the law asks for. -/
inductive Report where
  /-- any report 'o rezultatima' of the examination -/
  | onResults
  /-- the reading not taken: one of the original copies of the form -/
  | formCopy
  deriving DecidableEq, Repr

/-- ZZNR čl. 58 st. 2 (quoted above). Conditions: an examination of čl. 57 st. 1, preliminary or periodic, for a job with increased risk. Compliant: the
results are recorded and the report reaches the employer within 15 days of the examination. -/
def law (r : Report) : Norm Examination Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
        gazette := "Službene novine Federacije BiH 79/20", article := "čl. 58 st. 2" }
    enacted := 20201107
    scope := fun s => s.increasedRisk = true
    deontic := .duty fun s c => c.recorded = true ∧ (∃ d, c.employerInformed = some d ∧ s.carriedOut ≤ d ∧ d ≤ s.carriedOut + 15) ∧
      (r = .formCopy → 1 ≤ c.toEmployer) }

/-- Rulebook čl. 7 st. 6 (quoted above). Conditions: a preliminary examination for a job with increased risk (čl. 7 st. 1). Compliant: two copies, one given
to the person, one kept; no more copies are handed out than are made. -/
def rulebook : Norm Examination Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku raspoređivanja radnika na poslove sa povećanim rizikom i o postupku prethodnih i periodičnih ljekarskih pregleda radnika koji obavljaju poslove sa povećanim rizikom",
        gazette := "Službene novine Federacije BiH 9/23, 29/25", article := "čl. 7 st. 6" }
    enacted := 20230209
    scope := fun s => s.kind = .preliminary ∧ s.increasedRisk = true
    deontic := .duty fun _ c => c.copies = 2 ∧ c.toPerson = 1 ∧ c.kept = 1 ∧ c.toPerson + c.kept + c.toEmployer ≤ c.copies }

/-- In every situation one conduct meets both: one copy to the person, one kept, the results recorded and reported to the employer. -/
theorem both_honoured (s : Examination) :
    ∃ c : Handling, (c.recorded = true ∧ (∃ d, c.employerInformed = some d ∧ s.carriedOut ≤ d ∧ d ≤ s.carriedOut + 15) ∧
        (Report.onResults = .formCopy → 1 ≤ c.toEmployer)) ∧
      (c.copies = 2 ∧ c.toPerson = 1 ∧ c.kept = 1 ∧ c.toPerson + c.kept + c.toEmployer ≤ c.copies) :=
  ⟨⟨2, 1, 1, 0, true, some s.carriedOut⟩,
    ⟨rfl, ⟨s.carriedOut, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩, fun h => nomatch h⟩, rfl, rfl, rfl, Nat.le_refl 2⟩

/-- The rejection: the two duties never collide. -/
theorem not_genuine : ¬ GenuineConflict rulebook (law .onResults) := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  obtain ⟨c, hl, hr⟩ := both_honoured s
  exact h c ⟨hr, hl⟩

/-- Both duties do govern one situation, so the rejection is not for want of overlap: a welder examined before starting work. -/
theorem overlap : rulebook.applies ⟨.preliminary, true, 0⟩ ∧ (law .onResults).applies ⟨.preliminary, true, 0⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The reading **not** taken, that of the candidate: were the law's report an original copy of the form, none of the two would be left for the employer. -/
theorem conflict_if_same_document : GenuineConflict rulebook (law .formCopy) := by
  refine ⟨⟨.preliminary, true, 0⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, ?_⟩
  · intro c ⟨⟨h1, h2, h3, h4⟩, _, _, h⟩
    have := h rfl
    omega
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2021
