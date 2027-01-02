import BihLaw.Defeasible

/-!
# BIH-4076, cross-check (MH-3971): expert bodies a health institution may set up, and the fine for not setting them up

Written from the articles, before the first module was opened. Brčko Zakon o zdravstvenoj zaštiti:
* čl. 70: 'Zdravstvena ustanova može uspostaviti stručna tijela.' Čl. 90 st. 1: 'U zdravstvenoj ustanovi mogu se uspostaviti sljedeća stručna tijela: a) stručno vijeće;
  b) etički odbor; c) komisija za lijekove i d) komisija za unapređenje kvaliteta rada.' St. 4: several institutions may have joint bodies.
* čl. 176 st. 1 tač. v: 'Novčanom kaznom do 15.000 KM kaznit će se zdravstvena ustanova za prekršaj ako: … ne formira stručna tijela (članovi 91, 92, 93 i 94)'.

**The choice.** 'Može', 'mogu se' leave the setting up to the institution: čl. 69, just before, says of the bodies every institution has that they manage it ('upravlja',
'rukovodi'). So leaving the bodies out is allowed. If the words only gave the power to set them up, nothing would collide (`no_conflict_if_power_only`).

**The fine as a duty.** A misdemeanour may be an omission (Brčko Zakon o prekršajima čl. 3 st. 2); what is fined is forbidden. Čl. 91 to 94, which the item cites, only say
what each body is and does; they order no setting up. So read as fining only the breach of a duty found there, the item would fine nothing, and it is read as written. One
duty stands elsewhere: before a medical trial the ethics committee decides (čl. 36 st. 11), and trials are banned in private institutions (st. 12). The item kept to that case
leaves no collision for an institution without trials (`no_conflict_if_trials_only`), but it cites four articles on four bodies and not čl. 36.

**How many bodies.** The item may be met by any one body or only by all four. The witness has none, so it breaks both.

**Priority.** One act, both for every health institution (čl. 2 tač. b): equal conditions, no clause.
-/

namespace BihLaw.Findings.Bih4076CrossCheck

/-- Who decides on its bodies. -/
structure Operator where
  /-- A health institution, public or private (čl. 2 tač. b), not a private practice. -/
  healthInstitution : Bool
  /-- It carries out medical trials (čl. 36). -/
  trials : Bool

/-- The bodies it has, of its own or jointly with others (čl. 90 st. 4). -/
structure Bodies where
  council : Bool
  ethics : Bool
  medicines : Bool
  quality : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article := article }

/-- Čl. 70, 90 st. 1: a health institution may set up the bodies; with or without them, both are allowed. -/
def may : Norm Operator Bodies :=
  { source := src "čl. 70; čl. 90 st. 1"
    enacted := 20111111
    scope := fun s => s.healthInstitution = true
    deontic := .permission fun _ _ => True }

/-- At least one body. The weaker demand; whoever meets the stronger one (all four) meets it too. -/
def Some' (c : Bodies) : Prop := c.council = true ∨ c.ethics = true ∨ c.medicines = true ∨ c.quality = true

/-- Čl. 176 st. 1 tač. v: a health institution that does not form the bodies of čl. 91 to 94 is fined. -/
def must : Norm Operator Bodies :=
  { source := src "čl. 176 st. 1 tač. v"
    enacted := 20111111
    scope := fun s => s.healthInstitution = true
    deontic := .duty fun _ c => Some' c }

/-- A dental surgery organised as a health institution, without trials. -/
def witness : Operator := { healthInstitution := true, trials := false }

/-- It sets up none of the bodies. -/
def none' : Bodies := { council := false, ethics := false, medicines := false, quality := false }

theorem not_some : ¬ Some' none' := by
  intro h
  rcases h with h | h | h | h <;> exact Bool.noConfusion h

/-- The witness: čl. 70 and 90 leave it to the surgery whether to have the bodies; it has none, and čl. 176 fines it. -/
theorem conflict : GenuineConflict may must :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, none', trivial, not_some⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The item asking for all four bodies. -/
def mustAll : Norm Operator Bodies :=
  { must with deontic := .duty fun _ c => c.council = true ∧ c.ethics = true ∧ c.medicines = true ∧ c.quality = true }

/-- The same result if all four are needed. -/
theorem conflict_if_all : GenuineConflict may mustAll :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, none', trivial, fun h => Bool.noConfusion h.1⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- 'Može' as a power to set the bodies up, silent on leaving them out. -/
def powerOnly : Norm Operator Bodies := { may with deontic := .permission fun _ c => Some' c }

theorem no_conflict_if_power_only : ¬ GenuineConflict powerOnly must :=
  fun ⟨_, hc, _⟩ => hc.2.2.elim fun _ h => h.2 h.1

/-- The fine only for an institution that carries out trials. -/
def mustForTrials : Norm Operator Bodies := { must with scope := fun s => s.healthInstitution = true ∧ s.trials = true }

/-- Then an institution without trials is not fined, and for the others the item is the special rule. -/
theorem no_conflict_if_trials_only : ¬ GenuineConflict may mustForTrials :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr (settled_specialis_within_act (a := mustForTrials) (b := may) rfl rfl rfl
    ⟨fun _ h => h.1, witness, rfl, fun h => Bool.noConfusion h.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h))) hg

end BihLaw.Findings.Bih4076CrossCheck
