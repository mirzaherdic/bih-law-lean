import BihLaw.Defeasible

/-!
# BIH-2731: an application for an environmental permit not completed in time: dismissed (čl. 87 st. 2) or refused (čl. 92 st. 1)

FBiH Zakon o zaštiti okoliša (15/21).

* Čl. 87 st. 1: 'Ukoliko zahtjev ne sadrži propisane podatke ili dokumentaciju iz člana 86. nadležno ministarstvo će zatražiti od podnosioca zahtjeva da
  dostavi podatke ili dokumentaciju koji nedostaju.' St. 2: 'Ako podnosiocj zahtjeva ne dostavi tražene podatke ili dokumentaciju u određenom roku,
  nadležno ministarstvo će bez odgađanja donijeti zaključak o odbacivanju zahtjeva.'
* Čl. 92 st. 1: 'Nadležno ministarstvo za izdavanje okolinske dozvole će odbiti zahtjev za izdavanje iste ukoliko zahtjev nije blagovremeno upotpunjen ili
  sadrži netačne podatke koji su od uticaja za izdavanje okolinske dozvole.' St. 4: a 'Rješenje o odbijanju zahtjeva' goes to the applicant and the inspection.

**Two outcomes.** The law names a conclusion that dismisses and a decision that refuses. The procedure law, which čl. 87 st. 3 brings in, keeps them apart: an
application not put in order is deemed never filed, by a conclusion (Zakon o upravnom postupku čl. 67 st. 2); a decision rules on the matter. If 'odbiti' were only a
loose word for every negative end, nothing would collide (`no_collision_if_loose`).

**The cases compared.** 'Nije blagovremeno upotpunjen' and 'sadrži netačne podatke' are different facts, so they are compared one by one. The first has
the cases of čl. 87 st. 2: something is missing, a time was set to supply it, and it was not supplied in that time (also when it came late). 'Blagovremeno' needs
such a time, and čl. 87 st. 1 is where the ministry sets it. Compared whole, čl. 92 st. 1 is the wider rule and čl. 87 prevails (`settled_if_whole`); so too if the
first ground also took in the papers of a renewal (čl. 93 st. 4), which čl. 87 st. 1 does not name (`settled_if_renewal_too`). Either way the words 'nije
blagovremeno upotpunjen' would decide nothing, or almost nothing. No words of the act choose.
-/

namespace BihLaw.Findings.Bih2731

/-- An application for an environmental permit before the competent ministry. -/
structure Application where
  /-- Data or documents of čl. 86 are missing. -/
  lacksArt86 : Bool
  /-- On renewal: a paper of čl. 93 st. 4 is missing. -/
  lacksRenewalPaper : Bool
  /-- The ministry asked for what is missing and set a time (čl. 87 st. 1). -/
  asked : Bool
  suppliedInTime : Bool
  /-- It contains inaccurate data that bear on the permit. -/
  inaccurate : Bool
  deriving Repr

/-- How the ministry ends the procedure. -/
inductive Ending where
  /-- A conclusion that dismisses the application ('zaključak o odbacivanju'). -/
  | dismissed
  /-- A decision that refuses it ('rješenje o odbijanju'). -/
  | refused
  | granted
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- Čl. 87 st. 2 (quoted above): what čl. 86 asks for is missing, was asked for, and was not supplied in the time set. -/
def NotSupplied (a : Application) : Prop :=
  a.lacksArt86 = true ∧ a.asked = true ∧ a.suppliedInTime = false

/-- The duty to dismiss. -/
def dismissal : Norm Application Ending :=
  { source := src "čl. 87 st. 2", scope := NotSupplied, deontic := .duty fun _ e => e = .dismissed }

/-- Čl. 92 st. 1, first ground ('nije blagovremeno upotpunjen'): incomplete, and not completed in the time set. The duty to refuse, by a decision (st. 4). -/
def refusal : Norm Application Ending :=
  { source := src "čl. 92 st. 1, 4", scope := fun a => a.lacksArt86 = true ∧ a.asked = true ∧ a.suppliedInTime = false
    deontic := .duty fun _ e => e = .refused }

/-- The waste management plan is missing (čl. 86 st. 3 tač. m), is asked for, and never comes. -/
def witness : Application :=
  { lacksArt86 := true, lacksRenewalPaper := false, asked := true, suppliedInTime := false, inaccurate := false }

theorem collide : Collide dismissal refusal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Ending.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: an operator applies without the waste management plan, is given 15 days to add it and sends nothing. Čl. 87 st. 2 has the ministry
dismiss the application, čl. 92 st. 1 has it refuse it. One act, the same cases, no clause on priority. -/
theorem conflict : GenuineConflict dismissal refusal :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 92 st. 1 compared whole, with its second ground. -/
def refusalWhole : Norm Application Ending :=
  { refusal with scope := fun a => NotSupplied a ∨ a.inaccurate = true }

/-- Then čl. 87 st. 2 is the narrower rule and the application is dismissed. -/
theorem settled_if_whole : Settled dismissal refusalWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, { witness with suppliedInTime := true, inaccurate := true }, Or.inr rfl, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The first ground of čl. 92 st. 1 if it also took in the papers of a renewal. -/
def refusalWithRenewal : Norm Application Ending :=
  { refusal with scope := fun a => (a.lacksArt86 = true ∨ a.lacksRenewalPaper = true) ∧ a.asked = true ∧ a.suppliedInTime = false }

theorem settled_if_renewal_too : Settled dismissal refusalWithRenewal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2⟩, { witness with lacksArt86 := false, lacksRenewalPaper := true }, ⟨Or.inr rfl, rfl, rfl⟩,
      fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- 'Odbiti' as a loose word for every negative end, a dismissal among them. -/
def refusalLoose : Norm Application Ending :=
  { refusal with deontic := .duty fun _ e => e = .refused ∨ e = .dismissed }

theorem no_collision_if_loose (a : Application) : ¬ Collide dismissal refusalLoose a :=
  fun h => h.2.2 .dismissed ⟨rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih2731
