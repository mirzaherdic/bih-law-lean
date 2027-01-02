import BihLaw.Defeasible

/-!
# BIH-2716: whom the governing board appoints as director of a federal institution of social protection (FBiH decree 95/22 čl. 26 st. 1 vs appointments law čl. 12 st. 3)

Formalized in MH-3079. Decree: 95/22. Laws: appointments law (12/03, 34/03, 65/13); ZUSZ (64/22).

* Decree čl. 26 st. 1: 'Na osnovu Liste uspješnih kandidata, upravni odbor … odabire kandidata koji će biti imenovan na poziciju direktora te ustanove.' St. 2: the limit on terms; st. 3: the Government's consent.
* Decree čl. 24 st. 2: the order on the list follows the marks of the interview, from higher to lower. Čl. 28 st. 4: if the selected candidate cannot be appointed, 'drugog kandidata s Liste' is proposed.
* Appointments law čl. 12 st. 3: the responsible official 'će, osim ako ima opravdane razloge (s dokazima koji to potvrđuju) da vjeruje da principi i procedure utvrđeni ovim zakonom nisu ispoštovani ili da bi
  imenovanje bilo kojeg od kandidata … dovelo do sukoba interesa, osigurati da se izvrši konačno imenovanje kandidata koji je prvi na rang-listi u skladu s postojećim zakonima, pravilima i propisima'.
* ZUSZ čl. 86 st. 3: what ZUSZ does not regulate on the procedure of appointing the boards and directors follows the appointments law. ZUSZ čl. 61 and 62 say who appoints, with whose consent and under which conditions,
  not which of the listed candidates.

**Readings.**
* *Is the board bound?* The sentence addresses the responsible official, for an institution of the Parliament the Parliament (čl. 2 st. 1 tač. 1.6), who must ensure the result; čl. 18 leaves the appointing body as it is.
  Taken: the rule fixes who is to be appointed and through ZUSZ čl. 86 st. 3 holds for the board's appointment; a duty to ensure the appointment of the first says nothing if the appointing body may take another
  (`bindsBoard`). If it binds only the Parliament, nothing collides (`no_conflict_if_only_founder`).
* *Is the board free?* Taken: 'odabire' gives a choice among the listed, and čl. 28 st. 4 speaks of another candidate from the list, not of the next. If 'na osnovu Liste' means in its order, nothing collides
  (`no_conflict_if_in_order`).
No words decide either.

**Exceptions of the law.** (1) Justified reasons with evidence: whether reasons are justified is an open term, but where no evidence is offered the exception cannot hold, so the theorem needs no hypothesis.
(2) 'U skladu s postojećim zakonima': the first cannot be appointed (a bar of ZUSZ čl. 63, a third term, consent refused).

**Priority.** A bylaw against a law of one legal order: never settled; the law prevails.
-/

namespace BihLaw.Findings.Bih2716

/-- The appointment of a director from a list. -/
structure Appointment where
  /-- The number of candidates on the list. -/
  listed : Nat
  /-- Evidence is offered of a breach of the procedure or of a conflict of interest. -/
  evidence : Bool
  /-- The first on the list can lawfully be appointed (no bar, terms not used up, consent not refused). -/
  firstEligible : Bool

/-- The rank on the list of the candidate the board appoints. -/
abbrev Chosen := Nat

def decree (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite",
    gazette := "Službene novine Federacije BiH 95/22", article }

def appointments (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- 'Opravdane razloge' (appointments law čl. 12 st. 3). -/
def justified : OpenTerm Appointment :=
  { term := "opravdane razloge (s dokazima koji to potvrđuju)", source := appointments "čl. 12 st. 3", decidedBy := "the responsible official",
    why := "the law does not say when reasons are justified; it only asks for evidence" }

/-- Decree čl. 26 st. 1 (quoted above): a list has been delivered. Allowed: a listed candidate, the first only if eligible. `inOrder`: the choice follows the order of the list. -/
def select (inOrder : Prop) : Norm Appointment Chosen :=
  { source := decree "čl. 26 st. 1"
    scope := fun s => 1 ≤ s.listed
    deontic := .permission fun s c => 1 ≤ c ∧ c ≤ s.listed ∧ (c = 1 → s.firstEligible = true) ∧ (inOrder → s.firstEligible = true → s.evidence = false → c = 1) }

/-- Appointments law čl. 12 st. 3 with ZUSZ čl. 86 st. 3 (quoted above). -/
def first (bindsBoard : Prop) : Norm Appointment Chosen :=
  { source := appointments "čl. 12 st. 3"
    scope := fun s => bindsBoard ∧ 1 ≤ s.listed
    exceptions := [
      { source := appointments "čl. 12 st. 3", holds := fun s => s.evidence = true ∧ justified.Holds s },
      { source := appointments "čl. 12 st. 3 ('u skladu s postojećim zakonima')", holds := fun s => s.firstEligible = false }]
    deontic := .duty fun _ c => c = 1 }

def witness : Appointment := { listed := 2, evidence := false, firstEligible := true }

theorem applies_first : (first True).applies witness := by
  refine ⟨⟨trivial, by decide⟩, ?_⟩
  intro e he hh
  rcases List.mem_cons.mp he with h | h
  · rw [h] at hh; exact Bool.noConfusion hh.1
  · rw [List.mem_singleton.mp h] at hh; exact Bool.noConfusion hh

/-- The witness in words: two candidates are on the list for director, nothing stands against the first and no evidence of a breach or a conflict of interest is offered. The decree lets the board select the second; under
the law the first is to be appointed. -/
theorem conflict : GenuineConflict (select False) (first True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (show 1 ≤ 2 by decide), applies_first, 2,
      ⟨by decide, by decide, fun h => absurd h (by decide), fun h => h.elim⟩, fun h => absurd h (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The reading not taken: the rule binds only the founder, not the board. -/
theorem no_conflict_if_only_founder : ¬ GenuineConflict (select False) (first False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- The reading not taken: the board selects in the order of the list. Where no evidence is offered nothing collides. -/
theorem no_conflict_if_in_order (s : Appointment) (he : s.evidence = false) : ¬ GenuineConflictAt (select True) (first True) s := by
  intro ⟨⟨_, hf, c, hc, hn⟩, _⟩
  have hel : s.firstEligible = true := by
    cases hs : s.firstEligible with
    | true => rfl
    | false => exact absurd hs (hf.2 _ (List.mem_cons.mpr (Or.inr (List.mem_singleton.mpr rfl))))
  exact hn (hc.2.2.2 trivial hel he)

end BihLaw.Findings.Bih2716
