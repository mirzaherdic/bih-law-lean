import BihLaw.Defeasible

/-!
# BIH-3387 (rejected): timely withdrawal of the traveller for an unavoidable cause or with a replacement

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

Čl. 877:
* st. 2: "Ako putnik pre početka putovanja odustane od ugovra u razumnom roku koji se određuje s obzirom na vrstu aranžmana
  (blagovremeni odustanak), organizator putovanja ima pravo samo na naknadu administrativnih troškova."
* st. 4: "Organizator putovanja ima pravo samo na naknadu učinjenih troškova ako je putnik odustao od ugovora zbog okolnosti
  koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora, predstavljale opravdan razlog da
  ne zaključi ugovor, kao i u slučaju ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator."

'Samo' in st. 4 lowers what the organiser could claim without it (the percentage of st. 3, the full price of st. 5). After a
timely withdrawal it could claim administrative costs alone, so there is nothing to lower and st. 2 stays (`not_genuine`). The
same holds if both paragraphs only set ceilings (`no_collision_if_ceilings`). If st. 4 gave a right of its own to the costs in
every case, the two would collide (`conflict_if_own_right`).
-/

namespace BihLaw.Findings.Bih3387

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- When the traveller withdraws, and from what kind of journey. -/
structure Timing where
  /-- 'vrsta aranžmana' (st. 2). -/
  arrangement : String
  daysBeforeStart : Nat
  deriving Repr

/-- St. 2: the withdrawal is timely. -/
def reasonableTime : OpenTerm Timing :=
  { term := "u razumnom roku koji se određuje s obzirom na vrstu aranžmana"
    source := zoo "čl. 877 st. 2"
    decidedBy := "the court deciding the dispute between the organiser and the traveller"
    why := "the law gives no number of days" }

/-- A traveller withdraws from a contract on an organised journey. Sums in fening. -/
structure Withdrawal where
  /-- 'pre početka putovanja' (st. 2); otherwise 'nakon početka putovanja' (st. 5). -/
  beforeStart : Bool
  timing : Timing
  /-- 'zbog okolnosti koje nije mogao izbeći ili otkloniti i koje bi, da su postojale u vreme zaključenja ugovora,
  predstavljale opravdan razlog da ne zaključi ugovor' (st. 4). -/
  unavoidableCause : Bool
  /-- 'ako je putnik obezbedio odgovarajuću zamenu ili je zamenu našao sam organizator' (st. 4). -/
  replacementFound : Bool
  /-- 'administrativni troškovi' (st. 2). -/
  administrativeCosts : Nat
  /-- 'učinjeni troškovi' (st. 4). -/
  costsIncurred : Nat
  deriving Repr

/-- St. 2: after a timely withdrawal the organiser may claim no more than the administrative costs. The conduct is the sum it
claims. -/
def onlyAdministrative : Norm Withdrawal Nat :=
  { source := zoo "čl. 877 st. 2"
    scope := fun s => s.beforeStart = true ∧ reasonableTime.Holds s.timing
    deontic := .duty fun s claim => claim ≤ s.administrativeCosts }

/-- St. 4 as a right of its own in every case of its causes: the organiser may claim the costs incurred. -/
def mayClaimCosts : Norm Withdrawal Nat :=
  { source := zoo "čl. 877 st. 4"
    scope := fun s => s.unavoidableCause = true ∨ s.replacementFound = true
    deontic := .permission fun s claim => claim ≤ s.costsIncurred }

/-- St. 4 as the reduction its 'samo' says it is: where st. 2 already leaves only the administrative costs, it does not give
more. -/
def mayClaimReduced : Norm Withdrawal Nat :=
  { mayClaimCosts with
    exceptions := [{ source := zoo "čl. 877 st. 2", holds := onlyAdministrative.scope }] }

theorem not_genuine : ¬ GenuineConflict mayClaimReduced onlyAdministrative := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- Long before the journey the traveller falls ill and withdraws; the organiser has spent 200 KM, 20 KM of it on
administration. -/
def illness : Withdrawal :=
  { beforeStart := true, timing := { arrangement := "two weeks by the sea", daysBeforeStart := 120 }, unavoidableCause := true, replacementFound := false,
    administrativeCosts := 2000, costsIncurred := 20000 }

/-- So read, st. 4 keeps its own cases: the same illness, when the withdrawal is late. -/
theorem late_withdrawal (t : Timing) (ht : ¬ reasonableTime.Holds t) :
    mayClaimReduced.applies { illness with timing := t } := by
  refine ⟨Or.inl rfl, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact ht h.2

/-! ## The other readings -/

/-- St. 4 if it only set a ceiling. -/
def costsCeiling : Norm Withdrawal Nat :=
  { mayClaimCosts with deontic := .duty fun s claim => claim ≤ s.costsIncurred }

/-- Two ceilings never clash: the lower one honours both. -/
theorem no_collision_if_ceilings : ¬ GenuineConflict costsCeiling onlyAdministrative := by
  intro ⟨_, h⟩
  exact h.1.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- If st. 4 gave the organiser the costs incurred also after a timely withdrawal, the 200 KM it allows would be forbidden by
st. 2, and the traveller with a good cause would owe more than one without. -/
theorem conflict_if_own_right (h : Determined [reasonableTime] illness.timing) :
    GenuineConflict mayClaimCosts onlyAdministrative :=
  ⟨illness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩,
      20000, Nat.le_refl 20000, (by decide : ¬ 20000 ≤ 2000)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { illness with beforeStart := false }) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { illness with unavoidableCause := false })
        ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩
        (fun h => h.elim Bool.noConfusion Bool.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3387
